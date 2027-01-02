# sox 14.9.0.2

> sox: command line sound converter, player, recorder and effects (SoX_ng)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://codeberg.org/sox_ng/sox_ng/releases/download/sox_ng-14.9.0.2/sox_ng-14.9.0.2.tar.gz |
| SHA-256 | `f78eba14ef4efb2f10cdf9bfff3ea6bc192f34879881a4baa5158dc89d0a8d58` |
| Build system | GNU Autotools |
| QNX patches | 2 |
| Build dependencies | [`lame`](../lame/) [`gsm`](../gsm/) [`flac`](../flac/) [`libogg`](../libogg/) [`libvorbis`](../libvorbis/) [`opus`](../opus/) [`opusfile`](../opusfile/) [`libsndfile`](../libsndfile/) [`wavpack`](../wavpack/) [`libpng`](../libpng/) [`zlib`](../zlib/) [`file`](../file/) [`fftw`](../fftw/) [`speexdsp`](../speexdsp/) |
| Run-time dependencies | [`fftw`](../fftw/) [`file`](../file/) [`flac`](../flac/) [`gsm`](../gsm/) [`lame`](../lame/) [`libogg`](../libogg/) [`libpng`](../libpng/) [`libsndfile`](../libsndfile/) [`libvorbis`](../libvorbis/) [`opus`](../opus/) [`opusfile`](../opusfile/) [`speexdsp`](../speexdsp/) [`wavpack`](../wavpack/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_sox`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `sox` (programs, shared libraries, run-time data) and `sox-dev` (headers, pkg-config/CMake files, static libraries; needs `sox`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`sox`](https://openqnx.github.io/oss/package/x86_64/sox.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sox.html)) · [`sox-dev`](https://openqnx.github.io/oss/package/x86_64/sox-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sox-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add sox` (dependencies come along); one version: `apk add sox=<version>` | `apk del sox` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install sox` (dependencies first) | `oss-get remove sox` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`sox-dev` the same way, by its own name (`apk add sox-dev`, `oss-get install sox-dev`, by hand with its own file and list `sox-dev.list`); remove it before `sox`, which it needs.

```sh
# on the QNX target, as root
apk add sox sox-dev
apk add qnx-test-sox && /usr/local/bin/qnx-port-tests/test_sox    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del sox sox-dev qnx-test-sox
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/sox.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/sox.list
rm var/lib/manual/sox.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild sox` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (23 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild lame gsm flac libogg libvorbis opus opusfile libsndfile wavpack libpng zlib file fftw speexdsp
```

<details><summary>Full build chain (23)</summary>

[`bzip2`](../bzip2/) [`fftw`](../fftw/) [`file`](../file/) [`flac`](../flac/) [`gettext`](../gettext/) [`gsm`](../gsm/) [`lame`](../lame/) [`libiconv`](../libiconv/) [`libogg`](../libogg/) [`libpng`](../libpng/) [`libsndfile`](../libsndfile/) [`libunistring`](../libunistring/) [`libvorbis`](../libvorbis/) [`mpg123`](../mpg123/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`opus`](../opus/) [`opusfile`](../opusfile/) [`speexdsp`](../speexdsp/) [`wavpack`](../wavpack/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://codeberg.org/sox_ng/sox_ng/releases/download/sox_ng-14.9.0.2/sox_ng-14.9.0.2.tar.gz
mkdir -p dist src/sox
curl -fL -o dist/$(basename $URL) $URL
echo "f78eba14ef4efb2f10cdf9bfff3ea6bc192f34879881a4baa5158dc89d0a8d58  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/sox --strip-components=1
```

### 3. Apply the QNX patches

2 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/sox < ports/sox/patches/0001-alsa-format-typedef.patch
patch -p1 -d src/sox < ports/sox/patches/0002-read-mp3-with-lame.patch
```

**[`0001-alsa-format-typedef.patch`](patches/0001-alsa-format-typedef.patch)** — ALSA: name the sample format type by its typedef

> This is a change for QNX. The ALSA driver declared the type of a sample
> format as "enum _snd_pcm_format", a tag that belongs to alsa-lib's own
> headers. Not every release of QNX's ALSA library has it; the public name,
> snd_pcm_format_t, is always there.

Touches: `src/alsa.c` · Upstream status: Pending

**[`0002-read-mp3-with-lame.patch`](patches/0002-read-mp3-with-lame.patch)** — Read MP3 files with the decoder of LAME.

> Without libmad SoX reads MP3 through libsndfile whenever that is there.
> libsndfile is built without MPEG support here, so every MP3 file was refused
> ("File contains data in an unimplemented format"). Prefer the decoder of LAME,
> which SoX has as well; it cannot seek, SoX then reads up to the position.

Touches: `src/mp3.c` · Upstream status: not submitted (depends on how libsndfile is built)

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/sox; B=build/$QNX_ARCH/sox; mkdir -p $B
```

```bash
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  install -Dm644 "$S/COPYING" "$STAGE$PREFIX/share/licenses/sox/COPYING"
  install -Dm644 "$S/libebur128/COPYING" "$STAGE$PREFIX/share/licenses/sox/COPYING.libebur128"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- sox: converts, plays, records and processes sound files on the command line ("sox in.wav -r 16000 out.flac", "soxi file", "play", "rec"), and libsox. The source is SoX_ng. The original SoX (sox.sourceforge.net) made its last release, 14.4.2, in 2015; distributions carry their own sets of security patches for it. SoX_ng is the fork that collects those fixes, is maintained and makes regular releases. --enable-replace installs the original names (sox, soxi, play, rec, sox.h) as links next to its own (sox_ng ...).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH sox`.

### 5. What it installs

36 files under `/usr/local`: 4 shared-library entries, 8 programs, 2 headers.

```
/usr/local/lib/libsox.so
/usr/local/lib/libsox_ng.so
/usr/local/lib/libsox_ng.so.5
/usr/local/lib/libsox_ng.so.5.0.0
/usr/local/bin/play
/usr/local/bin/play_ng
/usr/local/bin/rec
/usr/local/bin/rec_ng
/usr/local/bin/sox
/usr/local/bin/sox_ng
/usr/local/bin/soxi
/usr/local/bin/soxi_ng
```

The complete list is `stage/<arch>/.manifest/sox` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa sox
ls dists/8.0/*/ | grep '^sox-'
```

This writes `sox-<ver>-r0.tar.gz` (run time) and `sox-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add sox
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/sox-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/sox-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_sox`](../../tests/src/) links sox the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-sox`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-sox
/usr/local/bin/qnx-port-tests/test_sox
```

```
== sox ==
  ok   ...
PASS sox
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_sox` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_sox`](../../tests/src/) -- a program linked against sox the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version: …
   - 1 s, 8000 Hz, 16 bit: 16044 bytes
   - soxi: rate 8000, 8000 samples, 1 channel
   - stat: rough frequency … Hz (440)
   - …: same samples back
   - …: written and read, … Hz
   - resampled to 16000 Hz: 16000 samples
   - trim 0.25 s: 2000 samples
   - -M: two channels
   - play and rec are there

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sox 14.9.0.2-r0 | ❌ FAIL | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/sox-14.9.0.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sox 14.9.0.2-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/sox-14.9.0.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sox 14.9.0.2-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/sox-14.9.0.2-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sox 14.9.0.2-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/sox-14.9.0.2-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sox 14.9.0.2-r0 | ❌ FAIL | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/sox-14.9.0.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sox 14.9.0.2-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/sox-14.9.0.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sox 14.9.0.2-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/sox-14.9.0.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sox 14.9.0.2-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/sox-14.9.0.2-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **14.9.0.2**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add sox=<version>`), sources in `ported/sox/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates sox`; port one with `scripts/port-update sox`.

