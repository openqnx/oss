# s-tui 1.5.1

> Processor load and temperature graphs in the terminal, with a stress test

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/f7/01/11b3b1d0db21cec68c1a68179e75b89588f98313d5b05291652b75a6ea00/s_tui-1.5.1.tar.gz |
| SHA-256 | `656819e1c9d6be08a697f926c43915d0da3407ba11fb83b0d85bbb2d01eaf93f` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`python3`](../python3/) [`psutil`](../psutil/) [`python3-urwid`](../python3-urwid/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_s_tui`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `s-tui`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`s-tui`](https://openqnx.github.io/oss/package/x86_64/s-tui.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/s-tui.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add s-tui` (dependencies come along); one version: `apk add s-tui=<version>` | `apk del s-tui` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install s-tui` (dependencies first) | `oss-get remove s-tui` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-s-tui && /usr/local/bin/qnx-port-tests/test_s_tui    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del s-tui qnx-test-s-tui
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/s-tui.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/s-tui.list
rm var/lib/manual/s-tui.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild s-tui` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (18 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 psutil python3-urwid
```

<details><summary>Full build chain (18)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`psutil`](../psutil/) [`python3`](../python3/) [`python3-urwid`](../python3-urwid/) [`python3-wcwidth`](../python3-wcwidth/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/f7/01/11b3b1d0db21cec68c1a68179e75b89588f98313d5b05291652b75a6ea00/s_tui-1.5.1.tar.gz
mkdir -p dist src/s-tui
curl -fL -o dist/$(basename $URL) $URL
echo "656819e1c9d6be08a697f926c43915d0da3407ba11fb83b0d85bbb2d01eaf93f  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/s-tui --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/s-tui < ports/s-tui/patches/0001-qnx-no-frequency-graph.patch
```

**[`0001-qnx-no-frequency-graph.patch`](patches/0001-qnx-no-frequency-graph.patch)** — QNX: do not present the nominal frequency as a measurement

> psutil's cpu_freq() has the speed that the system found at boot; it does not
> change when the processor slows down or throttles. A monitor that draws it as
> the current frequency is wrong just when it matters, so the frequency graph
> is left out on QNX. Utilisation and temperature (service sensorsd of the port
> qnx-sensors) are measured.

Touches: `s_tui/sources/freq_source.py` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/s-tui; B=build/$QNX_ARCH/s-tui; mkdir -p $B
```

```bash
do_build() { qnx_py_wheel_pure; }
```

```bash
do_install() { qnx_py_install && qnx_py_scripts "$B"/wheel/*.whl; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- s-tui: processor load and temperature as moving graphs in the terminal, with a built-in stress test to watch how the machine behaves under load (it also drives stress-ng when that is installed). "s-tui -t" and "-j" print the values once. Temperatures come from the service sensorsd (port qnx-sensors).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH s-tui`.

### 5. What it installs

36 files under `/usr/local`, 1 programs.

```
/usr/local/bin/s-tui
```

The complete list is `stage/<arch>/.manifest/s-tui` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa s-tui
ls dists/8.0/*/ | grep '^s-tui-'
```

This writes `s-tui-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add s-tui
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/s-tui-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/s-tui-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_s_tui`](../../tests/src/) links s-tui the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-s-tui`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-s-tui
/usr/local/bin/qnx-port-tests/test_s_tui
```

```
== s-tui ==
  ok   ...
PASS s-tui
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_s_tui` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_s_tui`](../../tests/src/) -- a program linked against s-tui the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - -j: load of … processors
   - -j: temperatures …
   - -t: one line of text
   - screen: controls and the load graph
   - q ends it
   - ) and
   - the stress test loads all processors

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | s-tui 1.5.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/s-tui-1.5.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | s-tui 1.5.1-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/s-tui-1.5.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | s-tui 1.5.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/s-tui-1.5.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | s-tui 1.5.1-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/s-tui-1.5.1-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.5.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add s-tui=<version>`), sources in `ported/s-tui/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates s-tui`; port one with `scripts/port-update s-tui`.

<details><summary>recipe.sh</summary>

```bash
# s-tui: processor load and temperature as moving graphs in the terminal,
# with a built-in stress test to watch how the machine behaves under load
# (it also drives stress-ng when that is installed). "s-tui -t" and "-j"
# print the values once. Temperatures come from the service sensorsd (port
# qnx-sensors).
VERSION=1.5.1
TARBALL=https://files.pythonhosted.org/packages/f7/01/11b3b1d0db21cec68c1a68179e75b89588f98313d5b05291652b75a6ea00/s_tui-1.5.1.tar.gz
SHA256=656819e1c9d6be08a697f926c43915d0da3407ba11fb83b0d85bbb2d01eaf93f
DEPS="python3 psutil python3-urwid"
RUNTIME_DEPS="python3 psutil python3-urwid"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install && qnx_py_scripts "$B"/wheel/*.whl; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
