# lcov 2.6

> Front end to gcov coverage data: tracefile tools (lcov, geninfo) and HTML reports (genhtml)

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/linux-test-project/lcov/releases/download/v2.6/lcov-2.6.tar.gz |
| SHA-256 | `67a45db99b8ef0260c3fac9a2e3749fd8fa350a15e235dd3c29b356d97755c75` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`perl`](../perl/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_lcov`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `lcov` (programs, shared libraries, run-time data) and `lcov-dev` (headers, pkg-config/CMake files, static libraries; needs `lcov`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`lcov`](https://openqnx.github.io/oss/package/x86_64/lcov.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/lcov.html)) · [`lcov-dev`](https://openqnx.github.io/oss/package/x86_64/lcov-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/lcov-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add lcov` (dependencies come along); one version: `apk add lcov=<version>` | `apk del lcov` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install lcov` (dependencies first) | `oss-get remove lcov` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`lcov-dev` the same way, by its own name (`apk add lcov-dev`, `oss-get install lcov-dev`, by hand with its own file and list `lcov-dev.list`); remove it before `lcov`, which it needs.

```sh
# on the QNX target, as root
apk add lcov lcov-dev
apk add qnx-test-lcov && /usr/local/bin/qnx-port-tests/test_lcov    # its on-target test, from tests-8.0.6-<arch>-l
apk del lcov lcov-dev qnx-test-lcov
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/lcov.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/lcov.list
rm var/lib/manual/lcov.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild lcov` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (2 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild perl
```

<details><summary>Full build chain (2)</summary>

[`libxcrypt`](../libxcrypt/) [`perl`](../perl/)
</details>

### 2. Get the upstream source

```bash
URL=https://github.com/linux-test-project/lcov/releases/download/v2.6/lcov-2.6.tar.gz
mkdir -p dist src/lcov
curl -fL -o dist/$(basename $URL) $URL
echo "67a45db99b8ef0260c3fac9a2e3749fd8fa350a15e235dd3c29b356d97755c75  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/lcov --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/lcov < ports/lcov/patches/0001-qnx-no-proc-self-stat.patch
```

**[`0001-qnx-no-proc-self-stat.patch`](patches/0001-qnx-no-proc-self-stat.patch)** — QNX: go on when the process size cannot be read from /proc

> Every worker that genhtml, geninfo and lcov fork for --parallel asks
> current_process_size() for the size of the parent. Without the optional
> Memory::Process module that is read from /proc/self/stat, a Linux file QNX
> does not have, and a failed open is reported as a "package" error, which is
> fatal by default ("ERROR: (package) unable to open: No such file or
> directory").
> Return 0 without the error instead. The size only feeds the memory throttle
> (--memory, memory_percentage), and init_parallel_params() already turns
> that off, with a message, when the size reads as 0.

Touches: `lib/lcovutil.pm` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/lcov; B=build/$QNX_ARCH/lcov; mkdir -p $B
```

```bash
do_configure() { mkdir -p "$B" && cp -a "$S/." "$B/"; }
```

```bash
do_build() { :; }
```

```bash
do_install() {
  local f
  touch "$B/doc" && \
  make -C "$B" install DESTDIR="$STAGE" PREFIX="$PREFIX" VERSION="$VERSION" RELEASE=0 LCOV_NO_XS=1 || return 1
  rm -rf "$STAGE$PREFIX/share/lcov/tests" "$STAGE$PREFIX/share/lcov/html"
  rm -f "$STAGE$PREFIX/bin/perl2lcov" "$STAGE$PREFIX/bin/genpng" \
        "$STAGE$PREFIX/share/man/man1/perl2lcov.1" "$STAGE$PREFIX/share/man/man1/genpng.1"
  for f in "$STAGE$PREFIX"/bin/* "$STAGE$PREFIX"/share/lcov/support-scripts/*; do
    [ -f "$f" ] || continue
    sed -i -e "1s|^#! */usr/bin/env perl\$|#!$PREFIX/bin/perl|" \
           -e "1s|^#! */usr/bin/env python3\$|#!$PREFIX/bin/python3|" "$f" || return 1
  done
  # Every tool must have come out with the release's version string.
  grep -q "^our \$VERSION = \"$VERSION-0\";" "$STAGE$PREFIX/lib/lcov/lcovutil.pm" || { echo "lcovutil.pm: unexpected version"; return 1; }
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- lcov: LCOV, the front end to gcov coverage data: lcov and geninfo collect and combine coverage data into tracefiles (.info), genhtml renders them as an HTML report with annotated source; gendesc and the *2lcov converters (LLVM, Python, Cobertura XML, JaCoCo, HTML) come along. Perl scripts and one module: nothing is compiled. "make install" as upstream, with: - VERSION/RELEASE given on the command line. The Makefile asks bin/get_version.sh, which runs "git describe" first -- inside a larger git work tree that would answer with that repository's tag; the release archive's own .version says 2.6 / 0. - the "doc" stamp touched: the release archive ships the generated man pages and HTML manual (docs/_build), so Sphinx is not run again. - LCOV_NO_XS=1: the optional C++ accelerator (lib/LcovUtil) is not built. Its Makefile.PL loads lcovutil.pm -- and with it DateTime, Capture::Tiny and Devel::StackTrace -- into the build machine's perl and probes the build machine's g++, neither of which fits a cross build. lcovutil.pm uses its pure Perl data containers when the extension is absent (the documented fallback: same results, slower on large data sets). After the install: - "#!/usr/bin/env perl|python3" becomes the target's interpreter, as in the other Perl and Python components (upstream's fix.pl leaves the env form alone on purpose); - share/lcov/tests (upstream's regression suite, 3.4 MB) is left out: it drives gcc, gcov, git and bash and is of use only in a source checkout; - share/lcov/html (the Sphinx-rendered HTML manual) is left out: it bundles third-party files under their own licences (jQuery, the Font Awesome, Lato and Roboto Slab fonts, the Sphinx theme) without their licence texts. The same manual is installed as man pages; - perl2lcov and genpng, with their man pages, are left out: perl2lcov needs Devel::Cover and genpng needs GD.pm, neither of which is packaged here, and without its module neither tool gets as far as --help. genhtml loads genpng for --frames (the overview image), so that one option is not usable. Patch 0001: --parallel works without Linux's /proc/self/stat. Run time: perl with Capture::Tiny, DateTime, Devel::StackTrace and Date::Parse (TimeDate); JSON::PP and the rest are part of perl. Optional, found at run time when used: a gcov for "lcov --capture" / geninfo (e.g. "--gcov-tool llvm-cov --gcov-tool gcov" with the llvm component; coverage data collected elsewhere needs none), python3 for py2lcov/xml2lcov and the spreadsheet script, git for the gitblame/gitdiff scripts, Memory::Process (not packaged) for the --memory limit of parallel runs. The system-wide configuration is read from $LCOV_HOME/etc/lcovrc only when LCOV_HOME is set; etc/lcovrc is upstream's commented sample.
- gzip: run for compressed tracefiles and between the processes of --parallel.
- The Makefile cleans example/ and tests/ and writes its stamp in the source directory: work on a copy.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH lcov`.

### 5. What it installs

58 files under `/usr/local`, 10 programs.

```
/usr/local/bin/gendesc
/usr/local/bin/genhtml
/usr/local/bin/geninfo
/usr/local/bin/html2lcov
/usr/local/bin/jacoco2lcov
/usr/local/bin/lcov
/usr/local/bin/llvm2lcov
/usr/local/bin/py2lcov
/usr/local/bin/xml2lcov
/usr/local/bin/xml2lcovutil.py
```

The complete list is `stage/<arch>/.manifest/lcov` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa lcov
ls dists/8.0/*/ | grep '^lcov-'
```

This writes `lcov-<ver>-r0.tar.gz` (run time) and `lcov-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add lcov
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/lcov-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/lcov-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_lcov`](../../tests/src/) links lcov the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-lcov`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-lcov
/usr/local/bin/qnx-port-tests/test_lcov
```

```
== lcov ==
  ok   ...
PASS lcov
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_lcov` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_lcov`](../../tests/src/) -- a program linked against lcov the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - … --version: 2.6-0
   - lcov --help lists its operations
   - genhtml --help
   - lcov --summary a.info
   - a: lines 62.5% (5 of 8)
   - a: functions 66.7% (2 of 3)
   - a: branches 50.0% (1 of 2)
   - no warnings
   - branch data is left out unless asked for
   - lcov -a a.info -a b.info -o m.info
   - merged: lines 75.0% (6 of 8)
   - merged: branches 100.0% (2 of 2)
   - merged line counts are the sums (5 5 5 5 1 4)
   - merged branch counts 1 and 4
   - merged function counts: add 5, sub 5, unused 0
   - two records in the merged file
   - --parallel 2 writes the same file
   - --list: calc.c 100% of 6 lines, 2 functions, 2 branches
   - --list: dead.c 0.0% of 2 lines, 1 function, no branches
   - --list: total row
   - --extract '*/calc.c': one file, 100.0% (6 of 6)
   - --remove '*/calc.c': dead.c is left, 0.0% (0 of 2)
   - --substitute rewrites the source paths
   - a gzip-compressed tracefile is read
   - --fail-under-lines 90 fails at 62.5% (rc …)
   - ... and 19 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lcov 2.6-r0 | ❌ FAIL | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/lcov-2.6-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lcov 2.6-r1 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/lcov-2.6-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lcov 2.6-r0 | ❌ FAIL | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/lcov-2.6-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | lcov 2.6-r1 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/lcov-2.6-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.6**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add lcov=<version>`), sources in `ported/lcov/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates lcov`; port one with `scripts/port-update lcov`.

<details><summary>recipe.sh</summary>

```bash
# lcov: LCOV, the front end to gcov coverage data: lcov and geninfo collect
# and combine coverage data into tracefiles (.info), genhtml renders them as
# an HTML report with annotated source; gendesc and the *2lcov converters
# (LLVM, Python, Cobertura XML, JaCoCo, HTML) come along.
#
# Perl scripts and one module: nothing is compiled. "make install" as
# upstream, with:
#  - VERSION/RELEASE given on the command line. The Makefile asks
#    bin/get_version.sh, which runs "git describe" first -- inside a larger
#    git work tree that would answer with that repository's tag; the release
#    archive's own .version says 2.6 / 0.
#  - the "doc" stamp touched: the release archive ships the generated man
#    pages and HTML manual (docs/_build), so Sphinx is not run again.
#  - LCOV_NO_XS=1: the optional C++ accelerator (lib/LcovUtil) is not built.
#    Its Makefile.PL loads lcovutil.pm -- and with it DateTime, Capture::Tiny
#    and Devel::StackTrace -- into the build machine's perl and probes the
#    build machine's g++, neither of which fits a cross build. lcovutil.pm
#    uses its pure Perl data containers when the extension is absent (the
#    documented fallback: same results, slower on large data sets).
# After the install:
#  - "#!/usr/bin/env perl|python3" becomes the target's interpreter, as in
#    the other Perl and Python components (upstream's fix.pl leaves the env
#    form alone on purpose);
#  - share/lcov/tests (upstream's regression suite, 3.4 MB) is left out: it
#    drives gcc, gcov, git and bash and is of use only in a source checkout;
#  - share/lcov/html (the Sphinx-rendered HTML manual) is left out: it
#    bundles third-party files under their own licences (jQuery, the Font
#    Awesome, Lato and Roboto Slab fonts, the Sphinx theme) without their
#    licence texts. The same manual is installed as man pages;
#  - perl2lcov and genpng, with their man pages, are left out: perl2lcov
#    needs Devel::Cover and genpng needs GD.pm, neither of which is packaged
#    here, and without its module neither tool gets as far as --help.
#    genhtml loads genpng for --frames (the overview image), so that one
#    option is not usable.
#
# Patch 0001: --parallel works without Linux's /proc/self/stat.
#
# Run time: perl with Capture::Tiny, DateTime, Devel::StackTrace and
# Date::Parse (TimeDate); JSON::PP and the rest are part of perl.
# Optional, found at run time when used: a gcov for "lcov --capture" /
# geninfo (e.g. "--gcov-tool llvm-cov --gcov-tool gcov" with the llvm
# component; coverage data collected elsewhere needs none), python3 for
# py2lcov/xml2lcov and the spreadsheet script, git
# for the gitblame/gitdiff scripts, Memory::Process (not packaged) for the
# --memory limit of parallel runs.
# The system-wide configuration is read from $LCOV_HOME/etc/lcovrc only when
# LCOV_HOME is set; etc/lcovrc is upstream's commented sample.
VERSION=2.6
TARBALL=https://github.com/linux-test-project/lcov/releases/download/v2.6/lcov-2.6.tar.gz
SHA256=67a45db99b8ef0260c3fac9a2e3749fd8fa350a15e235dd3c29b356d97755c75
DEPS="perl"
# gzip: run for compressed tracefiles and between the processes of --parallel.
RUNTIME_DEPS="perl perl-capture-tiny perl-datetime perl-devel-stacktrace perl-timedate gzip"
BUILDSYS=custom
# The Makefile cleans example/ and tests/ and writes its stamp in the source
# directory: work on a copy.
do_configure() { mkdir -p "$B" && cp -a "$S/." "$B/"; }
do_build() { :; }
do_install() {
  local f
  touch "$B/doc" && \
  make -C "$B" install DESTDIR="$STAGE" PREFIX="$PREFIX" VERSION="$VERSION" RELEASE=0 LCOV_NO_XS=1 || return 1
  rm -rf "$STAGE$PREFIX/share/lcov/tests" "$STAGE$PREFIX/share/lcov/html"
  rm -f "$STAGE$PREFIX/bin/perl2lcov" "$STAGE$PREFIX/bin/genpng" \
        "$STAGE$PREFIX/share/man/man1/perl2lcov.1" "$STAGE$PREFIX/share/man/man1/genpng.1"
  for f in "$STAGE$PREFIX"/bin/* "$STAGE$PREFIX"/share/lcov/support-scripts/*; do
    [ -f "$f" ] || continue
    sed -i -e "1s|^#! */usr/bin/env perl\$|#!$PREFIX/bin/perl|" \
           -e "1s|^#! */usr/bin/env python3\$|#!$PREFIX/bin/python3|" "$f" || return 1
  done
  # Every tool must have come out with the release's version string.
  grep -q "^our \$VERSION = \"$VERSION-0\";" "$STAGE$PREFIX/lib/lcov/lcovutil.pm" || { echo "lcovutil.pm: unexpected version"; return 1; }
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