<details><summary>recipe.sh</summary>

```bash
# sox: converts, plays, records and processes sound files on the command line
# ("sox in.wav -r 16000 out.flac", "soxi file", "play", "rec"), and libsox.
#
# The source is SoX_ng. The original SoX (sox.sourceforge.net) made its last
# release, 14.4.2, in 2015; distributions carry their own sets of security
# patches for it. SoX_ng is the fork that collects those fixes, is maintained
# and makes regular releases. --enable-replace installs the original names
# (sox, soxi, play, rec, sox.h) as links next to its own (sox_ng ...).
VERSION=14.9.0.2
TARBALL=https://codeberg.org/sox_ng/sox_ng/releases/download/sox_ng-14.9.0.2/sox_ng-14.9.0.2.tar.gz
SHA256=f78eba14ef4efb2f10cdf9bfff3ea6bc192f34879881a4baa5158dc89d0a8d58
DEPS="lame gsm flac libogg libvorbis opus opusfile libsndfile wavpack libpng zlib file fftw speexdsp"
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --enable-replace --disable-static
  # Every format is part of the library: nothing to load at run time.
  --without-libltdl --without-ladspa
  # No compiler support for OpenMP in the QNX toolchain.
  --disable-openmp
  # MP3 is read with LAME's decoder; there are no ports of these.
  --without-mad --without-id3tag --without-twolame
  # Sound goes through the ALSA library of the QNX SDP.
  --with-alsa=yes --with-ao=no --with-pulseaudio=no --with-sndio=no
  --with-oss=no --with-sunaudio=no )
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  install -Dm644 "$S/COPYING" "$STAGE$PREFIX/share/licenses/sox/COPYING"
  install -Dm644 "$S/libebur128/COPYING" "$STAGE$PREFIX/share/licenses/sox/COPYING.libebur128"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
