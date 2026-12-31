# go-cross 1.27.5

> Go 1.27.5 cross toolchain for QNX OS 8.0 (GOOS=qnx; amd64 and arm64), running on Linux x86_64 (build-machine tool)

**🛠 Build-machine tool** — runs on the Linux build machine, not on a QNX target; there is no target package (`qnxbuild` reports it as not applicable).

| | |
|---|---|
| Upstream | https://go.dev/dl/go1.27.5.src.tar.gz |
| SHA-256 | `72b8bac669666b1a72706f0703babf8936f316183afd4cdc479adb2a59b34779` |
| QNX patches | 2 |

go-cross: Go 1.27.5 with the QNX ports (GOOS=qnx, GOARCH=amd64 or arm64; QNX OS 8.0) as a cross toolchain running on Linux x86_64. A build-machine tool (a hosttools/ tarball), not a target package: qnxbuild never builds it for a target. The same source and patches (patches/ here) give the "go" component, Go running on QNX itself, which this toolchain builds.

patches/0001 is the QNX port published as github.com/krishnakumar-101/go-on-qnx (Go's BSD-3-Clause license), taken unchanged; 0002 adds this repository's CA bundle (the ca-certificates component, /usr/local/ssl/cert.pem) to the places crypto/x509 looks in.

Go's own linker writes the QNX executable (program interpreter /usr/lib/ldqnx-64.so.2, libc.so.6 and libsocket.so.4 as its only libraries), so pure Go programs are built without a QNX SDP. Programs with C code (cgo) are linked by the SDP's qcc: they need the SDP's environment and CGO_ENABLED=1.

Install (Linux x86_64, any distribution: the programs are static): take the release file go-qnx-1.27.5-r0-linux-x86_64.tar.xz of this component, check its SHA-256, unpack it where it should live and use it:

```bash
tar xJf go-qnx-1.27.5-r0-linux-x86_64.tar.xz -C <dir>
export PATH=<dir>/go-qnx/bin:$PATH
GOOS=qnx GOARCH=arm64 go build -o hello ./hello      # GOARCH=amd64 for x86_64
source <SDP>/qnxsdp-env.sh; CGO_ENABLED=1 GOOS=qnx GOARCH=arm64 go build ./withc
```

golang.org/x/sys/unix has no QNX files: a module that needs it does not build as it is. Build it yourself (bash, tar, xz, patch, readelf and an unpacked Go >= 1.24.6 for Linux x86_64 as the bootstrap compiler; no SDP, no C compiler):

```bash
files/build-go-cross.sh go1.27.5.src.tar.gz patches <bootstrap GOROOT> <out-dir>
# -> <out-dir>/go-qnx-1.27.5-r0-linux-x86_64.tar.xz (prefix go-qnx/)
```

The toolchain carries Go's patched source (src/) without Go's own tests (test/, api/), the prebuilt race detector and BoringCrypto objects (*.syso for other systems; neither exists for QNX) and the generator of one test's data tables (src/crypto/internal/cryptotest/wycheproof/_schema). The go build makes this file itself when neither hosttools/go-qnx nor the file in dist/ is there, or when they were built from another version, other patches or another build-go-cross.sh (the toolchain's .qnx-build-id).

License: Go is BSD-3-Clause (LICENSE, PATENTS). The source in the toolchain includes the modules Go vendors: BSD-3-Clause, and github.com/google/pprof, Apache-2.0.

## QNX patches

2 patch(es) in [`patches/`](patches/), applied in order:

**[`0001-qnx-port-amd64-arm64.patch`](patches/0001-qnx-port-amd64-arm64.patch)** — Add the qnx/amd64 and qnx/arm64 ports (QNX OS 8.0).

> Go has no QNX port. This is the port published as
> https://github.com/krishnakumar-101/go-on-qnx (patches/0001-qnx-amd64.patch
> at commit 77fbfb7dfd62b1f44cc31ad61ee740617be6a416, for go1.27.5), taken
> unchanged; despite its file name it carries both architectures. It is under
> Go's own BSD-3-Clause license (the repository's LICENSE is Go's): of its 64
> new files 52 have the Go Authors header, 11 are the output of Go's
> generators (mkerrors.sh, mksyscall.pl, mkasm.go, cgo -godefs, gengoos.go)
> and one, src/syscall/mkqnx.sh, the script that runs those generators, has no
> header. By its own account it builds on an older personal port for QNX 6.5
> (github.com/XIAZY/go-qnx, BSD-3-Clause), Go's OpenBSD port (libc called
> through assembly trampolines) and Go's AIX network poller.
>
> What it does:
> - runtime, syscall, os, net, internal/poll, internal/syscall/unix and
>   crypto: GOOS=qnx. All system services go through libc.so.6 and
>   libsocket.so.4 (QNX has no stable system call ABI); the network poller
>   uses poll(), or ionotify() pulses with -tags=qnxpulse (cgo only).
> - cmd/link writes QNX executables itself: program interpreter
>   /usr/lib/ldqnx-64.so.2, PT_GNU_STACK, and an entry point that calls
>   libc's _init_libc as the SDP's crt1.o does. A pure Go program therefore
>   needs neither the SDP nor a C compiler to be built. With cgo the link is
>   external, through qcc.
> - cmd/dist, cmd/go, internal/platform, go/build: the two platforms are
>   known, with cgo, and marked as "broken" (not built or listed by default)
>   because upstream does not test them.
> - os.Root, os.Rename, os.Open and syscall.Close follow what QNX's resource
>   managers do (a directory descriptor stands for a name, ".." is removed
>   from a path before symbolic links are resolved, a directory opened
>   without O_DIRECTORY cannot be read, an interrupted close() leaves the
>   descriptor open).

Touches: `src/archive/tar/stat_actime_qnx.go`, `src/cmd/cgo/gcc.go`, `src/cmd/dist/build.go`, `src/cmd/dist/buildgo.go`, `src/cmd/dist/main.go`, `src/cmd/go/internal/load/pkg.go` …

**[`0002-qnx-x509-roots-usr-local-ssl.patch`](patches/0002-qnx-x509-roots-usr-local-ssl.patch)** — crypto/x509: also look for CA certificates under /usr/local/ssl on QNX.

> QNX installs no CA certificates, and the port's root_qnx.go names only
> /etc/openssl, the directory of the OpenSSL that QNX ships. The
> ca-certificates component of this repository installs the Mozilla bundle as
> /usr/local/ssl/cert.pem (the default CA file of an OpenSSL built with the
> prefix /usr/local). Without this, every TLS client written in Go -- the go
> command itself when it downloads a module -- fails with "certificate signed
> by unknown authority" unless SSL_CERT_FILE is set. The file and directory
> are added after QNX's own; SSL_CERT_FILE and SSL_CERT_DIR still override
> both.

Touches: `src/crypto/x509/root_qnx.go`

---
<sub>Generated by <code>scripts/gen-port-docs</code> from [`recipe.sh`](recipe.sh).</sub>
