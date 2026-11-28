/* SPDX-License-Identifier: GPL-2.0-or-later
 *
 * us428-boot --hwtest: check the hardware with Tascam's own, unmodified
 * firmware (the protocol the Linux driver uses), independent of the
 * class-compliant firmware:
 *   - boots the 8051 and the FPGA
 *   - shows every fader, button and wheel as you use them
 *   - walks through every LED
 *   - records 3 s from inputs A-D: measures the unit's real sample clock and
 *     the input levels
 * Power-cycle the unit afterwards to go back to class-compliant mode.
 */
#include "hwtest.h"
#include "usb_boot.h"
#include "platform.h"

#include <math.h>
#include <signal.h>
#include <stdlib.h>
#include <string.h>
#include <sys/time.h>
#include <time.h>
#include <unistd.h>

#define BCD_TASCAM 0x0001
#define EP_CMD   0x04
#define EP_CTLS  0x84
#define EP_CAP_AB 0x88
#define EP_CAP_CD 0x8A

static volatile int g_stop;
static void on_sigint(int s) { (void)s; g_stop = 1; }

static double now_s(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec + ts.tv_nsec / 1e9;
}

/* ------------------------------------------------------------ names */

static const char *button_name(int id)
{
    static char buf[24];
    static const char *n[] = {
        [72] = "RECORD", [73] = "PLAY", [74] = "STOP", [75] = "FFWD", [76] = "REW",
        [77] = "SOLO", [78] = "REC", [79] = "NULL", [80] = "INPUT MONITOR",
        [81] = "BANK <", [82] = "BANK >", [83] = "LOCATE <", [84] = "LOCATE >",
        [85] = "SET", [87] = "INPUT C-D?", [90] = "HIGH", [91] = "HI-MID",
        [92] = "LOW-MID", [93] = "LOW", [120] = "AUX 1", [121] = "AUX 2",
        [122] = "AUX 3", [123] = "AUX 4", [124] = "ASGN", [125] = "F1",
        [126] = "F2", [127] = "F3" };
    if (id >= 96 && id < 104) { snprintf(buf, sizeof buf, "SELECT %d", id - 95); return buf; }
    if (id >= 104 && id < 112) { snprintf(buf, sizeof buf, "MUTE %d", id - 103); return buf; }
    if (id < (int)(sizeof n / sizeof n[0]) && n[id]) return n[id];
    snprintf(buf, sizeof buf, "button %d (unknown)", id);
    return buf;
}

static const char *led_name(int l)
{
    static char buf[24];
    static const char *n[] = {
        [24] = "SOLO", [25] = "INPUT MONITOR", [26] = "BANK <", [27] = "BANK >",
        [28] = "REW", [29] = "FFWD", [30] = "PLAY", [31] = "RECORD",
        [32] = "ANALOG/DIGITAL?", [34] = "NULL", [36] = "LOW", [37] = "LOW-MID",
        [38] = "HI-MID", [39] = "HIGH" };
    if (l < 8)  { snprintf(buf, sizeof buf, "SELECT %d", l + 1); return buf; }
    if (l < 16) { snprintf(buf, sizeof buf, "REC %d", l - 7); return buf; }
    if (l < 24) { snprintf(buf, sizeof buf, "MUTE %d", l - 15); return buf; }
    if (l < (int)(sizeof n / sizeof n[0]) && n[l]) return n[l];
    snprintf(buf, sizeof buf, "LED %d (unknown)", l);
    return buf;
}

static const char *wheel_name[5] = { "EQ GAIN", "EQ FREQ", "EQ Q", "PAN", "JOG" };

/* ------------------------------------------------------------ commands */

static int cmd(libusb_device_handle *h, const uint8_t *b, int n)
{
    int done = 0;
    int r = libusb_bulk_transfer(h, EP_CMD, (unsigned char *)b, n, &done, 1000);
    if (r || done != n) { LOGE("EP4 command failed: %s", libusb_error_name(r)); return -1; }
    return 0;
}

static int set_lights(libusb_device_handle *h, const uint8_t v[7])
{
    uint8_t m[14];
    for (int i = 0; i < 7; i++) { m[2 * i] = (uint8_t)(0x19 + i); m[2 * i + 1] = v[i]; }
    return cmd(h, m, 14);
}

