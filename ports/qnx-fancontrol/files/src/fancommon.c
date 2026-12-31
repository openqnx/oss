/*
 * qnx-fancontrol: the settings (built-in and from a file), the step logic
 * and the two files it works with -- the fan driver's device (a decimal
 * number 0..255, read and written as text) and a temperature in degrees C.
 *
 * Copyright 2026 openqnx-oss contributors
 * SPDX-License-Identifier: Apache-2.0
 */
#include <ctype.h>
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/stat.h>
#include "fan.h"

void fan_cfg_default(struct fan_cfg *c)
{
    /* Four steps, 5 degrees of hysteresis, off below the first step. */
    static const struct fan_step def[] = { { 50000, 75 }, { 60000, 125 }, { 67500, 175 }, { 75000, 250 } };
    memset(c, 0, sizeof *c);
    snprintf(c->fan, sizeof c->fan, "%s", FAN_DEV);
    snprintf(c->sensor, sizeof c->sensor, "%s", FAN_SENSOR);
    snprintf(c->from, sizeof c->from, "built-in");
    c->interval_ms = 2000;
    c->hyst_mc = 5000;
    c->idle = 0;
    c->failsafe = FAN_MAX;
    c->nsteps = (int)(sizeof def / sizeof def[0]);
    memcpy(c->step, def, sizeof def);
}

const char *fan_cfg_find(void)
{
    /* Packages live under /usr/local, or under /data/oss/usr/local where the
     * package root is /data/oss. */
    static const char *const places[] = {
        "/usr/local/etc/" FAN_CONF_NAME, "/data/oss/usr/local/etc/" FAN_CONF_NAME, "/etc/" FAN_CONF_NAME
    };
    for (unsigned i = 0; i < sizeof places / sizeof places[0]; i++)
        if (access(places[i], R_OK) == 0) return places[i];
    return NULL;
}

void fan_fmt(int mc, char *buf, int len)
{
    int neg = mc < 0;
    long a = neg ? -(long)mc : mc;
    a = (a + 5) / 10;                     /* hundredths, rounded */
    snprintf(buf, len, "%s%ld.%02ld", neg && a ? "-" : "", a / 100, a % 100);
}

/* A decimal number of degrees, by hand: exact to the milli-degree, and no
 * surprises from the locale or from strtod. */
int fan_parse_temp(const char *s, int *mc)
{
    long v = 0;
    int neg = 0, nd = 0;
    while (isspace((unsigned char)*s)) s++;
    if (*s == '-') { neg = 1; s++; } else if (*s == '+') s++;
    for (; isdigit((unsigned char)*s); s++, nd++) { v = v * 10 + (*s - '0'); if (v > 100000) return -1; }
    if (!nd) return -1;
    v *= 1000;
    if (*s == '.') {
        int scale = 100, fd = 0;
        for (s++; isdigit((unsigned char)*s); s++, fd++) { v += (*s - '0') * scale; scale /= 10; }
        if (!fd) return -1;
    }
    while (isspace((unsigned char)*s)) s++;
    if (*s) return -1;
    *mc = (int)(neg ? -v : v);
    return 0;
}

int fan_parse_speed(const char *s, int *speed)
{
    long v = 0;
    int nd = 0;
    while (isspace((unsigned char)*s)) s++;
    for (; isdigit((unsigned char)*s); s++, nd++) { v = v * 10 + (*s - '0'); if (v > 100000) return -1; }
    if (!nd) return -1;
    if (*s == '%') { if (v > 100) return -1; v = (v * FAN_MAX + 50) / 100; s++; }
    while (isspace((unsigned char)*s)) s++;
    if (*s || v > FAN_MAX) return -1;
    *speed = (int)v;
    return 0;
}

static int read_text(const char *path, char *buf, int len)
{
    int fd = open(path, O_RDONLY);
    if (fd == -1) return -1;
    ssize_t n = read(fd, buf, len - 1);
    int e = errno;
    close(fd);
    if (n < 0) { errno = e; return -1; }
    buf[n] = 0;
    return 0;
}

int fan_dev_check(const char *dev, int any_file)
{
    struct stat sb;
    if (stat(dev, &sb) == -1) return -1;
    if (!S_ISCHR(sb.st_mode) && !(any_file && S_ISREG(sb.st_mode))) { errno = ENODEV; return -1; }
    return 0;
}

int fan_percent(int speed) { return (speed * 100 + FAN_MAX / 2) / FAN_MAX; }

int fan_read_speed(const char *dev, int *speed)
{
    char buf[32];
    if (read_text(dev, buf, sizeof buf)) return -1;
    if (fan_parse_speed(buf, speed) || strchr(buf, '%')) { errno = EINVAL; return -1; }
    return 0;
}

int fan_write_speed(const char *dev, int speed)
{
    /* As `echo N > device` does it, but without creating a file where no
     * device is. */
    char buf[16];
    int len = snprintf(buf, sizeof buf, "%d\n", speed);
    int fd = open(dev, O_WRONLY | O_TRUNC);
    if (fd == -1) return -1;
    ssize_t n = write(fd, buf, len);
    int e = errno;
    close(fd);
    if (n != len) { errno = n < 0 ? e : EIO; return -1; }
    return 0;
}

