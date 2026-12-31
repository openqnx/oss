# sed 4.10

> GNU sed, the stream editor

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://ftp.gnu.org/gnu/sed/sed-4.10.tar.xz |
| SHA-256 | `b8e72182b2ec96a3574e2998c47b7aaa64cc20ce000d8e9ac313cc07cecf28c7` |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_sed`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `sed` (programs, shared libraries, run-time data) and `sed-dev` (headers, pkg-config/CMake files, static libraries; needs `sed`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`sed`](https://openqnx.github.io/oss/package/x86_64/sed.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sed.html)) · [`sed-dev`](https://openqnx.github.io/oss/package/x86_64/sed-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/sed-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add sed` (dependencies come along); one version: `apk add sed=<version>` | `apk del sed` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install sed` (dependencies first) | `oss-get remove sed` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`sed-dev` the same way, by its own name (`apk add sed-dev`, `oss-get install sed-dev`, by hand with its own file and list `sed-dev.list`); remove it before `sed`, which it needs.

```sh
# on the QNX target, as root
apk add sed sed-dev
apk add qnx-test-sed && /usr/local/bin/qnx-port-tests/test_sed    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del sed sed-dev qnx-test-sed
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/sed.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/sed.list
rm var/lib/manual/sed.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild sed` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

No other component has to be built first.

### 2. Get the upstream source

```bash
URL=https://ftp.gnu.org/gnu/sed/sed-4.10.tar.xz
mkdir -p dist src/sed
curl -fL -o dist/$(basename $URL) $URL
echo "b8e72182b2ec96a3574e2998c47b7aaa64cc20ce000d8e9ac313cc07cecf28c7  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/sed --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/sed && cd build/$QNX_ARCH/sed
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
gl_cv_func_mbrtowc_C_locale_sans_EILSEQ=yes \
gl_cv_func_mbrtoc32_C_locale_sans_EILSEQ=yes \
gl_cv_func_getcwd_null=yes \
gl_cv_func_getcwd_path_max=yes \
$OLDPWD/src/sed/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --disable-nls \
    --without-selinux \
    --disable-acl
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- GNU sed. The SDP has its own sed; this one installs in /usr/local/bin and offers the GNU extensions scripts written on Linux expect (-i, -E, -z, \+ \? \|, the e/F/W/z commands).
- A cross build cannot run gnulib's getcwd() probes and then replaces getcwd() with an implementation that walks ".." with openat(), which QNX refuses (ENOTDIR): every relative name failed with "Not a directory". QNX's own getcwd() is fine, getcwd(NULL, 0) included (hazard 102). In QNX the "C" locale is UTF-8 too (MB_CUR_MAX 6). configure guesses, when cross-compiling, that mbrtowc() needs the replacement that takes each byte of the C locale as a character; with it a regular expression with a character outside ASCII matched nothing.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH sed`.

### 5. What it installs

3 files under `/usr/local`, 1 programs.

```
/usr/local/bin/sed
```

The complete list is `stage/<arch>/.manifest/sed` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa sed
ls dists/8.0/*/ | grep '^sed-'
```

This writes `sed-<ver>-r0.tar.gz` (run time) and `sed-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add sed
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/sed-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/sed-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_sed`](../../tests/src/) links sed the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-sed`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-sed
/usr/local/bin/qnx-port-tests/test_sed
```

```
== sed ==
  ok   ...
PASS sed
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_sed` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_sed`](../../tests/src/) -- a program linked against sed the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`.

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sed 4.10-r0 | ✅ PASS | 2026-12-02 | [log](../../tests/logs/8.0.6/aarch64le/sed-4.10-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sed 4.10-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/sed-4.10-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sed 4.10-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/sed-4.10-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sed 4.10-r0 | ✅ PASS | 2026-12-02 | [log](../../tests/logs/8.0.6/x86_64/sed-4.10-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sed 4.10-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/sed-4.10-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | sed 4.10-r2 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/sed-4.10-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.10**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add sed=<version>`), sources in `ported/sed/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates sed`; port one with `scripts/port-update sed`.

<details><summary>recipe.sh</summary>

```bash
# GNU sed. The SDP has its own sed; this one installs in
# /usr/local/bin and offers the GNU extensions scripts written on Linux
# expect (-i, -E, -z, \+ \? \|, the e/F/W/z commands).
VERSION=4.10
TARBALL=https://ftp.gnu.org/gnu/sed/sed-4.10.tar.xz
SHA256=b8e72182b2ec96a3574e2998c47b7aaa64cc20ce000d8e9ac313cc07cecf28c7
DEPS=""
BUILDSYS=autotools
CONF_ARGS_EXTRA=( --disable-nls --without-selinux --disable-acl )
# A cross build cannot run gnulib's getcwd() probes and then replaces getcwd()
# with an implementation that walks ".." with openat(), which QNX refuses
# (ENOTDIR): every relative name failed with "Not a directory". QNX's own
# getcwd() is fine, getcwd(NULL, 0) included (hazard 102).
# In QNX the "C" locale is UTF-8 too (MB_CUR_MAX 6). configure guesses, when
# cross-compiling, that mbrtowc() needs the replacement that takes each byte of
# the C locale as a character; with it a regular expression with a character
# outside ASCII matched nothing.
CONF_ENV=( gl_cv_func_mbrtowc_C_locale_sans_EILSEQ=yes gl_cv_func_mbrtoc32_C_locale_sans_EILSEQ=yes
  gl_cv_func_getcwd_null=yes gl_cv_func_getcwd_path_max=yes )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
