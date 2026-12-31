/*
 * fancontrold: sets the cooling fan from the temperature.
 *
 * Every interval it reads the temperature file (qnx-sensors' sensorsd:
 * /dev/sensors/soc) and writes the speed of the step that temperature
 * belongs to into the fan driver's device (/dev/fan, 0..255). A step is
 * left only once the temperature is the hysteresis below it, so the fan
 * does not switch back and forth at a threshold. When the temperature
 * cannot be read three times in a row the fan runs at the failsafe speed.
 *
 *   /dev/fancontrol   read: the state, one "name value" a line (pid, mode,
 *                     speed, device, level, steps, temp_c, state, config,
 *                     then the settings)
 *                     write: "auto", "manual N" (or just "N"; N 0..255 or
 *                     0%..100%) -- root only
 *
 * While it runs it owns the fan: a speed somebody else wrote into the
 * device is put back at the next look. On SIGTERM/SIGINT it writes the
 * speed it found at start back and goes.
 *
 * Copyright 2026 openqnx-oss contributors
 * SPDX-License-Identifier: Apache-2.0
 */
struct ctl_ocb;
#define IOFUNC_OCB_T struct ctl_ocb
#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <signal.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
#include <sys/iofunc.h>
#include <sys/dispatch.h>
#include <sys/procmgr.h>
#include <sys/neutrino.h>
#include <sys/siginfo.h>
#include "fan.h"

struct ctl_ocb { iofunc_ocb_t hdr; char buf[2048]; int len; int ready; };

static struct fan_cfg cfg;
static struct {
    int manual, manual_speed;   /* held speed instead of the steps */
    int level;                  /* step reached (0 = below the first) */
    int speed;                  /* what was written last, -1 = nothing yet */
    int dev;                    /* what the device said at the last look, -1 = unreadable */
    int mc, temp_ok;            /* last temperature */
    int fails;                  /* temperature reads failed in a row */
    int werr;                   /* errno of a failing write, said once */
    int initial;                /* the device's speed at start, -1 = unknown */
} st = { .speed = -1, .dev = -1, .fails = 3, .initial = -1 };
static int verbose, fg, any_file;
static volatile sig_atomic_t stop;

static void say(const char *fmt, ...)
{
    va_list ap;
    if (!fg || !verbose) return;
    va_start(ap, fmt);
    fputs("fancontrold: ", stderr); vfprintf(stderr, fmt, ap); fputc('\n', stderr);
    va_end(ap);
}

static void apply(int want, const char *why)
{
    int cur, have = fan_read_speed(cfg.fan, &cur) == 0;
    st.dev = have ? cur : -1;
    if (have && cur == want && st.speed == want) return;
    if (fan_write_speed(cfg.fan, want) == 0) {
        if (st.speed != want) say("speed %d (%s)", want, why);
        else say("speed %d again (the device said %d)", want, st.dev);
        st.speed = st.dev = want; st.werr = 0;
    } else {
        if (st.werr != errno) say("cannot write %s: %s", cfg.fan, strerror(errno));
        st.werr = errno;
    }
}

static void look(void)
{
    char why[64], t[24];
    int mc;
    if (fan_read_temp(cfg.sensor, &mc) == 0) { st.mc = mc; st.temp_ok = 1; st.fails = 0; }
    else {
        if (st.temp_ok || st.fails == 3) say("cannot read %s: %s", cfg.sensor, strerror(errno));
        st.temp_ok = 0; if (st.fails < 1000) st.fails++;
    }
    if (st.temp_ok) st.level = fan_level(&cfg, st.level, st.mc);
    if (st.manual) { apply(st.manual_speed, "manual"); return; }
    if (st.temp_ok) {
        fan_fmt(st.mc, t, sizeof t);
        snprintf(why, sizeof why, "%s C, step %d of %d", t, st.level, cfg.nsteps);
        apply(fan_speed(&cfg, st.level), why);
    } else if (st.fails >= 3) apply(cfg.failsafe, "failsafe: no temperature");
    /* else: one or two missed readings, the speed stays */
}

