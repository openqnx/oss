# perl-html-parser 3.87

> HTML::Parser, an event-driven HTML parser for Perl (XS), with HTML::Entities and HTML::LinkExtor

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://cpan.metacpan.org/authors/id/O/OA/OALDERS/HTML-Parser-3.87.tar.gz |
| SHA-256 | `04342b30b3b1675041b28cfecb693a3d3a0c051587cc40b746a7f9a72a7e3b8a` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`perl`](../perl/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_perl_html`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `perl-html-parser` (programs, shared libraries, run-time data) and `perl-html-parser-dev` (headers, pkg-config/CMake files, static libraries; needs `perl-html-parser`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`perl-html-parser`](https://openqnx.github.io/oss/package/x86_64/perl-html-parser.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/perl-html-parser.html)) · [`perl-html-parser-dev`](https://openqnx.github.io/oss/package/x86_64/perl-html-parser-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/perl-html-parser-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add perl-html-parser` (dependencies come along); one version: `apk add perl-html-parser=<version>` | `apk del perl-html-parser` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install perl-html-parser` (dependencies first) | `oss-get remove perl-html-parser` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`perl-html-parser-dev` the same way, by its own name (`apk add perl-html-parser-dev`, `oss-get install perl-html-parser-dev`, by hand with its own file and list `perl-html-parser-dev.list`); remove it before `perl-html-parser`, which it needs.

```sh
# on the QNX target, as root
apk add perl-html-parser perl-html-parser-dev
apk add qnx-test-perl-html && /usr/local/bin/qnx-port-tests/test_perl_html    # its on-target test, from tests-8.0.6-<arch>-p
apk del perl-html-parser perl-html-parser-dev qnx-test-perl-html
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/perl-html-parser.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/perl-html-parser.list
rm var/lib/manual/perl-html-parser.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild perl-html-parser` performs exactly the same steps (2–5) in one command.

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
URL=https://cpan.metacpan.org/authors/id/O/OA/OALDERS/HTML-Parser-3.87.tar.gz
mkdir -p dist src/perl-html-parser
curl -fL -o dist/$(basename $URL) $URL
echo "04342b30b3b1675041b28cfecb693a3d3a0c051587cc40b746a7f9a72a7e3b8a  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/perl-html-parser --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/perl-html-parser; B=build/$QNX_ARCH/perl-html-parser; mkdir -p $B
```

```bash
do_configure() { qnx_perl_xs_configure; }
```

```bash
do_build() { qnx_perl_xs_make; }
```

```bash
do_install() { qnx_perl_xs_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- perl-html-parser: HTML::Parser, an event-driven HTML parser for Perl (XS), with HTML::Entities and HTML::LinkExtor.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH perl-html-parser`.

### 5. What it installs

15 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/perl-html-parser` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa perl-html-parser
ls dists/8.0/*/ | grep '^perl-html-parser-'
```

This writes `perl-html-parser-<ver>-r0.tar.gz` (run time) and `perl-html-parser-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add perl-html-parser
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/perl-html-parser-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/perl-html-parser-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_perl_html`](../../tests/src/) links perl-html-parser the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-perl-html`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-perl-html
/usr/local/bin/qnx-port-tests/test_perl_html
```

```
== perl-html-parser ==
  ok   ...
PASS perl-html-parser
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_perl_html` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_perl_html`](../../tests/src/) -- a program linked against perl-html-parser the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`.

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | perl-encode-locale 1.05-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/perl-encode-locale-1.05-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | perl-html-parser 3.86-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/perl-html-parser-3.86-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | perl-html-tagset 3.24-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/perl-html-tagset-3.24-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | perl-io-html 1.004-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/perl-io-html-1.004-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-html-parser 3.86-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/perl-html-parser-3.86-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-encode-locale 1.05-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/perl-encode-locale-1.05-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-html-parser 3.87-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/perl-html-parser-3.87-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-html-tagset 3.24-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/perl-html-tagset-3.24-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-io-html 1.004-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/perl-io-html-1.004-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-html-parser 3.87-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/perl-html-parser-3.87-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-html-tagset 3.24-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/perl-html-tagset-3.24-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-io-html 1.004-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/perl-io-html-1.004-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-encode-locale 1.05-r1 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/perl-encode-locale-1.05-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-encode-locale 1.05-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/perl-encode-locale-1.05-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-html-parser 3.87-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/perl-html-parser-3.87-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-html-tagset 3.24-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/perl-html-tagset-3.24-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-io-html 1.004-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/perl-io-html-1.004-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-encode-locale 1.05-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/perl-encode-locale-1.05-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-html-parser 3.87-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/perl-html-parser-3.87-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-html-tagset 3.24-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/perl-html-tagset-3.24-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-io-html 1.004-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/perl-io-html-1.004-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | perl-html-parser 3.86-r0 | ✅ PASS | 2026-11-04 | [log](../../tests/logs/x86_64/perl-html-parser-3.86-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | perl-encode-locale 1.05-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/perl-encode-locale-1.05-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | perl-html-tagset 3.24-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/perl-html-tagset-3.24-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | perl-io-html 1.004-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/perl-io-html-1.004-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-html-parser 3.86-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/perl-html-parser-3.86-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-encode-locale 1.05-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/perl-encode-locale-1.05-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-html-parser 3.87-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/perl-html-parser-3.87-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-html-tagset 3.24-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/perl-html-tagset-3.24-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-io-html 1.004-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/perl-io-html-1.004-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-html-parser 3.87-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/perl-html-parser-3.87-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-html-tagset 3.24-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/perl-html-tagset-3.24-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-io-html 1.004-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/perl-io-html-1.004-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-encode-locale 1.05-r1 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/x86_64/perl-encode-locale-1.05-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-encode-locale 1.05-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/perl-encode-locale-1.05-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-html-parser 3.87-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/perl-html-parser-3.87-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-html-tagset 3.24-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/perl-html-tagset-3.24-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-io-html 1.004-r2 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/perl-io-html-1.004-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-encode-locale 1.05-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/perl-encode-locale-1.05-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-html-parser 3.87-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/perl-html-parser-3.87-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-html-tagset 3.24-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/perl-html-tagset-3.24-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perl-io-html 1.004-r3 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/perl-io-html-1.004-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.87**. Kept from earlier: `3.86` ([recipe and patches](versions/3.86/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add perl-html-parser=<version>`), sources in `ported/perl-html-parser/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates perl-html-parser`; port one with `scripts/port-update perl-html-parser`.

<details><summary>recipe.sh</summary>

```bash
# perl-html-parser: HTML::Parser, an event-driven HTML parser for Perl (XS), with HTML::Entities and HTML::LinkExtor.
VERSION=3.87
TARBALL=https://cpan.metacpan.org/authors/id/O/OA/OALDERS/HTML-Parser-3.87.tar.gz
SHA256=04342b30b3b1675041b28cfecb693a3d3a0c051587cc40b746a7f9a72a7e3b8a
DEPS="perl"
RUNTIME_DEPS="perl perl-html-tagset perl-http-message perl-uri"
BUILDSYS=custom
source "$WS/scripts/lib/perl-module.sh"
do_configure() { qnx_perl_xs_configure; }
do_build() { qnx_perl_xs_make; }
do_install() { qnx_perl_xs_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
