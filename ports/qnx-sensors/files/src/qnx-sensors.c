/*
 * qnx-sensors: show the temperature sensors, as lm-sensors' `sensors` does.
 * Reads sensorsd's /dev/sensors/all when sensorsd runs, else the hardware
 * directly (root). -j prints JSON.
 *
 * Copyright 2026 openqnx-oss contributors
 * SPDX-License-Identifier: Apache-2.0
 */
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include "sensors.h"

struct row { char name[24], label[40], chip[24], chipdesc[80]; int mc, ok, crit; };
static struct row rows[SENS_MAX];
static int nrows;

static void usage(const char *p)
{
    printf("usage: %s [-j] [-d] [-v] [-x backend[,backend]] [-p dir] [name ...]\n"
           "Shows the temperature sensors of this machine, like lm-sensors' `sensors`.\n"
           "Reads sensorsd's %s/%s when sensorsd runs, else the hardware directly\n"
           "(needs root).\n"
           "  -j      JSON: {\"source\":...,\"sensors\":[{\"name\",\"label\",\"chip\",\"source\",\n"
           "          \"temp_c\" (null when no valid reading),\"crit_c\" (null when unknown)}]}\n"
           "  -d      read the hardware directly even when sensorsd runs\n"
           "  -v      direct reads: say why each backend was or was not used\n"
           "  -x LIST direct reads: leave out these backends (%s)\n"
           "  -p DIR  sensorsd's directory (default %s)\n"
           "  name    only these sensors; one name without -j prints just its value\n"
           "Exit status: 0 = readings shown, 1 = no sensors or no valid reading, 2 = usage.\n",
           p, SENS_DIR, SENS_ALL, sensors_backends(), SENS_DIR);
}

static int from_daemon(const char *dir)
{
    char path[512], line[512];
    snprintf(path, sizeof path, "%s/%s", dir, SENS_ALL);
    FILE *f = fopen(path, "r");
    if (!f) return -1;
    while (nrows < SENS_MAX && fgets(line, sizeof line, f)) {
        char *fld[6]; int n = 0;
        char *p = line, *nl = strchr(line, '\n');
        if (nl) *nl = 0;
        while (n < 6) { fld[n++] = p; char *t = strchr(p, '\t'); if (!t) break; *t = 0; p = t + 1; }
        if (n < 6) continue;
        struct row *r = &rows[nrows++];
        snprintf(r->name, sizeof r->name, "%s", fld[0]);
        r->ok = strcmp(fld[1], "-") != 0; r->mc = r->ok ? atoi(fld[1]) : 0;
        r->crit = atoi(fld[2]);
        snprintf(r->chip, sizeof r->chip, "%s", fld[3]);
        snprintf(r->chipdesc, sizeof r->chipdesc, "%s", fld[4]);
        snprintf(r->label, sizeof r->label, "%s", fld[5]);
    }
    fclose(f);
    return 0;
}

static void from_hw(const char *skip, int verbose)
{
    static struct sensor tab[SENS_MAX];
    int n = sensors_probe(tab, SENS_MAX, skip, verbose);
    for (int i = 0; i < n; i++) {
        struct row *r = &rows[nrows++];
        snprintf(r->name, sizeof r->name, "%.23s", tab[i].name);
        snprintf(r->label, sizeof r->label, "%.39s", tab[i].label);
        snprintf(r->chip, sizeof r->chip, "%.23s", tab[i].chip);
        snprintf(r->chipdesc, sizeof r->chipdesc, "%.79s", tab[i].chipdesc);
        r->crit = tab[i].crit_mc;
        r->ok = sensors_read(&tab[i], &r->mc) == 0;
    }
}

static void json_str(const char *s)
{
    putchar('"');
    for (; *s; s++) {
        if (*s == '"' || *s == '\\') printf("\\%c", *s);
        else if ((unsigned char)*s < 0x20) printf("\\u%04x", *s);
        else putchar(*s);
    }
    putchar('"');
}

