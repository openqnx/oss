/*
 * qnx-sensors: temperature sensors for QNX 8.0 -- shared declarations.
 *
 * Copyright 2026 openqnx-oss contributors
 * SPDX-License-Identifier: Apache-2.0
 */
#ifndef QNX_SENSORS_H
#define QNX_SENSORS_H

#define SENS_MAX      16
#define SENS_DIR      "/dev/sensors"
#define SENS_ALL      "all"

/* One temperature input. Values are in milli-degrees Celsius. */
struct sensor {
    char name[24];      /* file name under /dev/sensors: cpu-package, gpu, soc, ... */
    char label[40];     /* human label: "CPU package" */
    char chip[24];      /* backend instance: intel-mchbar, it8622, nvidia, bcm2712-avs */
    char chipdesc[80];  /* where it is read from */
    int crit_mc;        /* critical temperature (TjMax, ...), 0 = unknown */
    int (*read)(struct sensor *s, int *mc);  /* 0 = ok, -1 = no valid reading now */
    int backend;        /* index into the backend table */
    int arg;            /* backend specific */
};

/* Backend names, for -x (skip) lists: "mchbar,it87,nvidia,avs". */
const char *sensors_backends(void);

/* Find the sensors of this machine. skip: comma separated backend names to
 * leave out (may be NULL). Returns the number found (0 = none) and prints
 * the reasons a backend was not used to stderr when verbose. Needs root:
 * physical memory, port I/O and PCI configuration space reads. */
int sensors_probe(struct sensor *tab, int max, const char *skip, int verbose);

/* Read one sensor (serialised with other qnx-sensors processes where the
 * hardware needs an index/data register pair). */
int sensors_read(struct sensor *s, int *mc);

/* After fork (procmgr_daemon): take the I/O privilege again. */
int sensors_after_fork(void);

/* "44.65" / "-3.50": two decimals, rounded. */
void sensors_fmt(int mc, char *buf, int len);

#endif
