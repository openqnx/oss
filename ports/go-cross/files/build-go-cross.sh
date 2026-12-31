#!/bin/bash
# build-go-cross.sh -- build the Go toolchain with the QNX ports (qnx/amd64, qnx/arm64)
# as a cross toolchain that runs on Linux x86_64.
#   build-go-cross.sh <go1.27.5.src.tar.gz> <patches-dir> <bootstrap GOROOT> <out-dir>
# <patches-dir> is ports/go-cross/patches of this repository; <bootstrap GOROOT> any Go 1.24.6
# or newer for Linux x86_64 (an unpacked go.dev release). Needs bash, tar, xz, patch and
# readelf; no QNX SDP and no C compiler (Go builds its commands without cgo, so the
# programs are static and run on any Linux x86_64).
# Result: <out-dir>/go-qnx-1.27.5-r0-linux-x86_64.tar.xz, prefix "go-qnx/" (a GOROOT:
# bin/go, bin/gofmt, pkg/tool/linux_amd64, src, lib). Left out of it: Go's own tests
# (test/, api/), the generator of one test's data tables and the prebuilt objects of
# the race detector and of BoringCrypto, which exist for other systems only. Before
# packing, the standard library and a program that uses net/http are built for both
# QNX targets and the program's ELF header is checked.
set -eo pipefail
TB=${1:?go source tarball}; PD=${2:?patches dir}; BOOT=${3:?bootstrap GOROOT}; OUT=${4:?out dir}
V=1.27.5; REL=r0; NAME=go-qnx-$V-$REL-linux-x86_64
TB=$(readlink -f "$TB"); PD=$(readlink -f "$PD"); BOOT=$(readlink -f "$BOOT"); SELF=$(readlink -f "$0")
mkdir -p "$OUT"; OUT=$(readlink -f "$OUT")
[ -x "$BOOT/bin/go" ] || { echo "no bootstrap Go in $BOOT"; exit 1; }
log() { echo "[$(date +%H:%M:%S)] $*"; }
W="$OUT/$NAME.work"; R="$W/go-qnx"
rm -rf "$W"; mkdir -p "$R" "$W/home" "$W/tmp"
# Nothing of the caller's build environment (a target CC, CFLAGS, GOFLAGS, GOOS ...) may
# reach the Go build, and nothing is written outside the work directory.
goenv() {
  env -i PATH="/usr/local/bin:/usr/bin:/bin" HOME="$W/home" TMPDIR="$W/tmp" LC_ALL=C \
    GOCACHE="$W/cache" GOPATH="$W/gopath" GOTOOLCHAIN=local GOPROXY=off "$@"
}
log "source + patches"
tar xf "$TB" -C "$R" --strip-components=1
for p in "$PD"/*.patch; do echo "  $(basename "$p")"; patch -d "$R" -p1 -s < "$p"; done
# What this toolchain was built from: the version, the patches and this script. The go
# component computes the same from its own files and builds the toolchain again when
# they differ.
{ echo "go$V"; cat "$PD"/*.patch "$SELF"; } | sha256sum | cut -d' ' -f1 > "$R/.qnx-build-id"
# make.bash of a release tree (VERSION says go1.x.y) builds the commands without cgo
# (static programs), with -trimpath (no build directory in them) and without DWARF
# (GOFLAGS=-trimpath -ldflags=-w -gcflags=cmd/...=-dwarf=false in cmd/dist). CGO_ENABLED stays
# unset: its value at this point becomes the default of every go command built from this
# tree, the QNX one too, and "unset" means "cgo when a C compiler is there".
log "make.bash (bootstrap: $(goenv "$BOOT/bin/go" env GOVERSION))"
( cd "$R/src" && goenv GOROOT_BOOTSTRAP="$BOOT" bash ./make.bash ) > "$OUT/$NAME.make.log" 2>&1 \
  || { tail -n 40 "$OUT/$NAME.make.log"; exit 1; }
goenv "$R/bin/go" version
for t in qnx/amd64 qnx/arm64; do
  goenv "$R/bin/go" tool dist list -broken | grep -qx "$t" || { echo "the toolchain does not know $t"; exit 1; }
done
# Not part of this toolchain (QNX has neither a race detector nor BoringCrypto, and
# nothing here is built with -race for Linux):
# - src/runtime/race/**/*.syso, src/crypto/internal/boring/syso/*.syso: objects built
#   from other projects (LLVM's ThreadSanitizer runtime, BoringSSL) for Linux, the
#   BSDs, macOS and Windows, 13 MB under their own licenses;
# - src/crypto/internal/cryptotest/wycheproof/_schema: a module of its own (go.mod)
#   that only regenerates schema.go beside it; the go command never reads a directory
#   whose name starts with "_".
# The standard library is built below without them, for both QNX targets.
log "leave out: race detector and BoringCrypto objects, the wycheproof schema generator"
for d in "$R/src/runtime/race" "$R/src/crypto/internal/boring/syso"; do
  [ -d "$d" ] || { echo "no $d: the source tree is not laid out as expected"; exit 1; }
  find "$d" -type f -name '*.syso' -delete
done
[ -d "$R/src/crypto/internal/cryptotest/wycheproof/_schema" ] || { echo "no wycheproof/_schema: the source tree is not laid out as expected"; exit 1; }
rm -rf "$R/src/crypto/internal/cryptotest/wycheproof/_schema"
log "check: the standard library and a net/http program for both QNX targets"
mkdir -p "$W/smoke" && cat > "$W/smoke/main.go" <<'EOF'
package main

import (
	"fmt"
	"io"
	"net"
	"net/http"
	"os"
	"runtime"
)

func main() {
	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		fmt.Println("listen:", err)
		os.Exit(1)
	}
	go http.Serve(ln, http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		fmt.Fprintf(w, "hello from %s/%s", runtime.GOOS, runtime.GOARCH)
	}))
	resp, err := http.Get("http://" + ln.Addr().String() + "/")
	if err != nil {
		fmt.Println("get:", err)
		os.Exit(1)
	}
	body, _ := io.ReadAll(resp.Body)
	fmt.Printf("%s (%s)\n", body, runtime.Version())
}
EOF
printf 'module smoke\n\ngo 1.27\n' > "$W/smoke/go.mod"
for a in amd64 arm64; do
  case $a in amd64) m='X86-64' ;; arm64) m='AArch64' ;; esac
  ( cd "$R/src" && goenv GOOS=qnx GOARCH=$a CGO_ENABLED=0 "$R/bin/go" build std ) || { echo "go build std fails for qnx/$a"; exit 1; }
  echo "  std: built for qnx/$a"
  ( cd "$W/smoke" && goenv GOOS=qnx GOARCH=$a CGO_ENABLED=0 "$R/bin/go" build -trimpath -o "$W/smoke/hello-$a" . )
  h=$(LC_ALL=C readelf -h -l -d "$W/smoke/hello-$a")
  echo "$h" | grep -Eq "Machine:.*$m" || { echo "hello-$a: not an $m program"; exit 1; }
  echo "$h" | grep -q 'interpreter: /usr/lib/ldqnx-64.so.2' || { echo "hello-$a: not QNX's program interpreter"; exit 1; }
  echo "$h" | grep -q 'NEEDED.*libc.so.6' || { echo "hello-$a: does not need libc.so.6"; exit 1; }
  echo "  hello-$a: $m, /usr/lib/ldqnx-64.so.2, $(stat -c %s "$W/smoke/hello-$a") bytes"
done
log "pack"
# what only the build of the toolchain itself, or work on Go itself, needs
rm -rf "$R/pkg/obj" "$R/pkg/bootstrap" "$R/pkg/distpack" "$R/test" "$R/api" "$R/bin/qnx_amd64" "$R/bin/qnx_arm64" \
  "$R/pkg/tool/qnx_amd64" "$R/pkg/tool/qnx_arm64"
cat > "$R/README.qnx" <<EOF
Go $V with the qnx/amd64 and qnx/arm64 ports (QNX OS 8.0), for Linux x86_64.

  export PATH=<here>/bin:\$PATH
  GOOS=qnx GOARCH=arm64 go build ./...        # or GOARCH=amd64; pure Go, no QNX SDP needed
  # C code (cgo): the SDP's environment (qnxsdp-env.sh) for qcc, and
  CGO_ENABLED=1 GOOS=qnx GOARCH=arm64 go build ./...

The source in src/ is go$V plus the patches of the go-cross component (ports/go-cross/patches);
LICENSE and PATENTS are Go's. Not included: Go's own tests (test/, api/), the prebuilt
race detector and BoringCrypto objects (*.syso for other systems; neither exists for QNX)
and src/crypto/internal/cryptotest/wycheproof/_schema (the generator of schema.go there).
EOF
# an archive that depends only on its content: sorted, no owner, one date
tar --sort=name --owner=0 --group=0 --numeric-owner --mtime='2026-12-04 00:00:00Z' \
  -C "$W" -cf - go-qnx | xz -T0 -6 > "$OUT/$NAME.tar.xz"
rm -rf "$W"
log "done: $OUT/$NAME.tar.xz ($(stat -c %s "$OUT/$NAME.tar.xz") bytes, sha256 $(sha256sum "$OUT/$NAME.tar.xz" | cut -d' ' -f1))"
