/*
 * qnx-sensors: hardware backends. Every backend only reads temperatures;
 * the only writes are the ones reading needs (Super I/O configuration entry,
 * logical device select and exit; the hardware monitor's index register).
 *
 *   x86_64
 *     mchbar  Intel 4th generation Core (Haswell) host bridge: the package
 *             control unit's temperatures in the MCHBAR window (offset
 *             0x5978 package, 0x597c power plane 0 = cores, 0x5980 power
 *             plane 1 = graphics; degrees C in bits 7:0) and TjMax in
 *             0x599c bits 23:16 (the MSR_TEMPERATURE_TARGET value). QNX
 *             gives user space no way to read MSRs (rdmsr faults), so the
 *             digital thermal sensor MSRs (IA32_THERM_STATUS) are out of
 *             reach; the PCU registers carry the same sensor.
 *     it87    ITE IT86xx/IT87xx Super I/O hardware monitor at port 0x2e
 *             (0x4e when 0x2e has none): temperatures 1-3 (registers
 *             0x29-0x2b, signed degrees C, 0x80 = no sensor); register 0x51
 *             gives each input's type (bits 7:6 the PECI channel + 1, bits
 *             0-2 diode, 3-5 thermistor) as Linux's it87 reads it. A
 *             negative PECI value is relative to TjMax (boards whose
 *             firmware leaves the PECI offset unset): shown as TjMax + value
 *             when TjMax is known (from mchbar), else left out.
 *     nvidia  NVIDIA Pascal GPUs (GP10x): register 0x020460 in BAR0, as
 *             nouveau's gp100 thermal code reads it: bits 16:3 the
 *             temperature in 1/32 degrees C, bit 29 valid. Only while the
 *             GPU answers with its own ID and its memory decoding is on.
 *   aarch64
 *     avs     Raspberry Pi 5 (BCM2712): the AVS monitor's temperature status
 *             (physical 0x10_7d542000 + 0x200; bits 9:0 data, bit 16 or
 *             10 set = valid), milli-degrees = 450000 - 550 * data (the device
 *             tree's thermal coefficients, as Linux's bcm2711_thermal).
 *
 * Copyright 2026 openqnx-oss contributors
 * SPDX-License-Identifier: Apache-2.0
 */
#include <errno.h>
#include <fcntl.h>
#include <semaphore.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <sys/mman.h>
#include <sys/neutrino.h>
#include <sys/utsname.h>
#include "sensors.h"
#if defined(__X86_64__) || defined(__x86_64__)
#include <hw/inout.h>
#include <pci/pci.h>
#define SENS_X86 1
#endif

static int verbose;
static void note(const char *fmt, ...)
{
    if (!verbose) return;
    va_list ap; va_start(ap, fmt);
    fputs("qnx-sensors: ", stderr); vfprintf(stderr, fmt, ap); fputc('\n', stderr);
    va_end(ap);
}

static int skipped(const char *skip, const char *name)
{
    if (!skip) return 0;
    size_t n = strlen(name);
    for (const char *p = skip; *p; ) {
        const char *e = strchr(p, ',');
        size_t l = e ? (size_t)(e - p) : strlen(p);
        if (l == n && !strncmp(p, name, n)) return 1;
        if (!e) break;
        p = e + 1;
    }
    return 0;
}

static struct sensor *add(struct sensor *tab, int *n, int max, const char *name, const char *label,
                          const char *chip, const char *chipdesc, int crit, int (*rd)(struct sensor *, int *), int backend, int arg)
{
    if (*n >= max) return NULL;
    struct sensor *s = &tab[(*n)++];
    memset(s, 0, sizeof *s);
    snprintf(s->name, sizeof s->name, "%s", name);
    snprintf(s->label, sizeof s->label, "%s", label);
    snprintf(s->chip, sizeof s->chip, "%s", chip);
    snprintf(s->chipdesc, sizeof s->chipdesc, "%s", chipdesc);
    s->crit_mc = crit; s->read = rd; s->backend = backend; s->arg = arg;
    return s;
}

/* Index/data register pairs are shared by every process that reads them:
 * one named semaphore serialises qnx-sensors processes (a holder that died
 * only delays the next reader by the timeout). */
