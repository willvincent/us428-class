/* SPDX-License-Identifier: GPL-2.0-or-later
 *
 * us428-boot — turns a freshly powered TASCAM US-428 into a class-compliant
 * USB Audio + MIDI device, then exits. After that macOS's own drivers do
 * everything; nothing of ours stays running.
 *
 *   1604:8000                 bare chip      -> upload us428fw-class.ihx
 *   1604:8001 bcdDevice 1.01  boot mode      -> send FPGA bitstream on EP2,
 *                                               then vendor request 0xC1
 *   1604:8001 bcdDevice 2.01  class mode     -> done
 *   1604:8001 other           Tascam's own firmware (loaded by another
 *                                               driver): needs a power cycle
 *
 * Started by launchd when the bare chip appears (see the plist), or by hand.
 */
#include "usb_boot.h"
#include "platform.h"
#include "hwtest.h"

#include <signal.h>
#include <errno.h>

#include <getopt.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
#ifdef __APPLE__
#include <xpc/xpc.h>
#include <dispatch/dispatch.h>
#endif

#ifndef US428_FIRMWARE_DIR
#define US428_FIRMWARE_DIR "/Library/Application Support/US428"
#endif

#define BCD_BOOT   0x0101
#define BCD_CLASS  0x0201
#define VREQ_STATUS 0xC0
#define VREQ_CLASS  0xC1

static const char *g_dir = US428_FIRMWARE_DIR;
static int g_diag;

/* while --hwtest runs, the launchd-started instance must leave the unit alone */
#define HOLD_PATH "/tmp/us428-boot.hold"

static int hold_active(void)
{
    FILE *f = fopen(HOLD_PATH, "r");
    if (!f) return 0;
    int pid = 0;
    int ok = fscanf(f, "%d", &pid) == 1;
    fclose(f);
    return ok && pid > 0 && (kill(pid, 0) == 0 || errno == EPERM);
}

/* -d: describe a device in detail */
static void diag_device(libusb_device *dev, const char *when)
{
    if (!g_diag) return;
    struct libusb_device_descriptor dd;
    if (libusb_get_device_descriptor(dev, &dd)) return;
    printf("--- %s: %04x:%04x bcdDevice %x.%02x class %02x, bus %d port %d, %s speed\n", when,
           dd.idVendor, dd.idProduct, dd.bcdDevice >> 8, dd.bcdDevice & 0xFF, dd.bDeviceClass,
           libusb_get_bus_number(dev), libusb_get_port_number(dev),
           libusb_get_device_speed(dev) == LIBUSB_SPEED_FULL ? "full" : "other");
    libusb_device_handle *h;
    if (libusb_open(dev, &h) == 0) {
        unsigned char s[128];
        if (dd.iProduct && libusb_get_string_descriptor_ascii(h, dd.iProduct, s, sizeof s) > 0)
            printf("    product \"%s\"\n", s);
        if (dd.idProduct == US428_PID_WARM && (dd.bcdDevice == 0x0101 || dd.bcdDevice == 0x0201)) {
            uint8_t st[4];
            if (libusb_control_transfer(h, 0xC0, 0xC0, 0, 0, st, 4, 1000) == 4)
                printf("    firmware v%u: class mode %s, FPGA %s, rate code 0x%02x (%s)\n", st[2],
                       st[0] ? "on" : "off", st[1] ? "loaded" : "not loaded", st[3],
                       st[3] == 0x08 ? "44.1 kHz" : st[3] == 0x09 ? "48 kHz" : "not set");
        }
        libusb_close(h);
    } else {
        printf("    (can't open it for strings; normal once macOS's drivers own it)\n");
    }
    struct libusb_config_descriptor *cfg;
    if (libusb_get_active_config_descriptor(dev, &cfg) == 0 ||
        libusb_get_config_descriptor(dev, 0, &cfg) == 0) {
        printf("    configuration: %d interface(s), %d bytes\n", cfg->bNumInterfaces, cfg->wTotalLength);
        static const char *cls[] = { [1] = "audio" };
        for (int i = 0; i < cfg->bNumInterfaces; i++)
            for (int a = 0; a < cfg->interface[i].num_altsetting; a++) {
                const struct libusb_interface_descriptor *id = &cfg->interface[i].altsetting[a];
                printf("      if %d alt %d: class %02x/%02x %s", id->bInterfaceNumber, id->bAlternateSetting,
                       id->bInterfaceClass, id->bInterfaceSubClass,
                       id->bInterfaceClass == 1 ? (id->bInterfaceSubClass == 1 ? "audio control" :
                       id->bInterfaceSubClass == 2 ? "audio stream" : "MIDI") : id->bInterfaceClass == 0xFF ? "vendor" : "");
                for (int e = 0; e < id->bNumEndpoints; e++)
                    printf(" ep%02x/%d", id->endpoint[e].bEndpointAddress, id->endpoint[e].wMaxPacketSize);
                printf("\n");
            }
        (void)cls;
        libusb_free_config_descriptor(cfg);
    }
    fflush(stdout);
}

