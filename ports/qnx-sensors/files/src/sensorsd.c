/*
 * sensorsd: temperature sensors as files.
 *
 *   /dev/sensors/<name>   one sensor in degrees C ("44.65\n"); EIO when the
 *                         hardware has no valid reading at that moment
 *   /dev/sensors/all      every sensor, one line each, tab separated:
 *                         name, milli-degrees C (or "-"), critical
 *                         milli-degrees (0 = unknown), chip, where from, label
 *
 * Read only (writes and opens for writing: EROFS). A reading is at most
 * -i milliseconds old (default 500): readers in a loop do not hammer the
 * hardware. Runs as root (physical memory, port I/O, PCI configuration).
 *
 * Copyright 2026 openqnx-oss contributors
 * SPDX-License-Identifier: Apache-2.0
 */
struct sens_attr;
struct sens_ocb;
#define IOFUNC_ATTR_T struct sens_attr
#define IOFUNC_OCB_T  struct sens_ocb
#include <errno.h>
#include <fcntl.h>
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
#include "sensors.h"

struct sens_attr { iofunc_attr_t hdr; int idx; };              /* idx -1 = "all" */
struct sens_ocb { iofunc_ocb_t hdr; char buf[2048]; int len; int ready; };

static struct sensor tab[SENS_MAX];
static int ntab;
static struct { int mc, ok; uint64_t at; } cache[SENS_MAX];
static uint64_t max_age_ns = 500000000ULL;
static int verbose;

static uint64_t now_ns(void)
{
    struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts);
    return (uint64_t)ts.tv_sec * 1000000000ULL + ts.tv_nsec;
}

static int sample(int i, int *mc)
{
    uint64_t t = now_ns();
    if (!cache[i].at || t - cache[i].at >= max_age_ns) {
        cache[i].ok = sensors_read(&tab[i], &cache[i].mc) == 0;
        cache[i].at = t;
    }
    *mc = cache[i].mc;
    return cache[i].ok ? 0 : -1;
}

static int render(struct sens_ocb *o, int idx)
{
    char v[24];
    int mc, len = 0;
    if (idx >= 0) {
        if (sample(idx, &mc)) return EIO;
        sensors_fmt(mc, v, sizeof v);
        len = snprintf(o->buf, sizeof o->buf, "%s\n", v);
    } else {
        for (int i = 0; i < ntab && len < (int)sizeof o->buf; i++) {
            const struct sensor *s = &tab[i];
            if (sample(i, &mc) == 0) snprintf(v, sizeof v, "%d", mc); else strcpy(v, "-");
            len += snprintf(o->buf + len, sizeof o->buf - len, "%s\t%s\t%d\t%s\t%s\t%s\n",
                            s->name, v, s->crit_mc, s->chip, s->chipdesc, s->label);
        }
        if (len > (int)sizeof o->buf) len = sizeof o->buf;
    }
    o->len = len; o->ready = 1;
    return EOK;
}

static struct sens_ocb *ocb_calloc(resmgr_context_t *ctp, struct sens_attr *attr)
{
    (void)ctp; (void)attr;
    return calloc(1, sizeof(struct sens_ocb));
}
static void ocb_free(struct sens_ocb *o) { free(o); }
static iofunc_funcs_t ocb_funcs = { .nfuncs = _IOFUNC_NFUNCS, .ocb_calloc = ocb_calloc, .ocb_free = ocb_free };
static iofunc_mount_t mountpt = { .funcs = &ocb_funcs };

static int io_open(resmgr_context_t *ctp, io_open_t *msg, RESMGR_HANDLE_T *handle, void *extra)
{
    if (msg->connect.ioflag & (_IO_FLAG_WR | O_TRUNC | O_CREAT)) return EROFS;
    return iofunc_open_default(ctp, msg, &handle->hdr, extra);
}

static int io_read(resmgr_context_t *ctp, io_read_t *msg, struct sens_ocb *o)
{
    int st = iofunc_read_verify(ctp, msg, &o->hdr, NULL);
    if (st != EOK) return st;
    if ((msg->i.xtype & _IO_XTYPE_MASK) != _IO_XTYPE_NONE) return ENOSYS;
    if (o->hdr.offset == 0 || !o->ready) {
        st = render(o, o->hdr.attr->idx);
        if (st != EOK) return st;
    }
    off_t off = o->hdr.offset;
    size_t nb = off < o->len ? (size_t)(o->len - off) : 0;
    if (nb > msg->i.nbytes) nb = msg->i.nbytes;
    _IO_SET_READ_NBYTES(ctp, nb);
    if (nb) {
        SETIOV(ctp->iov, o->buf + off, nb);
        o->hdr.offset += nb;
        o->hdr.attr->hdr.flags |= IOFUNC_ATTR_ATIME;
        return _RESMGR_NPARTS(1);
    }
    return _RESMGR_NPARTS(0);
}

