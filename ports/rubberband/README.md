# rubberband 4.0.0

> Rubber Band: audio time-stretching and pitch-shifting library and command-line tool

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/breakfastquay/rubberband.git (tag `v4.0.0`) |
| Build system | Meson |
| QNX patches | 1 |
| Build dependencies | [`fftw`](../fftw/) [`libsamplerate`](../libsamplerate/) [`libsndfile`](../libsndfile/) |
| Run-time dependencies | [`fftw`](../fftw/) [`libsamplerate`](../libsamplerate/) [`libsndfile`](../libsndfile/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_rubberband`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `rubberband` (programs, shared libraries, run-time data) and `rubberband-dev` (headers, pkg-config/CMake files, static libraries; needs `rubberband`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`rubberband`](https://openqnx.github.io/oss/package/x86_64/rubberband.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/rubberband.html)) · [`rubberband-dev`](https://openqnx.github.io/oss/package/x86_64/rubberband-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/rubberband-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add rubberband` (dependencies come along); one version: `apk add rubberband=<version>` | `apk del rubberband` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install rubberband` (dependencies first) | `oss-get remove rubberband` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`rubberband-dev` the same way, by its own name (`apk add rubberband-dev`, `oss-get install rubberband-dev`, by hand with its own file and list `rubberband-dev.list`); remove it before `rubberband`, which it needs.

```sh
# on the QNX target, as root
apk add rubberband rubberband-dev
apk add qnx-test-rubberband && /usr/local/bin/qnx-port-tests/test_rubberband    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del rubberband rubberband-dev qnx-test-rubberband
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/rubberband.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/rubberband.list
rm var/lib/manual/rubberband.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild rubberband` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (7 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild fftw libsamplerate libsndfile
```

<details><summary>Full build chain (7)</summary>

[`fftw`](../fftw/) [`flac`](../flac/) [`libogg`](../libogg/) [`libsamplerate`](../libsamplerate/) [`libsndfile`](../libsndfile/) [`libvorbis`](../libvorbis/) [`opus`](../opus/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v4.0.0 --recurse-submodules --shallow-submodules \
    https://github.com/breakfastquay/rubberband.git src/rubberband
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/rubberband < ports/rubberband/patches/0001-qnx-processor-count.patch
```

**[`0001-qnx-processor-count.patch`](patches/0001-qnx-processor-count.patch)** — Count the processors with sysconf() on QNX.

> system_is_multiprocessor() counts "processor" lines of /proc/cpuinfo on
> every system that is not Windows, macOS or Solaris. QNX has no
> /proc/cpuinfo, so the function always answered "one processor" and the
> stretcher never used its per-channel worker threads. On QNX the number of
> online processors comes from sysconf(_SC_NPROCESSORS_ONLN).

Touches: `src/common/sysutils.cpp` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/rubberband src/rubberband \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dfft=fftw \
      -Dresampler=libsamplerate \
      -Dcmdline=enabled \
      -Djni=disabled \
      -Dladspa=disabled \
      -Dlv2=disabled \
      -Dvamp=disabled \
      -Dtests=disabled
ninja -C build/$QNX_ARCH/rubberband
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/rubberband install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Rubber Band: changes the tempo and the pitch of audio independently of each other (time-stretching and pitch-shifting) -- librubberband (C++ and C API) and the rubberband command-line tool. mpv's "rubberband" audio filter keeps the pitch when the playback speed changes.
- fftw: the FFT; libsamplerate: the resampler of the pitch shifter; libsndfile: reads and writes the audio files of the command-line tool.
- - fft=fftw, resampler=libsamplerate: the ported libraries rather than the built-in implementations (upstream: the built-in FFT is the slowest choice; these two are what distributions build with). - cmdline=enabled: the rubberband and rubberband-r3 programs. - no plugins (LADSPA, LV2 and Vamp hosts are not ported), no Java bindings, no unit tests (they need Boost.Test and are not installed).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH rubberband`.

### 5. What it installs

10 files under `/usr/local`: 3 shared-library entries, 2 programs, 3 headers.

```
/usr/local/lib/librubberband.so
/usr/local/lib/librubberband.so.3
/usr/local/lib/librubberband.so.3.0.0
/usr/local/bin/rubberband
/usr/local/bin/rubberband-r3
```

The complete list is `stage/<arch>/.manifest/rubberband` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa rubberband
ls dists/8.0/*/ | grep '^rubberband-'
```

This writes `rubberband-<ver>-r0.tar.gz` (run time) and `rubberband-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add rubberband
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/rubberband-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/rubberband-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_rubberband`](../../tests/src/) links rubberband the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-rubberband`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-rubberband
/usr/local/bin/qnx-port-tests/test_rubberband
```

```
== rubberband ==
  ok   ...
PASS rubberband
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_rubberband` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_rubberband`](../../tests/src/) -- a program linked against rubberband the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - header version 4.0.0
   - set_time_ratio(2.0) is read back
   - real-time stretcher created
   - real time: ratio and pitch changed between blocks
   - temporary directory
   - input WAV written (44100 frames)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rubberband 4.0.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/rubberband-4.0.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rubberband 4.0.0-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/rubberband-4.0.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rubberband 4.0.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/rubberband-4.0.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | rubberband 4.0.0-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/rubberband-4.0.0-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.0.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add rubberband=<version>`), sources in `ported/rubberband/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates rubberband`; port one with `scripts/port-update rubberband`.

<details><summary>recipe.sh</summary>

```bash
# Rubber Band: changes the tempo and the pitch of audio independently of
# each other (time-stretching and pitch-shifting) -- librubberband (C++ and
# C API) and the rubberband command-line tool. mpv's "rubberband" audio
# filter keeps the pitch when the playback speed changes.
VERSION=4.0.0; GIT=https://github.com/breakfastquay/rubberband.git; REF=v4.0.0
# fftw: the FFT; libsamplerate: the resampler of the pitch shifter;
# libsndfile: reads and writes the audio files of the command-line tool.
DEPS="fftw libsamplerate libsndfile"
BUILDSYS=meson
# - fft=fftw, resampler=libsamplerate: the ported libraries rather than the
#   built-in implementations (upstream: the built-in FFT is the slowest
#   choice; these two are what distributions build with).
# - cmdline=enabled: the rubberband and rubberband-r3 programs.
# - no plugins (LADSPA, LV2 and Vamp hosts are not ported), no Java
#   bindings, no unit tests (they need Boost.Test and are not installed).
MESON_ARGS_EXTRA=( -Dfft=fftw -Dresampler=libsamplerate -Dcmdline=enabled
                   -Djni=disabled -Dladspa=disabled -Dlv2=disabled -Dvamp=disabled -Dtests=disabled )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
