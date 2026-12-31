# go-cross: Go 1.27.5 with the QNX ports (GOOS=qnx, GOARCH=amd64 or arm64; QNX OS 8.0)
# as a cross toolchain running on Linux x86_64. A build-machine tool (a hosttools/
# tarball), not a target package: qnxbuild never builds it for a target. The same
# source and patches (patches/ here) give the "go" component, Go running on QNX itself,
# which this toolchain builds.
#
# patches/0001 is the QNX port published as github.com/krishnakumar-101/go-on-qnx
# (Go's BSD-3-Clause license), taken unchanged; 0002 adds this repository's CA bundle
# (the ca-certificates component, /usr/local/ssl/cert.pem) to the places crypto/x509
# looks in.
#
# Go's own linker writes the QNX executable (program interpreter
# /usr/lib/ldqnx-64.so.2, libc.so.6 and libsocket.so.4 as its only libraries), so pure
# Go programs are built without a QNX SDP. Programs with C code (cgo) are linked by the
# SDP's qcc: they need the SDP's environment and CGO_ENABLED=1.
#
# Install (Linux x86_64, any distribution: the programs are static): take the release
# file go-qnx-1.27.5-r0-linux-x86_64.tar.xz of this component, check its SHA-256,
# unpack it where it should live and use it:
#   tar xJf go-qnx-1.27.5-r0-linux-x86_64.tar.xz -C <dir>
#   export PATH=<dir>/go-qnx/bin:$PATH
#   GOOS=qnx GOARCH=arm64 go build -o hello ./hello      # GOARCH=amd64 for x86_64
#   source <SDP>/qnxsdp-env.sh; CGO_ENABLED=1 GOOS=qnx GOARCH=arm64 go build ./withc
# golang.org/x/sys/unix has no QNX files: a module that needs it does not build as it is.
# Build it yourself (bash, tar, xz, patch, readelf and an unpacked Go >= 1.24.6 for
# Linux x86_64 as the bootstrap compiler; no SDP, no C compiler):
#   files/build-go-cross.sh go1.27.5.src.tar.gz patches <bootstrap GOROOT> <out-dir>
#   # -> <out-dir>/go-qnx-1.27.5-r0-linux-x86_64.tar.xz (prefix go-qnx/)
# The toolchain carries Go's patched source (src/) without Go's own tests (test/, api/),
# the prebuilt race detector and BoringCrypto objects (*.syso for other systems; neither
# exists for QNX) and the generator of one test's data tables
# (src/crypto/internal/cryptotest/wycheproof/_schema).
# The go build makes this file itself when neither hosttools/go-qnx nor the file in
# dist/ is there, or when they were built from another version, other patches or
# another build-go-cross.sh (the toolchain's .qnx-build-id).
#
# License: Go is BSD-3-Clause (LICENSE, PATENTS). The source in the toolchain includes
# the modules Go vendors: BSD-3-Clause, and github.com/google/pprof, Apache-2.0.
VERSION=1.27.5
TARBALL=https://go.dev/dl/go1.27.5.src.tar.gz
SHA256=72b8bac669666b1a72706f0703babf8936f316183afd4cdc479adb2a59b34779
BUILDSYS=custom
# a build-machine tool: no QNX target build (see above)
ARCHES_SUPPORTED="host"
do_build() { :; }
do_install() { :; }