int fan_read_temp(const char *file, int *mc)
{
    char buf[32];
    if (read_text(file, buf, sizeof buf)) return -1;
    if (fan_parse_temp(buf, mc) || *mc < -50000 || *mc > 150000) { errno = EINVAL; return -1; }
    return 0;
}

int fan_level(const struct fan_cfg *c, int level, int mc)
{
    if (level < 0) level = 0;
    if (level > c->nsteps) level = c->nsteps;
    while (level < c->nsteps && mc >= c->step[level].mc) level++;
    while (level > 0 && mc < c->step[level - 1].mc - c->hyst_mc) level--;
    return level;
}

int fan_speed(const struct fan_cfg *c, int level)
{
    if (level <= 0 || c->nsteps == 0) return c->idle;
    if (level > c->nsteps) level = c->nsteps;
    return c->step[level - 1].speed;
}

static int cfg_check(const struct fan_cfg *c, char *err, int errlen)
{
    for (int i = 0; i < c->nsteps; i++) {
        if (i && c->step[i].mc <= c->step[i - 1].mc) {
            snprintf(err, errlen, "step %d: its temperature is not above the step before it", i + 1); return -1;
        }
        if (c->step[i].speed < (i ? c->step[i - 1].speed : c->idle)) {
            snprintf(err, errlen, "step %d: its speed is below the %s", i + 1, i ? "step before it" : "idle speed"); return -1;
        }
    }
    return 0;
}

int fan_cfg_load(struct fan_cfg *c, const char *path, char *err, int errlen)
{
    char line[512];
    int ln = 0, own_steps = 0;
    FILE *f = fopen(path, "r");
    if (!f) { snprintf(err, errlen, "%s: %s", path, strerror(errno)); return -1; }
    while (fgets(line, sizeof line, f)) {
        char *w[4];
        int n = 0, v;
        char *p = strchr(line, '#');
        ln++;
        if (p) *p = 0;
        for (p = strtok(line, " \t\r\n"); p && n < 4; p = strtok(NULL, " \t\r\n")) w[n++] = p;
        if (n == 0) continue;
#define BAD(what) do { snprintf(err, errlen, "%s line %d: %s", path, ln, what); fclose(f); return -1; } while (0)
        if (!strcmp(w[0], "step")) {
            if (n != 3) BAD("step needs a temperature and a speed");
            if (!own_steps) { c->nsteps = 0; own_steps = 1; }   /* the file's steps replace the built-in ones */
            if (c->nsteps == FAN_STEPS) BAD("too many steps (16 at most)");
            if (fan_parse_temp(w[1], &v) || v < 0 || v > 120000) BAD("the temperature must be 0 to 120 (degrees C)");
            c->step[c->nsteps].mc = v;
            if (fan_parse_speed(w[2], &v)) BAD("the speed must be 0 to 255, or 0% to 100%");
            c->step[c->nsteps++].speed = v;
            continue;
        }
        if (n != 2) BAD("expected: <setting> <value>");
        if (!strcmp(w[0], "fan")) { if (strlen(w[1]) >= sizeof c->fan) BAD("path too long"); strcpy(c->fan, w[1]); }
        else if (!strcmp(w[0], "sensor")) { if (strlen(w[1]) >= sizeof c->sensor) BAD("path too long"); strcpy(c->sensor, w[1]); }
        else if (!strcmp(w[0], "interval")) {
            /* seconds, with decimals: the same number syntax as a temperature */
            if (fan_parse_temp(w[1], &v) || v < 100 || v > 60000) BAD("the interval must be 0.1 to 60 (seconds)");
            c->interval_ms = v;
        }
        else if (!strcmp(w[0], "hysteresis")) {
            if (fan_parse_temp(w[1], &v) || v < 0 || v > 30000) BAD("the hysteresis must be 0 to 30 (degrees C)");
            c->hyst_mc = v;
        }
        else if (!strcmp(w[0], "idle")) { if (fan_parse_speed(w[1], &v)) BAD("the speed must be 0 to 255, or 0% to 100%"); c->idle = v; }
        else if (!strcmp(w[0], "failsafe")) { if (fan_parse_speed(w[1], &v)) BAD("the speed must be 0 to 255, or 0% to 100%"); c->failsafe = v; }
        else BAD("unknown setting (fan, sensor, interval, hysteresis, idle, failsafe, step)");
#undef BAD
    }
    fclose(f);
    char why[160];
    if (cfg_check(c, why, sizeof why)) { snprintf(err, errlen, "%s: %s", path, why); return -1; }
    snprintf(c->from, sizeof c->from, "%.255s", path);
    return 0;
}

int fan_cfg_print(const struct fan_cfg *c, char *buf, int len)
{
    char t[24];
    int n;
    fan_fmt(c->hyst_mc, t, sizeof t);
    n = snprintf(buf, len, "fan %s\nsensor %s\ninterval %d.%03d\nhysteresis %s\nidle %d\nfailsafe %d\n",
                 c->fan, c->sensor, c->interval_ms / 1000, c->interval_ms % 1000, t, c->idle, c->failsafe);
    for (int i = 0; i < c->nsteps && n < len; i++) {
        fan_fmt(c->step[i].mc, t, sizeof t);
        n += snprintf(buf + n, len - n, "step %s %d\n", t, c->step[i].speed);
    }
    return n < len ? n : len - 1;
}
