# glances 5.0.1

> System monitor: processors, memory, disks, network, temperatures, processes; also as web page and JSON

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/c1/3d/47745385bf76221864d394d871eaf381a53d6f7c8f08f670a28896890af3/glances-5.0.1.tar.gz |
| SHA-256 | `c6eeb2efc41a4dc3de06ab7c684c6740b2069c3dcb8ddd3216055545c1b669b1` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`python3`](../python3/) [`psutil`](../psutil/) [`python3-requests`](../python3-requests/) [`python3-shtab`](../python3-shtab/) [`python3-jinja2`](../python3-jinja2/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_glances`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `glances` (programs, shared libraries, run-time data) and `glances-dev` (headers, pkg-config/CMake files, static libraries; needs `glances`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`glances`](https://openqnx.github.io/oss/package/x86_64/glances.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/glances.html)) · [`glances-dev`](https://openqnx.github.io/oss/package/x86_64/glances-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/glances-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add glances` (dependencies come along); one version: `apk add glances=<version>` | `apk del glances` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install glances` (dependencies first) | `oss-get remove glances` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`glances-dev` the same way, by its own name (`apk add glances-dev`, `oss-get install glances-dev`, by hand with its own file and list `glances-dev.list`); remove it before `glances`, which it needs.

```sh
# on the QNX target, as root
apk add glances glances-dev
apk add qnx-test-glances && /usr/local/bin/qnx-port-tests/test_glances    # its on-target test, from tests-8.0.6-<arch>-g
apk del glances glances-dev qnx-test-glances
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/glances.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/glances.list
rm var/lib/manual/glances.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild glances` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (20 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 psutil python3-requests python3-shtab python3-jinja2
```

<details><summary>Full build chain (20)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`psutil`](../psutil/) [`python3`](../python3/) [`python3-jinja2`](../python3-jinja2/) [`python3-markupsafe`](../python3-markupsafe/) [`python3-requests`](../python3-requests/) [`python3-shtab`](../python3-shtab/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/c1/3d/47745385bf76221864d394d871eaf381a53d6f7c8f08f670a28896890af3/glances-5.0.1.tar.gz
mkdir -p dist src/glances
curl -fL -o dist/$(basename $URL) $URL
echo "c6eeb2efc41a4dc3de06ab7c684c6740b2069c3dcb8ddd3216055545c1b669b1  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/glances --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/glances < ports/glances/patches/0001-qnx-measured-values-only.patch
```

**[`0001-qnx-measured-values-only.patch`](patches/0001-qnx-measured-values-only.patch)** — QNX: show only what is measured

> - cpu and percpu: psutil cannot tell user from system time on QNX and has all
>   busy time as "system" and 0 as "user". Show total and idle, as on systems
>   that do not report "user".
> - Process status: psutil gives the kernel's thread state. Glances shows the
>   first letter and counts "running" and "sleeping", so "receive" and "reply",
>   which are waiting states, looked like "R". Map them to psutil's constants.
> - system: show the release of QNX.

Touches: `glances/globals.py`, `glances/plugins/cpu/model.py`, `glances/plugins/percpu/model.py`, `glances/plugins/percpu/render_curses.py`, `glances/plugins/system/model.py`, `glances/processes.py` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/glances; B=build/$QNX_ARCH/glances; mkdir -p $B
```

```bash
do_build() { qnx_py_wheel_pure; }
```

```bash
do_install() { qnx_py_install && qnx_py_install_data && qnx_py_scripts "$B"/wheel/*.whl; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- glances: one screen with processors, memory, disks and their I/O, network interfaces, temperatures and processes; also as text ("glances --stdout cpu.total,mem.percent"), as JSON for scripts, and as a web page ("glances -w"). Temperatures come from the service sensorsd (port qnx-sensors).
- The last five are for the web page and its API.
- The wheel carries the manual page and a sample glances.conf in its .data/.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH glances`.

### 5. What it installs

341 files under `/usr/local`, 1 programs.

```
/usr/local/bin/glances
```

The complete list is `stage/<arch>/.manifest/glances` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa glances
ls dists/8.0/*/ | grep '^glances-'
```

This writes `glances-<ver>-r0.tar.gz` (run time) and `glances-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add glances
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/glances-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/glances-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_glances`](../../tests/src/) links glances the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-glances`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-glances
/usr/local/bin/qnx-port-tests/test_glances
```

```
== glances ==
  ok   ...
PASS glances
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_glances` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_glances`](../../tests/src/) -- a program linked against glances the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - cpu: total …, idle …
   - percpu: … processors
   - mem: total and used as psutil has them
   - fs: mounted file systems
   - network: …
   - processes: …
   - sensors: … temperatures (psutil …)
   - system: …
   - screen: CPU, MEM, TASKS, FILE SYS
   - q ends it
   - web page: … bytes
   - API: /api/5/mem has the memory size

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | glances 5.0.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/glances-5.0.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | glances 5.0.1-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/glances-5.0.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | glances 5.0.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/glances-5.0.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | glances 5.0.1-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/glances-5.0.1-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.0.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add glances=<version>`), sources in `ported/glances/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates glances`; port one with `scripts/port-update glances`.

<details><summary>recipe.sh</summary>

```bash
# glances: one screen with processors, memory, disks and their I/O, network
# interfaces, temperatures and processes; also as text ("glances --stdout
# cpu.total,mem.percent"), as JSON for scripts, and as a web page ("glances
# -w"). Temperatures come from the service sensorsd (port qnx-sensors).
VERSION=5.0.1
TARBALL=https://files.pythonhosted.org/packages/c1/3d/47745385bf76221864d394d871eaf381a53d6f7c8f08f670a28896890af3/glances-5.0.1.tar.gz
SHA256=c6eeb2efc41a4dc3de06ab7c684c6740b2069c3dcb8ddd3216055545c1b669b1
DEPS="python3 psutil python3-requests python3-shtab python3-jinja2"
# The last five are for the web page and its API.
RUNTIME_DEPS="python3 psutil python3-requests python3-shtab python3-jinja2 python3-fastapi python3-uvicorn python3-starlette python3-msgpack python3-pyjwt"
BUILDSYS=custom
# The wheel carries the manual page and a sample glances.conf in its .data/.
source "$WS/scripts/lib/pywheel.sh"
source "$WS/scripts/lib/pywheel-data.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install && qnx_py_install_data && qnx_py_scripts "$B"/wheel/*.whl; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