static int render(struct ctl_ocb *o)
{
    char t[24];
    int n;
    if (st.temp_ok) fan_fmt(st.mc, t, sizeof t); else strcpy(t, "-");
    n = snprintf(o->buf, sizeof o->buf, "pid %d\nmode %s\nspeed %d\ndevice %d\nlevel %d\nsteps %d\ntemp_c %s\nstate %s\nconfig %s\n",
                 (int)getpid(), st.manual ? "manual" : "auto", st.speed, st.dev, st.level, cfg.nsteps, t,
                 st.manual ? "manual" : st.temp_ok || st.fails < 3 ? "ok" : "failsafe", cfg.from);
    n += fan_cfg_print(&cfg, o->buf + n, (int)sizeof o->buf - n);
    o->len = n; o->ready = 1;
    return EOK;
}

static struct ctl_ocb *ocb_calloc(resmgr_context_t *ctp, iofunc_attr_t *attr)
{
    (void)ctp; (void)attr;
    return calloc(1, sizeof(struct ctl_ocb));
}
static void ocb_free(struct ctl_ocb *o) { free(o); }
static iofunc_funcs_t ocb_funcs = { .nfuncs = _IOFUNC_NFUNCS, .ocb_calloc = ocb_calloc, .ocb_free = ocb_free };
static iofunc_mount_t mountpt = { .funcs = &ocb_funcs };

static int io_read(resmgr_context_t *ctp, io_read_t *msg, struct ctl_ocb *o)
{
    int s = iofunc_read_verify(ctp, msg, &o->hdr, NULL);
    if (s != EOK) return s;
    if ((msg->i.xtype & _IO_XTYPE_MASK) != _IO_XTYPE_NONE) return ENOSYS;
    if (o->hdr.offset == 0 || !o->ready) render(o);
    off_t off = o->hdr.offset;
    size_t nb = off < o->len ? (size_t)(o->len - off) : 0;
    if (nb > msg->i.nbytes) nb = msg->i.nbytes;
    _IO_SET_READ_NBYTES(ctp, nb);
    if (nb) {
        SETIOV(ctp->iov, o->buf + off, nb);
        o->hdr.offset += nb;
        o->hdr.attr->flags |= IOFUNC_ATTR_ATIME;
        return _RESMGR_NPARTS(1);
    }
    return _RESMGR_NPARTS(0);
}

static int io_write(resmgr_context_t *ctp, io_write_t *msg, struct ctl_ocb *o)
{
    char buf[64], *p, *e;
    int v, s = iofunc_write_verify(ctp, msg, &o->hdr, NULL);
    if (s != EOK) return s;
    if ((msg->i.xtype & _IO_XTYPE_MASK) != _IO_XTYPE_NONE) return ENOSYS;
    size_t nb = _IO_WRITE_GET_NBYTES(msg);
    if (nb == 0) { _IO_SET_WRITE_NBYTES(ctp, 0); return _RESMGR_NPARTS(0); }
    if (nb >= sizeof buf) return EINVAL;
    if (resmgr_msgget(ctp, buf, nb, sizeof msg->i) < (ssize_t)nb) return EBADMSG;
    buf[nb] = 0;
    for (p = buf; *p == ' ' || *p == '\t'; p++) ;
    for (e = p + strlen(p); e > p && (e[-1] == '\n' || e[-1] == '\r' || e[-1] == ' ' || e[-1] == '\t'); ) *--e = 0;
    if (!strcmp(p, "auto")) { st.manual = 0; say("automatic"); }
    else {
        if (!strncmp(p, "manual", 6) && (p[6] == ' ' || p[6] == '\t')) p += 7;
        if (fan_parse_speed(p, &v)) return EINVAL;
        st.manual = 1; st.manual_speed = v; say("manual %d", v);
    }
    look();                                   /* at once, not at the next interval */
    o->hdr.attr->flags |= IOFUNC_ATTR_MTIME | IOFUNC_ATTR_CTIME;
    _IO_SET_WRITE_NBYTES(ctp, nb);
    return _RESMGR_NPARTS(0);
}

static int on_timer(message_context_t *ctp, int code, unsigned flags, void *handle)
{
    (void)ctp; (void)code; (void)flags; (void)handle;
    look();
    return 0;
}

static void on_signal(int sig) { (void)sig; stop = 1; }

