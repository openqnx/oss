# swayidle 1.9.1

> Idle management daemon for wlroots Wayland compositors (runs commands on idle and resume)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/swaywm/swayidle.git (tag `v1.9.1`) |
| Build system | Meson |
| QNX patches | 1 |
| Build dependencies | [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) |
| Run-time dependencies | [`wayland`](../wayland/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_swayidle`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `swayidle`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`swayidle`](https://openqnx.github.io/oss/package/x86_64/swayidle.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/swayidle.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add swayidle` (dependencies come along); one version: `apk add swayidle=<version>` | `apk del swayidle` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install swayidle` (dependencies first) | `oss-get remove swayidle` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-swayidle && /usr/local/bin/qnx-port-tests/test_swayidle    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del swayidle qnx-test-swayidle
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/swayidle.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/swayidle.list
rm var/lib/manual/swayidle.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild swayidle` performs exactly the same steps (2–5) in one command.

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
git clone --depth 1 -b v1.9.1 --recurse-submodules --shallow-submodules \
    https://github.com/swaywm/swayidle.git src/swayidle
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/swayidle < ports/swayidle/patches/0001-qnx-wordexp-replacement.patch
```

**[`0001-qnx-wordexp-replacement.patch`](patches/0001-qnx-wordexp-replacement.patch)** — swayidle: parse the configuration without wordexp() on QNX.

> QNX libc declares wordexp() but it is a stub: it returns -1 with ENOSYS
> for every string. swayidle splits each configuration line with it (and
> expands the configuration path), so with a configuration file it logged
> "Shell expansion error ... unknown error (-1)" and exited. Use a small
> replacement on QNX: words split on blanks, single and double quotes and
> backslashes honoured, a leading ~ and $VAR / ${VAR} expanded. The
> commands themselves are still run by sh -c.

Touches: `main.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/swayidle src/swayidle \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dlogind=disabled \
      -Dman-pages=disabled \
      -Dwerror=false \
      -Dzsh-completions=true \
      -Dbash-completions=true \
      -Dfish-completions=true
ninja -C build/$QNX_ARCH/swayidle
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/swayidle install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- swayidle: the idle management daemon of wlroots compositors such as labwc. It asks the compositor (ext-idle-notify-v1) to tell it when there has been no input for a given time and runs commands then and when activity resumes: swayidle -w timeout 300 'swaylock -f' timeout 600 'wlopm --off "*"' resume 'wlopm --on "*"' SIGUSR1 runs the idle commands at once.
- wayland: libwayland-client, and libwayland-server for its event loop.
- - logind (systemd/elogind): the before-sleep, after-resume, lock and unlock events come from logind over sd-bus; QNX has neither, so only the timeout and resume commands are built; - no man page (scdoc is not a build tool here); the shell completions are data; - werror=false: upstream builds with -Werror, and the QNX headers under -D_POSIX_C_SOURCE with GCC 12 are not warning-free on both architectures.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH swayidle`.

### 5. What it installs

4 files under `/usr/local`, 1 programs.

```
/usr/local/bin/swayidle
```

The complete list is `stage/<arch>/.manifest/swayidle` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa swayidle
ls dists/8.0/*/ | grep '^swayidle-'
```

This writes `swayidle-<ver>-r0.tar.gz` (run time) and `swayidle-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add swayidle
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/swayidle-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/swayidle-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_swayidle`](../../tests/src/) links swayidle the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-swayidle`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-swayidle
/usr/local/bin/qnx-port-tests/test_swayidle
```

```
== swayidle ==
  ok   ...
PASS swayidle
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_swayidle` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_swayidle`](../../tests/src/) -- a program linked against swayidle the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - swayidle -h prints the usage
   - without a compositor: exit … (…)
   - labwc up (headless)
   - swayidle running (ext-idle-notify-v1 bound)
   - after 2 s: the 1 s timeout ran, the 3 s one not yet
   - the 3 s timeout ran after it
   - SIGTERM ran the pending resume command
   - swayidle ended with status 0
   - configuration file read; the one-hour timeout is waiting
   - SIGUSR1 ran the timeout command at once

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | swayidle 1.9.1-r0 | ❌ FAIL | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/swayidle-1.9.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | swayidle 1.9.1-r1 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/swayidle-1.9.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | swayidle 1.9.1-r2 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/swayidle-1.9.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | swayidle 1.9.1-r0 | ❌ FAIL | 2026-11-25 | [log](../../tests/logs/8.0.6/x86_64/swayidle-1.9.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | swayidle 1.9.1-r1 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/x86_64/swayidle-1.9.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | swayidle 1.9.1-r2 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/swayidle-1.9.1-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.9.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add swayidle=<version>`), sources in `ported/swayidle/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates swayidle`; port one with `scripts/port-update swayidle`.

<details><summary>recipe.sh</summary>

```bash
# swayidle: the idle management daemon of wlroots compositors such as labwc.
# It asks the compositor (ext-idle-notify-v1) to tell it when there has been no
# input for a given time and runs commands then and when activity resumes:
#   swayidle -w timeout 300 'swaylock -f' timeout 600 'wlopm --off "*"' resume 'wlopm --on "*"'
# SIGUSR1 runs the idle commands at once.
VERSION=1.9.1; GIT=https://github.com/swaywm/swayidle.git; REF=v1.9.1
# wayland: libwayland-client, and libwayland-server for its event loop.
DEPS="wayland wayland-protocols"
BUILDSYS=meson
# - logind (systemd/elogind): the before-sleep, after-resume, lock and unlock
#   events come from logind over sd-bus; QNX has neither, so only the timeout
#   and resume commands are built;
# - no man page (scdoc is not a build tool here); the shell completions are data;
# - werror=false: upstream builds with -Werror, and the QNX headers under
#   -D_POSIX_C_SOURCE with GCC 12 are not warning-free on both architectures.
MESON_ARGS_EXTRA=( -Dlogind=disabled -Dman-pages=disabled -Dwerror=false
                   -Dzsh-completions=true -Dbash-completions=true -Dfish-completions=true )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
