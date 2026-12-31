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
