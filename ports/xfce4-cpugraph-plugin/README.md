# xfce4-cpugraph-plugin 1.3.1

> Xfce panel plugin: CPU load graph and per-processor bars

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://archive.xfce.org/src/panel-plugins/xfce4-cpugraph-plugin/1.3/xfce4-cpugraph-plugin-1.3.1.tar.xz |
| SHA-256 | `d5f466b4e6aa61fdfc4d6edaf535cc5c7e02ff6df69119266f2c7bf606ddd614` |
| Build system | Meson |
| QNX patches | 2 |
| Build dependencies | [`glib`](../glib/) [`gtk3`](../gtk3/) [`libxfce4util`](../libxfce4util/) [`libxfce4ui`](../libxfce4ui/) [`xfconf`](../xfconf/) [`xfce4-panel`](../xfce4-panel/) |
| Run-time dependencies | [`cairo`](../cairo/) [`gettext`](../gettext/) [`glib`](../glib/) [`gtk3`](../gtk3/) [`libxfce4ui`](../libxfce4ui/) [`libxfce4util`](../libxfce4util/) [`xfce4-panel`](../xfce4-panel/) [`xfconf`](../xfconf/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_xfce4_cpugraph_panel`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `xfce4-cpugraph-plugin`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`xfce4-cpugraph-plugin`](https://openqnx.github.io/oss/package/x86_64/xfce4-cpugraph-plugin.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/xfce4-cpugraph-plugin.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add xfce4-cpugraph-plugin` (dependencies come along); one version: `apk add xfce4-cpugraph-plugin=<version>` | `apk del xfce4-cpugraph-plugin` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install xfce4-cpugraph-plugin` (dependencies first) | `oss-get remove xfce4-cpugraph-plugin` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-xfce4-cpugraph-panel && /usr/local/bin/qnx-port-tests/test_xfce4_cpugraph_panel    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del xfce4-cpugraph-plugin qnx-test-xfce4-cpugraph-panel
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/xfce4-cpugraph-plugin.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/xfce4-cpugraph-plugin.list
rm var/lib/manual/xfce4-cpugraph-plugin.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild xfce4-cpugraph-plugin` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (66 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild glib gtk3 libxfce4util libxfce4ui xfconf xfce4-panel
```

<details><summary>Full build chain (66)</summary>

[`at-spi2-core`](../at-spi2-core/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`cairo`](../cairo/) [`dbus`](../dbus/) [`exo`](../exo/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`garcon`](../garcon/) [`gdbm`](../gdbm/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`graphite2`](../graphite2/) [`gtk-layer-shell`](../gtk-layer-shell/) [`gtk3`](../gtk3/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`libepoxy`](../libepoxy/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libunistring`](../libunistring/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxcomposite`](../libxcomposite/) [`libxcursor`](../libxcursor/) [`libxdamage`](../libxdamage/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxfce4ui`](../libxfce4ui/) [`libxfce4util`](../libxfce4util/) [`libxfce4windowing`](../libxfce4windowing/) [`libxfixes`](../libxfixes/) [`libxft`](../libxft/) [`libxi`](../libxi/) [`libxinerama`](../libxinerama/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`libxrandr`](../libxrandr/) [`libxrender`](../libxrender/) [`libxtst`](../libxtst/) [`lzo`](../lzo/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`xcb-proto`](../xcb-proto/) [`xfce4-panel`](../xfce4-panel/) [`xfconf`](../xfconf/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://archive.xfce.org/src/panel-plugins/xfce4-cpugraph-plugin/1.3/xfce4-cpugraph-plugin-1.3.1.tar.xz
mkdir -p dist src/xfce4-cpugraph-plugin
curl -fL -o dist/$(basename $URL) $URL
echo "d5f466b4e6aa61fdfc4d6edaf535cc5c7e02ff6df69119266f2c7bf606ddd614  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/xfce4-cpugraph-plugin --strip-components=1
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/xfce4-cpugraph-plugin < ports/xfce4-cpugraph-plugin/patches/0001-qnx-cpu-load-backend.patch
patch -p1 -d src/xfce4-cpugraph-plugin < ports/xfce4-cpugraph-plugin/patches/0002-constexpr-abs-for-libcxx.patch
```

**[`0001-qnx-cpu-load-backend.patch`](patches/0001-qnx-cpu-load-backend.patch)** — os: a CPU load backend for QNX

> The plugin reads the processors' time counters from /proc/stat (Linux),
> sysctl (the BSDs, macOS) or kstat (Solaris) and stops the build with
> "Your OS is not supported" anywhere else. QNX has none of these. Each
> processor has an idle thread in the kernel process (pid 1, thread ids
> 1..num_cpu); the CPU time that thread has consumed is the processor's idle
> time and is readable, without access to /proc, through the thread's
> CPU-time clock (ClockId(1, cpu + 1), ClockTime). The load of a processor
> over an interval is then 1 - (idle time used / time elapsed on the monotonic
> clock). The number of processors comes from the system page. Only the
> overall load per processor is filled in: QNX keeps no user/system/nice/iowait
> split per processor (the "Detailed" colour mode is offered on Linux only), and there is no
> topology (SMT) information, as on the BSDs.

Touches: `panel-plugin/os.cc` · Upstream status: QNX-specific

**[`0002-constexpr-abs-for-libcxx.patch`](patches/0002-constexpr-abs-for-libcxx.patch)** — fuzzy-cmp: no std::abs in a constexpr function

> fuzzy_cmp() is constexpr and calls std::abs, which the C++ standard makes
> constexpr only from C++23. GCC's libstdc++ declares it constexpr earlier as an
> extension, so this builds on Linux; QNX's C++ library (libc++) follows the
> standard and the C++17 build stops with "call to non-'constexpr' function
> 'double abs(double)'". A small constexpr absolute value in the header does the
> same for both types.

Touches: `xfce4cpp/fuzzy-cmp.hh` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/xfce4-cpugraph-plugin src/xfce4-cpugraph-plugin \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both
ninja -C build/$QNX_ARCH/xfce4-cpugraph-plugin
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/xfce4-cpugraph-plugin install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- xfce4-cpugraph-plugin: a graph of the CPU load in the Xfce panel -- one history graph (normal, LED, no-history or grid mode) and optional bars per processor, colours and update interval configurable, a command on click. QNX backend (patches/0001): panel-plugin/os.cc reads the processors' time counters from /proc/stat (Linux), sysctl (BSD, macOS) or kstat (Solaris) and stops with '#error "Your OS is not supported."' anywhere else. On QNX each processor's idle time is the CPU time of its idle thread in the kernel process (pid 1, thread ids 1..num_cpu, priority 0), read through the thread's CPU-time clock (ClockId(1, cpu + 1), ClockTime) -- no /proc access needed, so it works for a non-root session too -- against the monotonic clock; the processor count is from the system page. One load figure per processor (QNX keeps no user/system/iowait split, so "Detailed" colouring has nothing to show). patches/0002: a constexpr std::abs that libc++ in C++17 does not have.
- Release tarball, as for every Xfce package here: it carries the generated sources a git checkout makes with xfce4-dev-tools.
- The panel loads the plugin; its settings are in xfconf (channel xfce4-panel).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH xfce4-cpugraph-plugin`.

### 5. What it installs

65 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/xfce4-cpugraph-plugin` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa xfce4-cpugraph-plugin
ls dists/8.0/*/ | grep '^xfce4-cpugraph-plugin-'
```

This writes `xfce4-cpugraph-plugin-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add xfce4-cpugraph-plugin
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/xfce4-cpugraph-plugin-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/xfce4-cpugraph-plugin-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_xfce4_cpugraph_panel`](../../tests/src/) links xfce4-cpugraph-plugin the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-xfce4-cpugraph-panel`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-xfce4-cpugraph-panel
/usr/local/bin/qnx-port-tests/test_xfce4_cpugraph_panel
```

```
== xfce4-cpugraph-plugin ==
  ok   ...
PASS xfce4-cpugraph-plugin
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_xfce4_cpugraph_panel` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_xfce4_cpugraph_panel`](../../tests/src/) -- a program linked against xfce4-cpugraph-plugin the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - libcpugraph.so and cpugraph.desktop installed
   - cpugraph.desktop names the module
   - libcpugraph.so loads (ldd)
   - one idle thread per processor in process 1 (ids 1..…, priority 0)
   - labwc up (headless)
   - private D-Bus session bus
   - panel configuration written to xfconf
   - xfce4-panel with the plugin running after 6 s
   - the plugin set up its processors (no \
   - xfce4-panel --quit
   - the plugin saved its settings to xfconf (it was loaded and running)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-cpugraph-plugin 1.3.0-r0 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/xfce4-cpugraph-plugin-1.3.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-cpugraph-plugin 1.3.0-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/xfce4-cpugraph-plugin-1.3.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-cpugraph-plugin 1.3.1-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/xfce4-cpugraph-plugin-1.3.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-cpugraph-plugin 1.3.1-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/xfce4-cpugraph-plugin-1.3.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-cpugraph-plugin 1.3.0-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/x86_64/xfce4-cpugraph-plugin-1.3.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-cpugraph-plugin 1.3.0-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/xfce4-cpugraph-plugin-1.3.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-cpugraph-plugin 1.3.1-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/xfce4-cpugraph-plugin-1.3.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | xfce4-cpugraph-plugin 1.3.1-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/xfce4-cpugraph-plugin-1.3.1-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.3.1**. Kept from earlier: `1.3.0` ([recipe and patches](versions/1.3.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add xfce4-cpugraph-plugin=<version>`), sources in `ported/xfce4-cpugraph-plugin/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates xfce4-cpugraph-plugin`; port one with `scripts/port-update xfce4-cpugraph-plugin`.

