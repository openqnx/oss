/*
 * qnx-fancontrol: the cooling fan from the command line -- its state, a
 * speed by hand, back to automatic, and the temperature/speed table.
 *
 * With fancontrold running it talks to it (/dev/fancontrol); without it
 * the fan driver's device (/dev/fan, a number 0..255) is read and written
 * directly.
 *
 * Copyright 2026 openqnx-oss contributors
 * SPDX-License-Identifier: Apache-2.0
 */
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include "fan.h"

static const char *prog;
static const char *o_conf, *o_fan, *o_sensor, *o_ctl = FAN_CTL;
static int o_json, o_any;

static void usage(FILE *f)
{
    fprintf(f,
        "usage: %s [-j] [-c file] [-F device] [-t file] [-p path] [-T] [command]\n"
        "The cooling fan (Raspberry Pi 5: the BSP's fan-rpi5 driver, %s).\n"
        "  status        the speed, the temperature and who sets the fan (the default)\n"
        "  set SPEED     hold this speed: 0 = off .. %d = full, or 0%%..100%%\n"
        "  auto          back to the temperature steps (needs fancontrold)\n"
        "  table         the settings in use, in the settings file's form\n"
        "  check FILE    is FILE a valid settings file?\n"
        "  try TEMP...   the step and speed for a row of temperatures (degrees C), one\n"
        "                after the other as fancontrold would see them; nothing is set\n"
        "  -j            status as JSON\n"
        "  -c FILE       settings file for table/try, and for the paths when fancontrold\n"
        "                does not run (default: %s in /usr/local/etc,\n"
        "                /data/oss/usr/local/etc or /etc; else the built-in settings)\n"
        "  -F DEVICE     fan device (default %s)\n"
        "  -t FILE       temperature in degrees C (default %s)\n"
        "  -p PATH       fancontrold's state and command file (default %s)\n"
        "  -T            testing: the fan device may be an ordinary file\n"
        "With fancontrold running, set and auto go to it (root only) and the speed is\n"
        "held until `auto`. Without it, set writes the device once and status reads it.\n"
        "A low speed may not turn the fan at all.\n"
        "Exit status: 0 = ok, 1 = no supported fan device or another failure, 2 = usage.\n",
        prog, FAN_DEV, FAN_MAX, FAN_CONF_NAME, FAN_DEV, FAN_SENSOR, FAN_CTL);
}

/* fancontrold's state: "name value" lines. -1 = fancontrold does not run. */
static int ctl_read(char *buf, int len)
{
    int fd = open(o_ctl, O_RDONLY), n = 0;
    ssize_t r;
    if (fd == -1) return -1;
    while (n < len - 1 && (r = read(fd, buf + n, len - 1 - n)) > 0) n += (int)r;
    close(fd);
    buf[n] = 0;
    return n ? 0 : -1;
}

static int ctl_get(const char *buf, const char *name, char *out, int len)
{
    size_t nl = strlen(name);
    for (const char *p = buf; p && *p; p = strchr(p, '\n'), p = p ? p + 1 : p) {
        if (!strncmp(p, name, nl) && p[nl] == ' ') {
            const char *e = strchr(p, '\n');
            int n = e ? (int)(e - (p + nl + 1)) : (int)strlen(p + nl + 1);
            if (n >= len) n = len - 1;
            memcpy(out, p + nl + 1, n); out[n] = 0;
            return 0;
        }
    }
    return -1;
}

static int ctl_write(const char *cmd)
{
    int fd = open(o_ctl, O_WRONLY), e;
    ssize_t n;
    if (fd == -1) return -1;
    n = write(fd, cmd, strlen(cmd));
    e = errno;
    close(fd);
    if (n != (ssize_t)strlen(cmd)) { errno = n < 0 ? e : EIO; return -1; }
    return 0;
}

/* The settings without fancontrold: -c, else the usual file, else built in;
 * -F and -t on top. */
static int load_cfg(struct fan_cfg *c)
{
    char err[400];
    const char *conf = o_conf ? o_conf : fan_cfg_find();
    fan_cfg_default(c);
    if (conf && fan_cfg_load(c, conf, err, sizeof err)) { fprintf(stderr, "%s: %s\n", prog, err); return -1; }
    if (o_fan) snprintf(c->fan, sizeof c->fan, "%.255s", o_fan);
    if (o_sensor) snprintf(c->sensor, sizeof c->sensor, "%.255s", o_sensor);
    return 0;
}