#ifdef SENS_X86
static sem_t *hw_lock_sem;
static int hw_lock_held;
static void hw_lock(void)
{
    if (!hw_lock_sem) {
        hw_lock_sem = sem_open("/qnx-sensors-hwm", O_CREAT, 0600, 1);
        if (hw_lock_sem == SEM_FAILED) { hw_lock_sem = NULL; return; }
    }
    struct timespec ts; clock_gettime(CLOCK_REALTIME, &ts); ts.tv_sec += 2;
    int r;
    while ((r = sem_timedwait(hw_lock_sem, &ts)) == -1 && errno == EINTR) { }
    hw_lock_held = r == 0;
}
static void hw_unlock(void)
{
    if (hw_lock_sem && hw_lock_held) { hw_lock_held = 0; sem_post(hw_lock_sem); }
}
#endif

static volatile uint32_t *map_phys(uint64_t pa, size_t len)
{
    void *p = mmap_device_memory(NULL, len, PROT_READ | PROT_NOCACHE, 0, pa);
    return p == MAP_FAILED ? NULL : (volatile uint32_t *)p;
}

void sensors_fmt(int mc, char *buf, int len)
{
    int neg = mc < 0; long v = neg ? -(long)mc : mc;
    v = (v + 5) / 10;                       /* hundredths */
    snprintf(buf, len, "%s%ld.%02ld", neg ? "-" : "", v / 100, v % 100);
}

static int io_level(void)
{
#ifdef SENS_X86
    return ThreadCtl(_NTO_TCTL_IO_LEVEL, (void *)(uintptr_t)(_NTO_IO_LEVEL_1 | _NTO_TCTL_IO_LEVEL_INHERIT));
#else
    return 0;
#endif
}

int sensors_after_fork(void) { return io_level(); }

#ifdef SENS_X86
/* ---------------------------------------------------------------- mchbar */
static volatile uint32_t *mch;      /* MCHBAR + 0x5000, one page */
static int tjmax_c;                 /* 0 = unknown */

/* Haswell host bridges (4th generation Core, Xeon E3 v3): the PCU registers
 * at MCHBAR 0x5978-0x599c are those of the 4th generation datasheet. */
static const uint16_t hsw_host[] = { 0x0c00, 0x0c04, 0x0c08, 0x0a04, 0x0d00, 0x0d04 };

static int mch_read(struct sensor *s, int *mc)
{
    uint32_t v = mch[s->arg / 4] & 0xff;
    if (v == 0 || v > 150) return -1;
    *mc = (int)v * 1000;
    return 0;
}

static void probe_mchbar(struct sensor *tab, int *n, int max)
{
    uint32_t id = 0, lo = 0, hi = 0;
    if (pci_device_cfg_rd32(PCI_BDF(0, 0, 0), 0, &id) != PCI_ERR_OK || (id & 0xffff) != 0x8086) { note("mchbar: no Intel host bridge"); return; }
    int known = 0;
    for (unsigned i = 0; i < sizeof hsw_host / sizeof hsw_host[0]; i++) if ((id >> 16) == hsw_host[i]) known = 1;
    if (!known) { note("mchbar: host bridge 8086:%04x is not a 4th generation Core one", id >> 16); return; }
    pci_device_cfg_rd32(PCI_BDF(0, 0, 0), 0x48, &lo);
    pci_device_cfg_rd32(PCI_BDF(0, 0, 0), 0x4c, &hi);
    uint64_t base = (((uint64_t)hi << 32) | lo) & 0x7fffff8000ULL;
    if (!(lo & 1) || !base) { note("mchbar: MCHBAR not enabled"); return; }
    if (!(mch = map_phys(base + 0x5000, 0x1000))) { note("mchbar: cannot map MCHBAR (%s)", strerror(errno)); return; }
    uint32_t t = (mch[0x99c / 4] >> 16) & 0xff, pkg = mch[0x978 / 4] & 0xff;
    if (pkg == 0 || pkg > 150) { note("mchbar: package temperature %u out of range", pkg); munmap_device_memory((void *)mch, 0x1000); mch = NULL; return; }
    tjmax_c = (t >= 60 && t <= 125) ? (int)t : 0;
    char desc[80];
    snprintf(desc, sizeof desc, "Intel 4th gen Core host bridge 8086:%04x, MCHBAR PCU", id >> 16);
    add(tab, n, max, "cpu-package", "CPU package", "intel-mchbar", desc, tjmax_c * 1000, mch_read, 0, 0x978);
    add(tab, n, max, "cpu-pp0", "CPU cores (PP0)", "intel-mchbar", desc, tjmax_c * 1000, mch_read, 0, 0x97c);
    add(tab, n, max, "cpu-pp1", "CPU graphics (PP1)", "intel-mchbar", desc, tjmax_c * 1000, mch_read, 0, 0x980);
}

