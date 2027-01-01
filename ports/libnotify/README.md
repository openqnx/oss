# libnotify 0.8.9

> Library for sending desktop notifications

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://gitlab.gnome.org/GNOME/libnotify.git (tag `0.8.9`) |
| Build system | Meson |
| QNX patches | 0 |
| Build dependencies | [`glib`](../glib/) [`gdk-pixbuf`](../gdk-pixbuf/) |
| Run-time dependencies | [`gdk-pixbuf`](../gdk-pixbuf/) [`glib`](../glib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_libnotify`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `libnotify` (programs, shared libraries, run-time data) and `libnotify-dev` (headers, pkg-config/CMake files, static libraries; needs `libnotify`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`libnotify`](https://openqnx.github.io/oss/package/x86_64/libnotify.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libnotify.html)) · [`libnotify-dev`](https://openqnx.github.io/oss/package/x86_64/libnotify-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/libnotify-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add libnotify` (dependencies come along); one version: `apk add libnotify=<version>` | `apk del libnotify` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install libnotify` (dependencies first) | `oss-get remove libnotify` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`libnotify-dev` the same way, by its own name (`apk add libnotify-dev`, `oss-get install libnotify-dev`, by hand with its own file and list `libnotify-dev.list`); remove it before `libnotify`, which it needs.

```sh
# on the QNX target, as root
apk add libnotify libnotify-dev
apk add qnx-test-libnotify && /usr/local/bin/qnx-port-tests/test_libnotify    # its on-target test, from tests-8.0.6-<arch>-l
apk del libnotify libnotify-dev qnx-test-libnotify
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/libnotify.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/libnotify.list
rm var/lib/manual/libnotify.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild libnotify` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (12 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild glib gdk-pixbuf
```

<details><summary>Full build chain (12)</summary>

[`bzip2`](../bzip2/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`pcre2`](../pcre2/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 0.8.9 --recurse-submodules --shallow-submodules \
    https://gitlab.gnome.org/GNOME/libnotify.git src/libnotify
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/libnotify src/libnotify \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dtests=false \
      -Dintrospection=disabled \
      -Dman=false \
      -Dgtk_doc=false \
      -Ddocbook_docs=disabled
ninja -C build/$QNX_ARCH/libnotify
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/libnotify install
```

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH libnotify`.

### 5. What it installs

10 files under `/usr/local`: 3 shared-library entries, 1 programs, 5 headers.

```
/usr/local/lib/libnotify.so
/usr/local/lib/libnotify.so.4
/usr/local/lib/libnotify.so.4.0.0
/usr/local/bin/notify-send
```

The complete list is `stage/<arch>/.manifest/libnotify` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa libnotify
ls dists/8.0/*/ | grep '^libnotify-'
```

This writes `libnotify-<ver>-r0.tar.gz` (run time) and `libnotify-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add libnotify
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/libnotify-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/libnotify-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_libnotify`](../../tests/src/) links libnotify the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-libnotify`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-libnotify
/usr/local/bin/qnx-port-tests/test_libnotify
```

```
== libnotify ==
  ok   ...
PASS libnotify
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_libnotify` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_libnotify`](../../tests/src/) -- a program linked against libnotify the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - notify_init
   - notify_is_initted
   - app name
   - notify_notification_new
   - notify_notification_update
   - the absence of a daemon is reported as an error
   - notify_uninit

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | libnotify 0.8.3-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/libnotify-0.8.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libnotify 0.8.3-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/libnotify-0.8.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libnotify 0.8.9-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/libnotify-0.8.9-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libnotify 0.8.9-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/libnotify-0.8.9-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libnotify 0.8.9-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/libnotify-0.8.9-r2.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | libnotify 0.8.3-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/libnotify-0.8.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libnotify 0.8.3-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/libnotify-0.8.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libnotify 0.8.9-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/libnotify-0.8.9-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libnotify 0.8.9-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/libnotify-0.8.9-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | libnotify 0.8.9-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/libnotify-0.8.9-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.8.9**. Kept from earlier: `0.8.3` ([recipe and patches](versions/0.8.3/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add libnotify=<version>`), sources in `ported/libnotify/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates libnotify`; port one with `scripts/port-update libnotify`.

<details><summary>recipe.sh</summary>

```bash
VERSION=0.8.9; GIT=https://gitlab.gnome.org/GNOME/libnotify.git; REF=0.8.9
DEPS="glib gdk-pixbuf"
BUILDSYS=meson
MESON_ARGS_EXTRA=( -Dtests=false -Dintrospection=disabled -Dman=false -Dgtk_doc=false
                   -Ddocbook_docs=disabled )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
