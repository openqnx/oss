# python3-dbus 1.5.1

> Python bindings for D-Bus (libdbus), with GLib main loop integration

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/f3/cc/23f24bc7cbfec3a0ab508b7e11bc98837d77a91445d5f666a8545353a147/dbus_python-1.5.1.tar.gz |
| SHA-256 | `57423cf87d09b7d084f420b55b737fe654c33339b06df77945620d97795c6ac4` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`dbus`](../dbus/) [`glib`](../glib/) |
| Run-time dependencies | [`dbus`](../dbus/) [`glib`](../glib/) [`python3`](../python3/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_dbus`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-dbus`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-dbus`](https://openqnx.github.io/oss/package/x86_64/python3-dbus.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-dbus.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-dbus` (dependencies come along); one version: `apk add python3-dbus=<version>` | `apk del python3-dbus` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-dbus` (dependencies first) | `oss-get remove python3-dbus` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-dbus && /usr/local/bin/qnx-port-tests/test_python3_dbus    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-dbus qnx-test-python3-dbus
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-dbus.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-dbus.list
rm var/lib/manual/python3-dbus.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-dbus` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild python3 dbus glib
```

<details><summary>Full build chain (18)</summary>

[`bzip2`](../bzip2/) [`dbus`](../dbus/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`glib`](../glib/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/f3/cc/23f24bc7cbfec3a0ab508b7e11bc98837d77a91445d5f666a8545353a147/dbus_python-1.5.1.tar.gz
mkdir -p dist src/python3-dbus
curl -fL -o dist/$(basename $URL) $URL
echo "57423cf87d09b7d084f420b55b737fe654c33339b06df77945620d97795c6ac4  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-dbus --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-dbus; B=build/$QNX_ARCH/python3-dbus; mkdir -p $B
```

```bash
do_configure() { qnx_py_venv "meson-python>=0.16" "meson>=1.2" setuptools ninja "patchelf>=0.11.0" && qnx_py_crossfile; }
```

```bash
do_build() {
  qnx_py_wheel -Cbuild-dir="$B/build" -Csetup-args="--cross-file=$B/qnx-cross.ini" \
    -Csetup-args="--native-file=$B/qnx-native.ini" -Csetup-args="-Dtests=disabled" \
    -Csetup-args="-Ddoc=disabled" -Csetup-args="--wrap-mode=nodownload"
}
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- dbus-python: the Python bindings for libdbus (dbus.SessionBus, dbus.service exported objects, signals) with its GLib main loop integration (dbus.mainloop.glib, from the bundled dbus-gmain). Its C extensions (_dbus_bindings, _dbus_glib_bindings) are built with meson-python, cross compiled against the ported dbus and glib (scripts/lib/pywheel.sh).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-dbus`.

### 5. What it installs

30 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-dbus` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-dbus
ls dists/8.0/*/ | grep '^python3-dbus-'
```

This writes `python3-dbus-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-dbus
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-dbus-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-dbus-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_dbus`](../../tests/src/) links python3-dbus the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-dbus`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-dbus
/usr/local/bin/qnx-port-tests/test_python3_dbus
```

```
== python3-dbus ==
  ok   ...
PASS python3-dbus
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_dbus` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_dbus`](../../tests/src/) -- a program linked against python3-dbus the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - dbus-python: Add(2, 40) = 42 (an Int32)
   - dbus-python: Upper(\"qnx\")
   - dbus-python: introspection XML of the service
   - dbus-python: the service's signal arrives in the main loop
   - missing method raises UnknownMethod
   - pydbus: calls the dbus-python service
   - pydbus: org.freedesktop.DBus.ListNames
   - dbus-python calls the object pydbus published

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-dbus 1.5.1-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-dbus-1.5.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-pydbus 0.6.0-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-pydbus-0.6.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-dbus 1.5.1-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-dbus-1.5.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pydbus 0.6.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-pydbus-0.6.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-dbus 1.5.1-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-dbus-1.5.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pydbus 0.6.0-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-pydbus-0.6.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-dbus 1.5.1-r2 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/python3-dbus-1.5.1-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-dbus 1.5.1-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/python3-dbus-1.5.1-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pydbus 0.6.0-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/python3-pydbus-0.6.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pydbus 0.6.0-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/python3-pydbus-0.6.0-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-dbus 1.5.1-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-dbus-1.5.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-pydbus 0.6.0-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-pydbus-0.6.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pydbus 0.6.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-pydbus-0.6.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-dbus 1.5.1-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/x86_64/python3-dbus-1.5.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-dbus 1.5.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-dbus-1.5.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pydbus 0.6.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-pydbus-0.6.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-dbus 1.5.1-r2 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/python3-dbus-1.5.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-dbus 1.5.1-r3 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/python3-dbus-1.5.1-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pydbus 0.6.0-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/python3-pydbus-0.6.0-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.5.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-dbus=<version>`), sources in `ported/python3-dbus/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-dbus`; port one with `scripts/port-update python3-dbus`.

<details><summary>recipe.sh</summary>

```bash
# dbus-python: the Python bindings for libdbus (dbus.SessionBus, dbus.service
# exported objects, signals) with its GLib main loop integration
# (dbus.mainloop.glib, from the bundled dbus-gmain). Its C extensions
# (_dbus_bindings, _dbus_glib_bindings) are built with meson-python, cross
# compiled against the ported dbus and glib (scripts/lib/pywheel.sh).
VERSION=1.5.1
TARBALL=https://files.pythonhosted.org/packages/f3/cc/23f24bc7cbfec3a0ab508b7e11bc98837d77a91445d5f666a8545353a147/dbus_python-1.5.1.tar.gz
SHA256=57423cf87d09b7d084f420b55b737fe654c33339b06df77945620d97795c6ac4
DEPS="python3 dbus glib"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_configure() { qnx_py_venv "meson-python>=0.16" "meson>=1.2" setuptools ninja "patchelf>=0.11.0" && qnx_py_crossfile; }
do_build() {
  qnx_py_wheel -Cbuild-dir="$B/build" -Csetup-args="--cross-file=$B/qnx-cross.ini" \
    -Csetup-args="--native-file=$B/qnx-native.ini" -Csetup-args="-Dtests=disabled" \
    -Csetup-args="-Ddoc=disabled" -Csetup-args="--wrap-mode=nodownload"
}
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