/* ------------------------------------------------------------------ it87 */
static int ite_hwm;                 /* HWM base port (index base+5, data base+6) */

static uint8_t sio_rd(int port, uint8_t reg) { out8(port, reg); return in8(port + 1); }

static uint8_t hwm_rd(uint8_t reg)
{
    out8(ite_hwm + 5, reg);
    return in8(ite_hwm + 6);
}

static int it87_read(struct sensor *s, int *mc)
{
    int reg = s->arg & 0xff, peci = s->arg >> 8;
    hw_lock();
    uint8_t v = hwm_rd(reg);
    hw_unlock();
    if (v == 0x80) return -1;
    int c = (int8_t)v;
    if (peci && c < 0) {                /* PECI relative to TjMax */
        if (!tjmax_c) return -1;
        c += tjmax_c;
    }
    if (c <= 0 || c > 125) return -1;
    *mc = c * 1000;
    return 0;
}

static void probe_it87(struct sensor *tab, int *n, int max)
{
    static const int ports[2] = { 0x2e, 0x4e };
    uint16_t chip = 0; int base = 0, act = 0, port = 0;
    hw_lock();
    for (int i = 0; i < 2 && !chip; i++) {
        int p = ports[i];
        /* ITE MB PnP entry key (0x87 0x01 0x55 0x55 at 0x2e, ... 0xaa at 0x4e) */
        out8(p, 0x87); out8(p, 0x01); out8(p, 0x55); out8(p, p == 0x2e ? 0x55 : 0xaa);
        uint16_t id = (uint16_t)(sio_rd(p, 0x20) << 8 | sio_rd(p, 0x21));
        if ((id >> 8) == 0x86 || (id >> 8) == 0x87) {
            out8(p, 0x07); out8(p + 1, 0x04);          /* logical device 4: environment controller */
            act = sio_rd(p, 0x30) & 1;
            base = sio_rd(p, 0x60) << 8 | sio_rd(p, 0x61);
            chip = id; port = p;
        }
        /* exit as Linux's it87 does: configuration control (0x02) bit 1, "wait for key" */
        out8(p, 0x02); out8(p + 1, 0x02);
    }
    if (!chip) { hw_unlock(); note("it87: no ITE Super I/O at 0x2e/0x4e"); return; }
    if (!act || base == 0 || base == 0xffff || (base & 7)) { hw_unlock(); note("it87: IT%04x hardware monitor not active (base %#x)", chip, base); return; }
    ite_hwm = base & ~7;
    uint8_t vendor = hwm_rd(0x58);
    uint8_t t[3], en = hwm_rd(0x51);    /* temperature input types (as Linux's it87) */
    for (int i = 0; i < 3; i++) t[i] = hwm_rd(0x29 + i);
    hw_unlock();
    if (vendor != 0x90) { note("it87: IT%04x at %#x: monitor vendor id %#x, not ITE", chip, base, vendor); return; }
    char cname[24], desc[80];
    snprintf(cname, sizeof cname, "it%04x", chip);
    snprintf(desc, sizeof desc, "ITE IT%04X Super I/O at %#x, monitor at %#x", chip, port, ite_hwm);
    for (int i = 0; i < 3; i++) {
        int c = (int8_t)t[i];
        char name[24], label[40];
        /* register 0x51: bits 7:6 = the PECI channel + 1, bits 0-2 thermal
         * diode, bits 3-5 thermistor (Linux it87 get_temp_type) */
        int peci = (en >> 6) == i + 1, diode = en & (1 << i), therm = en & (1 << (i + 3));
        if (t[i] == 0x80) { note("it87: temp%d: no sensor (0x80)", i + 1); continue; }
        if (peci) {
            if (c < 0 && !tjmax_c) { note("it87: temp%d = %d: PECI relative to TjMax, TjMax unknown", i + 1, c); continue; }
            if ((c < 0 ? c + tjmax_c : c) <= 0 || (c < 0 ? c + tjmax_c : c) > 125) { note("it87: temp%d (PECI) = %d out of range", i + 1, c); continue; }
            snprintf(name, sizeof name, "cpu-peci");
            snprintf(label, sizeof label, "CPU (PECI, temp%d)", i + 1);
            add(tab, n, max, name, label, cname, desc, c < 0 ? tjmax_c * 1000 : 0, it87_read, 1, 1 << 8 | (0x29 + i));
        } else if (!diode && !therm) {
            note("it87: temp%d: input not configured (register 0x51 = %#x)", i + 1, en);
        } else if (c > 0 && c <= 125) {
            snprintf(name, sizeof name, "it87-temp%d", i + 1);
            snprintf(label, sizeof label, "temp%d (%s)", i + 1, diode ? "diode" : "thermistor");
            add(tab, n, max, name, label, cname, desc, 0, it87_read, 1, 0x29 + i);
        } else note("it87: temp%d = %d out of range", i + 1, c);
    }
}