static int set_rate_48k(libusb_device_handle *h)
{
    static const uint8_t seq[33] = { 0x09, 0x40,0x42,0x45,0x46,0x48,0x4A,0x4C,0x4E,0x50,0x52,0x54,
        0x56,0x58,0x5A,0x5C,0x5E,0x60,0x62,0x64,0x66,0x68,0x6A,0x6C,0x6E,0x70,0x73,0x74,0x76,0x78,
        0x7A,0x7C,0x7E };
    for (int i = 0; i < 33; i++) {
        uint8_t m[2] = { (uint8_t)(i ? 0x18 : 0x14), seq[i] };
        if (cmd(h, m, 2)) return -1;
    }
    return 0;
}

/* ------------------------------------------------------------ surface */

static int read_ctls(libusb_device_handle *h, uint8_t c[21], int timeout_ms)
{
    uint8_t buf[64];
    int n = 0;
    int r = libusb_interrupt_transfer(h, EP_CTLS, buf, sizeof buf, &n, (unsigned)timeout_ms);
    if (r == LIBUSB_ERROR_TIMEOUT) return 0;
    if (r) { LOGE("control-surface read failed: %s", libusb_error_name(r)); return -1; }
    if (n < 21) return 0;
    memcpy(c, buf, 21);
    return 1;
}

static void describe_change(const uint8_t *o, const uint8_t *c)
{
    for (int i = 0; i < 9; i++)
        if (o[i] != c[i]) {
            if (i == 8) printf("  MASTER fader   %3d\n", c[i]);
            else printf("  fader %d        %3d\n", i + 1, c[i]);
        }
    for (int b = 9; b < 16; b++) {
        uint8_t d = o[b] ^ c[b];
        for (int bit = 0; bit < 8; bit++)
            if (d & (1 << bit))
                printf("  %-14s %s\n", button_name(8 * b + bit), (c[b] >> bit) & 1 ? "pressed" : "released");
    }
    for (int w = 0; w < 5; w++) {
        int d = (int8_t)(uint8_t)(c[16 + w] - o[16 + w]);
        if (d) printf("  %-14s %+d\n", wheel_name[w], d);
    }
    fflush(stdout);
}

/* ------------------------------------------------------------ audio */

typedef struct {
    long frames[2];
    long packets[2];
    int  hist[2][64];
    int32_t peak[4];
    int  errors;
    int  pending;
} capture_t;

static void LIBUSB_CALL cap_cb(struct libusb_transfer *t)
{
    capture_t *c = t->user_data;
    int pair = t->endpoint == EP_CAP_AB ? 0 : 1;
    if (t->status == LIBUSB_TRANSFER_COMPLETED) {
        for (int i = 0; i < t->num_iso_packets; i++) {
            struct libusb_iso_packet_descriptor *p = &t->iso_packet_desc[i];
            if (p->status != LIBUSB_TRANSFER_COMPLETED) { c->errors++; continue; }
            int n = (int)p->actual_length / 6;
            c->frames[pair] += n;
            c->packets[pair]++;
            c->hist[pair][n < 63 ? n : 63]++;
            const uint8_t *s = libusb_get_iso_packet_buffer_simple(t, (unsigned)i);
            for (int f = 0; f < n; f++, s += 6)
                for (int ch = 0; ch < 2; ch++) {
                    int32_t v = (int32_t)((uint32_t)s[3 * ch] << 8 | (uint32_t)s[3 * ch + 1] << 16 |
                                          (uint32_t)s[3 * ch + 2] << 24) >> 8;
                    if (v < 0) v = -v;
                    if (v > c->peak[2 * pair + ch]) c->peak[2 * pair + ch] = v;
                }
        }
        if (!g_stop && libusb_submit_transfer(t) == 0) return;
    } else if (t->status != LIBUSB_TRANSFER_CANCELLED) {
        c->errors++;
    }
    c->pending--;
}