static void usage(FILE *out, const char *p)
{
    fprintf(out, "usage: %s [-f] [-v] [-T] [-c file] [-F device] [-t file] [-i ms] [-p path]\n"
           "Sets the cooling fan from the temperature: every interval the temperature is\n"
           "read and the speed of the step it belongs to is written to the fan device\n"
           "(0 = off .. %d = full). Built-in steps: 50 C -> 75, 60 C -> 125, 67.5 C -> 175,\n"
           "75 C -> 250, left 5 C below; off below the first step; %d while the temperature\n"
           "cannot be read. `qnx-fancontrol table` prints the settings in use.\n"
           "  -f        stay in the foreground (default: become a daemon)\n"
           "  -v        with -f: say every change of speed\n"
           "  -c FILE   settings file (default: %s in /usr/local/etc,\n"
           "            /data/oss/usr/local/etc or /etc; without one the built-in settings)\n"
           "  -F DEVICE fan device (default %s, the Raspberry Pi 5 BSP's fan-rpi5 driver)\n"
           "  -t FILE   temperature in degrees C (default %s, from qnx-sensors' sensorsd)\n"
           "  -i MS     time between two looks, 100..60000 (default 2000)\n"
           "  -p PATH   state and command file (default %s)\n"
           "  -T        testing: the fan device may be an ordinary file\n"
           "Settings file, one a line, # starts a comment:\n"
           "  fan PATH | sensor PATH | interval SECONDS | hysteresis DEGREES |\n"
           "  idle SPEED | failsafe SPEED | step DEGREES SPEED   (SPEED: 0..255 or 0%%..100%%)\n"
           "%s: read it for the state; root writes \"auto\" or \"manual N\" (the\n"
           "qnx-fancontrol command does both). Needs root. Stop it with kill <pid>: the fan\n"
           "goes back to the speed it had before.\n"
           "Without -f it returns once it is ready (%s is there): 0 = running in\n"
           "the background. A temperature that cannot be read at start means %d at once,\n"
           "later only after three readings in a row.\n"
           "Exit status: 0 = started (without -f) or stopped by a signal (-f), 1 = no\n"
           "supported fan device, not root or another failure, 2 = usage.\n",
           p, FAN_MAX, FAN_MAX, FAN_CONF_NAME, FAN_DEV, FAN_SENSOR, FAN_CTL, FAN_CTL, FAN_CTL, FAN_MAX);
}

