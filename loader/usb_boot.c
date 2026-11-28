/* SPDX-License-Identifier: GPL-2.0-or-later
 *
 * Two-stage boot of the TASCAM US-428, after the Linux usx2y tools:
 *   1. the bare Cypress AN2131 (EZ-USB) gets the 8051 firmware written into
 *      its RAM with the standard 0xA0 "firmware load" vendor request
 *      (what fxload does), then re-enumerates as 1604:8001;
 *   2. the FPGA gets a 72-byte prepad followed by the Xilinx bitstream,
 *      both sent as bulk OUT to endpoint 2 (see snd_usx2y_hwdep_dsp_load()
 *      in the Linux kernel).
 */
#include "usb_boot.h"
#include "platform.h"

#include <ctype.h>
#include <errno.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#define EZUSB_REQ_FW_LOAD   0xA0
#define AN21XX_CPUCS        0x7F92   /* CPU control/status: bit0 = 8051 reset */
#define EZ_CHUNK            1023

uint8_t *read_file(const char *path, size_t *len)
{
    FILE *f = fopen(path, "rb");
    if (!f) { LOGE("cannot open %s: %s", path, strerror(errno)); return NULL; }
    fseek(f, 0, SEEK_END);
    long n = ftell(f);
    fseek(f, 0, SEEK_SET);
    if (n <= 0) { fclose(f); return NULL; }
    uint8_t *buf = malloc((size_t)n + 1);
    if (!buf) { fclose(f); return NULL; }
    if (fread(buf, 1, (size_t)n, f) != (size_t)n) { free(buf); fclose(f); return NULL; }
    buf[n] = 0;
    fclose(f);
    *len = (size_t)n;
    return buf;
}

static int hexbyte(const char *p)
{
    int v = 0;
    for (int i = 0; i < 2; i++) {
        char c = p[i];
        v <<= 4;
        if (c >= '0' && c <= '9') v |= c - '0';
        else if (c >= 'A' && c <= 'F') v |= c - 'A' + 10;
        else if (c >= 'a' && c <= 'f') v |= c - 'a' + 10;
        else return -1;
    }
    return v;
}

int ihx_parse(const char *text, size_t len, ihx_image_t *img)
{
    memset(img, 0, sizeof *img);
    img->data  = calloc(1, 0x10000);
    img->valid = calloc(1, 0x10000);
    if (!img->data || !img->valid) { ihx_free(img); return -1; }

    const char *p = text, *end = text + len;
    int line = 0;
    while (p < end) {
        const char *eol = memchr(p, '\n', (size_t)(end - p));
        if (!eol) eol = end;
        line++;
        while (p < eol && isspace((unsigned char)*p)) p++;
        if (p < eol && *p == ':') {
            size_t l = (size_t)(eol - p);
            while (l > 0 && isspace((unsigned char)p[l - 1])) l--;
            if (l < 11) { LOGE("ihx line %d too short", line); goto bad; }
            int n = hexbyte(p + 1), ah = hexbyte(p + 3), al = hexbyte(p + 5), t = hexbyte(p + 7);
            if (n < 0 || ah < 0 || al < 0 || t < 0 || l < (size_t)(11 + 2 * n)) {
                LOGE("ihx line %d malformed", line); goto bad;
            }
            unsigned sum = (unsigned)(n + ah + al + t);
            unsigned addr = ((unsigned)ah << 8) | (unsigned)al;
            for (int i = 0; i < n; i++) {
                int b = hexbyte(p + 9 + 2 * i);
                if (b < 0) { LOGE("ihx line %d bad digit", line); goto bad; }
                sum += (unsigned)b;
                if (t == 0) {
                    if (addr + (unsigned)i >= 0x10000) { LOGE("ihx line %d out of range", line); goto bad; }
                    img->data[addr + i]  = (uint8_t)b;
                    img->valid[addr + i] = 1;
                }
            }
            int cks = hexbyte(p + 9 + 2 * n);
            if (cks < 0 || ((sum + (unsigned)cks) & 0xFF) != 0) {
                LOGE("ihx line %d checksum mismatch", line); goto bad;
            }
            if (t == 0 && addr + (unsigned)n > img->size) img->size = addr + (unsigned)n;
            if (t == 1) break;  /* EOF record */
            if (t != 0 && t != 1) { LOGE("ihx line %d: unsupported record type %d", line, t); goto bad; }
        }
        p = eol + 1;
    }
    if (img->size == 0) { LOGE("ihx: no data"); goto bad; }
    return 0;
bad:
    ihx_free(img);
    return -1;
}

int ihx_load(const char *path, ihx_image_t *img)
{
    size_t len;
    uint8_t *txt = read_file(path, &len);
    if (!txt) return -1;
    int r = ihx_parse((const char *)txt, len, img);
    free(txt);
    return r;
}

