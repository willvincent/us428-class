/* SPDX-License-Identifier: GPL-2.0-or-later */
#ifndef US428_PLATFORM_H
#define US428_PLATFORM_H

#include <stdint.h>
#include <stdio.h>
#include <stdarg.h>

#ifdef __APPLE__
#include <mach/mach_time.h>
static inline uint64_t host_now(void) { return mach_absolute_time(); }
static inline double host_ticks_per_second(void)
{
    mach_timebase_info_data_t tb;
    mach_timebase_info(&tb);
    return 1e9 * (double)tb.denom / (double)tb.numer;
}
#else
#include <time.h>
static inline uint64_t host_now(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (uint64_t)ts.tv_sec * 1000000000ull + (uint64_t)ts.tv_nsec;
}
static inline double host_ticks_per_second(void) { return 1e9; }
#endif

extern int g_verbose;

void us_log(int level, const char *fmt, ...) __attribute__((format(printf, 2, 3)));
#define LOGE(...) us_log(0, __VA_ARGS__)
#define LOGI(...) us_log(1, __VA_ARGS__)
#define LOGD(...) us_log(2, __VA_ARGS__)
#define LOGT(...) us_log(3, __VA_ARGS__)

/* Raise the calling thread to real-time (time-constraint) priority.
 * period_ms is the expected wake-up interval. No-op off macOS. */
void make_thread_realtime(double period_ms);

#endif
