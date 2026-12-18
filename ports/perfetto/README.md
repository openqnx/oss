# perfetto 52.0

> Perfetto system-wide tracing: the tracing service (traced, traced_relay), the perfetto command-line client, QNX kernel events (traced_qnx_probes), the trace processor (SQL over traces), traceconv, and the client SDKs (C++ libperfetto.a, C libperfetto_c.so)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/google/perfetto.git (tag `v52.0`) |
| Build system | custom (see recipe) |
| QNX patches | 11 |
| Build dependencies | [`zlib`](../zlib/) [`sqlite`](../sqlite/) [`jsoncpp`](../jsoncpp/) |
| Run-time dependencies | [`jsoncpp`](../jsoncpp/) [`sqlite`](../sqlite/) [`zlib`](../zlib/) |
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
./scripts/qnxbuild zlib sqlite jsoncpp
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v52.0 --recurse-submodules --shallow-submodules \
    https://github.com/google/perfetto.git src/perfetto
```

### 3. Apply the QNX patches

11 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/perfetto < ports/perfetto/patches/0001-gn-system-jsoncpp.patch
patch -p1 -d src/perfetto < ports/perfetto/patches/0002-qnx-config-proto.patch
patch -p1 -d src/perfetto < ports/perfetto/patches/0003-traced-qnx-probes.patch
patch -p1 -d src/perfetto < ports/perfetto/patches/0004-c-api-headers-as-c.patch
patch -p1 -d src/perfetto < ports/perfetto/patches/0005-gn-traced-relay-integrationtests.patch
patch -p1 -d src/perfetto < ports/perfetto/patches/0006-gn-build-libperfetto-c.patch
patch -p1 -d src/perfetto < ports/perfetto/patches/0007-qnx-v4l2-major-minor-macros.patch
patch -p1 -d src/perfetto < ports/perfetto/patches/0008-qnx-symbolizer-nftw.patch
patch -p1 -d src/perfetto < ports/perfetto/patches/0009-qnx-link-libregex.patch
patch -p1 -d src/perfetto < ports/perfetto/patches/0010-qnx-sdk-major-minor-macros.patch
patch -p1 -d src/perfetto < ports/perfetto/patches/0011-qnx-getpeereid-gid.patch
```

**[`0001-gn-system-jsoncpp.patch`](patches/0001-gn-system-jsoncpp.patch)** — gn: option to use the system jsoncpp (perfetto_use_system_jsoncpp)