static int no_device(const char *dev)
{
    fprintf(stderr, "%s: no supported fan device (%s: %s)\n", prog, dev,
            errno == ENODEV ? "not a character device" : strerror(errno));
    return 1;
}

static void json_str(const char *s)
{
    putchar('"');
    for (; *s; s++) {
        if (*s == '"' || *s == '\\') { putchar('\\'); putchar(*s); }
        else if ((unsigned char)*s < 0x20) printf("\\u%04x", *s);
        else putchar(*s);
    }
    putchar('"');
}

static int cmd_status(void)
{
    char st[4096], fan[256] = "", mode[32] = "direct", temp[32] = "-", state[32] = "", from[256] = "", v[64];
    int daemon = ctl_read(st, sizeof st) == 0, speed = -1, level = -1, steps = -1;

    if (daemon) {
        ctl_get(st, "fan", fan, sizeof fan);
        ctl_get(st, "mode", mode, sizeof mode);
        ctl_get(st, "temp_c", temp, sizeof temp);
        ctl_get(st, "state", state, sizeof state);
        ctl_get(st, "config", from, sizeof from);
        if (!ctl_get(st, "device", v, sizeof v)) speed = atoi(v);
        if (speed < 0 && !ctl_get(st, "speed", v, sizeof v)) speed = atoi(v);
        if (!ctl_get(st, "level", v, sizeof v)) level = atoi(v);
        if (!ctl_get(st, "steps", v, sizeof v)) steps = atoi(v);
    } else {
        struct fan_cfg c;
        int mc;
        if (load_cfg(&c)) return 1;
        if (fan_dev_check(c.fan, o_any)) return no_device(c.fan);
        if (fan_read_speed(c.fan, &speed)) { fprintf(stderr, "%s: cannot read %s: %s\n", prog, c.fan, strerror(errno)); return 1; }
        snprintf(fan, sizeof fan, "%s", c.fan);
        if (fan_read_temp(c.sensor, &mc) == 0) fan_fmt(mc, temp, sizeof temp);
    }
    if (o_json) {
        printf("{\"fan\":"); json_str(fan);
        printf(",\"fancontrold\":%s,\"mode\":", daemon ? "true" : "false"); json_str(mode);
        if (speed >= 0) printf(",\"speed\":%d,\"percent\":%d", speed, fan_percent(speed));
        else printf(",\"speed\":null,\"percent\":null");
        printf(",\"temp_c\":%s", strcmp(temp, "-") ? temp : "null");
        if (daemon) {
            printf(",\"step\":%d,\"steps\":%d,\"state\":", level, steps); json_str(state);
            printf(",\"config\":"); json_str(from);
        }
        printf("}\n");
        return 0;
    }
    printf("fan     %s\n", fan);
    if (speed >= 0) printf("speed   %d of %d (%d%%)\n", speed, FAN_MAX, fan_percent(speed));
    else printf("speed   unknown\n");
    if (strcmp(temp, "-")) printf("temp    %s C\n", temp); else printf("temp    unknown\n");
    if (daemon) {
        printf("mode    %s (fancontrold)\n", mode);
        printf("step    %d of %d\n", level, steps);
        printf("state   %s\n", state);
        printf("config  %s\n", from);
    } else printf("mode    direct (fancontrold is not running)\n");
    return 0;
}

static int cmd_set(const char *arg)
{
    char buf[4096], cmd[32];
    int speed;
    if (fan_parse_speed(arg, &speed)) {
        fprintf(stderr, "%s: bad speed %s (0..%d or 0%%..100%%)\n", prog, arg, FAN_MAX); return 2;
    }
    if (ctl_read(buf, sizeof buf) == 0) {
        snprintf(cmd, sizeof cmd, "manual %d\n", speed);
        if (ctl_write(cmd)) { fprintf(stderr, "%s: cannot write %s: %s\n", prog, o_ctl, strerror(errno)); return 1; }
        printf("speed %d (%d%%), held by fancontrold until `%s auto`\n", speed, fan_percent(speed), prog);
        return 0;
    }
    struct fan_cfg c;
    if (load_cfg(&c)) return 1;
    if (fan_dev_check(c.fan, o_any)) return no_device(c.fan);
    if (fan_write_speed(c.fan, speed)) { fprintf(stderr, "%s: cannot write %s: %s\n", prog, c.fan, strerror(errno)); return 1; }
    printf("speed %d (%d%%) written to %s (fancontrold is not running)\n", speed, fan_percent(speed), c.fan);
    return 0;
}

