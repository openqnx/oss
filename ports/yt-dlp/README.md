# yt-dlp 2026.12.12

> Download or stream video and audio from YouTube and other sites

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/c8/b0/648ddb4e9c0a03af66f85e363f8034def1ca281c48e73118238e00676299/yt_dlp-2026.12.12-py3-none-any.whl |
| SHA-256 | `76b13e5485f34841bf10807be1103bb9d8e0551c0aef9aedbfd0e8eb69d9d974` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_yt_dlp`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `yt-dlp`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`yt-dlp`](https://openqnx.github.io/oss/package/x86_64/yt-dlp.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/yt-dlp.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add yt-dlp` (dependencies come along); one version: `apk add yt-dlp=<version>` | `apk del yt-dlp` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install yt-dlp` (dependencies first) | `oss-get remove yt-dlp` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-yt-dlp && /usr/local/bin/qnx-port-tests/test_yt_dlp    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del yt-dlp qnx-test-yt-dlp
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/yt-dlp.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/yt-dlp.list
rm var/lib/manual/yt-dlp.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild yt-dlp` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (15 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3
```

<details><summary>Full build chain (15)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/c8/b0/648ddb4e9c0a03af66f85e363f8034def1ca281c48e73118238e00676299/yt_dlp-2026.12.12-py3-none-any.whl
mkdir -p dist src/yt-dlp
curl -fL -o dist/$(basename $URL) $URL
echo "76b13e5485f34841bf10807be1103bb9d8e0551c0aef9aedbfd0e8eb69d9d974  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/yt-dlp --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/yt-dlp; B=build/$QNX_ARCH/yt-dlp; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- yt-dlp: download or stream video and audio from YouTube and many other sites (a command line program). Pure Python: the published wheel is platform independent, so it is installed as released (scripts/lib/pywheel.sh); its console script is written as a launcher (qnx_py_scripts). Without the optional extras it needs only Python; ffmpeg (ported) merges separate video and audio streams and converts formats when it is installed. It plays nothing itself: hand its stream URL to a player (parole, vlc). No DRM: sites protected by Widevine (Netflix and the like) are not supported.
- Python modules are imported, not linked: what they need is named here.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH yt-dlp`.

### 5. What it installs

1059 files under `/usr/local`, 1 programs.

```
/usr/local/bin/yt-dlp
```

The complete list is `stage/<arch>/.manifest/yt-dlp` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa yt-dlp
ls dists/8.0/*/ | grep '^yt-dlp-'
```

This writes `yt-dlp-<ver>-r0.tar.gz` (run time) and `yt-dlp-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add yt-dlp
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/yt-dlp-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/yt-dlp-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_yt_dlp`](../../tests/src/) links yt-dlp the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-yt-dlp`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-yt-dlp
/usr/local/bin/qnx-port-tests/test_yt_dlp
```

```
== yt-dlp ==
  ok   ...
PASS yt-dlp
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_yt_dlp` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_yt_dlp`](../../tests/src/) -- a program linked against yt-dlp the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - yt-dlp --version: …
   - extractors: …, youtube/vimeo/generic among them
   - generic extractor downloaded http://127.0.0.1/clip.mp4 byte for byte

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | yt-dlp 2026.10.26-r0 | ✅ PASS | 2026-11-23 | [log](../../tests/logs/8.0.6/aarch64le/yt-dlp-2026.10.26-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | yt-dlp 2026.10.26-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/yt-dlp-2026.10.26-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | yt-dlp 2026.10.26-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/yt-dlp-2026.10.26-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | yt-dlp 2026.11.23-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/aarch64le/yt-dlp-2026.11.23-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | yt-dlp 2026.12.6-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/yt-dlp-2026.12.6-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | yt-dlp 2026.12.12-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/yt-dlp-2026.12.12-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | yt-dlp 2026.10.26-r0 | ✅ PASS | 2026-11-23 | [log](../../tests/logs/8.0.6/x86_64/yt-dlp-2026.10.26-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | yt-dlp 2026.10.26-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/yt-dlp-2026.10.26-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | yt-dlp 2026.10.26-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/x86_64/yt-dlp-2026.10.26-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | yt-dlp 2026.11.23-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/x86_64/yt-dlp-2026.11.23-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | yt-dlp 2026.12.6-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/yt-dlp-2026.12.6-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | yt-dlp 2026.12.12-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/x86_64/yt-dlp-2026.12.12-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2026.12.12**. Kept from earlier: `2026.10.26` ([recipe and patches](versions/2026.10.26/)), `2026.11.23` ([recipe and patches](versions/2026.11.23/)), `2026.12.6` ([recipe and patches](versions/2026.12.6/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add yt-dlp=<version>`), sources in `ported/yt-dlp/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates yt-dlp`; port one with `scripts/port-update yt-dlp`.

<details><summary>recipe.sh</summary>

```bash
# yt-dlp: download or stream video and audio from YouTube and many other
# sites (a command line program). Pure Python: the published wheel is
# platform independent, so it is installed as released (scripts/lib/pywheel.sh);
# its console script is written as a launcher (qnx_py_scripts). Without the
# optional extras it needs only Python; ffmpeg (ported) merges separate
# video and audio streams and converts formats when it is installed.
# It plays nothing itself: hand its stream URL to a player (parole, vlc).
# No DRM: sites protected by Widevine (Netflix and the like) are not supported.
VERSION=2026.12.12
TARBALL=https://files.pythonhosted.org/packages/c8/b0/648ddb4e9c0a03af66f85e363f8034def1ca281c48e73118238e00676299/yt_dlp-2026.12.12-py3-none-any.whl
SHA256=76b13e5485f34841bf10807be1103bb9d8e0551c0aef9aedbfd0e8eb69d9d974
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
