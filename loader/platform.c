/* SPDX-License-Identifier: GPL-2.0-or-later */
#include "platform.h"
#include <time.h>

#ifdef __APPLE__
#include <mach/mach.h>
#include <mach/thread_policy.h>
#include <os/log.h>
#endif

int g_verbose = 1;

void us_log(int level, const char *fmt, ...)
{
    if (level > g_verbose)
        return;
    char buf[1024];
    va_list ap;
    va_start(ap, fmt);
    vsnprintf(buf, sizeof buf, fmt, ap);
    va_end(ap);
#ifdef __APPLE__
    os_log_with_type(OS_LOG_DEFAULT, level == 0 ? OS_LOG_TYPE_ERROR : OS_LOG_TYPE_DEFAULT,
                     "us428d: %{public}s", buf);
#endif
    static const char *tag[] = { "ERR", "INF", "DBG", "TRC" };
    fprintf(stderr, "[%s] %s\n", tag[level & 3], buf);
}

void make_thread_realtime(double period_ms)
{
#ifdef __APPLE__
    double ticks_per_ms = host_ticks_per_second() / 1000.0;
    thread_time_constraint_policy_data_t p;
    p.period      = (uint32_t)(period_ms * ticks_per_ms);
    p.computation = (uint32_t)(0.3 * ticks_per_ms);
    p.constraint  = (uint32_t)(period_ms * 0.9 * ticks_per_ms);
    p.preemptible = 1;
    kern_return_t kr = thread_policy_set(mach_thread_self(), THREAD_TIME_CONSTRAINT_POLICY,
                                         (thread_policy_t)&p, THREAD_TIME_CONSTRAINT_POLICY_COUNT);
    if (kr != KERN_SUCCESS)
        LOGE("could not set real-time thread policy (%d)", kr);
#else
    (void)period_ms;
#endif
}