/* ---------------------------------------------------------------- nvidia */
struct gpu { pci_bdf_t bdf; uint64_t bar0; uint32_t boot0; volatile uint32_t *pmc, *therm; };
static struct gpu gpus[4];

static uint64_t gpu_bar0(pci_bdf_t bdf, uint32_t *cmd)
{
    uint32_t c = 0, lo = 0, hi = 0;
    pci_device_cfg_rd32(bdf, 4, &c); pci_device_cfg_rd32(bdf, 0x10, &lo);
    if ((lo & 6) == 4) pci_device_cfg_rd32(bdf, 0x14, &hi);
    *cmd = c;
    return (((uint64_t)hi << 32) | lo) & ~0xfULL;
}

static int gpu_map(struct gpu *g)
{
    if (g->pmc) munmap_device_memory((void *)g->pmc, 0x1000);
    if (g->therm) munmap_device_memory((void *)g->therm, 0x1000);
    g->pmc = g->therm = NULL;
    if (!(g->pmc = map_phys(g->bar0, 0x1000))) return -1;
    if (!(g->therm = map_phys(g->bar0 + 0x20000, 0x1000))) return -1;
    return 0;
}

static int nv_read(struct sensor *s, int *mc)
{
    struct gpu *g = &gpus[s->arg];
    uint32_t cmd;
    uint64_t bar = gpu_bar0(g->bdf, &cmd);
    if (!(cmd & 2) || !bar) return -1;              /* memory decoding off: do not touch */
    if (bar != g->bar0) { g->bar0 = bar; if (gpu_map(g)) return -1; }
    if (!g->pmc || g->pmc[0] != g->boot0) return -1; /* not answering as the same GPU */
    uint32_t t = g->therm[0x460 / 4];
    if (t == 0xffffffffu || !(t & (1u << 29))) return -1;
    *mc = (int)(((t & 0x1fff8) >> 3) * 1000 / 32);
    return 0;
}

