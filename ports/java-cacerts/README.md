# java-cacerts 1.1

> Java trust store (JKS cacerts) of the Mozilla CA certificates from ca-certificates

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | see recipe.sh |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`ca-certificates`](../ca-certificates/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_java_cacerts`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `java-cacerts`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`java-cacerts`](https://openqnx.github.io/oss/package/x86_64/java-cacerts.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/java-cacerts.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add java-cacerts` (dependencies come along); one version: `apk add java-cacerts=<version>` | `apk del java-cacerts` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install java-cacerts` (dependencies first) | `oss-get remove java-cacerts` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-java-cacerts && /usr/local/bin/qnx-port-tests/test_java_cacerts    # its on-target test, from tests-8.0.6-<arch>
apk del java-cacerts qnx-test-java-cacerts
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/java-cacerts.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/java-cacerts.list
rm var/lib/manual/java-cacerts.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild java-cacerts` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (1 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild ca-certificates
```

### 2. Get the upstream source

Fetched by the recipe's `do_fetch` hook:

```bash
do_fetch() { mkdir -p "$SRCROOT" && cp "$WS/ports/java-cacerts/mkjks.py" "$SRCROOT/"; }
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/java-cacerts; B=build/$QNX_ARCH/java-cacerts; mkdir -p $B
```

```bash
do_build() {
  local pem="$STAGE_SYSROOT$PREFIX/ssl/cert.pem" when
  [ -f "$pem" ] || { echo "no $PREFIX/ssl/cert.pem in staging: build ca-certificates first"; return 1; }
  when=$(sed -n 's/^## Certificate data from Mozilla as of: //p' "$pem" | head -n1)
  when=$(date -u -d "$when" +%s) || return 1
  mkdir -p "$B" && python3 -I "$S/mkjks.py" "$pem" "$B/cacerts" "$when"
}
```

```bash
do_install() {
  install -d "$STAGE$PREFIX/etc/ssl/certs/java" && \
  install -m644 "$B/cacerts" "$STAGE$PREFIX/etc/ssl/certs/java/cacerts"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- java-cacerts: the Java trust store, /usr/local/etc/ssl/certs/java/cacerts -- a JKS keystore (password "changeit", as the JDK's own) of the CA certificates the ca-certificates component installs, so Java's TLS (HTTPS, LDAPS) can verify servers. A JDK links its lib/security/cacerts here (openjdk25 does). Follows QNX's own package (qnx-ports/aports, extra/java-cacerts 1.1, the one oss.qnx.com ships) in what it makes and where; QNX's makes the keystore on the target with p11-kit's `trust extract --format=java-cacerts`, from a ca-certificates update hook. This tree's p11-kit is built without its trust module and tool, and its ca-certificates is the curl/Mozilla bundle without update hooks, so the keystore is written here at build time from that bundle (mkjks.py: the JDK's JKS format, aliases from the bundle's titles, its timestamp the bundle's "as of" date, so the same bundle gives the same file). A new ca-certificates means rebuilding this component. No upstream source.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH java-cacerts`.

### 5. What it installs

1 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/java-cacerts` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa java-cacerts
ls dists/8.0/*/ | grep '^java-cacerts-'
```

This writes `java-cacerts-<ver>-r0.tar.gz` (run time) and `java-cacerts-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add java-cacerts
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/java-cacerts-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/java-cacerts-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_java_cacerts`](../../tests/src/) links java-cacerts the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-java-cacerts`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-java-cacerts
/usr/local/bin/qnx-port-tests/test_java_cacerts
```

```
== java-cacerts ==
  ok   ...
PASS java-cacerts
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_java_cacerts` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_java_cacerts`](../../tests/src/) -- a program linked against java-cacerts the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:


Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | java-cacerts 1.1-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/aarch64le/java-cacerts-1.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | java-cacerts 1.1-r0 | ✅ PASS | 2026-12-07 | [log](../../tests/logs/8.0.6/x86_64/java-cacerts-1.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add java-cacerts=<version>`), sources in `ported/java-cacerts/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates java-cacerts`; port one with `scripts/port-update java-cacerts`.

<details><summary>recipe.sh</summary>

```bash
# java-cacerts: the Java trust store, /usr/local/etc/ssl/certs/java/cacerts --
# a JKS keystore (password "changeit", as the JDK's own) of the CA certificates
# the ca-certificates component installs, so Java's TLS (HTTPS, LDAPS) can
# verify servers. A JDK links its lib/security/cacerts here (openjdk25 does).
# Follows QNX's own package (qnx-ports/aports, extra/java-cacerts 1.1, the one
# oss.qnx.com ships) in what it makes and where; QNX's makes the keystore on the
# target with p11-kit's `trust extract --format=java-cacerts`, from a
# ca-certificates update hook. This tree's p11-kit is built without its trust
# module and tool, and its ca-certificates is the curl/Mozilla bundle without
# update hooks, so the keystore is written here at build time from that bundle
# (mkjks.py: the JDK's JKS format, aliases from the bundle's titles, its
# timestamp the bundle's "as of" date, so the same bundle gives the same file).
# A new ca-certificates means rebuilding this component. No upstream source.
VERSION=1.1
DEPS="ca-certificates"
BUILDSYS=custom
do_fetch() { mkdir -p "$SRCROOT" && cp "$WS/ports/java-cacerts/mkjks.py" "$SRCROOT/"; }
do_build() {
  local pem="$STAGE_SYSROOT$PREFIX/ssl/cert.pem" when
  [ -f "$pem" ] || { echo "no $PREFIX/ssl/cert.pem in staging: build ca-certificates first"; return 1; }
  when=$(sed -n 's/^## Certificate data from Mozilla as of: //p' "$pem" | head -n1)
  when=$(date -u -d "$when" +%s) || return 1
  mkdir -p "$B" && python3 -I "$S/mkjks.py" "$pem" "$B/cacerts" "$when"
}
do_install() {
  install -d "$STAGE$PREFIX/etc/ssl/certs/java" && \
  install -m644 "$B/cacerts" "$STAGE$PREFIX/etc/ssl/certs/java/cacerts"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