void ihx_free(ihx_image_t *img)
{
    free(img->data);
    free(img->valid);
    memset(img, 0, sizeof *img);
}

uint8_t *rbt_parse(const char *text, size_t textlen, size_t *out_len)
{
    size_t length = 0, idx = 0;
    uint8_t *img = NULL;
    int data = 0, c = 0;
    const char *p = text, *end = text + textlen;

    while (p < end) {
        const char *eol = memchr(p, '\n', (size_t)(end - p));
        if (!eol) eol = end;
        if ((size_t)(eol - p) >= 5 && strncmp(p, "Bits:", 5) == 0) {
            long bits = strtol(p + 5, NULL, 10);
            if (bits <= 0) { LOGE("rbt: bad Bits line"); free(img); return NULL; }
            length = (size_t)bits / 8;
            free(img);
            img = calloc(1, length + 1);
            if (!img) return NULL;
        } else if (p < eol && (*p == '0' || *p == '1')) {
            if (!img) { LOGE("rbt: data before Bits line"); return NULL; }
            for (const char *q = p; q < eol && (*q == '0' || *q == '1'); q++) {
                data |= (*q - '0') << c;
                if (++c >= 8) {
                    if (idx >= length) break;   /* ignore trailing bits, like usx2yloader */
                    img[idx++] = (uint8_t)data;
                    data = c = 0;
                }
            }
        }
        p = eol + 1;
    }
    if (!img || idx != length) {
        LOGE("rbt: length mismatch (%zu != %zu)", idx, length);
        free(img);
        return NULL;
    }
    *out_len = length;
    return img;
}

uint8_t *rbt_load(const char *path, size_t *len)
{
    size_t tl;
    uint8_t *txt = read_file(path, &tl);
    if (!txt) return NULL;
    uint8_t *r = rbt_parse((const char *)txt, tl, len);
    free(txt);
    return r;
}

static int ez_write(libusb_device_handle *h, uint16_t addr, const uint8_t *buf, uint16_t len)
{
    int r = libusb_control_transfer(h,
                LIBUSB_ENDPOINT_OUT | LIBUSB_REQUEST_TYPE_VENDOR | LIBUSB_RECIPIENT_DEVICE,
                EZUSB_REQ_FW_LOAD, addr, 0, (unsigned char *)buf, len, 1000);
    if (r != len) {
        LOGE("EZ-USB write @0x%04x len %u failed: %s", addr, len,
             r < 0 ? libusb_error_name(r) : "short");
        return -1;
    }
    return 0;
}

static int ez_cpu_reset(libusb_device_handle *h, int hold)
{
    uint8_t v = hold ? 1 : 0;
    return ez_write(h, AN21XX_CPUCS, &v, 1);
}

int us428_upload_8051(libusb_device_handle *h, const ihx_image_t *img)
{
    if (img->size > 0x1B40) {
        /* The AN2131 only has 0x0000-0x1B3F of internal code RAM; the
         * TASCAM image fits, so we never need fxload's 2nd-stage loader. */
        LOGE("8051 image too large for AN2131 internal RAM (%zu)", img->size);
        return -1;
    }
    LOGI("uploading 8051 firmware (%zu bytes)", img->size);
    if (ez_cpu_reset(h, 1)) return -1;

    size_t a = 0;
    while (a < img->size) {
        while (a < img->size && !img->valid[a]) a++;
        size_t s = a;
        while (a < img->size && img->valid[a] && a - s < EZ_CHUNK) a++;
        if (a > s && ez_write(h, (uint16_t)s, img->data + s, (uint16_t)(a - s)))
            return -1;
    }
    /* Releasing reset starts the firmware; the device drops off the bus and
     * comes back as 1604:8001. The control transfer may fail as it goes. */
    ez_cpu_reset(h, 0);
    return 0;
}

int us428_upload_fpga(libusb_device_handle *h,
                      const uint8_t *prepad, size_t prepad_len,
                      const uint8_t *fpga, size_t fpga_len)
{
    int r;
    /* the class firmware's boot mode has EP2 on interface 0 / alt 0 */

    const struct { const uint8_t *p; size_t n; const char *what; } parts[2] = {
        { prepad, prepad_len, "prepad" }, { fpga, fpga_len, "FPGA bitstream" } };
    for (int i = 0; i < 2; i++) {
        int done = 0;
        LOGI("sending %s (%zu bytes)", parts[i].what, parts[i].n);
        r = libusb_bulk_transfer(h, 0x02, (unsigned char *)parts[i].p, (int)parts[i].n, &done, 6000);
        if (r || (size_t)done != parts[i].n) {
            LOGE("%s upload failed: %s (%d/%zu)", parts[i].what,
                 libusb_error_name(r), done, parts[i].n);
            return -1;
        }
    }
    usleep(250 * 1000);   /* "give the device some time" */
    return 0;
}