typedef enum { ST_NONE, ST_COLD, ST_BOOT, ST_CLASS, ST_FOREIGN } state_t;

static state_t find(libusb_context *ctx, libusb_device **out)
{
    libusb_device **list;
    ssize_t n = libusb_get_device_list(ctx, &list);
    state_t st = ST_NONE;
    *out = NULL;
    for (ssize_t i = 0; i < n && st == ST_NONE; i++) {
        struct libusb_device_descriptor dd;
        if (libusb_get_device_descriptor(list[i], &dd) || dd.idVendor != TASCAM_VID) continue;
        if (dd.idProduct == US428_PID_COLD) st = ST_COLD;
        else if (dd.idProduct == US428_PID_WARM)
            st = dd.bcdDevice == BCD_CLASS ? ST_CLASS : dd.bcdDevice == BCD_BOOT ? ST_BOOT : ST_FOREIGN;
        else continue;
        *out = libusb_ref_device(list[i]);
    }
    if (n >= 0) libusb_free_device_list(list, 1);
    return st;
}

static int do_cold(libusb_device *dev)
{
    char path[1024];
    ihx_image_t img;
    snprintf(path, sizeof path, "%s/us428fw-class.ihx", g_dir);
    if (ihx_load(path, &img)) return -1;
    libusb_device_handle *h;
    int r = libusb_open(dev, &h);
    if (r) { LOGE("open: %s", libusb_error_name(r)); ihx_free(&img); return -1; }
    r = us428_upload_8051(h, &img);
    libusb_close(h);
    ihx_free(&img);
    return r;
}

static int vendor_status(libusb_device_handle *h, uint8_t st[4])
{
    int r = libusb_control_transfer(h, 0xC0, VREQ_STATUS, 0, 0, st, 4, 1000);
    if (r != 4) { LOGE("status request failed: %s", r < 0 ? libusb_error_name(r) : "short"); return -1; }
    return 0;
}

static int do_boot(libusb_device *dev)
{
    char p1[1024], p2[1024];
    snprintf(p1, sizeof p1, "%s/us428.prepad", g_dir);
    snprintf(p2, sizeof p2, "%s/us428.rbt", g_dir);
    libusb_device_handle *h;
    int r = libusb_open(dev, &h);
    if (r) { LOGE("open: %s", libusb_error_name(r)); return -1; }
    int conf = 0;
    if (libusb_get_configuration(h, &conf) == 0 && conf == 0) libusb_set_configuration(h, 1);
    if (libusb_kernel_driver_active(h, 0) == 1) libusb_detach_kernel_driver(h, 0);
    r = libusb_claim_interface(h, 0);
    if (r) { LOGE("claim interface: %s", libusb_error_name(r)); libusb_close(h); return -1; }

    uint8_t st[4];
    if (vendor_status(h, st)) goto fail;
    LOGI("boot-mode firmware v%u, FPGA %s", st[2], st[1] ? "already loaded" : "not loaded");
    if (!st[1]) {
        size_t lp = 0, lf = 0;
        uint8_t *prepad = read_file(p1, &lp);
        uint8_t *fpga = rbt_load(p2, &lf);
        if (!prepad || !fpga) { free(prepad); free(fpga); goto fail; }
        r = us428_upload_fpga(h, prepad, lp, fpga, lf);
        free(prepad); free(fpga);
        if (r) goto fail;
        if (vendor_status(h, st)) goto fail;
        if (!st[1]) { LOGE("firmware did not accept the FPGA bitstream"); goto fail; }
        LOGI("FPGA loaded");
    }
    /* switch to class mode; the unit disconnects right after acknowledging */
    r = libusb_control_transfer(h, 0x40, VREQ_CLASS, 0, 0, NULL, 0, 1000);
    if (r < 0 && r != LIBUSB_ERROR_NO_DEVICE && r != LIBUSB_ERROR_PIPE)
        LOGE("switch request returned %s (checking anyway)", libusb_error_name(r));
    libusb_release_interface(h, 0);
    libusb_close(h);
    return 0;
fail:
    libusb_release_interface(h, 0);
    libusb_close(h);
    return -1;
}

