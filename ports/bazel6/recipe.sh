# Bazel 6.6.0 (the bazel command: the C++ client with the Java server and the
# embedded tools appended to it as a zip archive), installed as
# /usr/local/bin/bazel. Carries QNX's own port: qnx-ports/aports extra/bazel6,
# the bazel6 6.5.0 package oss.qnx.com ships -- its qnx.patch on upstream's
# distribution archive is patches/0001 (on 6.6.0 without its --add-opens hunk, upstream now). The server runs on the
# openjdk25 package (patches/0002: its place under /usr/local, and bash's).
#
# Built here as a cross build from Linux; QNX builds its package on QNX, with
# Bazel bootstrapping itself there. Upstream's compile.sh does it in two steps,
# and both run on the build machine:
#  1. javac compiles Bazel's Java sources into a bootstrap Bazel (a jar, no
#     native code), run by the build machine's JDK: BOOT_JDK, or
#     hosttools/boot-jdk (the boot JDK of the openjdk25 recipe), or the Linux
#     JDK that recipe builds. A JDK 21 or later (-proc:full); QNX builds with 25.
#  2. that Bazel builds //src:bazel_nojdk. The server jar is the same for every
#     platform; the client, the JNI library (libunix_jni.so), process-wrapper,
#     build-runfiles and daemonize are C++ and are built for QNX: the target
#     platform is //qnx_cross:target (@platforms//os:qnx + the CPU;
#     patches/0004 lets compile.sh take it), and the C++ toolchain for it is
#     the SDP's gcc, described in qnx_cross/BUILD, which do_configure writes
#     because it holds this machine's SDP paths. The tools the build itself
#     runs (protoc, the gRPC plugins, singlejar, ijar) are built for the build
#     machine by Bazel's own automatic toolchain (gcc/g++ on PATH).
# --cpu=qnx_x64 / qnx_arm64 is what Bazel on QNX detects for itself: with the
# build machine's value (k8) Abseil's BUILD files would add x86 options
# (-maes -msse4.1) to an aarch64 build.
#
# libunix_jni.so includes the JDK's jni_md.h for the *target*, which the
# patched BUILD files take from the JDK Bazel runs on (include/qnx/jni_md.h):
# a Linux JDK has include/linux only. do_configure makes a directory of links
# to the build JDK with the staged openjdk25's include/qnx added, and that is
# JAVA_HOME for the build; hence openjdk25 in DEPS.
#
# protobuf, gRPC and Abseil: patches/0001 replaces the copies in the archive's
# derived/distdir by QNX's forks (they carry the QNX source changes). do_fetch
# downloads the three with pinned checksums into derived/distdir, so the build
# takes them from there (--distdir) and needs no network.
#
# The installed file is not stripped: stripping cuts off the appended archive.
# No bash completion: generating it runs the built bazel.
VERSION=6.6.0
TARBALL=https://github.com/bazelbuild/bazel/releases/download/6.6.0/bazel-6.6.0-dist.zip
SHA256=276c395ab589d36317b52d3cddf70c026a975793c53f3e855c4f104e10da7fcd
DEPS="openjdk25"
# The server is started with openjdk25's java, genrules and tests with bash
# (patches/0002): programs Bazel executes, no DT_NEEDED names them.
RUNTIME_DEPS="openjdk25 bash"
BUILDSYS=custom
# QNX's forks, as patches/0001 names them in distdir_deps.bzl: URL, SHA-256.
_BAZEL_FORKS="
https://github.com/qnx-ports/protobuf/archive/qnx-v3.19.6.tar.gz 06897227957e7b5b361922729a6aa02f5eb86239598c80c76c646de7347a4eb2
https://github.com/qnx-ports/grpc/archive/qnx-v1.47.0.tar.gz 20b641cef20249350b08da91833332b551a1f78264f626bbf21ce22efbe91b76
https://github.com/qnx-ports/abseil-cpp/archive/qnx-20230802.0.tar.gz cb72959836f2c98b673a7ce66ce6b7c8a2870e191c0faa68793ddc82ebc37892
"
# A zip archive without a top-level directory: the default fetch (tar,
# --strip-components=1) cannot unpack it.
do_fetch() {
  local tb="$WS/dist/$(basename "$TARBALL")" u s f; mkdir -p "$WS/dist" "$SRCROOT"
  [ -f "$tb" ] || curl -fsSL --retry 3 -o "$tb" "$TARBALL" || return 1
  echo "$SHA256  $tb" | sha256sum -c --status || { echo "bazel6: checksum mismatch: $tb"; return 1; }
  unzip -q -d "$SRCROOT" "$tb" || return 1
  # Bazel looks a repository's archive up in --distdir by the URL's file name.
  # dist/ keeps them under the project's name too: the three would collide.
  while read -r u s; do
    [ -n "$u" ] || continue
    f="$WS/dist/bazel6-$(echo "$u" | cut -d/ -f5)-$(basename "$u")"
    [ -f "$f" ] || curl -fsSL --retry 3 -o "$f" "$u" || return 1
    echo "$s  $f" | sha256sum -c --status || { echo "bazel6: checksum mismatch: $f"; return 1; }
    cp "$f" "$SRCROOT/derived/distdir/$(basename "$u")" || return 1
  done <<EOF
$_BAZEL_FORKS
EOF
}
_bazel_boot_jdk() {
  local j
  for j in "${BOOT_JDK:-}" "$WS/hosttools/boot-jdk" "$BUILD_DIR"/host/openjdk25-*/images/jdk; do
    [ -n "$j" ] && [ -x "$j/bin/javac" ] && { echo "$j"; return 0; }
  done
  return 1
}
do_configure() {
  local boot cpu bcpu tp inc d
  boot=$(_bazel_boot_jdk) || { echo "no JDK (21 or later) for the build machine: set BOOT_JDK or unpack one in hosttools/boot-jdk (see the openjdk25 recipe)"; return 1; }
  inc="$STAGE_SYSROOT$PREFIX/lib/jvm/java-25-openjdk/include/qnx"
  [ -f "$inc/jni_md.h" ] || { echo "no $inc/jni_md.h: build openjdk25 first"; return 1; }
  # compile.sh builds inside its source tree (output/, scripts/bootstrap/BUILD),
  # and the tree is shared by both architectures: a copy per build directory.
  # Bazel leaves directories of an interrupted build without write permission.
  [ ! -d "$B" ] || chmod -R u+w "$B" 2>/dev/null
  rm -rf "$B" && mkdir -p "$B" && cp -a "$S/." "$B/" || return 1
  # The build JDK with the target's jni_md.h (see the header).
  mkdir -p "$B/_jdk/include" || return 1
  for d in "$boot"/*; do [ "$(basename "$d")" = include ] || ln -s "$d" "$B/_jdk/"; done
  ln -s "$boot"/include/* "$B/_jdk/include/" && ln -s "$inc" "$B/_jdk/include/qnx" || return 1
  # The QNX platform and the SDP's gcc as its C++ toolchain. gcc, not g++, is
  # the driver for compiling and linking, as in every Bazel Unix toolchain: the
  # C++ library is named for the link (libc++, QNX's; -lsocket where needed is
  # in the patched BUILD files). The SDP's gcc reads QNX_HOST and QNX_TARGET
  # (--action_env in do_build). Headers it finds by itself are declared by
  # directory: Bazel checks every included file against that list.
  if [ "$QNX_CPU" = aarch64 ]; then cpu=qnx_arm64 bcpu=aarch64; else cpu=qnx_x64 bcpu=x86_64; fi
  tp="$QNX_HOST/usr/bin/nto$QNX_CPU"
  # protobuf's BUILD links -lpthread on everything that is not Android or
  # MSVC, and Bazel's own blaze_util library -lrt on everything it has no
  # condition for. QNX 8 has those functions in libc and the SDP neither
  # library: empty archives of those names, on the toolchain's library path.
  mkdir -p "$B/qnx_cross/lib" || return 1
  for d in pthread rt; do printf '!<arch>\n' > "$B/qnx_cross/lib/lib$d.a" || return 1; done
  mkdir -p "$B/qnx_cross" && cat > "$B/qnx_cross/BUILD" <<EOF
load("@bazel_tools//tools/cpp:unix_cc_toolchain_config.bzl", "cc_toolchain_config")

package(default_visibility = ["//visibility:public"])

platform(
    name = "target",
    constraint_values = ["@platforms//os:qnx", "@platforms//cpu:$bcpu"],
)

filegroup(name = "empty")

cc_toolchain_config(
    name = "config",
    cpu = "$cpu",
    compiler = "gcc",
    toolchain_identifier = "qnx-sdp-gcc-$cpu",
    host_system_name = "local",
    target_system_name = "$QNX_TRIPLE",
    target_libc = "qnx",
    abi_version = "qnx8",
    abi_libc_version = "qnx8",
    cxx_builtin_include_directories = [
        "$QNX_HOST",
        "$QNX_TARGET",
        "$(readlink -f "$QNX_HOST")",
        "$(readlink -f "$QNX_TARGET")",
    ],
    tool_paths = {
        "gcc": "$tp-gcc",
        "cpp": "$tp-cpp",
        "ar": "$tp-ar",
        "ld": "$tp-ld",
        "nm": "$tp-nm",
        "objcopy": "$tp-objcopy",
        "objdump": "$tp-objdump",
        "strip": "$tp-strip",
        "gcov": "$tp-gcov",
        "llvm-cov": "/bin/false",
        "dwp": "/bin/false",
    },
    compile_flags = ["-D_QNX_SOURCE", "-w"$(printf ', "%s"' $QNX_PREFIX_MAP_FLAGS)],
    dbg_compile_flags = ["-g"],
    opt_compile_flags = ["-g0", "-O2", "-DNDEBUG", "-ffunction-sections", "-fdata-sections"],
    cxx_flags = ["-std=c++17"],
    link_flags = ["-L$B/qnx_cross/lib"],
    link_libs = ["-lc++", "-lm"],
    opt_link_flags = ["-Wl,--gc-sections"],
    unfiltered_compile_flags = [
        "-no-canonical-prefixes",
        "-fno-canonical-system-headers",
        "-Wno-builtin-macro-redefined",
        "-D__DATE__=\"redacted\"",
        "-D__TIMESTAMP__=\"redacted\"",
        "-D__TIME__=\"redacted\"",
    ],
    supports_start_end_lib = False,
)

cc_toolchain(
    name = "cc",
    toolchain_identifier = "qnx-sdp-gcc-$cpu",
    toolchain_config = ":config",
    all_files = ":empty",
    ar_files = ":empty",
    as_files = ":empty",
    compiler_files = ":empty",
    dwp_files = ":empty",
    linker_files = ":empty",
    objcopy_files = ":empty",
    strip_files = ":empty",
    supports_param_files = 1,
)

toolchain(
    name = "toolchain",
    target_compatible_with = ["@platforms//os:qnx", "@platforms//cpu:$bcpu"],
    toolchain = ":cc",
    toolchain_type = "@bazel_tools//tools/cpp:toolchain_type",
)

# For --crosstool_top: Bazel 6 still analyzes the suite that option names for
# the target's --cpu, also when the toolchain itself comes from toolchain
# resolution, and the automatic one (@local_config_cc) knows the build
# machine's CPU only.
cc_toolchain_suite(
    name = "suite",
    toolchains = {
        "$cpu": ":cc",
        "$cpu|gcc": ":cc",
    },
)
EOF
}
# Without the target's compiler variables: Bazel's automatic toolchain for the
# build machine reads CC, and compile.sh hands the whole environment on.
# BAZEL_WRKDIR keeps the bootstrap's output, Bazel's output base and its
# temporary files inside the build directory. EMBED_LABEL is what
# "bazel --version" prints. --tool_java_runtime_version=local_jdk as in QNX's
# build: the Java tools run on the build JDK, nothing is downloaded.
# --crosstool_top/--host_crosstool_top: see the suite in qnx_cross/BUILD; the
# tools for the build machine keep the automatic toolchain.
do_build() {
  local cpu; cpu=$([ "$QNX_CPU" = aarch64 ] && echo qnx_arm64 || echo qnx_x64)
  cd "$B" && env -u CC -u CXX -u CPP -u AR -u LD -u CFLAGS -u CXXFLAGS -u CPPFLAGS -u LDFLAGS \
    -u BAZEL -u JAVA_TOOL_OPTIONS \
    JAVA_HOME="$B/_jdk" BAZEL_WRKDIR="$B/_work" EMBED_LABEL="$VERSION" VERBOSE=yes \
    BAZEL_TARGET_PLATFORM=//qnx_cross:target \
    EXTRA_BAZEL_ARGS="--tool_java_runtime_version=local_jdk --cpu=$cpu --incompatible_enable_cc_toolchain_resolution --extra_toolchains=//qnx_cross:toolchain --crosstool_top=//qnx_cross:suite --host_crosstool_top=@bazel_tools//tools/cpp:toolchain --action_env=QNX_HOST --action_env=QNX_TARGET --jobs=${JOBS:-$(nproc)}" \
    bash ./compile.sh
}
# output/bazel must be a QNX program with its archive intact (unzip -t reads
# the appended archive; the server jar is in it).
do_install() {
  local f="$B/output/bazel"
  [ -f "$f" ] || { echo "no $f"; return 1; }
  grep -aq 'ldqnx-64\.so' "$f" || { echo "$f is not a QNX program (no ldqnx-64.so interpreter)"; return 1; }
  # (no "unzip -l | grep -q": grep leaving early fails the pipeline under pipefail)
  unzip -tq "$f" >/dev/null && unzip -tq "$f" A-server.jar >/dev/null || { echo "$f: the appended archive is damaged or has no server jar"; return 1; }
  install -d "$STAGE$PREFIX/bin" && install -m755 "$f" "$STAGE$PREFIX/bin/bazel"
}