static int io_write(resmgr_context_t *ctp, io_write_t *msg, struct sens_ocb *o)
{
    (void)ctp; (void)msg; (void)o;
    return EROFS;
}

static void usage(const char *p)
{
    printf("usage: %s [-f] [-v] [-x backend[,backend]] [-i ms] [-d dir]\n"
           "Temperature sensors as files: %s/<name> (degrees C) and %s/%s (every sensor:\n"
           "name, milli-degrees C or -, critical milli-degrees or 0, chip, source, label).\n"
           "  -f      stay in the foreground (default: become a daemon once the files are there)\n"
           "  -v      say why each backend was or was not used\n"
           "  -x LIST leave out these backends (%s)\n"
           "  -i MS   reuse a reading for at most MS milliseconds (default 500)\n"
           "  -d DIR  directory of the files (default %s)\n"
           "Needs root. Stop it with kill <pid>; the files go with it.\n"
           "Read them with cat or with qnx-sensors (-j for JSON).\n",
           p, SENS_DIR, SENS_DIR, SENS_ALL, sensors_backends(), SENS_DIR);
}

int main(int argc, char **argv)
{
    int fg = 0, c;
    const char *skip = NULL, *dir = SENS_DIR;
    for (int i = 1; i < argc; i++) if (!strcmp(argv[i], "--help")) { usage(argv[0]); return 0; }
    while ((c = getopt(argc, argv, "fvx:i:d:h")) != -1) {
        switch (c) {
        case 'f': fg = 1; break;
        case 'v': verbose = 1; break;
        case 'x': skip = optarg; break;
        case 'i': { long ms = strtol(optarg, NULL, 10); if (ms < 0 || ms > 60000) { fprintf(stderr, "%s: bad -i %s\n", argv[0], optarg); return 2; } max_age_ns = (uint64_t)ms * 1000000ULL; break; }
        case 'd': dir = optarg; break;
        case 'h': usage(argv[0]); return 0;
        default: usage(argv[0]); return 2;
        }
    }
    if (optind < argc) { usage(argv[0]); return 2; }
    ntab = sensors_probe(tab, SENS_MAX, skip, verbose);
    if (ntab == 0) { fprintf(stderr, "%s: no temperature sensors found (-v says why)\n", argv[0]); return 1; }
    if (verbose)
        for (int i = 0; i <= ntab; i++)
            fprintf(stderr, "sensorsd: %s/%s (%s)\n", dir, i < ntab ? tab[i].name : SENS_ALL, i < ntab ? tab[i].label : "all sensors");
    if (!fg) {
        /* stdin/stdout/stderr go to /dev/null: a daemon started over ssh
         * must not hold the session open. */
        if (procmgr_daemon(EXIT_SUCCESS, 0) == -1) { perror("procmgr_daemon"); return 1; }
        sensors_after_fork();
    }

    dispatch_t *dpp = dispatch_create();
    if (!dpp) { perror("dispatch_create"); return 1; }
    static resmgr_connect_funcs_t cf;
    static resmgr_io_funcs_t iof;
    iofunc_func_init(_RESMGR_CONNECT_NFUNCS, &cf, _RESMGR_IO_NFUNCS, &iof);
    cf.open = io_open;
    iof.read = io_read;
    iof.write = io_write;
    static struct sens_attr attrs[SENS_MAX + 1];
    for (int i = 0; i <= ntab; i++) {
        char path[PATH_MAX];
        struct sens_attr *a = &attrs[i];
        iofunc_attr_init(&a->hdr, S_IFREG | 0444, NULL, NULL);
        a->hdr.mount = &mountpt;
        a->idx = i < ntab ? i : -1;
        snprintf(path, sizeof path, "%.900s/%.23s", dir, i < ntab ? tab[i].name : SENS_ALL);
        if (resmgr_attach(dpp, NULL, path, _FTYPE_ANY, 0, &cf, &iof, a) == -1) {
            fprintf(stderr, "sensorsd: resmgr_attach %s: %s\n", path, strerror(errno));
            return 1;
        }
    }
    dispatch_context_t *ctp = dispatch_context_alloc(dpp);
    for (;;) {
        if (!(ctp = dispatch_block(ctp))) { perror("dispatch_block"); return 1; }
        dispatch_handler(ctp);
    }
}