static int capture(libusb_context *ctx, libusb_device_handle *h, double seconds)
{
    enum { NX = 6, NP = 8, MPS = 300 };
    capture_t c;
    memset(&c, 0, sizeof c);
    struct libusb_transfer *xs[2 * NX];
    int eps[2] = { EP_CAP_AB, EP_CAP_CD };
    for (int i = 0; i < 2 * NX; i++) {
        xs[i] = libusb_alloc_transfer(NP);
        unsigned char *buf = calloc(NP, MPS);
        libusb_fill_iso_transfer(xs[i], h, (unsigned char)eps[i / NX], buf, NP * MPS, NP, cap_cb, &c, 0);
        libusb_set_iso_packet_lengths(xs[i], MPS);
    }
    for (int i = 0; i < 2 * NX; i++)
        if (libusb_submit_transfer(xs[i]) == 0) c.pending++;
    double t0 = now_s(), t_start = 0;
    long f0 = 0;
    while (now_s() - t0 < seconds + 0.5 && !g_stop) {
        struct timeval tv = { 0, 100000 };
        libusb_handle_events_timeout_completed(ctx, &tv, NULL);
        if (!t_start && now_s() - t0 > 0.5) { t_start = now_s(); f0 = c.frames[0]; }  /* skip start-up */
    }
    double dt = now_s() - t_start;
    long frames = c.frames[0] - f0;
    g_stop = 1;
    for (int i = 0; i < 2 * NX; i++) libusb_cancel_transfer(xs[i]);
    double tq = now_s();
    while (c.pending > 0 && now_s() - tq < 2) {
        struct timeval tv = { 0, 100000 };
        libusb_handle_events_timeout_completed(ctx, &tv, NULL);
    }
    g_stop = 0;
    for (int i = 0; i < 2 * NX; i++) { free(xs[i]->buffer); libusb_free_transfer(xs[i]); }

    printf("\nAudio capture (inputs A-D, 24-bit, 48 kHz requested):\n");
    if (!c.packets[0]) { printf("  no audio packets received: FAIL\n"); return -1; }
    printf("  measured sample clock: %.1f Hz (from %ld frames in %.2f s of host time)\n",
           dt > 0 ? frames / dt : 0, frames, dt);
    for (int p = 0; p < 2; p++) {
        printf("  %s frames per 1 ms packet:", p ? "C/D" : "A/B");
        for (int n = 0; n < 64; n++) if (c.hist[p][n]) printf(" %d x%d", n, c.hist[p][n]);
        printf("\n");
    }
    static const char *in[4] = { "A", "B", "C", "D" };
    for (int i = 0; i < 4; i++) {
        double db = c.peak[i] ? 20 * log10(c.peak[i] / 8388608.0) : -144;
        printf("  input %s peak: %6.1f dBFS%s\n", in[i], db, db > -0.5 ? "  (clipping?)" : "");
    }
    if (c.errors) printf("  %d packet errors\n", c.errors);
    printf("  -> %s\n", c.errors ? "audio path works, with errors" : "audio path OK");
    return 0;
}

/* ------------------------------------------------------------ main test */

static int find_dev(libusb_context *ctx, uint16_t pid, int bcd, libusb_device **out)
{
    libusb_device **list;
    ssize_t n = libusb_get_device_list(ctx, &list);
    *out = NULL;
    for (ssize_t i = 0; i < n; i++) {
        struct libusb_device_descriptor dd;
        if (libusb_get_device_descriptor(list[i], &dd) || dd.idVendor != TASCAM_VID) continue;
        if (dd.idProduct == pid && (bcd < 0 || dd.bcdDevice == bcd)) { *out = libusb_ref_device(list[i]); break; }
    }
    if (n >= 0) libusb_free_device_list(list, 1);
    return *out ? 0 : -1;
}

