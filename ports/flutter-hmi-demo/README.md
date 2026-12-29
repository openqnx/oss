# flutter-hmi-demo 1.0

> A vehicle HMI mock-up in Flutter (cluster, navigation, media, climate) for QNX

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | see recipe.sh |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`flutter-engine`](../flutter-engine/) [`qnx-flutter-wayland`](../qnx-flutter-wayland/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_flutter_hmi_demo`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `flutter-hmi-demo`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`flutter-hmi-demo`](https://openqnx.github.io/oss/package/x86_64/flutter-hmi-demo.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/flutter-hmi-demo.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add flutter-hmi-demo` (dependencies come along); one version: `apk add flutter-hmi-demo=<version>` | `apk del flutter-hmi-demo` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install flutter-hmi-demo` (dependencies first) | `oss-get remove flutter-hmi-demo` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-flutter-hmi-demo && /usr/local/bin/qnx-port-tests/test_flutter_hmi_demo    # its on-target test, from tests-8.0.6-<arch>
apk del flutter-hmi-demo qnx-test-flutter-hmi-demo
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/flutter-hmi-demo.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/flutter-hmi-demo.list
rm var/lib/manual/flutter-hmi-demo.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild flutter-hmi-demo` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (21 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild flutter-engine qnx-flutter-wayland
```

<details><summary>Full build chain (21)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`flutter-engine`](../flutter-engine/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`libxkbcommon`](../libxkbcommon/) [`libxml2`](../libxml2/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`qnx-flutter-wayland`](../qnx-flutter-wayland/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

Fetched by the recipe's `do_fetch` hook:

```bash
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/flutter-hmi-demo/files/." "$SRCROOT/"; }
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/flutter-hmi-demo; B=build/$QNX_ARCH/flutter-hmi-demo; mkdir -p $B
```

```bash
do_build() {
  local F="$SRC_DIR/flutter-engine" A="$B/app"
  local E="$F/engine/src/out/qnx_release_$(_cpu)"
  [ -x "$E/clang_x64/gen_snapshot" ] || { echo "gen_snapshot missing: build flutter-engine first"; return 1; }
  export PATH="$F/bin:$PATH" CI=true FLUTTER_SUPPRESS_ANALYTICS=true PUB_CACHE="$B/pub-cache"
  flutter config --no-analytics >/dev/null 2>&1
  rm -rf "$A" && mkdir -p "$A" && cp -a "$S/pubspec.yaml" "$S/lib" "$A/" || return 1
  cd "$A" && flutter pub get && \
  flutter build bundle --release --target-platform=linux-x64 --asset-dir="$B/bundle/flutter_assets" && \
  "$F/bin/cache/dart-sdk/bin/dartaotruntime" "$F/bin/cache/artifacts/engine/linux-x64/frontend_server_aot.dart.snapshot" \
    --sdk-root "$E/flutter_patched_sdk/" --target=flutter --aot --tfa -Ddart.vm.product=true -Ddart.vm.profile=false \
    --packages .dart_tool/package_config.json --output-dill "$B/app.dill" package:hmi_demo/main.dart && \
  "$E/clang_x64/gen_snapshot" --deterministic --snapshot_kind=app-aot-elf --elf="$B/bundle/libapp.so" --strip "$B/app.dill"
}
```

```bash
do_install() {
  local D="$STAGE$PREFIX/share/flutter-apps/hmi-demo"
  mkdir -p "$D" && cp -a "$B/bundle/." "$D/" && \
  install -Dm755 "$S/flutter-hmi-demo" "$STAGE$PREFIX/bin/flutter-hmi-demo" && \
  sed -i "s|@PREFIX@|$PREFIX|g" "$STAGE$PREFIX/bin/flutter-hmi-demo" && \
  install -Dm644 "$S/flutter-hmi-demo.desktop" "$STAGE$PREFIX/share/applications/flutter-hmi-demo.desktop"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- flutter-hmi-demo: a vehicle HMI mock-up written for this tree (files/, Dart): instrument cluster (speed and rpm gauges, gear, turn signals, tell-tales, fuel/coolant/battery), navigation map with a moving route, media player, climate control, vehicle status (tyre pressures, drive modes), phone and settings on one 1280x720 screen, driven by a simulated drive cycle. Pure Flutter (CustomPainter and Material widgets, no packages), pointer input, software rendering: `flutter-hmi-demo` opens it on the desktop through qnx-flutter-wayland (--size 1280x720; HMI_SIZE=WxH overrides). Built like flutter-counter-example (see there): flutter build bundle for the assets, the Flutter checkout's frontend server for the AOT kernel, and the QNX engine build's gen_snapshot for libapp.so.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH flutter-hmi-demo`.

### 5. What it installs

11 files under `/usr/local`, 1 programs.

```
/usr/local/bin/flutter-hmi-demo
```

The complete list is `stage/<arch>/.manifest/flutter-hmi-demo` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa flutter-hmi-demo
ls dists/8.0/*/ | grep '^flutter-hmi-demo-'
```

This writes `flutter-hmi-demo-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add flutter-hmi-demo
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/flutter-hmi-demo-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/flutter-hmi-demo-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_flutter_hmi_demo`](../../tests/src/) links flutter-hmi-demo the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-flutter-hmi-demo`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-flutter-hmi-demo
/usr/local/bin/qnx-port-tests/test_flutter_hmi_demo
```

```
== flutter-hmi-demo ==
  ok   ...
PASS flutter-hmi-demo
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_flutter_hmi_demo` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_flutter_hmi_demo`](../../tests/src/) -- a program linked against flutter-hmi-demo the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - flutter-hmi-demo and the app bundle installed
   - libapp.so is AOT code for … (e_machine 0x…)
   - assets: Material icons font listed and present
   - menu entry: Vehicle HMI Demo, Exec=flutter-hmi-demo
   - labwc up (headless)
   - flutter-hmi-demo runs the app without LD_LIBRARY_PATH: …
   - still running 8 s later (animated screens on the headless output)
   - SIGTERM: clean exit (rc 0)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | flutter-hmi-demo 1.0-r0 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/flutter-hmi-demo-1.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | flutter-hmi-demo 1.0-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/flutter-hmi-demo-1.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | flutter-hmi-demo 1.0-r2 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/flutter-hmi-demo-1.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | flutter-hmi-demo 1.0-r3 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/flutter-hmi-demo-1.0-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | flutter-hmi-demo 1.0-r0 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/x86_64/flutter-hmi-demo-1.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | flutter-hmi-demo 1.0-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/x86_64/flutter-hmi-demo-1.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | flutter-hmi-demo 1.0-r2 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/x86_64/flutter-hmi-demo-1.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | flutter-hmi-demo 1.0-r3 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/flutter-hmi-demo-1.0-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | flutter-hmi-demo 1.0-r4 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/flutter-hmi-demo-1.0-r4.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add flutter-hmi-demo=<version>`), sources in `ported/flutter-hmi-demo/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates flutter-hmi-demo`; port one with `scripts/port-update flutter-hmi-demo`.

<details><summary>recipe.sh</summary>

```bash
# flutter-hmi-demo: a vehicle HMI mock-up written for this tree (files/, Dart):
# instrument cluster (speed and rpm gauges, gear, turn signals, tell-tales,
# fuel/coolant/battery), navigation map with a moving route, media player,
# climate control, vehicle status (tyre pressures, drive modes), phone and
# settings on one 1280x720 screen, driven by a simulated drive cycle. Pure
# Flutter (CustomPainter and Material widgets, no packages), pointer input,
# software rendering: `flutter-hmi-demo` opens it on the desktop through
# qnx-flutter-wayland (--size 1280x720; HMI_SIZE=WxH overrides).
#
# Built like flutter-counter-example (see there): flutter build bundle for the
# assets, the Flutter checkout's frontend server for the AOT kernel, and the
# QNX engine build's gen_snapshot for libapp.so.
VERSION=1.0
DEPS="flutter-engine qnx-flutter-wayland"
RUNTIME_DEPS="qnx-flutter-wayland"
BUILDSYS=custom
_cpu() { [ "$QNX_ARCH" = aarch64le ] && echo arm64 || echo x64; }
do_fetch() { mkdir -p "$SRCROOT" && cp -a "$RECIPE_DIR/flutter-hmi-demo/files/." "$SRCROOT/"; }
do_build() {
  local F="$SRC_DIR/flutter-engine" A="$B/app"
  local E="$F/engine/src/out/qnx_release_$(_cpu)"
  [ -x "$E/clang_x64/gen_snapshot" ] || { echo "gen_snapshot missing: build flutter-engine first"; return 1; }
  export PATH="$F/bin:$PATH" CI=true FLUTTER_SUPPRESS_ANALYTICS=true PUB_CACHE="$B/pub-cache"
  flutter config --no-analytics >/dev/null 2>&1
  rm -rf "$A" && mkdir -p "$A" && cp -a "$S/pubspec.yaml" "$S/lib" "$A/" || return 1
  cd "$A" && flutter pub get && \
  flutter build bundle --release --target-platform=linux-x64 --asset-dir="$B/bundle/flutter_assets" && \
  "$F/bin/cache/dart-sdk/bin/dartaotruntime" "$F/bin/cache/artifacts/engine/linux-x64/frontend_server_aot.dart.snapshot" \
    --sdk-root "$E/flutter_patched_sdk/" --target=flutter --aot --tfa -Ddart.vm.product=true -Ddart.vm.profile=false \
    --packages .dart_tool/package_config.json --output-dill "$B/app.dill" package:hmi_demo/main.dart && \
  "$E/clang_x64/gen_snapshot" --deterministic --snapshot_kind=app-aot-elf --elf="$B/bundle/libapp.so" --strip "$B/app.dill"
}
do_install() {
  local D="$STAGE$PREFIX/share/flutter-apps/hmi-demo"
  mkdir -p "$D" && cp -a "$B/bundle/." "$D/" && \
  install -Dm755 "$S/flutter-hmi-demo" "$STAGE$PREFIX/bin/flutter-hmi-demo" && \
  sed -i "s|@PREFIX@|$PREFIX|g" "$STAGE$PREFIX/bin/flutter-hmi-demo" && \
  install -Dm644 "$S/flutter-hmi-demo.desktop" "$STAGE$PREFIX/share/applications/flutter-hmi-demo.desktop"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