int main(int argc, char **argv)
{
    const char *conf = NULL, *fan = NULL, *sensor = NULL, *ctl = FAN_CTL;
    char err[400];
    int c, ms = 0;
    for (int i = 1; i < argc; i++) if (!strcmp(argv[i], "--help")) { usage(stdout, argv[0]); return 0; }
    while ((c = getopt(argc, argv, "fvTc:F:t:i:p:h")) != -1) {
        switch (c) {
        case 'f': fg = 1; break;
        case 'v': verbose = 1; break;
        case 'T': any_file = 1; break;
        case 'c': conf = optarg; break;
        case 'F': fan = optarg; break;
        case 't': sensor = optarg; break;
        case 'i': {
            char *end; long v = strtol(optarg, &end, 10);
            if (*end || end == optarg || v < 100 || v > 60000) { fprintf(stderr, "%s: bad -i %s (100..60000)\n", argv[0], optarg); return 2; }
            ms = (int)v; break;
        }
        case 'p': ctl = optarg; break;
        case 'h': usage(stdout, argv[0]); return 0;
        default: usage(stderr, argv[0]); return 2;
        }
    }
    if (optind < argc) { usage(stderr, argv[0]); return 2; }

    fan_cfg_default(&cfg);
    if (!conf) conf = fan_cfg_find();
    if (conf && fan_cfg_load(&cfg, conf, err, sizeof err)) { fprintf(stderr, "%s: %s\n", argv[0], err); return 1; }
    if (fan) snprintf(cfg.fan, sizeof cfg.fan, "%.255s", fan);
    if (sensor) snprintf(cfg.sensor, sizeof cfg.sensor, "%.255s", sensor);
    if (ms) cfg.interval_ms = ms;

    /* The fan first: a machine without the driver stops here. */
    if (fan_dev_check(cfg.fan, any_file)) {
        fprintf(stderr, "%s: no supported fan device (%s: %s)\n", argv[0], cfg.fan,
                errno == ENODEV ? "not a character device" : strerror(errno));
        return 1;
    }
    /* Attaching the state file needs root; said here, before anything is
     * set up. */
    if (geteuid() != 0) { fprintf(stderr, "%s: must be run as root\n", argv[0]); return 1; }
    if (fan_read_speed(cfg.fan, &st.initial)) st.initial = -1;   /* there, just not readable now */
    if (access(ctl, F_OK) == 0) { fprintf(stderr, "%s: %s is there already: is fancontrold running?\n", argv[0], ctl); return 1; }
    say("fan %s (now %d), temperature %s, every %d ms, settings: %s", cfg.fan, st.initial, cfg.sensor, cfg.interval_ms, cfg.from);

    /* A daemon keeps nothing of the caller's open but stdin/stdout/stderr
     * (those go to /dev/null below). Done before the state file is attached:
     * what is opened from here on is the daemon's own. */
    if (!fg) {
        long nfd = sysconf(_SC_OPEN_MAX);
        if (nfd < 0 || nfd > 4096) nfd = 4096;
        for (int fd = 3; fd < nfd; fd++) close(fd);
    }

    struct sigaction sa;
    memset(&sa, 0, sizeof sa);
    sa.sa_handler = on_signal;                /* no SA_RESTART: the wait for messages ends */
    sigemptyset(&sa.sa_mask);
    sigaction(SIGTERM, &sa, NULL);
    sigaction(SIGINT, &sa, NULL);

    dispatch_t *dpp = dispatch_create();
    if (!dpp) { perror("dispatch_create"); return 1; }
    static resmgr_connect_funcs_t cf;
    static resmgr_io_funcs_t iof;
    static iofunc_attr_t attr;
    iofunc_func_init(_RESMGR_CONNECT_NFUNCS, &cf, _RESMGR_IO_NFUNCS, &iof);
    iof.read = io_read;
    iof.write = io_write;
    iofunc_attr_init(&attr, S_IFCHR | 0644, NULL, NULL);
    attr.mount = &mountpt;
    int id = resmgr_attach(dpp, NULL, ctl, _FTYPE_ANY, 0, &cf, &iof, &attr);
    if (id == -1) { fprintf(stderr, "%s: resmgr_attach %s: %s\n", argv[0], ctl, strerror(errno)); return 1; }

    /* The interval: a timer that sends a pulse to the same channel. */
    int code = pulse_attach(dpp, MSG_FLAG_ALLOC_PULSE, 0, on_timer, NULL);
    int coid = code == -1 ? -1 : message_connect(dpp, MSG_FLAG_SIDE_CHANNEL);
    struct sigevent ev;
    timer_t timer;
    struct itimerspec its;
    if (coid == -1) { fprintf(stderr, "%s: timer pulse: %s\n", argv[0], strerror(errno)); return 1; }
    SIGEV_PULSE_INIT(&ev, coid, SIGEV_PULSE_PRIO_INHERIT, code, 0);
    if (timer_create(CLOCK_MONOTONIC, &ev, &timer) == -1) { fprintf(stderr, "%s: timer_create: %s\n", argv[0], strerror(errno)); return 1; }
    its.it_value.tv_sec = its.it_interval.tv_sec = cfg.interval_ms / 1000;
    its.it_value.tv_nsec = its.it_interval.tv_nsec = (long)(cfg.interval_ms % 1000) * 1000000L;
    if (timer_settime(timer, 0, &its, NULL) == -1) { fprintf(stderr, "%s: timer_settime: %s\n", argv[0], strerror(errno)); return 1; }

    /* Into the background only now, with the state file attached and the
     * timer set: whatever failed above was said on stderr and ended with
     * status 1, and the caller gets 0 only for a daemon that is ready.
     * procmgr_daemon() does not fork: the process, its channel and its timer
     * stay. NOCLOSE keeps the connections made above; stdin, stdout and
     * stderr go to /dev/null, so a daemon started over ssh does not hold the
     * session open. */
    if (!fg && procmgr_daemon(EXIT_SUCCESS, PROCMGR_DAEMON_NOCHDIR | PROCMGR_DAEMON_NOCLOSE) == -1) {
        fprintf(stderr, "%s: procmgr_daemon: %s\n", argv[0], strerror(errno));
        resmgr_detach(dpp, id, 0);
        return 1;
    }

    look();
    dispatch_context_t *ctp = dispatch_context_alloc(dpp);
    if (!ctp) { perror("dispatch_context_alloc"); return 1; }
    while (!stop) {
        dispatch_context_t *got = dispatch_block(ctp);
        if (got) { ctp = got; dispatch_handler(ctp); }
        else if (errno != EINTR && !stop) { perror("dispatch_block"); break; }
    }
    timer_delete(timer);
    resmgr_detach(dpp, id, 0);
    if (st.initial >= 0 && fan_write_speed(cfg.fan, st.initial) == 0) say("speed %d again, as at start", st.initial);
    return stop ? 0 : 1;
}