<details><summary>recipe.sh</summary>

```bash
# xfce4-cpugraph-plugin: a graph of the CPU load in the Xfce panel -- one
# history graph (normal, LED, no-history or grid mode) and optional bars per
# processor, colours and update interval configurable, a command on click.
#
# QNX backend (patches/0001): panel-plugin/os.cc reads the processors' time
# counters from /proc/stat (Linux), sysctl (BSD, macOS) or kstat (Solaris)
# and stops with '#error "Your OS is not supported."' anywhere else. On QNX
# each processor's idle time is the CPU time of its idle thread in the kernel
# process (pid 1, thread ids 1..num_cpu, priority 0), read through the
# thread's CPU-time clock (ClockId(1, cpu + 1), ClockTime) -- no /proc access
# needed, so it works for a non-root session too -- against the monotonic
# clock; the processor count is from the system page. One load figure per
# processor (QNX keeps no user/system/iowait split, so "Detailed" colouring
# has nothing to show). patches/0002: a constexpr std::abs that libc++ in
# C++17 does not have.
VERSION=1.3.1
# Release tarball, as for every Xfce package here: it carries the generated
# sources a git checkout makes with xfce4-dev-tools.
TARBALL=https://archive.xfce.org/src/panel-plugins/xfce4-cpugraph-plugin/1.3/xfce4-cpugraph-plugin-1.3.1.tar.xz
SHA256=d5f466b4e6aa61fdfc4d6edaf535cc5c7e02ff6df69119266f2c7bf606ddd614
DEPS="glib gtk3 libxfce4util libxfce4ui xfconf xfce4-panel"
# The panel loads the plugin; its settings are in xfconf (channel xfce4-panel).
RUNTIME_DEPS="xfce4-panel xfconf"
BUILDSYS=meson
# No options (C++17; the plugin has no X11-only part).
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
