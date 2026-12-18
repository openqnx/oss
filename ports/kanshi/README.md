# kanshi 1.9.0

> Applies output profiles on hotplug in wlroots Wayland compositors

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://gitlab.freedesktop.org/emersion/kanshi.git (tag `v1.9.0`) |
| Build system | Meson |
| QNX patches | 1 |
| Build dependencies | [`wayland`](../wayland/) [`libscfg`](../libscfg/) |
| Run-time dependencies | [`libscfg`](../libscfg/) [`wayland`](../wayland/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_kanshi`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `kanshi`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`kanshi`](https://openqnx.github.io/oss/package/x86_64/kanshi.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/kanshi.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add kanshi` (dependencies come along); one version: `apk add kanshi=<version>` | `apk del kanshi` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install kanshi` (dependencies first) | `oss-get remove kanshi` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-kanshi && /usr/local/bin/qnx-port-tests/test_kanshi    # its on-target test, from tests-8.0.6-<arch>
apk del kanshi qnx-test-kanshi
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/kanshi.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/kanshi.list
rm var/lib/manual/kanshi.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild kanshi` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild wayland libscfg
```

<details><summary>Full build chain (18)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libscfg`](../libscfg/) [`libunistring`](../libunistring/) [`libxml2`](../libxml2/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`wayland`](../wayland/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v1.9.0 --recurse-submodules --shallow-submodules \
    https://gitlab.freedesktop.org/emersion/kanshi.git src/kanshi
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/kanshi < ports/kanshi/patches/0001-qnx-no-open-memstream.patch
```

**[`0001-qnx-no-open-memstream.patch`](patches/0001-qnx-no-open-memstream.patch)** — Build the exec command string without open_memstream() on QNX.

> QNX 8's C library has no open_memstream(). config.c used it to build the
> command line of an "exec" directive (the parameters joined by spaces, with
> spaces, tabs, backslashes and quotes escaped). On QNX the same string is
> written into a buffer sized for the worst case (every character escaped).

Touches: `config.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/kanshi src/kanshi \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dipc=disabled \
      -Dman-pages=disabled
ninja -C build/$QNX_ARCH/kanshi
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/kanshi install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- kanshi: applies output profiles in a wlroots compositor (labwc, sway): the configuration lists sets of monitors with mode, position, scale and transform, and kanshi switches to the matching profile whenever outputs are plugged or unplugged (wlr-output-management). The Wayland counterpart of autorandr.
- - ipc=disabled: kanshictl talks to the daemon over Varlink, and libvarlink is not ported; profiles are still switched automatically and reloaded on SIGHUP; - no man pages (scdoc is not a build tool here).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH kanshi`.

### 5. What it installs

1 files under `/usr/local`, 1 programs.

```
/usr/local/bin/kanshi
```

The complete list is `stage/<arch>/.manifest/kanshi` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa kanshi
ls dists/8.0/*/ | grep '^kanshi-'
```

This writes `kanshi-<ver>-r0.tar.gz` (run time) and `kanshi-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add kanshi
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/kanshi-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/kanshi-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_kanshi`](../../tests/src/) links kanshi the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-kanshi`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-kanshi
/usr/local/bin/qnx-port-tests/test_kanshi
```

```
== kanshi ==
  ok   ...
PASS kanshi
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_kanshi` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_kanshi`](../../tests/src/) -- a program linked against kanshi the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - without a compositor: exit …
   - labwc up (headless)
   - a configuration with a syntax error is refused: …
   - kanshi is running
   - profile applied: scale 2, transform 90
   - exec ran with 2 arguments: 'two words' and \
   - SIGHUP: changed configuration applied (scale 1, transform normal)
   - kanshi ended on SIGTERM

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | kanshi 1.9.0-r0 | ✅ PASS | 2026-12-01 | [log](../../tests/logs/8.0.6/aarch64le/kanshi-1.9.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | kanshi 1.9.0-r0 | ✅ PASS | 2026-12-01 | [log](../../tests/logs/8.0.6/x86_64/kanshi-1.9.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.9.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add kanshi=<version>`), sources in `ported/kanshi/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates kanshi`; port one with `scripts/port-update kanshi`.

<details><summary>recipe.sh</summary>

```bash
# kanshi: applies output profiles in a wlroots compositor (labwc, sway): the
# configuration lists sets of monitors with mode, position, scale and
# transform, and kanshi switches to the matching profile whenever outputs are
# plugged or unplugged (wlr-output-management). The Wayland counterpart of
# autorandr.
VERSION=1.9.0; GIT=https://gitlab.freedesktop.org/emersion/kanshi.git; REF=v1.9.0
DEPS="wayland libscfg"
BUILDSYS=meson
# - ipc=disabled: kanshictl talks to the daemon over Varlink, and libvarlink
#   is not ported; profiles are still switched automatically and reloaded on
#   SIGHUP;
# - no man pages (scdoc is not a build tool here).
MESON_ARGS_EXTRA=( -Dipc=disabled -Dman-pages=disabled )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
