# cppcheck 2.23.1

> Static analysis of C and C++ code

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/cppcheck-opensource/cppcheck.git (tag `2.23.1`) |
| Build system | CMake |
| QNX patches | 0 |
| Build dependencies | [`pcre2`](../pcre2/) |
| Run-time dependencies | [`pcre2`](../pcre2/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_cppcheck`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `cppcheck` (programs, shared libraries, run-time data) and `cppcheck-dev` (headers, pkg-config/CMake files, static libraries; needs `cppcheck`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`cppcheck`](https://openqnx.github.io/oss/package/x86_64/cppcheck.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/cppcheck.html)) · [`cppcheck-dev`](https://openqnx.github.io/oss/package/x86_64/cppcheck-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/cppcheck-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add cppcheck` (dependencies come along); one version: `apk add cppcheck=<version>` | `apk del cppcheck` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install cppcheck` (dependencies first) | `oss-get remove cppcheck` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`cppcheck-dev` the same way, by its own name (`apk add cppcheck-dev`, `oss-get install cppcheck-dev`, by hand with its own file and list `cppcheck-dev.list`); remove it before `cppcheck`, which it needs.

```sh
# on the QNX target, as root
apk add cppcheck cppcheck-dev
apk add qnx-test-cppcheck && /usr/local/bin/qnx-port-tests/test_cppcheck    # its on-target test, from tests-8.0.6-<arch>
apk del cppcheck cppcheck-dev qnx-test-cppcheck
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/cppcheck.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/cppcheck.list
rm var/lib/manual/cppcheck.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild cppcheck` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (3 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild pcre2
```

<details><summary>Full build chain (3)</summary>

[`bzip2`](../bzip2/) [`pcre2`](../pcre2/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 2.23.1 --recurse-submodules --shallow-submodules \
    https://github.com/cppcheck-opensource/cppcheck.git src/cppcheck
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/cppcheck; B=build/$QNX_ARCH/cppcheck; mkdir -p $B
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  local d="$STAGE$PREFIX/share/man/man1"; install -d "$d"
  xsltproc --nonet --stringparam man.output.quietly 1 -o "$d/" \
    /usr/share/xml/docbook/stylesheet/docbook-xsl/manpages/docbook.xsl "$S/man/cppcheck.1.xml"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- cppcheck: static analysis of C and C++ code. The command line program; the window (Qt) is not built. The add-ons (MISRA, ...) are Python programs and need the python3 package, the analysis itself does not.
- FILESDIR: where the program looks for its library descriptions (cfg/) and add-ons. HAVE_RULES: --rule, with PCRE2. dmake, which regenerates upstream's plain makefile, is a program that would have to run on the build machine. Boost: only to speed containers up, and used unasked if it happens to be there.
- The manual page is DocBook. Not with upstream's "man" target: it wants the style sheet in another place than the build machine has it.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH cppcheck`.

### 5. What it installs

87 files under `/usr/local`, 2 programs.

```
/usr/local/bin/cppcheck
/usr/local/bin/cppcheck-htmlreport
```

The complete list is `stage/<arch>/.manifest/cppcheck` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa cppcheck
ls dists/8.0/*/ | grep '^cppcheck-'
```

This writes `cppcheck-<ver>-r0.tar.gz` (run time) and `cppcheck-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add cppcheck
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/cppcheck-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/cppcheck-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_cppcheck`](../../tests/src/) links cppcheck the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-cppcheck`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-cppcheck
/usr/local/bin/qnx-port-tests/test_cppcheck
```

```
== cppcheck ==
  ok   ...
PASS cppcheck
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_cppcheck` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_cppcheck`](../../tests/src/) -- a program linked against cppcheck the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version
   - --help
   - clean file
   - --error-exitcode
   - XML
   - library descriptions found
   - --rule
   - -j 2
   - MISRA add-on: octal constant

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cppcheck 2.23.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/cppcheck-2.23.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cppcheck 2.23.1-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/cppcheck-2.23.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cppcheck 2.23.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/cppcheck-2.23.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cppcheck 2.23.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/cppcheck-2.23.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.23.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add cppcheck=<version>`), sources in `ported/cppcheck/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates cppcheck`; port one with `scripts/port-update cppcheck`.

<details><summary>recipe.sh</summary>

```bash
# cppcheck: static analysis of C and C++ code. The command line program; the
# window (Qt) is not built. The add-ons (MISRA, ...) are Python programs and
# need the python3 package, the analysis itself does not.
VERSION=2.23.1; GIT=https://github.com/cppcheck-opensource/cppcheck.git; REF=2.23.1
DEPS="pcre2"
# FILESDIR: where the program looks for its library descriptions (cfg/) and
# add-ons. HAVE_RULES: --rule, with PCRE2. dmake, which regenerates upstream's
# plain makefile, is a program that would have to run on the build machine.
# Boost: only to speed containers up, and used unasked if it happens to be there.
CMAKE_ARGS_EXTRA=( -DBUILD_GUI=OFF -DBUILD_TESTS=OFF -DHAVE_RULES=ON -DDISABLE_DMAKE=ON -DUSE_BOOST=Off
                   -DFILESDIR="$PREFIX/share/cppcheck" )
# The manual page is DocBook. Not with upstream's "man" target: it wants the
# style sheet in another place than the build machine has it.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B"
  local d="$STAGE$PREFIX/share/man/man1"; install -d "$d"
  xsltproc --nonet --stringparam man.output.quietly 1 -o "$d/" \
    /usr/share/xml/docbook/stylesheet/docbook-xsl/manpages/docbook.xsl "$S/man/cppcheck.1.xml"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
