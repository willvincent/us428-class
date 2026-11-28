/* SPDX-License-Identifier: GPL-2.0-or-later */
#ifndef US428_HWTEST_H
#define US428_HWTEST_H
#include <libusb.h>
int us428_hwtest(libusb_context *ctx, const char *firmware_dir, int seconds);
#endif
