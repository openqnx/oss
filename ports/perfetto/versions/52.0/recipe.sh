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
