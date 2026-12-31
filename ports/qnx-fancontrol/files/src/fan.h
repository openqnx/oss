/*
 * qnx-fancontrol: temperature controlled cooling fan for QNX 8.0 -- shared
 * declarations.
 *
 * Copyright 2026 openqnx-oss contributors
 * SPDX-License-Identifier: Apache-2.0
 */
#ifndef QNX_FANCONTROL_H
#define QNX_FANCONTROL_H

#define FAN_DEV       "/dev/fan"          /* the fan driver: a number 0..255, read and write */
#define FAN_SENSOR    "/dev/sensors/soc"  /* qnx-sensors' sensorsd: degrees C, "44.65" */
#define FAN_CTL       "/dev/fancontrol"   /* fancontrold: state (read), commands (write) */
#define FAN_CONF_NAME "qnx-fancontrol.conf"
#define FAN_MAX       255
#define FAN_STEPS     16

struct fan_step { int mc, speed; };       /* from this temperature (milli-degrees C) on, this speed */

struct fan_cfg {
    char fan[256];                        /* fan device */
    char sensor[256];                     /* temperature file */
    char from[256];                       /* the file this came from, or "built-in" */
    int interval_ms;                      /* time between two looks at the temperature */
    int hyst_mc;                          /* a step is left this far below its temperature */
    int idle;                             /* speed below the first step */
    int failsafe;                         /* speed while the temperature cannot be read */
    int nsteps;
    struct fan_step step[FAN_STEPS];      /* rising temperatures, speeds never falling */
};

/* The built-in settings. */
void fan_cfg_default(struct fan_cfg *c);

/* The configuration file that is used when none is named: the first that
 * exists of the usual places, or NULL (built-in settings). */
const char *fan_cfg_find(void);

/* Read a configuration file over the settings in c. 0 = ok; -1 = cannot be
 * read or not valid, err says why (with the line number). */
int fan_cfg_load(struct fan_cfg *c, const char *path, char *err, int errlen);

/* The settings as text, in the configuration file's own form. */
int fan_cfg_print(const struct fan_cfg *c, char *buf, int len);

/* The step for temperature mc when the fan is at step `level` now
 * (0 = below the first step, n = step n reached). */
int fan_level(const struct fan_cfg *c, int level, int mc);
int fan_speed(const struct fan_cfg *c, int level);

/* "44.65" -> 44650; "128" or "50%" -> 0..255. 0 = ok, -1 = not valid. */
int fan_parse_temp(const char *s, int *mc);
int fan_parse_speed(const char *s, int *speed);

/* Is dev a fan device? 0 = yes; -1 = no: errno says why (ENOENT: not there;
 * ENODEV: there, but not a character device, which only counts when
 * any_file is set -- for trying things out with an ordinary file). */
int fan_dev_check(const char *dev, int any_file);

/* The device and the temperature file. 0 = ok, -1 = failed (errno says why;
 * EINVAL: what was read is not a number in range). */
int fan_read_speed(const char *dev, int *speed);
int fan_write_speed(const char *dev, int speed);
int fan_read_temp(const char *file, int *mc);

/* "44.65" / "-3.50": two decimals, rounded. */
void fan_fmt(int mc, char *buf, int len);

/* 0..255 as a rounded percentage. */
int fan_percent(int speed);

#endif