> perfetto's GN build has switches to link the zlib, sqlite and protobuf of the
> system instead of the copies tools/install-build-deps downloads into
> buildtools/ (perfetto_use_system_zlib, ...), but none for jsoncpp, which the
> trace processor uses for JSON traces and JSON export. This adds
> perfetto_use_system_jsoncpp (default false, so nothing changes unless it is
> set): the "jsoncpp" group then links libjsoncpp and takes <json/*.h> from the
> include path, with the same JSON_USE_EXCEPTION=0 and warning setting the
> buildtools copy gets. On QNX the jsoncpp component (ports/jsoncpp) is linked,
> so there is one jsoncpp on the system rather than a second one compiled into
> trace_processor_shell.

Touches: `gn/BUILD.gn`, `gn/perfetto.gni` · Upstream status: QNX-specific

**[`0002-qnx-config-proto.patch`](patches/0002-qnx-config-proto.patch)** — protos: QnxConfig, the configuration of the qnx.kernel data source

> traced_qnx_probes (next patch) is configured per tracing session through
> DataSourceConfig.qnx_config (QnxConfig: tracelog buffer counts, wide or fast
> kernel events, the parser's page cache). perfetto v52.0 does not have that
> message yet; it was added upstream later, with field number 150, as part of
> the QNX probe work of qnx-ports/perfetto. This adds the same
> protos/perfetto/config/qnx/qnx_config.proto (taken from
> https://github.com/qnx-ports/perfetto, branch qnx-main, commit
> fa7eb3bf5c3798c8d2f3a7f0528764edb436c244; Apache-2.0) and the field, so
> that a trace config text "qnx_config { ... }" is understood by the perfetto
> command-line client and the field number agrees with later releases.

Touches: `protos/perfetto/config/BUILD.gn`, `protos/perfetto/config/data_source_config.proto`, `protos/perfetto/config/qnx/BUILD.gn`, `protos/perfetto/config/qnx/qnx_config.proto` · Upstream status: QNX-specific

**[`0003-traced-qnx-probes.patch`](patches/0003-traced-qnx-probes.patch)** — traced_qnx_probes: QNX kernel events as a perfetto data source (from qnx-ports)

> Upstream turns traced_probes off on QNX: it reads ftrace and /proc, which
> QNX does not have, so on QNX the tracing service had no system data source.
> QNX's own source of scheduling data is the kernel event log (instrumented
> kernel, libtracelog). qnx-ports/perfetto wrote traced_qnx_probes for that: a
> producer that registers the data source "qnx.kernel", runs tracelog while a
> session is active, decodes the kernel events (thread created/running/ready/
> blocked/dead, thread names, process creation) and writes them as perfetto's
> OS-neutral generic kernel events (GenericKernelTaskStateEvent,
> GenericKernelTaskRenameEvent, GenericKernelProcessTree), which the trace
> processor of v52.0 already imports into its thread_state, thread and process
> tables.
>
> Source: https://github.com/qnx-ports/perfetto, branch qnx-main, commit
> fa7eb3bf5c3798c8d2f3a7f0528764edb436c244 (2026-04-20; Apache-2.0, the same
> licence as perfetto): src/traced/qnx_probes/ as it is there, with its QNX 8.0
> support and later fixes (bounds checks, page cache, CPU events, priority
> inheritance events ignored), and test/configs/qnx_probes.cfg. Changed here:
> - GenericKernelProcessTree.Thread.is_idle is not set: v52.0's trace format
>   has no such field (added upstream after v52.0).
> - libtracelog is linked by this program only. qnx-ports adds it to every
>   QNX binary in gn/standalone/BUILD.gn.
> - tracelog_acquire() is tried after the options are read, so --help and
>   --version answer without touching the kernel event log; --help is added.
> - Not taken from qnx-ports: the 1 MB IPC buffer ("WARNING HACK: TODO REVERT"
>   in include/perfetto/ext/ipc/basic_types.h), the getaddrinfo change for
>   QNX 7.1 (_NTO_VERSION <= 710), and the build changes for newer upstream
>   sources (abseil, re2) that v52.0 does not have.
> gn/perfetto.gni gets enable_perfetto_traced_qnx_probes (on for QNX with the
> platform services, as in qnx-ports) and BUILD.gn adds the program to "all".

Touches: `BUILD.gn`, `gn/perfetto.gni`, `src/traced/qnx_probes/BUILD.gn`, `src/traced/qnx_probes/kernel/BUILD.gn`, `src/traced/qnx_probes/kernel/kernel_data_source.cc`, `src/traced/qnx_probes/kernel/kernel_data_source.h` … · Upstream status: QNX-specific

**[`0004-c-api-headers-as-c.patch`](patches/0004-c-api-headers-as-c.patch)** — Make the C API headers pb_decoder.h and tracing_session.h compile as C

> Two headers of the stable C API (include/perfetto/public) do not compile as
> C, though the API is meant for C programs:
> - pb_decoder.h uses bool without <stdbool.h> and the struct type
>   PerfettoPbDecoderField without the "struct" keyword (C needs it);
> - tracing_session.h returns nullptr from an inline function; it now uses
>   PERFETTO_NULL from compiler.h (nullptr in C++, NULL in C).
> Headers only: the ABI, libperfetto_c.so and C++ users are unchanged.
> Seen with gcc -std=c11 (and qcc) on test_perfetto_c.c.

Touches: `include/perfetto/public/pb_decoder.h`, `include/perfetto/public/tracing_session.h` · Upstream status: QNX-specific

**[`0005-gn-traced-relay-integrationtests.patch`](patches/0005-gn-traced-relay-integrationtests.patch)** — Define traced_relay's integration tests only when integration tests are on

> gn gen failed with integration tests off (args enable_perfetto_integration_tests
> = false):
>   ERROR Unresolved dependencies.
>   //src/traced_relay:integrationtests needs //test:test_helper
> src/traced_relay/BUILD.gn defines its integrationtests source set
> unconditionally, while test:test_helper exists only when integration tests,
> benchmarks or fuzzers are on; GN resolves every target of a loaded build file,
> and traced_relay's file is loaded for the traced_relay program. The source set
> is now defined only with enable_perfetto_integration_tests, as the root
> BUILD.gn already uses it only then. No change to any built program.

Touches: `src/traced_relay/BUILD.gn` · Upstream status: QNX-specific

**[`0006-gn-build-libperfetto-c.patch`](patches/0006-gn-build-libperfetto-c.patch)** — Build libperfetto_c.so, the C SDK library, on QNX

> libperfetto_c.so, the library of the stable C SDK (include/perfetto/public),
> is what other ports link with, but upstream builds it only for its examples
> and tests: nothing else names src/shared_lib, so with tests off GN never
> loads that build file and ninja answered "unknown target 'libperfetto_c.so'".
> On QNX the root BUILD.gn now adds src/shared_lib:libperfetto_c to the
> default targets (with the platform services, as traced is).

Touches: `BUILD.gn` · Upstream status: QNX-specific

**[`0007-qnx-v4l2-major-minor-macros.patch`](patches/0007-qnx-v4l2-major-minor-macros.patch)** — Undefine QNX's major()/minor() macros in the v4l2 tracker

> QNX's <sys/types.h>, reached through <memory>, defines major() and minor()
> as macros. The generated v4l2.pbzero.h has accessors of those names, and
> v4l2_tracker.cc failed to compile ("expected unqualified-id before 'int'" at
> "int32_t minor() const"). The tracker undefines the two macros after its
> includes of system headers; it never uses the macros.

Touches: `src/trace_processor/importers/ftrace/v4l2_tracker.cc` · Upstream status: QNX-specific

**[`0008-qnx-symbolizer-nftw.patch`](patches/0008-qnx-symbolizer-nftw.patch)** — Walk symbol directories with nftw on QNX, which has no fts

> QNX has no <fts.h>, so src/profiling/symbolizer/filesystem_posix.cc did not
> compile (the local symbolizer is on: perfetto's build_config.h sets OS_LINUX
> on QNX). On QNX WalkDirectories now uses nftw(3) from <ftw.h>: the regular
> files of every directory, following symbolic links as FTS_LOGICAL does; a
> directory that cannot be read is skipped, as fts reports it as an error
> entry. trace_processor_shell and traceconv use this to find binaries for
> symbolization.

Touches: `src/profiling/symbolizer/filesystem_posix.cc` · Upstream status: QNX-specific

**[`0009-qnx-link-libregex.patch`](patches/0009-qnx-link-libregex.patch)** — Link libregex for POSIX regex on QNX

> trace_processor_shell and traceconv did not link on QNX: undefined references
> to regcomp, regexec and regfree. The trace processor uses POSIX <regex.h>,
> which QNX implements in libregex (libregex.so.1, part of the SDP), not in
> libc. The regex source set now links libregex on QNX; GN carries the library
> to every program that uses it.

Touches: `src/trace_processor/util/BUILD.gn` · Upstream status: QNX-specific

**[`0010-qnx-sdk-major-minor-macros.patch`](patches/0010-qnx-sdk-major-minor-macros.patch)** — Undefine QNX's major()/minor() macros in the one-file SDK header

> The one-file SDK did not compile on QNX: sdk/perfetto.h has protobuf
> accessors named minor() (and the same names may come as major()), and QNX's
> <sys/types.h> defines major() and minor() as function-like macros when
> _QNX_SOURCE (or another extension set) is on ("expected ')' before 'int'"
> at "int32_t minor() const"). The same header is installed for other
> programs, so the fix is in it: on QNX it includes <sys/types.h> first (that
> header has an include guard, so later includes add nothing) and undefines
> the two macros. A program that needs the macros after <perfetto.h> has to
> define them again itself (<sys/sysmacros.h> does it only on its first include).

Touches: `sdk/perfetto.h` · Upstream status: QNX-specific

**[`0011-qnx-getpeereid-gid.patch`](patches/0011-qnx-getpeereid-gid.patch)** — Pass a group id variable to getpeereid on QNX

> traced died with SIGSEGV on the first connection of any client (consumer or
> producer) on QNX 8.0.6: UnixSocket::ReadPeerCredentialsPosix calls
> getpeereid(fd, &peer_uid_, nullptr), and QNX's getpeereid() (libsocket)
> stores the group id without checking the pointer (fault at address 0 inside
> getpeereid, seen on the board). The call now passes a local gid_t. The same
> code is in the one-file SDK (sdk/perfetto.cc), changed the same way.

Touches: `src/base/unix_socket.cc`, `sdk/perfetto.cc` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/perfetto; B=build/$QNX_ARCH/perfetto; mkdir -p $B
```

```bash
do_patch() {
  local d="$SRCROOT/buildtools/protobuf"
  rm -rf "$d" && git init -q "$d" && git -C "$d" fetch -q --depth 1 "$PF_PROTOBUF_GIT" "$PF_PROTOBUF_REV" \
    && git -C "$d" -c advice.detachedHead=false checkout -q FETCH_HEAD \
    && [ "$(git -C "$d" rev-parse HEAD)" = "$PF_PROTOBUF_REV" ]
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
  # headers, which protobuf v21.12 relied on.
  # monolithic_binaries: each program links perfetto's code statically, instead
  # of all of them sharing libperfetto.so -- a library without a version in its
  # name that is perfetto's internals, not an API.
  # Left out: unit/integration tests and benchmarks (they need googletest and
  # google-benchmark in buildtools), the web UI (node, emscripten), heapprofd and
  # traced_perf (Linux/Android only), Linux's traced_probes (ftrace and /proc;
  # upstream turns it off for QNX -- traced_qnx_probes is QNX's), the ETM
  # importer and LLVM demangler (Linux/clang only), the macOS Instruments importer
  # (needs expat; macOS traces), the percentile SQL module (upstream compiles
  # sqlite's ext/misc/percentile.c into its own sqlite; the system sqlite does
  # not have it), the interactive line editor (linenoise; upstream enables it on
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
perfetto_use_system_jsoncpp = true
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
  # .h) that an application compiles in; its meson.build makes a static
  # libperfetto.a from it, and so does this.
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
- zlib, sqlite and jsoncpp are the existing components, not the copies upstream downloads into buildtools/ (perfetto_use_system_* below).
- Upstream builds with GN. Its tools/install-build-deps would download prebuilt gn, ninja and clang for the build machine and the third-party sources into buildtools/; none of that runs here: - gn: built from source by scripts/build-host-tools.sh (hosttools/bin/gn, the revision install-build-deps pins); - ninja: the build machine's; - clang: not used -- upstream builds QNX with qcc/q++ only (is_clang=false), and the build-time tools (protoc and perfetto's protoc plugins) with the build machine's gcc; - buildtools/protobuf: the one third-party source fetched (do_patch), at the commit install-build-deps pins (v21.12). It builds the host protoc and plugins, and is linked statically into trace_processor_shell (no shared library is installed). Not ports/protobuf (29.3): perfetto v52.0's protoc plugins use the libprotoc API from before protobuf 26 (upstream adapted them after v52.0), and the generated code must match the protoc that made it.
- What is built: the programs and the C API library by name (the default target would also build every tool and test GN knows about). -k 0: one pass reports every failing file, not just the first.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH perfetto`.

### 5. What it installs

57 files under `/usr/local`: 1 shared-library entries, 6 programs, 45 headers.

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
   - trace_processor_shell --help lists --query-file
   - traceconv usage lists the conversion modes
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
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | perfetto 52.0-r0 | ✅ PASS | 2026-12-13 | [log](../../tests/logs/8.0.6/x86_64/perfetto-52.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **52.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add perfetto=<version>`), sources in `ported/perfetto/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates perfetto`; port one with `scripts/port-update perfetto`.

<details><summary>recipe.sh</summary>

```bash
# perfetto: system-wide tracing for QNX -- the tracing service (traced), the
# relay for producers on another machine or VM (traced_relay), the command-line
# client (perfetto), the QNX kernel-event producer (traced_qnx_probes), the
# trace processor (trace_processor_shell, SQL over traces), traceconv, and the
# client libraries other components build against: the stable C API
# (libperfetto_c.so, <perfetto/public/...>) and the C++ SDK (libperfetto.a from
# the amalgamated sdk/perfetto.cc, <perfetto.h>, perfetto.pc).
VERSION=52.0; GIT=https://github.com/google/perfetto.git; REF=v52.0
# zlib, sqlite and jsoncpp are the existing components, not the copies upstream
# downloads into buildtools/ (perfetto_use_system_* below).
DEPS="zlib sqlite jsoncpp"
BUILDSYS=custom
# Upstream builds with GN. Its tools/install-build-deps would download prebuilt
# gn, ninja and clang for the build machine and the third-party sources into
# buildtools/; none of that runs here:
# - gn: built from source by scripts/build-host-tools.sh (hosttools/bin/gn, the
#   revision install-build-deps pins);
# - ninja: the build machine's;
# - clang: not used -- upstream builds QNX with qcc/q++ only (is_clang=false), and
#   the build-time tools (protoc and perfetto's protoc plugins) with the build
#   machine's gcc;
# - buildtools/protobuf: the one third-party source fetched (do_patch), at the
#   commit install-build-deps pins (v21.12). It builds the host protoc and
#   plugins, and is linked statically into trace_processor_shell (no shared
#   library is installed). Not ports/protobuf (29.3): perfetto v52.0's protoc
#   plugins use the libprotoc API from before protobuf 26 (upstream adapted
#   them after v52.0), and the generated code must match the protoc that made it.
PF_PROTOBUF_GIT=https://github.com/protocolbuffers/protobuf.git
PF_PROTOBUF_REV=f0dc78d7e6e331b8c6bb2d5283e06aa26883ca7c   # refs/tags/v21.12
PF_GN="$WS/hosttools/bin/gn"

do_patch() {
  local d="$SRCROOT/buildtools/protobuf"
  rm -rf "$d" && git init -q "$d" && git -C "$d" fetch -q --depth 1 "$PF_PROTOBUF_GIT" "$PF_PROTOBUF_REV" \
    && git -C "$d" -c advice.detachedHead=false checkout -q FETCH_HEAD \
    && [ "$(git -C "$d" rev-parse HEAD)" = "$PF_PROTOBUF_REV" ]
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
  # headers, which protobuf v21.12 relied on.
  # monolithic_binaries: each program links perfetto's code statically, instead
  # of all of them sharing libperfetto.so -- a library without a version in its
  # name that is perfetto's internals, not an API.
  # Left out: unit/integration tests and benchmarks (they need googletest and
  # google-benchmark in buildtools), the web UI (node, emscripten), heapprofd and
  # traced_perf (Linux/Android only), Linux's traced_probes (ftrace and /proc;
  # upstream turns it off for QNX -- traced_qnx_probes is QNX's), the ETM
  # importer and LLVM demangler (Linux/clang only), the macOS Instruments importer
  # (needs expat; macOS traces), the percentile SQL module (upstream compiles
  # sqlite's ext/misc/percentile.c into its own sqlite; the system sqlite does
  # not have it), the interactive line editor (linenoise; upstream enables it on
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
perfetto_use_system_jsoncpp = true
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
  # .h) that an application compiles in; its meson.build makes a static
  # libperfetto.a from it, and so does this.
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