static void probe_nvidia(struct sensor *tab, int *n, int max)
{
    int ng = 0;
    for (unsigned idx = 0; ng < 4; idx++) {
        pci_bdf_t bdf = pci_device_find(idx, 0x10de, PCI_DID_ANY, PCI_CCODE_ANY);
        if (bdf == PCI_BDF_NONE) break;
        uint32_t cc = 0, cmd = 0;
        pci_device_cfg_rd32(bdf, 8, &cc);
        if ((cc >> 24) != 0x03) continue;                   /* display controllers only */
        uint64_t bar = gpu_bar0(bdf, &cmd);
        if (!(cmd & 2) || !bar) { note("nvidia: %02x:%02x.%x memory decoding off", PCI_BUS(bdf), PCI_DEV(bdf), PCI_FUNC(bdf)); continue; }
        struct gpu *g = &gpus[ng];
        memset(g, 0, sizeof *g); g->bdf = bdf; g->bar0 = bar;
        if (gpu_map(g)) { note("nvidia: cannot map BAR0 (%s)", strerror(errno)); continue; }
        uint32_t boot0 = g->pmc[0], chip = (boot0 >> 20) & 0x1ff;
        if (boot0 == 0xffffffffu || chip < 0x130 || chip > 0x13f) {
            note("nvidia: %02x:%02x.%x chip %#x (PMC_BOOT_0 %08x) is not a Pascal GPU", PCI_BUS(bdf), PCI_DEV(bdf), PCI_FUNC(bdf), chip, boot0);
            munmap_device_memory((void *)g->pmc, 0x1000); munmap_device_memory((void *)g->therm, 0x1000);
            continue;
        }
        g->boot0 = boot0;
        char name[24], label[40], desc[80];
        snprintf(name, sizeof name, ng ? "gpu%d" : "gpu", ng);
        snprintf(label, sizeof label, "GPU (GP10%X)", chip - 0x130);
        snprintf(desc, sizeof desc, "NVIDIA GP10%X at PCI %02x:%02x.%x, BAR0 0x20460", chip - 0x130, PCI_BUS(bdf), PCI_DEV(bdf), PCI_FUNC(bdf));
        add(tab, n, max, name, label, "nvidia", desc, 0, nv_read, 2, ng);
        ng++;
    }
    if (!ng) note("nvidia: no NVIDIA Pascal GPU with memory decoding on");
}
#endif /* SENS_X86 */

#if defined(__aarch64__)
/* ------------------------------------------------------------------- avs */
#define AVS_PHYS      0x107d542000ULL
#define AVS_TEMP      0x200
static volatile uint32_t *avs;

static int avs_read(struct sensor *s, int *mc)
{
    (void)s;
    uint32_t v = avs[AVS_TEMP / 4];
    if (!(v & 0x10400)) return -1;     /* valid: bit 16 or bit 10, as Linux */
    *mc = 450000 - 550 * (int)(v & 0x3ff);
    return 0;
}

static void probe_avs(struct sensor *tab, int *n, int max)
{
    struct utsname u;
    memset(&u, 0, sizeof u);
    if (uname(&u) || !strstr(u.machine, "RaspberryPi5")) { note("avs: not a Raspberry Pi 5 (%s)", u.machine); return; }
    if (!(avs = map_phys(AVS_PHYS, 0x1000))) { note("avs: cannot map the AVS monitor (%s)", strerror(errno)); return; }
    int mc;
    struct sensor tmp = { 0 };
    if (avs_read(&tmp, &mc)) { note("avs: temperature status %08x not valid", avs[AVS_TEMP / 4]); return; }
    add(tab, n, max, "soc", "SoC (BCM2712)", "bcm2712-avs", "Broadcom BCM2712 AVS monitor", 110000, avs_read, 3, 0);
}
#endif

/* ------------------------------------------------------------- common */
static const char *const backend_names[] = { "mchbar", "it87", "nvidia", "avs" };

const char *sensors_backends(void)
{
#ifdef SENS_X86
    return "mchbar, it87, nvidia";
#elif defined(__aarch64__)
    return "avs";
#else
    return "";
#endif
}

int sensors_probe(struct sensor *tab, int max, const char *skip, int verb)
{
    int n = 0;
    verbose = verb;
    (void)backend_names;
#ifdef SENS_X86
    int io = io_level() != -1;
    if (!io) note("no I/O privilege (%s): it87 needs root", strerror(errno));
    if (!skipped(skip, "mchbar")) probe_mchbar(tab, &n, max);
    if (io && !skipped(skip, "it87")) probe_it87(tab, &n, max);
    if (!skipped(skip, "nvidia")) probe_nvidia(tab, &n, max);
#elif defined(__aarch64__)
    if (!skipped(skip, "avs")) probe_avs(tab, &n, max);
#endif
    return n;
}

int sensors_read(struct sensor *s, int *mc)
{
    return s->read ? s->read(s, mc) : -1;
}
