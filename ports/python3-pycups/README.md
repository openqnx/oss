# python3-pycups 2.0.4

> Python bindings for libcups (import cups)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/96/c4/b077f0422cd031e4f3a47c75ce0bcf77f2f2e5bf3648f6945a4d09fd44a5/pycups-2.0.4.tar.gz |
| SHA-256 | `843e385c1dbf694996ca84ef02a7f30c28376035588f5fbeacd6bae005cf7c8d` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`python3`](../python3/) [`cups`](../cups/) [`libiconv`](../libiconv/) |
| Run-time dependencies | [`cups`](../cups/) [`libiconv`](../libiconv/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_pycups`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-pycups`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-pycups`](https://openqnx.github.io/oss/package/x86_64/python3-pycups.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-pycups.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-pycups` (dependencies come along); one version: `apk add python3-pycups=<version>` | `apk del python3-pycups` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-pycups` (dependencies first) | `oss-get remove python3-pycups` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-pycups && /usr/local/bin/qnx-port-tests/test_python3_pycups    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-pycups qnx-test-python3-pycups
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-pycups.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-pycups.list
rm var/lib/manual/python3-pycups.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-pycups` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild python3 cups libiconv
```

<details><summary>Full build chain (23)</summary>

[`avahi`](../avahi/) [`bzip2`](../bzip2/) [`cups`](../cups/) [`dbus`](../dbus/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`glib`](../glib/) [`gobject-introspection`](../gobject-introspection/) [`libdaemon`](../libdaemon/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`libxcrypt`](../libxcrypt/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/96/c4/b077f0422cd031e4f3a47c75ce0bcf77f2f2e5bf3648f6945a4d09fd44a5/pycups-2.0.4.tar.gz
mkdir -p dist src/python3-pycups
curl -fL -o dist/$(basename $URL) $URL
echo "843e385c1dbf694996ca84ef02a7f30c28376035588f5fbeacd6bae005cf7c8d  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-pycups --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-pycups < ports/python3-pycups/patches/0001-qnx-link-libiconv.patch
```

**[`0001-qnx-link-libiconv.patch`](patches/0001-qnx-link-libiconv.patch)** — Link libiconv on QNX.

> cupsppd.c converts PPD strings with iconv(). This workspace's <iconv.h> is
> GNU libiconv's, a library of its own (iconv_open is libiconv_open in
> libiconv.so), as on FreeBSD and macOS where setup.py already adds it.
> Without it the module has no NEEDED libiconv and "import cups" fails with
> an unresolved libiconv_open. The target is taken from sysconfig as well:
> sys.platform is the build machine's when cross compiling.

Touches: `setup.py` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-pycups; B=build/$QNX_ARCH/python3-pycups; mkdir -p $B
```

```bash
do_configure() { qnx_py_venv "setuptools>=77"; }
```

```bash
do_build() {
  rm -rf "$S/build"   # setuptools' build tree is in the source: no stale objects
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV -I$STAGE$PREFIX/include" \
  LDFLAGS="-L$STAGE$PREFIX/lib" qnx_py_wheel
}
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- pycups: Python bindings for libcups ("import cups") -- cups.Connection (printers, classes, jobs, printing files, queue administration, server settings, PPD access), cups.PPD, cups.IPPRequest and the CUPS constants. What system-config-printer and other Python printing tools are written on. A setuptools C extension, cross compiled against the ported CUPS (scripts/lib/pywheel.sh).
- libiconv: PPD strings are converted with iconv() (patches/0001).
- setup.py imports distutils, which Python 3.12 dropped: setuptools carries it.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-pycups`.

### 5. What it installs

6 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-pycups` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-pycups
ls dists/8.0/*/ | grep '^python3-pycups-'
```

This writes `python3-pycups-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-pycups
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-pycups-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-pycups-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_pycups`](../../tests/src/) links python3-pycups the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-pycups`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-pycups
/usr/local/bin/qnx-port-tests/test_python3_pycups
```

```
== python3-pycups ==
  ok   ...
PASS python3-pycups
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_pycups` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_pycups`](../../tests/src/) -- a program linked against python3-pycups the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - private cupsd running
   - cups.require('2.0.4')
   - cups.require('99.0') raises RuntimeError
   - IPP printer and job state constants
   - IPP_NOT_FOUND and CUPS_PRINTER_LOCAL constants
   - setServer/setPort/setUser read back
   - setEncryption/getEncryption
   - cups.Connection() to 127.0.0.1:…
   - getPrinters() is empty on a new server
   - addPrinter, enablePrinter, acceptJobs
   - getPrinters(): device-uri
   - getPrinters(): printer-info and printer-location
   - getPrinters(): printer-state idle
   - getPrinterAttributes(): name, accepting jobs
   - getPrinterAttributes(): printer-uri-supported (…)
   - getDests() lists the queue
   - setDefault/getDefault
   - printFiles() returns a job id (…)
   - the job is listed by getJobs(which_jobs='completed')
   - the output file is both documents byte for byte (… bytes)
   - pycups-job
   - a held job is listed as not completed, state held
   - cancelJob() removes it
   - disablePrinter(): stopped, with the reason
   - rejectJobs(): not accepting
   - ... and 7 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pycups 2.0.4-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-pycups-2.0.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pycups 2.0.4-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/python3-pycups-2.0.4-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pycups 2.0.4-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-pycups-2.0.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pycups 2.0.4-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/python3-pycups-2.0.4-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.0.4**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-pycups=<version>`), sources in `ported/python3-pycups/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-pycups`; port one with `scripts/port-update python3-pycups`.

<details><summary>recipe.sh</summary>

```bash
# pycups: Python bindings for libcups ("import cups") -- cups.Connection
# (printers, classes, jobs, printing files, queue administration, server
# settings, PPD access), cups.PPD, cups.IPPRequest and the CUPS constants.
# What system-config-printer and other Python printing tools are written on.
# A setuptools C extension, cross compiled against the ported CUPS
# (scripts/lib/pywheel.sh).
VERSION=2.0.4
TARBALL=https://files.pythonhosted.org/packages/96/c4/b077f0422cd031e4f3a47c75ce0bcf77f2f2e5bf3648f6945a4d09fd44a5/pycups-2.0.4.tar.gz
SHA256=843e385c1dbf694996ca84ef02a7f30c28376035588f5fbeacd6bae005cf7c8d
# libiconv: PPD strings are converted with iconv() (patches/0001).
DEPS="python3 cups libiconv"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# setup.py imports distutils, which Python 3.12 dropped: setuptools carries it.
do_configure() { qnx_py_venv "setuptools>=77"; }
do_build() {
  rm -rf "$S/build"   # setuptools' build tree is in the source: no stale objects
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV -I$STAGE$PREFIX/include" \
  LDFLAGS="-L$STAGE$PREFIX/lib" qnx_py_wheel
}
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
