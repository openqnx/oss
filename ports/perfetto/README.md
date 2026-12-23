# perfetto 60.0

> Perfetto system-wide tracing: the tracing service (traced, traced_relay), the perfetto command-line client, QNX kernel events (traced_qnx_probes), the trace processor (SQL over traces), traceconv, and the client SDKs (C++ libperfetto.a, C libperfetto_c.so)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/google/perfetto.git (tag `v60.0`) |
| Build system | custom (see recipe) |
| QNX patches | 7 |
| Build dependencies | [`zlib`](../zlib/) [`sqlite`](../sqlite/) [`zstd`](../zstd/) |
| Run-time dependencies | [`sqlite`](../sqlite/) [`zlib`](../zlib/) [`zstd`](../zstd/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_perfetto_tools`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `perfetto` (programs, shared libraries, run-time data) and `perfetto-dev` (headers, pkg-config/CMake files, static libraries; needs `perfetto`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`perfetto`](https://openqnx.github.io/oss/package/x86_64/perfetto.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/perfetto.html)) · [`perfetto-dev`](https://openqnx.github.io/oss/package/x86_64/perfetto-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/perfetto-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add perfetto` (dependencies come along); one version: `apk add perfetto=<version>` | `apk del perfetto` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install perfetto` (dependencies first) | `oss-get remove perfetto` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`perfetto-dev` the same way, by its own name (`apk add perfetto-dev`, `oss-get install perfetto-dev`, by hand with its own file and list `perfetto-dev.list`); remove it before `perfetto`, which it needs.

```sh
# on the QNX target, as root
apk add perfetto perfetto-dev
apk add qnx-test-perfetto-tools && /usr/local/bin/qnx-port-tests/test_perfetto_tools    # its on-target test, from tests-8.0.6-<arch>-p
apk del perfetto perfetto-dev qnx-test-perfetto-tools
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/perfetto.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/perfetto.list
rm var/lib/manual/perfetto.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild perfetto` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild zlib sqlite zstd
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v60.0 --recurse-submodules --shallow-submodules \
    https://github.com/google/perfetto.git src/perfetto
```

### 3. Apply the QNX patches

7 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/perfetto < ports/perfetto/patches/0001-traced-qnx-probes.patch
patch -p1 -d src/perfetto < ports/perfetto/patches/0002-c-api-pb-decoder-stdbool.patch
patch -p1 -d src/perfetto < ports/perfetto/patches/0003-gn-build-libperfetto-c.patch
patch -p1 -d src/perfetto < ports/perfetto/patches/0004-qnx-v4l2-major-minor-macros.patch
patch -p1 -d src/perfetto < ports/perfetto/patches/0005-qnx-symbolizer-nftw.patch
patch -p1 -d src/perfetto < ports/perfetto/patches/0006-gn-system-zstd-libname.patch
patch -p1 -d src/perfetto < ports/perfetto/patches/0007-gn-qnx-subprocess.patch
```

**[`0001-traced-qnx-probes.patch`](patches/0001-traced-qnx-probes.patch)** — traced_qnx_probes: QNX kernel events as a perfetto data source (from qnx-ports)

> Upstream turns traced_probes off on QNX: it reads ftrace and /proc, which
> QNX does not have, so on QNX the tracing service had no system data source.
> QNX's own source of scheduling data is the kernel event log (instrumented
> kernel, libtracelog). qnx-ports/perfetto wrote traced_qnx_probes for that: a
> producer that registers the data source "qnx.kernel", runs tracelog while a
> session is active, decodes the kernel events (thread created/running/ready/
> blocked/dead, thread names, process creation) and writes them as perfetto's
> OS-neutral generic kernel events (GenericKernelTaskStateEvent,
> GenericKernelTaskRenameEvent, GenericKernelProcessTree), which the trace
> processor imports into its thread_state, thread and process tables.
> Upstream added the configuration of this data source after v52.0
> (DataSourceConfig.qnx_config, protos/perfetto/config/qnx), but not the
> program itself.
>
> Source: https://github.com/qnx-ports/perfetto, branch qnx-main, commit
> fa7eb3bf5c3798c8d2f3a7f0528764edb436c244 (2026-04-20; Apache-2.0, the same
> licence as perfetto): src/traced/qnx_probes/ as it is there, with its QNX 8.0
> support and later fixes (bounds checks, page cache, CPU events, priority
> inheritance events ignored). kernel/trace_handler.cc is unchanged from
> qnx-main, GenericKernelProcessTree.Thread.is_idle included (the field was
> added after v52.0; with v52.0 it had to be left out). Changed here:
> - base::Daemonize takes a callback with the daemon's pid since v60: the
>   parent prints the pid, as upstream's traced_probes does.
> - libtracelog is linked by this program only. qnx-ports adds it to every
>   QNX binary in gn/standalone/BUILD.gn.
> - tracelog_acquire() is tried after the options are read, so --help and
>   --version answer without touching the kernel event log; --help is added.
> - Not taken from qnx-ports: the 1 MB IPC buffer ("WARNING HACK: TODO REVERT"
>   in include/perfetto/ext/ipc/basic_types.h), the getaddrinfo change for
>   QNX 7.1 (_NTO_VERSION <= 710), and its build changes for abseil and re2
>   (stack_consumption.cc left out on QNX, -Wno-alloc-size-larger-than):
>   this port builds with -Wno-error, and abseil's stack_consumption.cc
>   compiles with qcc for both architectures.
> gn/perfetto.gni gets enable_perfetto_traced_qnx_probes (on for QNX with the
> platform services, as in qnx-ports) and BUILD.gn adds the program to "all".

Touches: `BUILD.gn`, `gn/perfetto.gni`, `src/traced/qnx_probes/BUILD.gn`, `src/traced/qnx_probes/kernel/BUILD.gn`, `src/traced/qnx_probes/kernel/kernel_data_source.cc`, `src/traced/qnx_probes/kernel/kernel_data_source.h` … · Upstream status: QNX-specific

**[`0002-c-api-pb-decoder-stdbool.patch`](patches/0002-c-api-pb-decoder-stdbool.patch)** — Make the C API header pb_decoder.h compile as C: include <stdbool.h>

> include/perfetto/public/pb_decoder.h, part of the stable C API, uses bool,
> true and false but does not include <stdbool.h>, and none of the headers it
> includes does: a C program (C11, the C of qcc's gcc 12) that includes it
> first fails with "unknown type name 'bool'". The header now includes
> <stdbool.h> itself (nothing in C++: <stdbool.h> defines nothing there).
> Headers only: the ABI, libperfetto_c.so and C++ users are unchanged.
> With perfetto v52.0 the same header also lacked "struct" before
> PerfettoPbDecoderField and tracing_session.h returned nullptr; upstream
> fixed those two, this part remains (seen with gcc -std=c11 and qcc on
> test_perfetto_c.c against v60.0's headers).

Touches: `include/perfetto/public/pb_decoder.h` · Upstream status: QNX-specific

**[`0003-gn-build-libperfetto-c.patch`](patches/0003-gn-build-libperfetto-c.patch)** — Build libperfetto_c.so, the C SDK library, on QNX

> libperfetto_c.so, the library of the stable C SDK (include/perfetto/public),
> is what other ports link with, but upstream builds it only for its examples
> and tests: nothing else names src/shared_lib, so with tests off GN never
> loads that build file and ninja answered "unknown target 'libperfetto_c.so'".
> On QNX the root BUILD.gn now adds src/shared_lib:libperfetto_c to the
> default targets (with the platform services, as traced is).

Touches: `BUILD.gn` · Upstream status: QNX-specific

**[`0004-qnx-v4l2-major-minor-macros.patch`](patches/0004-qnx-v4l2-major-minor-macros.patch)** — Undefine QNX's major()/minor() macros in the v4l2 tracker

> QNX's <sys/types.h>, reached through <memory>, defines major() and minor()
> as macros. The generated v4l2.pbzero.h has accessors of those names, and
> v4l2_tracker.cc failed to compile ("expected unqualified-id before 'int'" at
> "int32_t minor() const"). The tracker undefines the two macros after its
> includes of system headers; it never uses the macros.

Touches: `src/trace_processor/importers/ftrace/v4l2_tracker.cc` · Upstream status: QNX-specific

**[`0005-qnx-symbolizer-nftw.patch`](patches/0005-qnx-symbolizer-nftw.patch)** — Walk symbol directories with nftw on QNX, which has no fts

> QNX has no <fts.h>, so src/trace_processor/util/symbolizer/filesystem_posix.cc
> (src/profiling/symbolizer/ before v60) does not compile (the local
> symbolizer is on: perfetto's build_config.h sets OS_LINUX on QNX). On QNX
> WalkDirectories now uses nftw(3) from <ftw.h>: the regular files of every
> directory, following symbolic links as FTS_LOGICAL does; a directory that
> cannot be read is skipped, as fts reports it as an error entry.
> trace_processor_shell and traceconv use this to find binaries for
> symbolization.

Touches: `src/trace_processor/util/symbolizer/filesystem_posix.cc` · Upstream status: QNX-specific

**[`0006-gn-system-zstd-libname.patch`](patches/0006-gn-system-zstd-libname.patch)** — gn: link the system zstd as -lzstd, not -llibzstd

> With perfetto_use_system_zstd = true and pkg-config not used
> (perfetto_use_pkgconfig needs a system protobuf, which this build does not
> use), gn/BUILD.gn's fallback config lists libs = [ "libzstd" ]. GN passes a
> library name as -l<name>, so programs were to be linked with -llibzstd, a
> library that does not exist; the library is libzstd.so, linked as -lzstd.
> The fallback now names "zstd". This is how the zstd component
> (ports/zstd) is used instead of a second copy built from buildtools/zstd.

Touches: `gn/BUILD.gn` · Upstream status: QNX-specific

**[`0007-gn-qnx-subprocess.patch`](patches/0007-gn-qnx-subprocess.patch)** — gn: build base::Subprocess on QNX

> trace_processor_shell and traceconv did not link on QNX: undefined
> references to perfetto::base::Subprocess::Subprocess, ::Call and
> ::~Subprocess from src/trace_processor/util/symbolizer/debuginfod.cc (new
> after v52.0: the symbolizer fetches binaries from a debuginfod server
> through a child process). src/base/BUILD.gn compiles subprocess.cc and
> subprocess_posix.cc only for the OSes in _subprocess_supported, and QNX is
> not among them, although the code already handles QNX: perfetto's
> build_config.h sets OS_LINUX on QNX, and subprocess_posix.cc leaves out its
> one Linux-only call, prctl(PR_SET_PDEATHSIG), with OS_LINUX_BUT_NOT_QNX. It
> uses fork/execve/poll/waitpid, which QNX has (checked: subprocess.cc and
> subprocess_posix.cc compile with q++ for x86_64 and aarch64le and define
> the Subprocess members). QNX is added to _subprocess_supported.

Touches: `src/base/BUILD.gn` · Upstream status: QNX-specific

More QNX changes, outside the main source tree:

- [`deps/`](deps/) — 1 patches for dependencies the build fetches itself (applied by the recipe)

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/perfetto; B=build/$QNX_ARCH/perfetto; mkdir -p $B
```

```bash
do_patch() {
  pf_fetch "$SRCROOT/buildtools/protobuf" "$PF_PROTOBUF_GIT" "$PF_PROTOBUF_REV" \
    && pf_fetch "$SRCROOT/buildtools/abseil-cpp" "$PF_ABSEIL_GIT" "$PF_ABSEIL_REV" \
    && pf_fetch "$SRCROOT/buildtools/re2" "$PF_RE2_GIT" "$PF_RE2_REV" || return 1
  # dist/ caches downloads by file name: the version goes into it.
  local z="$WS/dist/perfetto-cpp-sdk-src-v$VERSION.zip" p
  mkdir -p "$WS/dist"
  [ -f "$z" ] || curl -fsSL --retry 3 -o "$z" "$PF_SDK_ZIP" || { rm -f "$z"; return 1; }
  echo "$PF_SDK_SHA256  $z" | sha256sum -c --status || { echo "!! checksum mismatch: $z"; rm -f "$z"; return 1; }
  python3 -I -c 'import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2], ["perfetto.h", "perfetto.cc"])' \
    "$z" "$SRCROOT/sdk" || return 1
  for p in "$WS/ports/perfetto/deps"/sdk-*.patch; do
    echo "-- patch $(basename "$p")"; patch -p1 -d "$SRCROOT" < "$p" || return 1
  done
}
```

```bash
do_configure() {
  # gn for the build machine, from source (scripts/build-host-tools.sh); the
  # QNX compiler variables of this environment are not for that build.
  [ -x "$PF_GN" ] || env -u CFLAGS -u CXXFLAGS -u LDFLAGS -u CPPFLAGS HOSTTOOLS_ONLY=gn \
    "$WS/scripts/build-host-tools.sh" || return 1
  local cpu tri
  case "$QNX_ARCH" in
    x86_64)    cpu=x64;   tri=ntox86_64 ;;
    aarch64le) cpu=arm64; tri=ntoaarch64 ;;
    *) echo "unsupported arch $QNX_ARCH"; return 1 ;;
  esac
  mkdir -p "$B"
  # The QNX toolchain is set through GN arguments, upstream's toolchain file
  # untouched: its own QNX defaults are SDP 7.1's (qcc -V8.3.0) and know only
  # arm64. target_linker is empty: upstream's "ntoaarch64-ld" would become
  # -fuse-ld=ntoaarch64-ld, which gcc does not take; qcc links by itself.
  # -Wno-error: upstream builds with -Werror and GCC 12/13 warn about things the
  # compilers upstream tests with do not. Build-machine C++ gets
  # "-include cstdint": GCC 13 no longer includes <cstdint> through other
  # headers, which older protobuf sources relied on (kept for v31.1: harmless).
  # -isystem $STAGE...: the staged components' headers (zlib, sqlite, zstd).
  # The staging tree also has ports/abseil, ports/re2 and ports/protobuf
  # headers; the bundled copies win, as their -I directories are searched
  # before any -isystem one.
  # monolithic_binaries: each program links perfetto's code statically, instead
  # of all of them sharing libperfetto.so -- a library without a version in its
  # name that is perfetto's internals, not an API.
  # Left out: unit/integration tests and benchmarks (they need googletest and
  # google-benchmark in buildtools), the web UI (node, emscripten), heapprofd and
  # traced_perf (Linux/Android only), Linux's traced_probes (ftrace and /proc;
  # upstream turns it off for QNX -- traced_qnx_probes is QNX's), the ETM
  # importer and LLVM demangler (Linux/clang only), the macOS Instruments importer
  # (needs expat; macOS traces), the percentile SQL module (upstream builds
  # its own sqlite with SQLITE_ENABLE_PERCENTILE; the system sqlite does not
  # have it, so percentile() is missing), the interactive line editor (linenoise; upstream enables it on
  # Linux/macOS only) and the x86-64 AVX2 build (Linux only upstream).
  cat > "$B/args.gn" <<EOF
target_os = "qnx"
target_cpu = "$cpu"
target_triplet = "$tri"
is_debug = false
is_clang = false
target_cc = "$QNX_HOST/usr/bin/qcc -V$QCC_TARGET"
target_cxx = "$QNX_HOST/usr/bin/q++ -V$QCC_TARGET"
target_ar = "$QNX_HOST/usr/bin/nto$QNX_CPU-ar"
target_linker = ""
target_strip = ""
extra_target_cflags = "-Wno-error -isystem $STAGE$PREFIX/include $QNX_PREFIX_MAP_FLAGS"
extra_target_ldflags = "-L$STAGE$PREFIX/lib -Wl,-rpath-link,$STAGE$PREFIX/lib"
extra_host_cflags = "-Wno-error"
extra_host_cxxflags = "-include cstdint"
skip_buildtools_check = true
monolithic_binaries = true
perfetto_use_system_zlib = true
perfetto_use_system_sqlite = true
perfetto_use_system_zstd = true
enable_perfetto_unittests = false
enable_perfetto_integration_tests = false
enable_perfetto_benchmarks = false
enable_perfetto_fuzzers = false
enable_perfetto_ui = false
enable_perfetto_heapprofd = false
enable_perfetto_traced_perf = false
enable_perfetto_traced_probes = false
enable_perfetto_traced_qnx_probes = true
enable_perfetto_etm_importer = false
enable_perfetto_llvm_demangle = false
enable_perfetto_trace_processor_mac_instruments = false
enable_perfetto_trace_processor_percentile = false
enable_perfetto_trace_processor_linenoise = false
enable_perfetto_stderr_crash_dump = false
enable_perfetto_x64_cpu_opt = false
enable_perfetto_grpc = false
EOF
  "$PF_GN" gen --root="$S" "$B"
}
```

```bash
do_build() {
  ninja -C "$B" -k 0 -j"$(nproc)" $PF_TARGETS || return 1
  # The C++ SDK: upstream ships it as one amalgamated source (sdk/perfetto.cc,
  # .h; from the release's perfetto-cpp-sdk-src.zip, see do_patch) that an
  # application compiles in; its meson.build makes a static libperfetto.a from
  # it, and so does this. zlib, zstd and re2 stay off in it (the SDK's
  # defaults; perfetto_sdk_config.h would turn them on), so -lsocket is all it
  # needs.
  mkdir -p "$B/qnx-sdk"
  "$QNX_HOST/usr/bin/q++" -V"$QCC_TARGET" -std=c++17 -O2 -fPIC -D_QNX_SOURCE $QNX_PREFIX_MAP_FLAGS \
    -c "$S/sdk/perfetto.cc" -o "$B/qnx-sdk/perfetto.o" \
    && rm -f "$B/qnx-sdk/libperfetto.a" && "$QNX_HOST/usr/bin/nto$QNX_CPU-ar" rcs "$B/qnx-sdk/libperfetto.a" "$B/qnx-sdk/perfetto.o"
}
```

```bash
do_install() {
  local strip="$QNX_HOST/usr/bin/nto$QNX_CPU-strip" p
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/lib/pkgconfig" "$STAGE$PREFIX/include/perfetto-sdk" \
    "$STAGE$PREFIX/share/perfetto/protos/perfetto/trace" "$STAGE$PREFIX/share/perfetto/configs"
  # GN builds with -g; the debug information is left out of what is installed
  # (trace_processor_shell alone is hundreds of MB with it). Symbols stay.
  for p in perfetto traced traced_relay traced_qnx_probes trace_processor_shell traceconv; do
    install -m 755 "$B/$p" "$STAGE$PREFIX/bin/$p"
    "$strip" --strip-debug "$STAGE$PREFIX/bin/$p"
  done
  install -m 755 "$B/libperfetto_c.so" "$STAGE$PREFIX/lib/libperfetto_c.so"
  "$strip" --strip-debug "$STAGE$PREFIX/lib/libperfetto_c.so"
  install -m 644 "$B/qnx-sdk/libperfetto.a" "$STAGE$PREFIX/lib/libperfetto.a"
  "$strip" --strip-debug "$STAGE$PREFIX/lib/libperfetto.a"
  # C API headers: include/perfetto/public (what libperfetto_c exports) and the
  # generated protozero headers under it.
  ( cd "$S/include" && find perfetto/public -name '*.h' -exec install -D -m 644 {} "$STAGE$PREFIX/include/{}" \; )
  install -m 644 "$S/sdk/perfetto.h" "$STAGE$PREFIX/include/perfetto-sdk/perfetto.h"
  # The trace format, for tools that decode traces themselves (upstream's
  # meson.build installs it too; pkg-config variable pkgdatadir).
  install -m 644 "$S/protos/perfetto/trace/perfetto_trace.proto" "$STAGE$PREFIX/share/perfetto/protos/perfetto/trace/"
  install -m 644 "$S/test/configs/qnx_probes.cfg" "$STAGE$PREFIX/share/perfetto/configs/qnx_probes.cfg"
  cat > "$STAGE$PREFIX/lib/pkgconfig/perfetto.pc" <<EOF
prefix=$PREFIX
libdir=\${prefix}/lib
includedir=\${prefix}/include
pkgdatadir=\${prefix}/share/perfetto/protos/perfetto/trace

Name: perfetto
Description: Perfetto tracing SDK (C++, amalgamated; #include <perfetto.h>)
Version: $VERSION
Cflags: -I\${includedir}/perfetto-sdk
Libs: -L\${libdir} -lperfetto -lsocket
EOF
  cat > "$STAGE$PREFIX/lib/pkgconfig/perfetto_c.pc" <<EOF
prefix=$PREFIX
libdir=\${prefix}/lib
includedir=\${prefix}/include

Name: perfetto_c
Description: Perfetto tracing SDK, stable C API (#include <perfetto/public/...>)
Version: $VERSION
Cflags: -I\${includedir}
Libs: -L\${libdir} -lperfetto_c
EOF
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- perfetto: system-wide tracing for QNX -- the tracing service (traced), the relay for producers on another machine or VM (traced_relay), the command-line client (perfetto), the QNX kernel-event producer (traced_qnx_probes), the trace processor (trace_processor_shell, SQL over traces), traceconv, and the client libraries other components build against: the stable C API (libperfetto_c.so, <perfetto/public/...>) and the C++ SDK (libperfetto.a from the amalgamated sdk/perfetto.cc, <perfetto.h>, perfetto.pc).
- zlib, sqlite and zstd are the existing components, not the copies upstream downloads into buildtools/ (perfetto_use_system_* below). jsoncpp is no longer used: after v52.0 the trace processor got a JSON parser of its own.
- Upstream builds with GN. Its tools/install-build-deps would download prebuilt gn, ninja and clang for the build machine and the third-party sources into buildtools/; none of that runs here: - gn: built from source by scripts/build-host-tools.sh (hosttools/bin/gn): revision 0725d782, v52.0's pin. v60.0 pins 127dd2a6, but its build files use nothing newer (gn gen of v60.0 passes with 0725d782); - ninja: the build machine's; - clang: not used -- upstream builds QNX with qcc/q++ only (is_clang=false), and the build-time tools (protoc and perfetto's protoc plugins) with the build machine's gcc; - the third-party sources fetched (do_patch), each at the commit install-build-deps of v60.0 pins: buildtools/protobuf (v31.1) and the abseil-cpp it needs since protobuf 22 (20250512.1), and buildtools/re2, the trace processor's regular expressions (v52.0 used POSIX <regex.h>; since v60 base::Regex is RE2, PCRE2 or std::regex, and standalone builds use RE2). protobuf builds the host protoc and plugins and is linked statically into trace_processor_shell; re2 and abseil are static too: no shared library of theirs is installed, so they do not meet ports/abseil and ports/re2 on the target. Not ports/protobuf (29.3): the generated code must match the protoc that made it, and the host protoc comes from this source.
- The C++ SDK: after v52.0 upstream no longer keeps the amalgamated sdk/perfetto.{h,cc} in the release tag; it is an asset of the GitHub release, made from the same tag by tools/gen_amalgamated (its version string is "v60.0-94182a3dc", the tag's commit). The checksum is the one GitHub lists for the asset. Its QNX change (ports/perfetto/deps/sdk-*.patch) is applied here.
- What is built: the programs and the C API library by name (the default target would also build every tool and test GN knows about). -k 0: one pass reports every failing file, not just the first.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH perfetto`.

### 5. What it installs

61 files under `/usr/local`: 1 shared-library entries, 6 programs, 49 headers.

```
/usr/local/lib/libperfetto_c.so
/usr/local/bin/perfetto
/usr/local/bin/trace_processor_shell
/usr/local/bin/traceconv
/usr/local/bin/traced
/usr/local/bin/traced_qnx_probes
/usr/local/bin/traced_relay
```

The complete list is `stage/<arch>/.manifest/perfetto` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa perfetto
ls dists/8.0/*/ | grep '^perfetto-'
```

This writes `perfetto-<ver>-r0.tar.gz` (run time) and `perfetto-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add perfetto
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/perfetto-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/perfetto-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_perfetto_tools`](../../tests/src/) links perfetto the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-perfetto-tools`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-perfetto-tools
/usr/local/bin/qnx-port-tests/test_perfetto_tools
```

```
== perfetto ==
  ok   ...
PASS perfetto
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_perfetto_tools` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_perfetto_tools`](../../tests/src/) -- a program linked against perfetto the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - … --version: …
   - perfetto --help lists --config and --txt
   - trace_processor_shell --help lists the query and convert commands
   - trace_processor_shell help query lists --query-file
   - traceconv --version: …
   - trace_processor_shell help convert lists the conversion formats (json, text)
   - traced_qnx_probes --help names its data source qnx.kernel
   - traced_qnx_probes --version: …
   - test_perfetto wrote an in-process trace ($(sz
   - traceconv json: 1000 tick events, outer's arguments
   - traceconv text: the packets as protobuf text
   - traced listens on its producer and consumer sockets
   - perfetto --query: the producer's track_event data source (categories qnxtest)
   - perfetto --txt -c: a 3 s session written ($(sz
   - the producer saw the session and emitted its events
   - traced_qnx_probes registered qnx.kernel
   - perfetto recorded a 2 s qnx.kernel session ($(sz
   - SQL: thread_state has … scheduling states
   - SQL: … of them Running
   - SQL: states of … threads
   - SQL: … named processes
   - SQL: the busy-loop shell (pid …) has … states

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perfetto 52.0-r0 | ✅ PASS | 2026-12-13 | [log](../../tests/logs/8.0.6/aarch64le/perfetto-52.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perfetto 60.0-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/perfetto-60.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perfetto 52.0-r0 | ✅ PASS | 2026-12-13 | [log](../../tests/logs/8.0.6/x86_64/perfetto-52.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perfetto 60.0-r0 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/perfetto-60.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **60.0**. Kept from earlier: `52.0` ([recipe and patches](versions/52.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add perfetto=<version>`), sources in `ported/perfetto/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates perfetto`; port one with `scripts/port-update perfetto`.

<details><summary>recipe.sh</summary>

```bash
# perfetto: system-wide tracing for QNX -- the tracing service (traced), the
# relay for producers on another machine or VM (traced_relay), the command-line
# client (perfetto), the QNX kernel-event producer (traced_qnx_probes), the
# trace processor (trace_processor_shell, SQL over traces), traceconv, and the
# client libraries other components build against: the stable C API
# (libperfetto_c.so, <perfetto/public/...>) and the C++ SDK (libperfetto.a from
# the amalgamated sdk/perfetto.cc, <perfetto.h>, perfetto.pc).
VERSION=60.0; GIT=https://github.com/google/perfetto.git; REF=v60.0
# zlib, sqlite and zstd are the existing components, not the copies upstream
# downloads into buildtools/ (perfetto_use_system_* below). jsoncpp is no
# longer used: after v52.0 the trace processor got a JSON parser of its own.
DEPS="zlib sqlite zstd"
BUILDSYS=custom
# Upstream builds with GN. Its tools/install-build-deps would download prebuilt
# gn, ninja and clang for the build machine and the third-party sources into
# buildtools/; none of that runs here:
# - gn: built from source by scripts/build-host-tools.sh (hosttools/bin/gn):
#   revision 0725d782, v52.0's pin. v60.0 pins 127dd2a6, but its build files
#   use nothing newer (gn gen of v60.0 passes with 0725d782);
# - ninja: the build machine's;
# - clang: not used -- upstream builds QNX with qcc/q++ only (is_clang=false), and
#   the build-time tools (protoc and perfetto's protoc plugins) with the build
#   machine's gcc;
# - the third-party sources fetched (do_patch), each at the commit
#   install-build-deps of v60.0 pins: buildtools/protobuf (v31.1) and the
#   abseil-cpp it needs since protobuf 22 (20250512.1), and buildtools/re2, the
#   trace processor's regular expressions (v52.0 used POSIX <regex.h>; since
#   v60 base::Regex is RE2, PCRE2 or std::regex, and standalone builds use RE2).
#   protobuf builds the host protoc and plugins and is linked statically into
#   trace_processor_shell; re2 and abseil are static too: no shared library of
#   theirs is installed, so they do not meet ports/abseil and ports/re2 on the
#   target. Not ports/protobuf (29.3): the generated code must match the
#   protoc that made it, and the host protoc comes from this source.
PF_PROTOBUF_GIT=https://github.com/protocolbuffers/protobuf.git
PF_PROTOBUF_REV=74211c0dfc2777318ab53c2cd2c317a2ef9012de   # refs/tags/v31.1
PF_ABSEIL_GIT=https://github.com/abseil/abseil-cpp.git
PF_ABSEIL_REV=76bb24329e8bf5f39704eb10d21b9a80befa7c81     # 20250512.1
PF_RE2_GIT=https://github.com/google/re2.git
PF_RE2_REV=927f5d53caf8111721e734cf24724686bb745f55
# The C++ SDK: after v52.0 upstream no longer keeps the amalgamated
# sdk/perfetto.{h,cc} in the release tag; it is an asset of the GitHub release,
# made from the same tag by tools/gen_amalgamated (its version string is
# "v60.0-94182a3dc", the tag's commit). The checksum is the one GitHub lists for
# the asset. Its QNX change (ports/perfetto/deps/sdk-*.patch) is applied here.
PF_SDK_ZIP=https://github.com/google/perfetto/releases/download/v$VERSION/perfetto-cpp-sdk-src.zip
PF_SDK_SHA256=d429ef25dcf813b1db49a631213119960ab94328b1f48028271922254ac9170e
PF_GN="$WS/hosttools/bin/gn"

pf_fetch() {  # <dir> <git> <commit>: that commit, shallow
  rm -rf "$1" && git init -q "$1" && git -C "$1" fetch -q --depth 1 "$2" "$3" \
    && git -C "$1" -c advice.detachedHead=false checkout -q FETCH_HEAD \
    && [ "$(git -C "$1" rev-parse HEAD)" = "$3" ]
}

do_patch() {
  pf_fetch "$SRCROOT/buildtools/protobuf" "$PF_PROTOBUF_GIT" "$PF_PROTOBUF_REV" \
    && pf_fetch "$SRCROOT/buildtools/abseil-cpp" "$PF_ABSEIL_GIT" "$PF_ABSEIL_REV" \
    && pf_fetch "$SRCROOT/buildtools/re2" "$PF_RE2_GIT" "$PF_RE2_REV" || return 1
  # dist/ caches downloads by file name: the version goes into it.
  local z="$WS/dist/perfetto-cpp-sdk-src-v$VERSION.zip" p
  mkdir -p "$WS/dist"
  [ -f "$z" ] || curl -fsSL --retry 3 -o "$z" "$PF_SDK_ZIP" || { rm -f "$z"; return 1; }
  echo "$PF_SDK_SHA256  $z" | sha256sum -c --status || { echo "!! checksum mismatch: $z"; rm -f "$z"; return 1; }
  python3 -I -c 'import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2], ["perfetto.h", "perfetto.cc"])' \
    "$z" "$SRCROOT/sdk" || return 1
  for p in "$WS/ports/perfetto/deps"/sdk-*.patch; do
    echo "-- patch $(basename "$p")"; patch -p1 -d "$SRCROOT" < "$p" || return 1
  done
}

do_configure() {
  # gn for the build machine, from source (scripts/build-host-tools.sh); the
  # QNX compiler variables of this environment are not for that build.
  [ -x "$PF_GN" ] || env -u CFLAGS -u CXXFLAGS -u LDFLAGS -u CPPFLAGS HOSTTOOLS_ONLY=gn \
    "$WS/scripts/build-host-tools.sh" || return 1
  local cpu tri
  case "$QNX_ARCH" in
    x86_64)    cpu=x64;   tri=ntox86_64 ;;
    aarch64le) cpu=arm64; tri=ntoaarch64 ;;
    *) echo "unsupported arch $QNX_ARCH"; return 1 ;;
  esac
  mkdir -p "$B"
  # The QNX toolchain is set through GN arguments, upstream's toolchain file
  # untouched: its own QNX defaults are SDP 7.1's (qcc -V8.3.0) and know only
  # arm64. target_linker is empty: upstream's "ntoaarch64-ld" would become
  # -fuse-ld=ntoaarch64-ld, which gcc does not take; qcc links by itself.
  # -Wno-error: upstream builds with -Werror and GCC 12/13 warn about things the
  # compilers upstream tests with do not. Build-machine C++ gets
  # "-include cstdint": GCC 13 no longer includes <cstdint> through other
  # headers, which older protobuf sources relied on (kept for v31.1: harmless).
  # -isystem $STAGE...: the staged components' headers (zlib, sqlite, zstd).
  # The staging tree also has ports/abseil, ports/re2 and ports/protobuf
  # headers; the bundled copies win, as their -I directories are searched
  # before any -isystem one.
  # monolithic_binaries: each program links perfetto's code statically, instead
  # of all of them sharing libperfetto.so -- a library without a version in its
  # name that is perfetto's internals, not an API.
  # Left out: unit/integration tests and benchmarks (they need googletest and
  # google-benchmark in buildtools), the web UI (node, emscripten), heapprofd and
  # traced_perf (Linux/Android only), Linux's traced_probes (ftrace and /proc;
  # upstream turns it off for QNX -- traced_qnx_probes is QNX's), the ETM
  # importer and LLVM demangler (Linux/clang only), the macOS Instruments importer
  # (needs expat; macOS traces), the percentile SQL module (upstream builds
  # its own sqlite with SQLITE_ENABLE_PERCENTILE; the system sqlite does not
  # have it, so percentile() is missing), the interactive line editor (linenoise; upstream enables it on
  # Linux/macOS only) and the x86-64 AVX2 build (Linux only upstream).
  cat > "$B/args.gn" <<EOF
target_os = "qnx"
target_cpu = "$cpu"
target_triplet = "$tri"
is_debug = false
is_clang = false
target_cc = "$QNX_HOST/usr/bin/qcc -V$QCC_TARGET"
target_cxx = "$QNX_HOST/usr/bin/q++ -V$QCC_TARGET"
target_ar = "$QNX_HOST/usr/bin/nto$QNX_CPU-ar"
target_linker = ""
target_strip = ""
extra_target_cflags = "-Wno-error -isystem $STAGE$PREFIX/include $QNX_PREFIX_MAP_FLAGS"
extra_target_ldflags = "-L$STAGE$PREFIX/lib -Wl,-rpath-link,$STAGE$PREFIX/lib"
extra_host_cflags = "-Wno-error"
extra_host_cxxflags = "-include cstdint"
skip_buildtools_check = true
monolithic_binaries = true
perfetto_use_system_zlib = true
perfetto_use_system_sqlite = true
perfetto_use_system_zstd = true
enable_perfetto_unittests = false
enable_perfetto_integration_tests = false
enable_perfetto_benchmarks = false
enable_perfetto_fuzzers = false
enable_perfetto_ui = false
enable_perfetto_heapprofd = false
enable_perfetto_traced_perf = false
enable_perfetto_traced_probes = false
enable_perfetto_traced_qnx_probes = true
enable_perfetto_etm_importer = false
enable_perfetto_llvm_demangle = false
enable_perfetto_trace_processor_mac_instruments = false
enable_perfetto_trace_processor_percentile = false
enable_perfetto_trace_processor_linenoise = false
enable_perfetto_stderr_crash_dump = false
enable_perfetto_x64_cpu_opt = false
enable_perfetto_grpc = false
EOF
  "$PF_GN" gen --root="$S" "$B"
}

# What is built: the programs and the C API library by name (the default
# target would also build every tool and test GN knows about). -k 0: one pass
# reports every failing file, not just the first.
PF_TARGETS="perfetto traced traced_relay traced_qnx_probes trace_processor_shell traceconv libperfetto_c.so"
do_build() {
  ninja -C "$B" -k 0 -j"$(nproc)" $PF_TARGETS || return 1
  # The C++ SDK: upstream ships it as one amalgamated source (sdk/perfetto.cc,
  # .h; from the release's perfetto-cpp-sdk-src.zip, see do_patch) that an
  # application compiles in; its meson.build makes a static libperfetto.a from
  # it, and so does this. zlib, zstd and re2 stay off in it (the SDK's
  # defaults; perfetto_sdk_config.h would turn them on), so -lsocket is all it
  # needs.
  mkdir -p "$B/qnx-sdk"
  "$QNX_HOST/usr/bin/q++" -V"$QCC_TARGET" -std=c++17 -O2 -fPIC -D_QNX_SOURCE $QNX_PREFIX_MAP_FLAGS \
    -c "$S/sdk/perfetto.cc" -o "$B/qnx-sdk/perfetto.o" \
    && rm -f "$B/qnx-sdk/libperfetto.a" && "$QNX_HOST/usr/bin/nto$QNX_CPU-ar" rcs "$B/qnx-sdk/libperfetto.a" "$B/qnx-sdk/perfetto.o"
}

do_install() {
  local strip="$QNX_HOST/usr/bin/nto$QNX_CPU-strip" p
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/lib/pkgconfig" "$STAGE$PREFIX/include/perfetto-sdk" \
    "$STAGE$PREFIX/share/perfetto/protos/perfetto/trace" "$STAGE$PREFIX/share/perfetto/configs"
  # GN builds with -g; the debug information is left out of what is installed
  # (trace_processor_shell alone is hundreds of MB with it). Symbols stay.
  for p in perfetto traced traced_relay traced_qnx_probes trace_processor_shell traceconv; do
    install -m 755 "$B/$p" "$STAGE$PREFIX/bin/$p"
    "$strip" --strip-debug "$STAGE$PREFIX/bin/$p"
  done
  install -m 755 "$B/libperfetto_c.so" "$STAGE$PREFIX/lib/libperfetto_c.so"
  "$strip" --strip-debug "$STAGE$PREFIX/lib/libperfetto_c.so"
  install -m 644 "$B/qnx-sdk/libperfetto.a" "$STAGE$PREFIX/lib/libperfetto.a"
  "$strip" --strip-debug "$STAGE$PREFIX/lib/libperfetto.a"
  # C API headers: include/perfetto/public (what libperfetto_c exports) and the
  # generated protozero headers under it.
  ( cd "$S/include" && find perfetto/public -name '*.h' -exec install -D -m 644 {} "$STAGE$PREFIX/include/{}" \; )
  install -m 644 "$S/sdk/perfetto.h" "$STAGE$PREFIX/include/perfetto-sdk/perfetto.h"
  # The trace format, for tools that decode traces themselves (upstream's
  # meson.build installs it too; pkg-config variable pkgdatadir).
  install -m 644 "$S/protos/perfetto/trace/perfetto_trace.proto" "$STAGE$PREFIX/share/perfetto/protos/perfetto/trace/"
  install -m 644 "$S/test/configs/qnx_probes.cfg" "$STAGE$PREFIX/share/perfetto/configs/qnx_probes.cfg"
  cat > "$STAGE$PREFIX/lib/pkgconfig/perfetto.pc" <<EOF
prefix=$PREFIX
libdir=\${prefix}/lib
includedir=\${prefix}/include
pkgdatadir=\${prefix}/share/perfetto/protos/perfetto/trace

Name: perfetto
Description: Perfetto tracing SDK (C++, amalgamated; #include <perfetto.h>)
Version: $VERSION
Cflags: -I\${includedir}/perfetto-sdk
Libs: -L\${libdir} -lperfetto -lsocket
EOF
  cat > "$STAGE$PREFIX/lib/pkgconfig/perfetto_c.pc" <<EOF
prefix=$PREFIX
libdir=\${prefix}/lib
includedir=\${prefix}/include

Name: perfetto_c
Description: Perfetto tracing SDK, stable C API (#include <perfetto/public/...>)
Version: $VERSION
Cflags: -I\${includedir}
Libs: -L\${libdir} -lperfetto_c
EOF
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
