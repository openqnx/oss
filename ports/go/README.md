# go 1.27.5

> Go 1.27.5 programming language toolchain (go, gofmt, compiler and linker, standard library source) for QNX OS 8.0

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | see recipe.sh |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_go`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `go` (programs, shared libraries, run-time data) and `go-dev` (headers, pkg-config/CMake files, static libraries; needs `go`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`go`](https://openqnx.github.io/oss/package/x86_64/go.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/go.html)) · [`go-dev`](https://openqnx.github.io/oss/package/x86_64/go-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/go-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add go` (dependencies come along); one version: `apk add go=<version>` | `apk del go` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install go` (dependencies first) | `oss-get remove go` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`go-dev` the same way, by its own name (`apk add go-dev`, `oss-get install go-dev`, by hand with its own file and list `go-dev.list`); remove it before `go`, which it needs.

```sh
# on the QNX target, as root
apk add go go-dev
apk add qnx-test-go && /usr/local/bin/qnx-port-tests/test_go    # its on-target test, from tests-8.0.6-<arch>-g
apk del go go-dev qnx-test-go
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/go.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/go.list
rm var/lib/manual/go.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild go` performs exactly the same steps (2–5) in one command.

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

Fetched by the recipe's `do_fetch` hook:

```bash
do_fetch() {
  mkdir -p "$SRCROOT" && echo "Go $VERSION with the patches of ports/go-cross: the source of the go-cross toolchain (hosttools/go-qnx/src)" > "$SRCROOT/SOURCE"
}
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/go; B=build/$QNX_ARCH/go; mkdir -p $B
```

```bash
do_configure() { _go_host; }
```

```bash
do_build() {
  local out="$B/out" t
  mkdir -p "$out/cmd" "$out/selftest" "$B/home" "$B/tmp" || return 1
  # Every command of the distribution (go, gofmt and the tools in pkg/tool), with the
  # options of a release build (toolenv in cmd/dist/build.go): no cgo, -trimpath, no
  # DWARF from the linker (-w) or the compiler (-dwarf=false for the cmd packages).
  ( cd "$GOQNX/src/cmd" && _go build -trimpath -ldflags=-w '-gcflags=cmd/...=-dwarf=false' -o "$out/cmd/" cmd/... ) || return 1
  for t in go gofmt $(ls "$GOQNX/pkg/tool/linux_amd64"); do
    [ -f "$out/cmd/$t" ] || { echo "!! $t was not built for qnx/$(_goarch)"; return 1; }
  done
  _go_elf "$out/cmd/go" && _go_elf "$out/cmd/compile" && _go_elf "$out/cmd/link" || return 1
  for t in "$out"/cmd/*; do
    ! LC_ALL=C readelf -S -W "$t" | grep -q '\.debug_' || { echo "!! $(basename "$t") has DWARF: not built as a release"; return 1; }
  done
  # The source to be installed is complete for the target: every package of the
  # standard library compiles from it (nothing is kept; the target compiles its own).
  ( cd "$GOQNX/src" && _go build std ) || { echo "!! go build std fails for qnx/$(_goarch)"; return 1; }
  echo "-- std: every package builds for qnx/$(_goarch)"
  # What the cross toolchain makes for a target, as a user builds it (DWARF kept):
  # pure Go, and C with Go through qcc.
  for t in hello httpcheck certcheck; do
    _go build -trimpath -o "$out/selftest/$t" "$WS/ports/go/files/selftest/$t.go" && _go_elf "$out/selftest/$t" || return 1
  done
  GO_CGO=1 _go build -trimpath -o "$out/selftest/cgohello" "$WS/ports/go/files/selftest/cgohello.go" \
    && _go_elf "$out/selftest/cgohello" || return 1
}
```

```bash
do_install() {
  local G="$STAGE$PREFIX/lib/go" out="$B/out" t f
  install -d "$G/bin" "$G/pkg/tool/qnx_$(_goarch)" "$G/misc/qnx-selftest" "$STAGE$PREFIX/bin" || return 1
  # The GOROOT: the source the commands compile the standard library from (with the
  # files make.bash generated in it), the time zone and other data, C headers for
  # assembly, the defaults and the license.
  cp -a "$GOQNX/src" "$GOQNX/lib" "$G/" && install -d "$G/pkg" && cp -a "$GOQNX/pkg/include" "$G/pkg/" || return 1
  # the test input of the standard library (see above)
  find "$G/src" -type d -name testdata -prune -exec rm -rf {} + || return 1
  t=$(find "$G/src" "$G/lib" "$G/pkg/include" -type f -size +3c | while IFS= read -r f; do
    [ "$(head -c4 "$f" | od -An -tx1 | tr -d ' ')" = 7f454c46 ] && echo "$f"; done)
  [ -z "$t" ] || { echo "!! programs or libraries of other systems in the source to install:"; echo "$t"; return 1; }
  # what build-go-cross.sh leaves out of the source must not come back
  t=$(find "$G/src/runtime/race" "$G/src/crypto/internal/boring" -name '*.syso'; ls -d "$G/src/crypto/internal/cryptotest/wycheproof/_schema" 2>/dev/null)
  [ -z "$t" ] || { echo "!! in the source to install, but not for QNX:"; echo "$t"; return 1; }
  install -m644 "$GOQNX/go.env" "$GOQNX/VERSION" "$GOQNX/LICENSE" "$GOQNX/PATENTS" "$G/" || return 1
  install -m755 "$out/cmd/go" "$out/cmd/gofmt" "$G/bin/" || return 1
  for t in $(ls "$GOQNX/pkg/tool/linux_amd64"); do
    install -m755 "$out/cmd/$t" "$G/pkg/tool/qnx_$(_goarch)/" || return 1
  done
  # go finds its GOROOT from where its program is, through these links too
  ln -sfn ../lib/go/bin/go "$STAGE$PREFIX/bin/go" && ln -sfn ../lib/go/bin/gofmt "$STAGE$PREFIX/bin/gofmt" || return 1
  install -m755 "$out/selftest/hello" "$out/selftest/httpcheck" "$out/selftest/certcheck" "$out/selftest/cgohello" "$G/misc/qnx-selftest/" || return 1
  install -m644 "$WS/ports/go/files/selftest"/*.go "$G/misc/qnx-selftest/"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Go 1.27.5 on QNX: the go command with its compiler, assembler and linker, gofmt and the standard library's source, in /usr/local/lib/go (a GOROOT; bin/go and bin/gofmt link to it). GOOS is "qnx", GOARCH amd64 (x86_64) or arm64 (aarch64le). Go has no QNX port of its own. The source is Go 1.27.5 with the patches of the go-cross component (ports/go-cross/patches): 0001 is the port published as github.com/krishnakumar-101/go-on-qnx (Go's BSD-3-Clause license, proposed to Go as golang/go#83946), taken unchanged; 0002 adds this repository's CA bundle to the places crypto/x509 looks in. Go calls QNX only through libc.so.6 and libsocket.so.4, and its own linker writes the QNX executable (program interpreter /usr/lib/ldqnx-64.so.2): - "go build", "go run", "go test", "go vet" of pure Go code work on the target with nothing else installed -- no C compiler is involved; - code with C in it (cgo) is linked by qcc, on the target only where a QNX compiler is installed (CGO_ENABLED is on by default exactly when go finds its C compiler); the optional ionotify()/pulse network poller (-tags=qnxpulse) needs cgo too; - the race detector, -buildmode=plugin/c-shared and -msan/-asan are not part of the port; golang.org/x/sys/unix has no QNX files, so modules that need it do not build as they are. Modules are downloaded over HTTPS into $HOME/go (the build cache is $HOME/.cache/go-build). The servers are verified with the CA bundle of the ca-certificates component, /usr/local/ssl/cert.pem: a run-time dependency. git is optional and not a dependency: go runs it only for modules it fetches straight from a repository (GOPROXY=direct, GOPRIVATE) instead of from the module proxy. Go is written in Go and cross-compiles itself: the commands are built here on the build machine by the Linux-hosted Go of the same patched source, the go-cross component (hosttools/go-qnx). When that is not there, it is unpacked from dist/go-qnx-1.27.5-r0-linux-x86_64.tar.xz, or first built by ports/go-cross/files/build-go-cross.sh with Go's official Linux binary as the bootstrap compiler (GO_BOOT_URL, checked against GO_BOOT_SHA256; or GOROOT_BOOTSTRAP). A toolchain of another Go version, or built with other patches or another build-go-cross.sh than the ones in ports/go-cross, is built again (.qnx-build-id). This component has no source tree of its own: what it installs as the GOROOT's src is the toolchain's patched source, with the files Go's build generated in it and without what build-go-cross.sh leaves out: the prebuilt objects of the race detector and of BoringCrypto (*.syso for other systems; neither exists for QNX) and the generator of one test's data tables (crypto/internal/cryptotest/wycheproof/_schema). The testdata directories (input of the standard library's own tests, about 33 MB) are left out of the package: some hold programs and libraries of other systems, and a shared library among them (debug/elf, libtiffxx.so.6) would be taken for one that this package provides. Nothing that is built needs them ("go build", "go vet" and "go test" of any other code work); only the standard library's own tests that read them fail (and with them "go vet std", which also checks the tests). The build checks that the whole standard library compiles for the target from that source ("go build std"). The commands are built with the options Go's own build uses for a release (cmd/dist: no cgo, GOFLAGS=-trimpath -ldflags=-w -gcflags=cmd/...=-dwarf=false), so they carry neither the build directory nor DWARF debug information. Four small programs are cross-compiled along with them and installed in lib/go/misc/qnx-selftest (hello, httpcheck: net/http over loopback, certcheck: the CA certificates crypto/x509 trusts, cgohello: C and Go calling each other, linked by qcc): what the cross toolchain makes, to run on a target. License: Go is BSD-3-Clause (LICENSE, PATENTS). The installed source includes the modules Go vendors (src/vendor, src/cmd/vendor): golang.org/x/*, github.com/ianlancetaylor/demangle and rsc.io/markdown are BSD-3-Clause, github.com/google/pprof (the source of "go tool pprof") is Apache-2.0.
- data read at run time, which no NEEDED entry shows (see above)
- The Linux-hosted Go with the QNX ports: of this version, built with exactly the patches and the build script of ports/go-cross (build-go-cross.sh writes the same fingerprint into the toolchain as .qnx-build-id).
- The Go command for the target (GO_CGO=1: with cgo). The build environment's CC, CFLAGS, LDFLAGS ... are for C projects: Go must not see them (it would take CC for cgo), and go's cache, module path and telemetry files stay in the build directory.
- $1: a program built for the target -- the right machine, QNX's program interpreter
- No source of its own (see above): a note of where the installed source comes from (an empty tree is a failed fetch).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH go`.

### 5. What it installs

7875 files under `/usr/local`, 2 programs.

```
/usr/local/bin/go
/usr/local/bin/gofmt
```

The complete list is `stage/<arch>/.manifest/go` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa go
ls dists/8.0/*/ | grep '^go-'
```

This writes `go-<ver>-r0.tar.gz` (run time) and `go-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add go
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/go-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/go-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_go`](../../tests/src/) links go the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-go`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-go
/usr/local/bin/qnx-port-tests/test_go
```

```
== go ==
  ok   ...
PASS go
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_go` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_go`](../../tests/src/) -- a program linked against go the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - go env GOROOT (…) has the QNX runtime source and the compiler
   - go tool dist list -broken names qnx/…
   - LICENSE installed
   - cross-built hello: …
   - cross-built httpcheck: net/http over loopback, $(echo
   - cross-built cgohello (cgo, linked by qcc): C and Go call each other
   - the installed crypto/x509 source names /usr/local/ssl/cert.pem and /usr/local/ssl/certs
   - certcheck makes its own CA certificate (crypto/rand, ecdsa, x509)
   - a certificate in no bundle is not trusted by the system's roots
   - the bundle in … is among the system's roots, nothing set (…)
   - SSL_CERT_FILE and SSL_CERT_DIR replace the system's roots
   - SSL_CERT_FILE names the trusted bundle
   - gofmt rejects a syntax error
   - go build (compiler, assembler and linker on the target, no C compiler)
   - go vet finds the wrong Printf verb
   - go vet passes clean packages
   - go test: a passing package passes
   - go test -bench runs a benchmark
   - go test: a failing package fails
   - go list std: … packages
   - go doc fmt.Println
   - go build for qnx/…
   - go build for linux/amd64
   - go build of the standard library program
   - crypto/sha256 of abc
   - ... and 38 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | go 1.27.5-r0 | ❌ FAIL | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/go-1.27.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | go 1.27.5-r1 | ❌ FAIL | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/go-1.27.5-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | go 1.27.5-r2 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/go-1.27.5-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | go 1.27.5-r0 | ❌ FAIL | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/go-1.27.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | go 1.27.5-r1 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/go-1.27.5-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | go 1.27.5-r2 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/go-1.27.5-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.27.5**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add go=<version>`), sources in `ported/go/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates go`; port one with `scripts/port-update go`.

<details><summary>recipe.sh</summary>

```bash
# Go 1.27.5 on QNX: the go command with its compiler, assembler and linker, gofmt and
# the standard library's source, in /usr/local/lib/go (a GOROOT; bin/go and bin/gofmt
# link to it). GOOS is "qnx", GOARCH amd64 (x86_64) or arm64 (aarch64le).
#
# Go has no QNX port of its own. The source is Go 1.27.5 with the patches of the
# go-cross component (ports/go-cross/patches): 0001 is the port published as
# github.com/krishnakumar-101/go-on-qnx (Go's BSD-3-Clause license, proposed to Go as
# golang/go#83946), taken unchanged; 0002 adds this repository's CA bundle to the places
# crypto/x509 looks in. Go calls QNX only through libc.so.6 and libsocket.so.4, and its
# own linker writes the QNX executable (program interpreter /usr/lib/ldqnx-64.so.2):
# - "go build", "go run", "go test", "go vet" of pure Go code work on the target with
#   nothing else installed -- no C compiler is involved;
# - code with C in it (cgo) is linked by qcc, on the target only where a QNX compiler
#   is installed (CGO_ENABLED is on by default exactly when go finds its C compiler);
#   the optional ionotify()/pulse network poller (-tags=qnxpulse) needs cgo too;
# - the race detector, -buildmode=plugin/c-shared and -msan/-asan are not part of the
#   port; golang.org/x/sys/unix has no QNX files, so modules that need it do not build
#   as they are.
# Modules are downloaded over HTTPS into $HOME/go (the build cache is
# $HOME/.cache/go-build). The servers are verified with the CA bundle of the
# ca-certificates component, /usr/local/ssl/cert.pem: a run-time dependency. git is
# optional and not a dependency: go runs it only for modules it fetches straight from
# a repository (GOPROXY=direct, GOPRIVATE) instead of from the module proxy.
#
# Go is written in Go and cross-compiles itself: the commands are built here on the
# build machine by the Linux-hosted Go of the same patched source, the go-cross
# component (hosttools/go-qnx). When that is not there, it is unpacked from
# dist/go-qnx-1.27.5-r0-linux-x86_64.tar.xz, or first built by
# ports/go-cross/files/build-go-cross.sh with Go's official Linux binary as the
# bootstrap compiler (GO_BOOT_URL, checked against GO_BOOT_SHA256; or GOROOT_BOOTSTRAP).
# A toolchain of another Go version, or built with other patches or another
# build-go-cross.sh than the ones in ports/go-cross, is built again (.qnx-build-id).
# This component has no source tree of its own: what it installs as the GOROOT's src
# is the toolchain's patched source, with the files Go's build generated in it and
# without what build-go-cross.sh leaves out: the prebuilt objects of the race detector
# and of BoringCrypto (*.syso for other systems; neither exists for QNX) and the
# generator of one test's data tables (crypto/internal/cryptotest/wycheproof/_schema).
# The testdata directories (input of the standard library's own tests, about 33 MB) are
# left out of the package: some hold programs and libraries of other systems, and a
# shared library among them (debug/elf, libtiffxx.so.6) would be taken for one that this
# package provides. Nothing that is built needs them ("go build", "go vet" and "go test"
# of any other code work); only the standard library's own tests that read them fail
# (and with them "go vet std", which also checks the tests).
# The build checks that the whole standard library compiles for the target from that
# source ("go build std").
# The commands are built with the options Go's own build uses for a release
# (cmd/dist: no cgo, GOFLAGS=-trimpath -ldflags=-w -gcflags=cmd/...=-dwarf=false), so
# they carry neither the build directory nor DWARF debug information.
# Four small programs are cross-compiled along with them and installed in
# lib/go/misc/qnx-selftest (hello, httpcheck: net/http over loopback, certcheck: the CA
# certificates crypto/x509 trusts, cgohello: C and Go calling each other, linked by
# qcc): what the cross toolchain makes, to run on a target.
#
# License: Go is BSD-3-Clause (LICENSE, PATENTS). The installed source includes the
# modules Go vendors (src/vendor, src/cmd/vendor): golang.org/x/*,
# github.com/ianlancetaylor/demangle and rsc.io/markdown are BSD-3-Clause,
# github.com/google/pprof (the source of "go tool pprof") is Apache-2.0.
VERSION=1.27.5
BUILDSYS=custom
# data read at run time, which no NEEDED entry shows (see above)
RUNTIME_DEPS="ca-certificates"
GO_SRC_URL=https://go.dev/dl/go1.27.5.src.tar.gz
GO_SRC_SHA256=72b8bac669666b1a72706f0703babf8936f316183afd4cdc479adb2a59b34779
GO_BOOT_URL=https://go.dev/dl/go1.27.5.linux-amd64.tar.gz
GO_BOOT_SHA256=174b28eaedab04ef98bf14ee72d24122d14f66fcde618c76028b61d9f88fff91
GOQNX_TARBALL=go-qnx-1.27.5-r0-linux-x86_64.tar.xz
GOQNX="$WS/hosttools/go-qnx"
GOX="$WS/ports/go-cross"
_goarch() { [ "$QNX_CPU" = aarch64 ] && echo arm64 || echo amd64; }
# The Linux-hosted Go with the QNX ports: of this version, built with exactly the
# patches and the build script of ports/go-cross (build-go-cross.sh writes the same
# fingerprint into the toolchain as .qnx-build-id).
_go_host() {
  local t="$WS/dist/$GOQNX_TARBALL" id boot bt src
  [ -f "$GOX/files/build-go-cross.sh" ] && ls "$GOX"/patches/*.patch >/dev/null 2>&1 \
    || { echo "!! no ports/go-cross (the patches and the build of the Linux-hosted Go)"; return 1; }
  id=$( { echo "go$VERSION"; cat "$GOX"/patches/*.patch "$GOX/files/build-go-cross.sh"; } | sha256sum | cut -d' ' -f1)
  _go_host_ok() { [ -x "$GOQNX/bin/go" ] && [ "$(cat "$GOQNX/.qnx-build-id" 2>/dev/null)" = "$id" ]; }
  _go_host_ok && return 0
  mkdir -p "$WS/hosttools" "$WS/dist"
  if [ -f "$t" ]; then
    rm -rf "$GOQNX" && tar xJf "$t" -C "$WS/hosttools" || return 1
    _go_host_ok && return 0
    echo "-- dist/$GOQNX_TARBALL is of another version, or was built with other patches or another build script: building it again"
  fi
  boot="${GOROOT_BOOTSTRAP:-$WS/hosttools/go-bootstrap}"
  if [ ! -x "$boot/bin/go" ]; then
    bt="$WS/dist/$(basename "$GO_BOOT_URL")"
    [ -f "$bt" ] || curl -fsSL --retry 3 -o "$bt" "$GO_BOOT_URL" || { rm -f "$bt"; echo "!! no bootstrap Go: $GO_BOOT_URL"; return 1; }
    echo "$GO_BOOT_SHA256  $bt" | sha256sum -c --status || { echo "!! checksum mismatch: $bt"; rm -f "$bt"; return 1; }
    rm -rf "$boot" && mkdir -p "$boot" && tar xzf "$bt" -C "$boot" --strip-components=1 || return 1
  fi
  src="$WS/dist/$(basename "$GO_SRC_URL")"
  [ -f "$src" ] || curl -fsSL --retry 3 -o "$src" "$GO_SRC_URL" || { rm -f "$src"; echo "!! no Go source: $GO_SRC_URL"; return 1; }
  echo "$GO_SRC_SHA256  $src" | sha256sum -c --status || { echo "!! checksum mismatch: $src"; return 1; }
  bash "$GOX/files/build-go-cross.sh" "$src" "$GOX/patches" "$boot" "$WS/dist" || return 1
  rm -rf "$GOQNX" && tar xJf "$t" -C "$WS/hosttools" || return 1
  _go_host_ok || { echo "!! the toolchain build-go-cross.sh made is not Go $VERSION: the script and this recipe name different versions"; return 1; }
}
# The Go command for the target (GO_CGO=1: with cgo). The build environment's CC, CFLAGS, LDFLAGS ... are for
# C projects: Go must not see them (it would take CC for cgo), and go's cache, module
# path and telemetry files stay in the build directory.
_go() {
  env -u CC -u CXX -u CPP -u AR -u LD -u CFLAGS -u CXXFLAGS -u CPPFLAGS -u LDFLAGS \
    -u CGO_CFLAGS -u CGO_CPPFLAGS -u CGO_CXXFLAGS -u CGO_LDFLAGS -u PKG_CONFIG \
    -u GOROOT -u GOBIN -u GOFLAGS -u GOENV -u GOEXPERIMENT -u GO111MODULE \
    HOME="$B/home" TMPDIR="$B/tmp" GOCACHE="$B/cache" GOPATH="$B/gopath" \
    GOTOOLCHAIN=local GOPROXY=off GOOS=qnx GOARCH="$(_goarch)" CGO_ENABLED="${GO_CGO:-0}" "$GOQNX/bin/go" "$@"
}
# $1: a program built for the target -- the right machine, QNX's program interpreter
_go_elf() {
  local h m; h=$(LC_ALL=C readelf -h -l -d "$1") || return 1
  [ "$QNX_CPU" = aarch64 ] && m=AArch64 || m=X86-64
  echo "$h" | grep -Eq "Machine:.*$m" || { echo "!! $1: not an $m program"; return 1; }
  echo "$h" | grep -q 'interpreter: /usr/lib/ldqnx-64.so.2' || { echo "!! $1: not QNX's program interpreter"; return 1; }
  echo "-- $(basename "$1"): $m, /usr/lib/ldqnx-64.so.2, needs$(echo "$h" | sed -n 's/.*(NEEDED).*\[\(.*\)\]/ \1/p' | tr -d '\n')"
}
# No source of its own (see above): a note of where the installed source comes from
# (an empty tree is a failed fetch).
do_fetch() {
  mkdir -p "$SRCROOT" && echo "Go $VERSION with the patches of ports/go-cross: the source of the go-cross toolchain (hosttools/go-qnx/src)" > "$SRCROOT/SOURCE"
}
do_configure() { _go_host; }
do_build() {
  local out="$B/out" t
  mkdir -p "$out/cmd" "$out/selftest" "$B/home" "$B/tmp" || return 1
  # Every command of the distribution (go, gofmt and the tools in pkg/tool), with the
  # options of a release build (toolenv in cmd/dist/build.go): no cgo, -trimpath, no
  # DWARF from the linker (-w) or the compiler (-dwarf=false for the cmd packages).
  ( cd "$GOQNX/src/cmd" && _go build -trimpath -ldflags=-w '-gcflags=cmd/...=-dwarf=false' -o "$out/cmd/" cmd/... ) || return 1
  for t in go gofmt $(ls "$GOQNX/pkg/tool/linux_amd64"); do
    [ -f "$out/cmd/$t" ] || { echo "!! $t was not built for qnx/$(_goarch)"; return 1; }
  done
  _go_elf "$out/cmd/go" && _go_elf "$out/cmd/compile" && _go_elf "$out/cmd/link" || return 1
  for t in "$out"/cmd/*; do
    ! LC_ALL=C readelf -S -W "$t" | grep -q '\.debug_' || { echo "!! $(basename "$t") has DWARF: not built as a release"; return 1; }
  done
  # The source to be installed is complete for the target: every package of the
  # standard library compiles from it (nothing is kept; the target compiles its own).
  ( cd "$GOQNX/src" && _go build std ) || { echo "!! go build std fails for qnx/$(_goarch)"; return 1; }
  echo "-- std: every package builds for qnx/$(_goarch)"
  # What the cross toolchain makes for a target, as a user builds it (DWARF kept):
  # pure Go, and C with Go through qcc.
  for t in hello httpcheck certcheck; do
    _go build -trimpath -o "$out/selftest/$t" "$WS/ports/go/files/selftest/$t.go" && _go_elf "$out/selftest/$t" || return 1
  done
  GO_CGO=1 _go build -trimpath -o "$out/selftest/cgohello" "$WS/ports/go/files/selftest/cgohello.go" \
    && _go_elf "$out/selftest/cgohello" || return 1
}
do_install() {
  local G="$STAGE$PREFIX/lib/go" out="$B/out" t f
  install -d "$G/bin" "$G/pkg/tool/qnx_$(_goarch)" "$G/misc/qnx-selftest" "$STAGE$PREFIX/bin" || return 1
  # The GOROOT: the source the commands compile the standard library from (with the
  # files make.bash generated in it), the time zone and other data, C headers for
  # assembly, the defaults and the license.
  cp -a "$GOQNX/src" "$GOQNX/lib" "$G/" && install -d "$G/pkg" && cp -a "$GOQNX/pkg/include" "$G/pkg/" || return 1
  # the test input of the standard library (see above)
  find "$G/src" -type d -name testdata -prune -exec rm -rf {} + || return 1
  t=$(find "$G/src" "$G/lib" "$G/pkg/include" -type f -size +3c | while IFS= read -r f; do
    [ "$(head -c4 "$f" | od -An -tx1 | tr -d ' ')" = 7f454c46 ] && echo "$f"; done)
  [ -z "$t" ] || { echo "!! programs or libraries of other systems in the source to install:"; echo "$t"; return 1; }
  # what build-go-cross.sh leaves out of the source must not come back
  t=$(find "$G/src/runtime/race" "$G/src/crypto/internal/boring" -name '*.syso'; ls -d "$G/src/crypto/internal/cryptotest/wycheproof/_schema" 2>/dev/null)
  [ -z "$t" ] || { echo "!! in the source to install, but not for QNX:"; echo "$t"; return 1; }
  install -m644 "$GOQNX/go.env" "$GOQNX/VERSION" "$GOQNX/LICENSE" "$GOQNX/PATENTS" "$G/" || return 1
  install -m755 "$out/cmd/go" "$out/cmd/gofmt" "$G/bin/" || return 1
  for t in $(ls "$GOQNX/pkg/tool/linux_amd64"); do
    install -m755 "$out/cmd/$t" "$G/pkg/tool/qnx_$(_goarch)/" || return 1
  done
  # go finds its GOROOT from where its program is, through these links too
  ln -sfn ../lib/go/bin/go "$STAGE$PREFIX/bin/go" && ln -sfn ../lib/go/bin/gofmt "$STAGE$PREFIX/bin/gofmt" || return 1
  install -m755 "$out/selftest/hello" "$out/selftest/httpcheck" "$out/selftest/certcheck" "$out/selftest/cgohello" "$G/misc/qnx-selftest/" || return 1
  install -m644 "$WS/ports/go/files/selftest"/*.go "$G/misc/qnx-selftest/"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