int us428_hwtest(libusb_context *ctx, const char *dir, int seconds)
{
    char path[1024];
    libusb_device *dev;
    signal(SIGINT, on_sigint);

    printf("US-428 hardware test (Tascam's original firmware)\n\n");
    if (find_dev(ctx, US428_PID_COLD, -1, &dev) && find_dev(ctx, US428_PID_WARM, BCD_TASCAM, &dev)) {
        printf("Switch the US-428 off, then on again (waiting up to 60 s)...\n");
        fflush(stdout);
        double t = now_s();
        while (!g_stop && now_s() - t < 60 && find_dev(ctx, US428_PID_COLD, -1, &dev)) usleep(200000);
        if (!dev) { printf("No freshly powered US-428 appeared.\n"); return 2; }
    }
    struct libusb_device_descriptor dd0;
    libusb_get_device_descriptor(dev, &dd0);
    if (dd0.idProduct == US428_PID_WARM) {
        printf("1. 8051 firmware: already running Tascam's firmware\n");
    } else {
        ihx_image_t img;
        snprintf(path, sizeof path, "%s/us428fw.ihx", dir);
        if (ihx_load(path, &img)) return 1;
        libusb_device_handle *h;
        int r = libusb_open(dev, &h);
        libusb_unref_device(dev);
        if (r) { LOGE("open: %s", libusb_error_name(r)); ihx_free(&img); return 1; }
        r = us428_upload_8051(h, &img);
        libusb_close(h);
        ihx_free(&img);
        if (r) { printf("1. 8051 firmware upload: FAIL\n"); return 1; }
        printf("1. 8051 firmware uploaded\n");
        double t = now_s();
        while (find_dev(ctx, US428_PID_WARM, BCD_TASCAM, &dev) && now_s() - t < 8) usleep(200000);
        if (!dev) { printf("   the unit did not come back as 1604:8001: FAIL\n"); return 1; }
        printf("   re-enumerated as 1604:8001 after %.1f s: OK\n", now_s() - t);
    }

    libusb_device_handle *h;
    int r = libusb_open(dev, &h);
    libusb_unref_device(dev);
    if (r) { LOGE("open: %s", libusb_error_name(r)); return 1; }
    int conf = 0;
    if (libusb_get_configuration(h, &conf) == 0 && conf == 0) libusb_set_configuration(h, 1);
    if (libusb_kernel_driver_active(h, 0) == 1) libusb_detach_kernel_driver(h, 0);
    if ((r = libusb_claim_interface(h, 0))) { LOGE("claim: %s", libusb_error_name(r)); libusb_close(h); return 1; }
    libusb_set_interface_alt_setting(h, 0, 1);

    size_t lp = 0, lf = 0;
    snprintf(path, sizeof path, "%s/us428.prepad", dir);
    uint8_t *prepad = read_file(path, &lp);
    snprintf(path, sizeof path, "%s/us428.rbt", dir);
    uint8_t *fpga = rbt_load(path, &lf);
    r = (prepad && fpga) ? us428_upload_fpga(h, prepad, lp, fpga, lf) : -1;
    free(prepad); free(fpga);
    printf("2. FPGA bitstream: %s\n", r ? "upload failed (may already be loaded; continuing)" : "loaded");

    uint8_t c[21], o[21];
    int got = 0;
    for (int i = 0; i < 20 && got <= 0; i++) got = read_ctls(h, c, 200);
    if (got <= 0) {
        printf("3. control surface: no reports: FAIL (FPGA not running?)\n");
    } else {
        printf("3. control surface reports: OK\n   positions:");
        for (int i = 0; i < 8; i++) printf(" F%d=%d", i + 1, c[i]);
        printf(" MASTER=%d\n", c[8]);
        uint16_t v16 = (uint16_t)(c[8] * 0x40);           /* output level from MASTER */
        uint8_t v0[5] = { 4, (uint8_t)(v16 >> 8), (uint8_t)v16, (uint8_t)(v16 >> 8), (uint8_t)v16 };
        cmd(h, v0, 5);
    }

    uint8_t vol[5] = { 4, 0, 0, 0, 0 };     /* master volume follows the fader below */
    printf("4. LED walk: each LED lights in turn, with its name printed\n");
    for (int l = 0; l < 40 && !g_stop; l++) {
        uint8_t v[7] = { 0 };
        v[l / 8] = (uint8_t)(1 << (l % 8));
        if (set_lights(h, v)) break;
        printf("   %-16s\r", led_name(l));
        fflush(stdout);
        usleep(150000);
    }
    uint8_t off[7] = { 0 };
    set_lights(h, off);
    printf("   done%-20s\n", "");

    libusb_set_interface_alt_setting(h, 0, 2);       /* 24-bit, as the Linux driver does */
    if (set_rate_48k(h) == 0) capture(ctx, h, 3.0);

    if (got > 0) {
        printf("\n5. Now move faders, press buttons, turn the knobs and the jog wheel.\n"
               "   MASTER sets the output level. Ctrl-C (or %d s) to finish.\n", seconds);
        memcpy(o, c, 21);
        double t0 = now_s();
        while (!g_stop && now_s() - t0 < seconds) {
            if (read_ctls(h, c, 200) <= 0) continue;
            if (memcmp(o, c, 21)) describe_change(o, c);
            if (c[8] != o[8]) {
                uint16_t v16 = (uint16_t)(c[8] * 0x40);
                vol[1] = vol[3] = (uint8_t)(v16 >> 8); vol[2] = vol[4] = (uint8_t)v16;
                cmd(h, vol, 5);
            }
            memcpy(o, c, 21);
        }
    }
    libusb_release_interface(h, 0);
    libusb_close(h);
    printf("\nFinished. Switch the US-428 off and on to go back to class-compliant mode.\n");
    return 0;
}