static int cmd_auto(void)
{
    char buf[4096];
    if (ctl_read(buf, sizeof buf)) { fprintf(stderr, "%s: fancontrold is not running (%s)\n", prog, o_ctl); return 1; }
    if (ctl_write("auto\n")) { fprintf(stderr, "%s: cannot write %s: %s\n", prog, o_ctl, strerror(errno)); return 1; }
    printf("automatic\n");
    return 0;
}

static int cmd_table(void)
{
    static const char *const keys[] = { "fan", "sensor", "interval", "hysteresis", "idle", "failsafe", "step" };
    char buf[4096], from[256] = "";
    if (!o_conf && ctl_read(buf, sizeof buf) == 0) {
        ctl_get(buf, "config", from, sizeof from);
        printf("# fancontrold's settings (%s)\n", from);
        for (char *l = strtok(buf, "\n"); l; l = strtok(NULL, "\n"))
            for (unsigned i = 0; i < sizeof keys / sizeof keys[0]; i++) {
                size_t n = strlen(keys[i]);
                if (!strncmp(l, keys[i], n) && l[n] == ' ') { puts(l); break; }
            }
        return 0;
    }
    struct fan_cfg c;
    if (load_cfg(&c)) return 1;
    fan_cfg_print(&c, buf, sizeof buf);
    printf("# settings (%s)\n%s", c.from, buf);
    return 0;
}

static int cmd_check(const char *file)
{
    struct fan_cfg c;
    char err[400];
    fan_cfg_default(&c);
    if (fan_cfg_load(&c, file, err, sizeof err)) { fprintf(stderr, "%s: %s\n", prog, err); return 1; }
    printf("%s: ok, %d step%s\n", file, c.nsteps, c.nsteps == 1 ? "" : "s");
    return 0;
}

static int cmd_try(int n, char **temps)
{
    struct fan_cfg c;
    int level = 0, mc;
    char t[24];
    if (load_cfg(&c)) return 1;
    for (int i = 0; i < n; i++)
        if (fan_parse_temp(temps[i], &mc)) { fprintf(stderr, "%s: bad temperature %s\n", prog, temps[i]); return 2; }
    for (int i = 0; i < n; i++) {
        fan_parse_temp(temps[i], &mc);
        level = fan_level(&c, level, mc);
        fan_fmt(mc, t, sizeof t);
        printf("%s C  step %d of %d  speed %d (%d%%)\n", t, level, c.nsteps, fan_speed(&c, level), fan_percent(fan_speed(&c, level)));
    }
    return 0;
}

int main(int argc, char **argv)
{
    int i;
    prog = argv[0];
    /* Options come before the command (so "try -5" is a temperature). */
    for (i = 1; i < argc && argv[i][0] == '-' && argv[i][1]; i++) {
        const char *a = argv[i];
        if (!strcmp(a, "--help") || !strcmp(a, "-h")) { usage(stdout); return 0; }
        if (!strcmp(a, "--")) { i++; break; }
        if (!strcmp(a, "-j")) o_json = 1;
        else if (!strcmp(a, "-T")) o_any = 1;
        else if (a[1] && strchr("cFtp", a[1]) && !a[2] && i + 1 < argc) {
            const char *v = argv[++i];
            switch (a[1]) {
            case 'c': o_conf = v; break;
            case 'F': o_fan = v; break;
            case 't': o_sensor = v; break;
            default:  o_ctl = v; break;
            }
        } else { fprintf(stderr, "%s: bad option %s\n", prog, a); usage(stderr); return 2; }
    }
    const char *cmd = i < argc ? argv[i++] : "status";
    int left = argc - i;
    if (!strcmp(cmd, "--help")) { usage(stdout); return 0; }
    if (!strcmp(cmd, "status") && left == 0) return cmd_status();
    if (!strcmp(cmd, "set") && left == 1) return cmd_set(argv[i]);
    if (!strcmp(cmd, "auto") && left == 0) return cmd_auto();
    if (!strcmp(cmd, "table") && left == 0) return cmd_table();
    if (!strcmp(cmd, "check") && left == 1) return cmd_check(argv[i]);
    if (!strcmp(cmd, "try") && left >= 1) return cmd_try(left, argv + i);
    usage(stderr);
    return 2;
}
