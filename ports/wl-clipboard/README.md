# wl-clipboard 2.3.0

> Command-line copy and paste for Wayland (wl-copy, wl-paste)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/bugaevc/wl-clipboard.git (tag `v2.3.0`) |
| Build system | Meson |
| QNX patches | 0 |
| Build dependencies | [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) |
| Run-time dependencies | [`wayland`](../wayland/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_wl_clipboard`](../../tests/src/) |

## Install and remove on a target

Not published as a package yet: build it as below, then `scripts/qnxpkg` makes `wl-clipboard` and `wl-clipboard-dev`, which install and remove like every other package ([INSTALL.md](../../INSTALL.md), [docs/packages.md](../../docs/packages.md)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild wl-clipboard` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild wayland wayland-protocols
```

<details><summary>Full build chain (18)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`libxml2`](../libxml2/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v2.3.0 --recurse-submodules --shallow-submodules \
    https://github.com/bugaevc/wl-clipboard.git src/wl-clipboard
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/wl-clipboard src/wl-clipboard \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both
ninja -C build/$QNX_ARCH/wl-clipboard
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/wl-clipboard install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- wl-clipboard: wl-copy and wl-paste, the command-line clipboard tools of Wayland sessions (labwc and other wlroots compositors): wl-copy takes text or a file from stdin, wl-paste prints the selection, also the primary one. Uses wlr-data-control when the compositor has it, so no window is needed.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH wl-clipboard`.

### 5. What it installs

11 files under `/usr/local`, 2 programs.

```
/usr/local/bin/wl-copy
/usr/local/bin/wl-paste
```

The complete list is `stage/<arch>/.manifest/wl-clipboard` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa wl-clipboard
ls dists/8.0/*/ | grep '^wl-clipboard-'
```

This writes `wl-clipboard-<ver>-r0.tar.gz` (run time) and `wl-clipboard-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add wl-clipboard
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/wl-clipboard-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/wl-clipboard-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_wl_clipboard`](../../tests/src/) links wl-clipboard the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-wl-clipboard`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-wl-clipboard
/usr/local/bin/qnx-port-tests/test_wl_clipboard
```

```
== wl-clipboard ==
  ok   ...
PASS wl-clipboard
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_wl_clipboard` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_wl_clipboard`](../../tests/src/) -- a program linked against wl-clipboard the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:


Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wl-clipboard 2.3.0-r0 | ✅ PASS | 2026-12-01 | [log](../../tests/logs/8.0.6/aarch64le/wl-clipboard-2.3.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wl-clipboard 2.3.0-r0 | ✅ PASS | 2026-12-01 | [log](../../tests/logs/8.0.6/x86_64/wl-clipboard-2.3.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.3.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add wl-clipboard=<version>`), sources in `ported/wl-clipboard/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates wl-clipboard`; port one with `scripts/port-update wl-clipboard`.

<details><summary>recipe.sh</summary>

```bash
# wl-clipboard: wl-copy and wl-paste, the command-line clipboard tools of
# Wayland sessions (labwc and other wlroots compositors): wl-copy takes text
# or a file from stdin, wl-paste prints the selection, also the primary one.
# Uses wlr-data-control when the compositor has it, so no window is needed.
VERSION=2.3.0; GIT=https://github.com/bugaevc/wl-clipboard.git; REF=v2.3.0
DEPS="wayland wayland-protocols"
BUILDSYS=meson
MESON_ARGS_EXTRA=( )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