/* Drive the unit to class mode. Returns 0 when it's there. */
static int run(libusb_context *ctx, int wait_s)
{
    time_t deadline = time(NULL) + wait_s;
    state_t last = (state_t)-1;
    int errors = 0;
    while (time(NULL) <= deadline) {
        libusb_device *dev;
        state_t st = find(ctx, &dev);
        if (st != last) {
            static const char *nm[] = { "not connected", "unbooted (1604:8000)", "boot mode", "class compliant", "running another firmware" };
            LOGI("US-428: %s", nm[st]);
            last = st;
        }
        int r = 0;
        if (st != ST_NONE) diag_device(dev, "found");
        switch (st) {
        case ST_CLASS:
            libusb_unref_device(dev);
            LOGI("ready: macOS should now list \"US-428\" as an audio and MIDI device");
            return 0;
        case ST_COLD:
            r = do_cold(dev);
            libusb_unref_device(dev);
            sleep(2);              /* firmware renumerates */
            break;
        case ST_BOOT:
            r = do_boot(dev);
            libusb_unref_device(dev);
            sleep(3);              /* 1.5 s disconnect + enumeration */
            break;
        case ST_FOREIGN:
            libusb_unref_device(dev);
            LOGE("the unit is running a different firmware (another US-428 driver loaded it). "
                 "Remove that driver, power the US-428 off and on, and run this again.");
            return 2;
        case ST_NONE:
            usleep(500 * 1000);
            break;
        }
        if (r && ++errors >= 3) { LOGE("giving up after repeated errors"); return 1; }
    }
    LOGE("timed out");
    return 1;
}

int main(int argc, char **argv)
{
    int wait_s = 20, c, hwtest = 0, test_s = 120;
    while ((c = getopt(argc, argv, "f:w:vqdTs:")) != -1) {
        switch (c) {
        case 'f': g_dir = optarg; break;
        case 'w': wait_s = atoi(optarg); break;
        case 'v': g_verbose++; break;
        case 'q': g_verbose = 0; break;
        case 'd': g_diag = 1; g_verbose++; break;
        case 'T': hwtest = 1; break;
        case 's': test_s = atoi(optarg); break;
        default:
            fprintf(stderr,
                "usage: us428-boot [-f firmware-dir] [-w seconds] [-v] [-d]\n"
                "       us428-boot -T [-s seconds] [-f firmware-dir]\n"
                "  -d  diagnostics: describe the unit at every step\n"
                "  -T  hardware test with Tascam's original firmware (surface, LEDs, audio clock)\n");
            return 1;
        }
    }
    if (!hwtest && hold_active()) {
        LOGI("hardware test in progress: leaving the US-428 alone");
        return 0;
    }
#ifdef __APPLE__
    /* when started by launchd for a USB match, take the event so launchd
     * doesn't start us again for the same one */
    xpc_set_event_stream_handler("com.apple.iokit.matching",
                                 dispatch_queue_create("us428.events", NULL),
                                 ^(xpc_object_t e) { (void)e; });
#endif
    libusb_context *ctx;
    if (libusb_init(&ctx)) { LOGE("libusb_init failed"); return 1; }
    if (hwtest) {
        FILE *f = fopen(HOLD_PATH, "w");
        if (f) { fprintf(f, "%d\n", (int)getpid()); fclose(f); }
        int r = us428_hwtest(ctx, g_dir, test_s);
        unlink(HOLD_PATH);
        libusb_exit(ctx);
        return r;
    }
    int r = run(ctx, wait_s);
    libusb_exit(ctx);
    return r;
}
