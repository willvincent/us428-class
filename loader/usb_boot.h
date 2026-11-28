/* SPDX-License-Identifier: GPL-2.0-or-later */
#ifndef US428_USB_BOOT_H
#define US428_USB_BOOT_H

#include <stddef.h>
#include <stdint.h>
#include <libusb.h>

#define TASCAM_VID          0x1604
#define US428_PID_COLD      0x8000   /* bare EZ-USB (AN2131), no firmware   */
#define US428_PID_WARM      0x8001   /* our 8051 firmware running           */

typedef struct {
    uint8_t  *data;     /* image bytes, 0x0000-based               */
    uint8_t  *valid;    /* 1 where data was given by the hex file  */
    size_t    size;     /* highest address + 1                     */
} ihx_image_t;

/* Parse an Intel HEX file into a flat image. Returns 0 on success. */
int  ihx_load(const char *path, ihx_image_t *img);
int  ihx_parse(const char *text, size_t len, ihx_image_t *img);
void ihx_free(ihx_image_t *img);

/* Parse a Xilinx ASCII bitstream (.rbt) the way usx2yloader does
 * (bits packed LSB-first). Returns malloc'd buffer, sets *len. */
uint8_t *rbt_load(const char *path, size_t *len);
uint8_t *rbt_parse(const char *text, size_t textlen, size_t *len);

/* Read a whole file. */
uint8_t *read_file(const char *path, size_t *len);

/* Stage 1: upload 8051 firmware into a cold (0x8000) device.
 * The device then disconnects and re-enumerates as 0x8001. */
int us428_upload_8051(libusb_device_handle *h, const ihx_image_t *img);

/* Stage 2: upload prepad + FPGA bitstream into a warm (0x8001) device.
 * Interface 0 must be claimed. */
int us428_upload_fpga(libusb_device_handle *h,
                      const uint8_t *prepad, size_t prepad_len,
                      const uint8_t *fpga, size_t fpga_len);

#endif