static int wanted(int argc, char **argv, int first, const char *name)
{
    if (first >= argc) return 1;
    for (int i = first; i < argc; i++) if (!strcmp(argv[i], name)) return 1;
    return 0;
}

int main(int argc, char **argv)
{
    int json = 0, direct = 0, verbose = 0, c;
    const char *skip = NULL, *dir = SENS_DIR;
    for (int i = 1; i < argc; i++) if (!strcmp(argv[i], "--help")) { usage(argv[0]); return 0; }
    while ((c = getopt(argc, argv, "jdvx:p:h")) != -1) {
        switch (c) {
        case 'j': json = 1; break;
        case 'd': direct = 1; break;
        case 'v': verbose = 1; break;
        case 'x': skip = optarg; break;
        case 'p': dir = optarg; break;
        case 'h': usage(argv[0]); return 0;
        default: usage(argv[0]); return 2;
        }
    }
    const char *source = "sensorsd";
    if (direct || from_daemon(dir) != 0) {
        if (!direct && errno != ENOENT) fprintf(stderr, "%s: %s/%s: %s; reading the hardware\n", argv[0], dir, SENS_ALL, strerror(errno));
        source = "direct";
        from_hw(skip, verbose);
    }
    for (int i = optind; i < argc; i++) {
        int found = 0;
        for (int k = 0; k < nrows; k++) if (!strcmp(rows[k].name, argv[i])) found = 1;
        if (!found) { fprintf(stderr, "%s: no sensor named %s\n", argv[0], argv[i]); return 1; }
    }
    int shown = 0, valid = 0;
    char v[24], cr[24];
    if (json) {
        printf("{\"source\":\"%s\",\"sensors\":[", source);
        for (int i = 0; i < nrows; i++) {
            struct row *r = &rows[i];
            if (!wanted(argc, argv, optind, r->name)) continue;
            printf("%s{\"name\":", shown ? "," : ""); json_str(r->name);
            printf(",\"label\":"); json_str(r->label);
            printf(",\"chip\":"); json_str(r->chip);
            printf(",\"source\":"); json_str(r->chipdesc);
            if (r->ok) { sensors_fmt(r->mc, v, sizeof v); printf(",\"temp_c\":%s", v); } else printf(",\"temp_c\":null");
            if (r->crit) { sensors_fmt(r->crit, cr, sizeof cr); printf(",\"crit_c\":%s}", cr); } else printf(",\"crit_c\":null}");
            shown++; valid += r->ok;
        }
        printf("]}\n");
    } else if (argc - optind == 1) {
        for (int i = 0; i < nrows; i++) {
            if (strcmp(rows[i].name, argv[optind])) continue;
            shown++;
            if (rows[i].ok) { sensors_fmt(rows[i].mc, v, sizeof v); printf("%s\n", v); valid++; }
            else fprintf(stderr, "%s: %s: no valid reading\n", argv[0], rows[i].name);
        }
    } else {
        const char *chip = "";
        for (int i = 0; i < nrows; i++) {
            struct row *r = &rows[i];
            if (!wanted(argc, argv, optind, r->name)) continue;
            if (strcmp(chip, r->chip)) {
                printf("%s%s\nAdapter: %s\n", shown ? "\n" : "", r->chip, r->chipdesc);
                chip = r->chip;
            }
            char lab[64];
            snprintf(lab, sizeof lab, "%s:", r->label);
            if (r->ok) {
                sensors_fmt(r->mc, v, sizeof v);
                printf("%-22s %s%s C", lab, r->mc >= 0 ? "+" : "", v);
                valid++;
            } else printf("%-22s N/A", lab);
            if (r->crit) { sensors_fmt(r->crit, cr, sizeof cr); printf("  (crit = +%s C)", cr); }
            printf("  [%s]\n", r->name);
            shown++;
        }
        if (shown) printf("\n(read %s)\n", strcmp(source, "direct") ? "through sensorsd" : "from the hardware");
    }
    if (!nrows) { fprintf(stderr, "%s: no temperature sensors found%s\n", argv[0], strcmp(source, "direct") ? "" : " (-v says why)"); return 1; }
    return valid ? 0 : 1;
}
