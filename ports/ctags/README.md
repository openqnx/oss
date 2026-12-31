# ctags 6.2.1

> Index of the definitions in source code, for editors (Universal Ctags)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/universal-ctags/ctags/releases/download/v6.2.1/universal-ctags-6.2.1.tar.gz |
| SHA-256 | `2c63efe9e0e083dc50e6fdd8c5414781cc8873d8c8940cf553c01870ed962f8c` |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | [`libxml2`](../libxml2/) [`jansson`](../jansson/) [`libyaml`](../libyaml/) [`pcre2`](../pcre2/) [`libiconv`](../libiconv/) |
| Run-time dependencies | [`jansson`](../jansson/) [`libiconv`](../libiconv/) [`libxml2`](../libxml2/) [`libyaml`](../libyaml/) [`pcre2`](../pcre2/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_ctags`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `ctags` (programs, shared libraries, run-time data) and `ctags-dev` (headers, pkg-config/CMake files, static libraries; needs `ctags`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`ctags`](https://openqnx.github.io/oss/package/x86_64/ctags.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ctags.html)) · [`ctags-dev`](https://openqnx.github.io/oss/package/x86_64/ctags-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ctags-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add ctags` (dependencies come along); one version: `apk add ctags=<version>` | `apk del ctags` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install ctags` (dependencies first) | `oss-get remove ctags` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`ctags-dev` the same way, by its own name (`apk add ctags-dev`, `oss-get install ctags-dev`, by hand with its own file and list `ctags-dev.list`); remove it before `ctags`, which it needs.

```sh
# on the QNX target, as root
apk add ctags ctags-dev
apk add qnx-test-ctags && /usr/local/bin/qnx-port-tests/test_ctags    # its on-target test, from tests-8.0.6-<arch>
apk del ctags ctags-dev qnx-test-ctags
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/ctags.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/ctags.list
rm var/lib/manual/ctags.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild ctags` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (19 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild libxml2 jansson libyaml pcre2 libiconv
```

<details><summary>Full build chain (19)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`jansson`](../jansson/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`libxml2`](../libxml2/) [`libyaml`](../libyaml/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://github.com/universal-ctags/ctags/releases/download/v6.2.1/universal-ctags-6.2.1.tar.gz
mkdir -p dist src/ctags
curl -fL -o dist/$(basename $URL) $URL
echo "2c63efe9e0e083dc50e6fdd8c5414781cc8873d8c8940cf553c01870ed962f8c  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/ctags --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

```bash
mkdir -p build/$QNX_ARCH/ctags && cd build/$QNX_ARCH/ctags
CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" CXX="q++ -V${QCC_TARGET}_cxx -D_QNX_SOURCE" \
CPP="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc -E" \
CPPFLAGS="-D_QNX_SOURCE -I$STAGE/usr/local/include -I$QNX_TARGET/usr/include" \
CFLAGS="$CPPFLAGS" CXXFLAGS="$CPPFLAGS" \
LDFLAGS="-L$STAGE/usr/local/lib -Wl,-rpath-link,$STAGE/usr/local/lib \
         -lsocket -lm -leventfd -lepoll -lsignalfd -ltimerfd -lfsnotify" \
CC_FOR_BUILD=gcc \
LIBYAML_LIBS=-lyaml \
LIBYAML_CFLAGS="-I$STAGE$PREFIX/include" \
$OLDPWD/src/ctags/configure --host=$QNX_TRIPLE --prefix=/usr/local \
    --disable-seccomp \
    --enable-tmpdir=/tmp
make -j$(nproc)
make DESTDIR=$STAGE install
cd -
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- ctags: Universal Ctags, the maintained continuation of Exuberant Ctags: indexes the definitions in source files of some 150 languages for editors (vim, emacs, ...). readtags looks names up in the index; optscript is the interpreter of the language option files can use. emacs brings its own etags; this package does not install one ("ctags -e" writes the emacs format).
- The release archive: it has the generated parsers and manual pages.
- seccomp (the sandbox of --_interactive) is Linux's. The directory for temporary files is otherwise taken from the environment of the build.
- libyaml is installed without a pkg-config file.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH ctags`.

### 5. What it installs

46 files under `/usr/local`, 3 programs.

```
/usr/local/bin/ctags
/usr/local/bin/optscript
/usr/local/bin/readtags
```

The complete list is `stage/<arch>/.manifest/ctags` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa ctags
ls dists/8.0/*/ | grep '^ctags-'
```

This writes `ctags-<ver>-r0.tar.gz` (run time) and `ctags-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add ctags
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/ctags-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/ctags-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_ctags`](../../tests/src/) links ctags the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-ctags`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-ctags
/usr/local/bin/qnx-port-tests/test_ctags
```

```
== ctags ==
  ok   ...
PASS ctags
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_ctags` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_ctags`](../../tests/src/) -- a program linked against ctags the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version
   - --help
   - feature …
   - … is a … in line …
   - JSON object member
   - JSON output
   - regular expression parser
   - the same with PCRE2
   - readtags

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ctags 6.2.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/ctags-6.2.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ctags 6.2.1-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/ctags-6.2.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ctags 6.2.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/ctags-6.2.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ctags 6.2.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/ctags-6.2.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **6.2.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add ctags=<version>`), sources in `ported/ctags/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates ctags`; port one with `scripts/port-update ctags`.

<details><summary>recipe.sh</summary>

```bash
# ctags: Universal Ctags, the maintained continuation of Exuberant Ctags:
# indexes the definitions in source files of some 150 languages for editors
# (vim, emacs, ...). readtags looks names up in the index; optscript is the
# interpreter of the language option files can use.
# emacs brings its own etags; this package does not install one ("ctags -e"
# writes the emacs format).
VERSION=6.2.1
# The release archive: it has the generated parsers and manual pages.
TARBALL=https://github.com/universal-ctags/ctags/releases/download/v6.2.1/universal-ctags-6.2.1.tar.gz
SHA256=2c63efe9e0e083dc50e6fdd8c5414781cc8873d8c8940cf553c01870ed962f8c
DEPS="libxml2 jansson libyaml pcre2 libiconv"
BUILDSYS=autotools
# seccomp (the sandbox of --_interactive) is Linux's. The directory for
# temporary files is otherwise taken from the environment of the build.
CONF_ARGS_EXTRA=( --disable-seccomp --enable-tmpdir=/tmp )
# libyaml is installed without a pkg-config file.
CONF_ENV=( CC_FOR_BUILD=gcc LIBYAML_LIBS=-lyaml LIBYAML_CFLAGS="-I$STAGE$PREFIX/include" )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
