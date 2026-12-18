# python3-capstone 5.0.9

> Python binding of the Capstone disassembly engine (on the system libcapstone)

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/39/01/6516910f546fbb996068207b9dd0229b14bc8dae223114d5e0e27d3cad11/capstone-5.0.9.tar.gz |
| SHA-256 | `0429af292ddc604d3c9344696807e281d5e728db029f00e6a4ea9e3bff1aac9e` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`python3`](../python3/) [`capstone`](../capstone/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_capstone`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-capstone`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-capstone`](https://openqnx.github.io/oss/package/x86_64/python3-capstone.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-capstone.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-capstone` (dependencies come along); one version: `apk add python3-capstone=<version>` | `apk del python3-capstone` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-capstone` (dependencies first) | `oss-get remove python3-capstone` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-capstone && /usr/local/bin/qnx-port-tests/test_python3_capstone    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-capstone qnx-test-python3-capstone
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-capstone.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-capstone.list
rm var/lib/manual/python3-capstone.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-capstone` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (16 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 capstone
```

<details><summary>Full build chain (16)</summary>

[`bzip2`](../bzip2/) [`capstone`](../capstone/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/39/01/6516910f546fbb996068207b9dd0229b14bc8dae223114d5e0e27d3cad11/capstone-5.0.9.tar.gz
mkdir -p dist src/python3-capstone
curl -fL -o dist/$(basename $URL) $URL
echo "0429af292ddc604d3c9344696807e281d5e728db029f00e6a4ea9e3bff1aac9e  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-capstone --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-capstone < ports/python3-capstone/patches/0001-load-system-libcapstone.patch
```

**[`0001-load-system-libcapstone.patch`](patches/0001-load-system-libcapstone.patch)** — Find a system libcapstone through the dynamic linker.

> capstone/__init__.py tries a list of directories for libcapstone.so; the
> empty entry is meant as the "global load" (the comment above the list),
> but _load_lib() joins it with the file name and tests os.path.exists(),
> so it only finds a library in the current directory. The binding built
> against the ported libcapstone (ports/capstone, installed in the
> system's library directory and not bundled in the package) then fails to
> import with "fail to load the dynamic library". For the empty entry the
> library is now loaded by name with ctypes.CDLL -- libcapstone.so.5 (the
> soname) first, then libcapstone.so -- so the dynamic linker searches its
> usual path.

Touches: `capstone/__init__.py` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-capstone; B=build/$QNX_ARCH/python3-capstone; mkdir -p $B
```

```bash
do_configure() { qnx_py_venv "setuptools>=77"; }
```

```bash
do_build() {
  rm -rf "$S/build" "$S/capstone/lib" "$S/capstone/include"
  LIBCAPSTONE_PATH="$STAGE$PREFIX/lib" qnx_py_wheel
}
```

```bash
do_install() {
  qnx_py_install || return 1
  ! ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/capstone/lib" 2>/dev/null | grep -q . || { echo "a bundled libcapstone in the wheel"; return 1; }
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- capstone (Python): the Python binding of the Capstone disassembly engine -- Cs(arch, mode).disasm() for x86, Arm, AArch64, RISC-V, MIPS, PowerPC, SPARC, SystemZ, M68K, BPF, WebAssembly, ..., detail mode (operands, registers read and written, groups), the lite disasm_lite(), syntax options and skipdata. A ctypes binding: it loads libcapstone at import time. The version of ports/capstone; LIBCAPSTONE_PATH makes setup.py skip building its own copy of the C library (the source distribution carries one), and the package loads the ported libcapstone.so.5 from the system's library directory (patches/0001). The two are updated together. No compiled code of its own, but setup.py tags the wheel with the platform (sysconfig of the target, as in scripts/lib/pywheel.sh).
- The package loads libcapstone.so.5.
- Nothing of the build machine's or a bundled libcapstone in the package.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-capstone`.

### 5. What it installs

42 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-capstone` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-capstone
ls dists/8.0/*/ | grep '^python3-capstone-'
```

This writes `python3-capstone-<ver>-r0.tar.gz` (run time) and `python3-capstone-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-capstone
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-capstone-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-capstone-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_capstone`](../../tests/src/) links python3-capstone the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-capstone`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-capstone
/usr/local/bin/qnx-port-tests/test_python3_capstone
```

```
== python3-capstone ==
  ok   ...
PASS python3-capstone
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_capstone` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_capstone`](../../tests/src/) -- a program linked against python3-capstone the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - library and binding are capstone 5.0 (…)
   - the binding loaded the system library by name: …
   - the library supports x86, AArch64, Arm, RISC-V
   - x86-64 prologue, RIP-relative load, call to the next instruction
   - movq
   - mov
   - nop
   - rsp
   - regs_access: reads rsp, writes rbp
   - call: CALL group, immediate target 0x2005, 5 bytes
   - memory operand: base rip, displacement 0x13b8, 8 bytes
   - an unknown architecture raises CsError(CS_ERR_ARCH)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-capstone 5.0.9-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/python3-capstone-5.0.9-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-capstone 5.0.9-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/python3-capstone-5.0.9-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.0.9**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-capstone=<version>`), sources in `ported/python3-capstone/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-capstone`; port one with `scripts/port-update python3-capstone`.

<details><summary>recipe.sh</summary>

```bash
# capstone (Python): the Python binding of the Capstone disassembly engine
# -- Cs(arch, mode).disasm() for x86, Arm, AArch64, RISC-V, MIPS, PowerPC,
# SPARC, SystemZ, M68K, BPF, WebAssembly, ..., detail mode (operands,
# registers read and written, groups), the lite disasm_lite(), syntax
# options and skipdata.
# A ctypes binding: it loads libcapstone at import time. The version of
# ports/capstone; LIBCAPSTONE_PATH makes setup.py skip building its own
# copy of the C library (the source distribution carries one), and the
# package loads the ported libcapstone.so.5 from the system's library
# directory (patches/0001). The two are updated together.
# No compiled code of its own, but setup.py tags the wheel with the
# platform (sysconfig of the target, as in scripts/lib/pywheel.sh).
VERSION=5.0.9
TARBALL=https://files.pythonhosted.org/packages/39/01/6516910f546fbb996068207b9dd0229b14bc8dae223114d5e0e27d3cad11/capstone-5.0.9.tar.gz
SHA256=0429af292ddc604d3c9344696807e281d5e728db029f00e6a4ea9e3bff1aac9e
DEPS="python3 capstone"
# The package loads libcapstone.so.5.
RUNTIME_DEPS="python3 capstone"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv "setuptools>=77"; }
do_build() {
  rm -rf "$S/build" "$S/capstone/lib" "$S/capstone/include"
  LIBCAPSTONE_PATH="$STAGE$PREFIX/lib" qnx_py_wheel
}
# Nothing of the build machine's or a bundled libcapstone in the package.
do_install() {
  qnx_py_install || return 1
  ! ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/capstone/lib" 2>/dev/null | grep -q . || { echo "a bundled libcapstone in the wheel"; return 1; }
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
