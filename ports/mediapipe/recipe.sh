# MediaPipe 1.5.0: Google's framework for perception pipelines (graphs of
# calculators over camera frames, with LiteRT -- the former TensorFlow Lite --
# inference). CPU inference only: built with MEDIAPIPE_DISABLE_GPU=1.
#
# Installed:
#  - lib/libmediapipe_tasks_vision.so and include/mediapipe/tasks/c: the C API
#    of the MediaPipe Tasks for vision (face detector and landmarker, gesture
#    recognizer, hand, pose and holistic landmarker, image classifier,
#    embedder and segmenter, object detector). It is upstream's own target.
#    The 0.10.26 package had libmediapipe_vision.so, made by a patch, with the
#    older API: the functions are now called Mp<Task>Create() and so on and
#    return an MpStatus, so programs have to be changed to use this version.
#  - bin/mediapipe_hand_tracking_cpu: QNX's hand tracking example. Camera
#    frames from the QNX Sensor Framework (--camera_unit), the result on a
#    Screen window or in a video file (--output_video_path).
#  - bin/mediapipe_hand_tracking_tflite: the same graph run once over a video
#    file, no camera and no window.
#  - bin/mediapipe_hello_world: a graph of two pass-through calculators; needs
#    no model and no hardware.
#  - share/mediapipe: the graph descriptions the two hand tracking programs
#    are started with (--calculator_graph_config_file) and the label file of
#    the handedness classifier, laid out as the graphs name them
#    (mediapipe/graphs/..., mediapipe/modules/...).
# No model file is installed. The hand tracking programs read
# mediapipe/modules/palm_detection/palm_detection_full.tflite and
# mediapipe/modules/hand_landmark/hand_landmark_full.tflite relative to the
# directory they are started in (or --resource_root_dir); the C API takes the
# path of a .task model bundle in its options.
#
# Not in the package:
#  - the interactive segmenter and the mask tracker: upstream publishes their
#    headers only, not the code. Their headers are not installed. The face
#    stylizer, which 0.10.26 had, has no C API any more.
#  - GPU inference: MediaPipe's GPU path is OpenGL ES compute, Metal or
#    WebGPU, chosen when it is built and then used without being asked for.
#  - the text, audio, decision and retrieval libraries of the C API: as in
#    the 0.10.26 package, vision only.
#
# Built with Bazel 7.7.0, the version upstream names (.bazelversion). It is a
# cross build from Linux:
#  - Bazel itself is upstream's release binary for the build machine (do_fetch,
#    checksum pinned; it carries its own Java runtime).
#  - The target platform is //qnx_cross:target (@platforms//os:qnx + the CPU)
#    and its C++ toolchain is the SDP's gcc with QNX's libc++, described in
#    qnx_cross/BUILD, which do_configure writes because it holds this
#    machine's SDP paths. --cpu, the older way to name a target, is k8 or
#    aarch64: XNNPACK, ruy and pthreadpool choose their files and gcc options
#    by those names, and what is specific to Linux is chosen by the platform.
#  - The programs the build runs (protoc, the graph and resource encoders)
#    are built for the build machine by Bazel's automatic toolchain (gcc on
#    PATH). Python for the build is the one rules_python downloads.
#  - OpenCV is the opencv package (the workspace's @linux_opencv: the staged
#    headers, the shared libraries by name). Everything else the workspace
#    names is downloaded by Bazel while it builds, with the checksums pinned
#    there, and linked statically: LiteRT, XNNPACK, Abseil 20260526.0,
#    protobuf 6.31.1, RE2, glog, gflags, FlatBuffers, Eigen, ruy, cpuinfo,
#    pthreadpool, FarmHash, ... -- the BUILD files reach into those source
#    trees and the generated protobuf code only fits the protobuf it was made
#    with, so the packaged versions of them cannot stand in. The library
#    exports its C API only, so they do not meet the packaged ones. The two
#    model files the example targets list as data are downloaded too and stay
#    in the build directory. do_install lists the downloaded repositories that
#    objects for the target were compiled from and stops at one whose license
#    text it does not install.
#  - files/MODULE.bazel.lock pins the checksums of the module descriptions
#    Bazel reads from the Bazel Central Registry (the registry's archives are
#    pinned in those).
#  - One of the modules (aspect_tools_telemetry, through the JavaScript rules)
#    sends a usage report from the build machine when Bazel sets it up.
#    _mp_bazel switches that off with the variables it documents.
# Everything Bazel writes (output base, repository cache, temporary files)
# stays inside the build directory.
VERSION=1.5.0
TARBALL=https://github.com/google-ai-edge/mediapipe/archive/refs/tags/v1.5.0.tar.gz
SHA256=2773095b167990d06ae54e066e774870e5820c3b0c2d5d7805dffae624bc90bb
_BAZEL_URL=https://github.com/bazelbuild/bazel/releases/download/7.7.0/bazel-7.7.0-linux-x86_64
_BAZEL_SHA256=fe7e799cbc9140f986b063e06800a3d4c790525075c877d00a7112669824acbf
DEPS="opencv"
BUILDSYS=custom
_MP_TARGETS="//mediapipe/tasks/c:mediapipe_tasks_vision
//mediapipe/examples/qnx/hand_tracking:hand_tracking_cpu
//mediapipe/examples/desktop/hand_tracking:hand_tracking_tflite
//mediapipe/examples/desktop/hello_world:hello_world"
do_fetch() {
  local tb="$WS/dist/mediapipe-$VERSION.tar.gz" bz="$WS/dist/$(basename "$_BAZEL_URL")"
  mkdir -p "$WS/dist" "$SRCROOT"
  [ -f "$bz" ] || curl -fsSL --retry 3 -o "$bz" "$_BAZEL_URL" || return 1
  echo "$_BAZEL_SHA256  $bz" | sha256sum -c --status || { echo "mediapipe: checksum mismatch: $bz"; rm -f "$bz"; return 1; }
  [ -f "$tb" ] || curl -fsSL --retry 3 -o "$tb" "$TARBALL" || return 1
  echo "$SHA256  $tb" | sha256sum -c --status || { echo "mediapipe: checksum mismatch: $tb"; rm -f "$tb"; return 1; }
  tar xf "$tb" -C "$SRCROOT" --strip-components=1
}
do_configure() {
  local cpu bcpu tp d pm="" bz="$WS/dist/$(basename "$_BAZEL_URL")" w="$B/src"
  local inc="$STAGE_SYSROOT$PREFIX/include" lib="$STAGE_SYSROOT$PREFIX/lib"
  echo "$_BAZEL_SHA256  $bz" | sha256sum -c --status || { echo "no Bazel for the build machine: $bz"; return 1; }
  [ -f "$inc/opencv4/opencv2/core.hpp" ] || { echo "no staged OpenCV headers: build opencv first"; return 1; }
  # Bazel leaves directories of an interrupted build without write permission.
  [ ! -d "$B" ] || chmod -R u+w "$B" 2>/dev/null
  rm -rf "$B" && mkdir -p "$B/_host" "$B/_work/home" "$B/_work/tmp" "$w" && cp -a "$S/." "$w/" || return 1
  install -m755 "$bz" "$B/_host/bazel" || return 1
  install -m644 "$WS/ports/mediapipe/files/MODULE.bazel.lock" "$w/MODULE.bazel.lock" || return 1

  # @linux_opencv: an installed OpenCV 4, as third_party/opencv_linux.BUILD
  # describes one (the libraries by name, without optflow, see patches/0004),
  # but without the headers as files of the repository: the staged include
  # directory is given to the compiler (-isystem in the options below) and
  # declared to Bazel as one of the toolchain's own, like the SDP's.
  mkdir -p "$B/_repo/opencv" && echo 'workspace(name = "linux_opencv")' > "$B/_repo/opencv/WORKSPACE" \
    && cat > "$B/_repo/opencv/BUILD.bazel" <<'EOT' || return 1
cc_library(
    name = "opencv",
    linkopts = [
        "-l:libopencv_core.so",
        "-l:libopencv_calib3d.so",
        "-l:libopencv_features2d.so",
        "-l:libopencv_highgui.so",
        "-l:libopencv_imgcodecs.so",
        "-l:libopencv_imgproc.so",
        "-l:libopencv_video.so",
        "-l:libopencv_videoio.so",
    ],
    visibility = ["//visibility:public"],
)
EOT

  # The QNX platform and the SDP's gcc as its C++ toolchain. gcc, not g++, is
  # the driver for compiling and linking, as in every Bazel Unix toolchain: the
  # C++ library is named for the link (libc++, QNX's). The SDP's gcc reads
  # QNX_HOST and QNX_TARGET (--action_env below). Headers it finds by itself
  # are declared by directory: Bazel checks every included file against that
  # list.
  if [ "$QNX_CPU" = aarch64 ]; then cpu=aarch64 bcpu=aarch64; else cpu=k8 bcpu=x86_64; fi
  tp="$QNX_HOST/usr/bin/nto$QNX_CPU"
  # BUILD files link -lpthread, -lrt and -ldl on everything they have no
  # other condition for. QNX 8 has those functions in libc and the SDP none
  # of the three libraries: empty archives of those names, on the toolchain's
  # library path.
  mkdir -p "$w/qnx_cross/lib" || return 1
  for d in pthread rt dl; do printf '!<arch>\n' > "$w/qnx_cross/lib/lib$d.a" || return 1; done
  # The prefix map options as further entries of compile_flags (none when the
  # variable is empty).
  for d in $QNX_PREFIX_MAP_FLAGS; do pm="$pm, \"$d\""; done
  cat > "$w/qnx_cross/BUILD" <<EOT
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
        "$inc/opencv4",
        "$(readlink -f "$inc/opencv4")",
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
    compile_flags = ["-D_QNX_SOURCE", "-w"$pm],
    dbg_compile_flags = ["-g"],
    opt_compile_flags = ["-g0", "-O2", "-DNDEBUG", "-ffunction-sections", "-fdata-sections"],
    cxx_flags = ["-std=c++20"],
    link_flags = ["-L$w/qnx_cross/lib"],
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
EOT
  # The build's options, read by every Bazel command through the workspace's
  # .bazelrc ("try-import %workspace%/.user.bazelrc").
  #  - --force_pic: one set of objects for the library and the programs
  #    instead of two.
  #  - -Wno-narrowing: gcc makes an error of some narrowing conversions that
  #    the sources, written for clang, contain.
  #  - __LITTLE_ENDIAN__ (which clang predefines and gcc does not) and
  #    FARMHASH_LITTLE_ENDIAN: told the byte order, FarmHash's header and
  #    source do not look for it in <endian.h> and <byteswap.h>, which QNX
  #    does not have.
  #  - <algorithm> before FarmHash's source: the source defines a macro
  #    x86_64 (as 1) and includes <algorithm> after it, which leads to QNX's
  #    <sys/cpuinline.h>, whose path is made from the word x86_64.
  #  - LiteRT for the CPU only. By default it also looks for GPU and NPU
  #    "accelerator" libraries by name and loads them when it finds one;
  #    none exists for QNX.
  #  - OpenCV: the staged headers, and the staged library directory for
  #    -l:libopencv_*.so and, with -rpath-link, for the libraries those are
  #    linked to.
  #  - XNNPACK's AVX-VNNI-INT8 kernels need -mavxvnniint8, which the SDP's
  #    gcc 12 does not know (gcc 13 does); XNNPACK picks its kernels by the
  #    CPU at run time and has the AVX-VNNI and AVX2 ones for the same work.
  #  - -lsocket for the BSD socket functions, only where something is taken
  #    from it (--as-needed).
  {
    echo "build --platforms=//qnx_cross:target --cpu=$cpu --extra_toolchains=//qnx_cross:toolchain"
    echo "build --action_env=QNX_HOST --action_env=QNX_TARGET"
    echo "build -c opt --define=MEDIAPIPE_DISABLE_GPU=1 --force_pic"
    echo "build --@litert//litert/build_common:build_include=cpu_only"
    echo "build --override_repository=linux_opencv=$B/_repo/opencv"
    echo "build --cxxopt=-Wno-narrowing"
    echo "build --copt=-D__LITTLE_ENDIAN__=1 --copt=-DFARMHASH_LITTLE_ENDIAN=1"
    echo "build --per_file_copt=external/farmhash_archive/src/farmhash[.]cc@-include,algorithm"
    echo "build --copt=-isystem$inc/opencv4"
    echo "build --linkopt=-L$lib --linkopt=-Wl,-rpath-link,$lib"
    echo "build --define=xnn_enable_avxvnniint8=false"
    echo "build --linkopt=-Wl,--as-needed --linkopt=-lsocket --linkopt=-Wl,--no-as-needed"
    echo "build --jobs=${JOBS:-$(nproc)} --verbose_failures"
    echo "build --color=no --curses=no --show_progress_rate_limit=60"
  } > "$w/.user.bazelrc"
}
# Without the target's compiler variables: Bazel's automatic toolchain for the
# build machine reads CC and the like. HOME, TMPDIR and --output_user_root
# keep Bazel's files inside the build directory. USER: Bazel refuses to start
# without a user name, and a build container need not have one.
# DO_NOT_TRACK, ASPECT_TOOLS_TELEMETRY*: no usage report (see the header).
_mp_bazel() {
  ( cd "$B/src" && env -u CC -u CXX -u CPP -u AR -u LD -u CFLAGS -u CXXFLAGS -u CPPFLAGS -u LDFLAGS \
      -u BAZEL -u JAVA_HOME -u JAVA_TOOL_OPTIONS -u PYTHONPATH -u PKG_CONFIG_LIBDIR -u PKG_CONFIG_SYSROOT_DIR \
      DO_NOT_TRACK=1 ASPECT_TOOLS_TELEMETRY=-all ASPECT_TOOLS_TELEMETRY_ENDPOINT= \
      HOME="$B/_work/home" TMPDIR="$B/_work/tmp" XDG_CACHE_HOME="$B/_work/home/.cache" \
      USER="${USER:-build}" \
      "$B/_host/bazel" --output_user_root="$B/_work/out" "$@" )
}
# -k: one run shows every source file that does not compile.
do_build() {
  local rc
  _mp_bazel build -k $_MP_TARGETS; rc=$?
  _mp_bazel shutdown
  return $rc
}
# The programs and the library must be the target's: linked to QNX's libc++,
# not to the build machine's libstdc++.
do_install() {
  local bin="$B/src/bazel-bin/mediapipe" src="$B/src" f n h
  local so="$bin/tasks/c/libmediapipe_tasks_vision.so"
  for f in "$so" "$bin/examples/qnx/hand_tracking/hand_tracking_cpu" \
           "$bin/examples/desktop/hand_tracking/hand_tracking_tflite" "$bin/examples/desktop/hello_world/hello_world"; do
    n=$("$QNX_HOST/usr/bin/nto$QNX_CPU-readelf" -d "$f" | grep NEEDED) || { echo "$f: not an ELF file"; return 1; }
    echo "$f:"; echo "$n"
    case "$n" in *libstdc++*) echo "$f is linked to libstdc++: built for the build machine"; return 1 ;; esac
    case "$n" in *libc++*) ;; *) echo "$f is not linked to libc++"; return 1 ;; esac
  done
  # Nothing but the C API may be exported (patches/0003).
  n=$("$QNX_HOST/usr/bin/nto$QNX_CPU-nm" -D --defined-only "$so" | awk '$2 != "A" && $3 !~ /^Mp[A-Z]/ {print $3}')
  [ -z "$n" ] || { echo "libmediapipe_tasks_vision.so exports more than the C API:"; echo "$n" | head; return 1; }
  install -d "$STAGE$PREFIX/lib" "$STAGE$PREFIX/bin" || return 1
  # (Bazel's outputs are read-only: install sets the mode.)
  install -m755 "$so" "$STAGE$PREFIX/lib/libmediapipe_tasks_vision.so" || return 1
  install -m755 "$bin/examples/qnx/hand_tracking/hand_tracking_cpu" "$STAGE$PREFIX/bin/mediapipe_hand_tracking_cpu" \
    && install -m755 "$bin/examples/desktop/hand_tracking/hand_tracking_tflite" "$STAGE$PREFIX/bin/mediapipe_hand_tracking_tflite" \
    && install -m755 "$bin/examples/desktop/hello_world/hello_world" "$STAGE$PREFIX/bin/mediapipe_hello_world" || return 1
  # The C API's headers, under the paths they include each other by. Not the
  # *_converter.h files: those are the library's own C++ glue. Not those of
  # the other domains and of the two tasks without code (see the header).
  ( cd "$src" && find mediapipe/tasks/c/core mediapipe/tasks/c/components mediapipe/tasks/c/vision -name '*.h' \
      ! -name '*_converter.h' ! -name '*test*' ! -path '*/interactive_segmenter/*' ! -path '*/mask_tracker/*' ) | while read -r h; do
    install -D -m644 "$src/$h" "$STAGE$PREFIX/include/$h" || exit 1
  done || return 1
  [ -f "$STAGE$PREFIX/include/mediapipe/tasks/c/vision/hand_landmarker/hand_landmarker.h" ] || { echo "C API headers not installed"; return 1; }
  # The graphs of the hand tracking programs and the handedness labels.
  for f in mediapipe/graphs/hand_tracking/hand_tracking_desktop.pbtxt \
           mediapipe/graphs/hand_tracking/hand_tracking_desktop_live.pbtxt \
           mediapipe/modules/hand_landmark/handedness.txt; do
    install -D -m644 "$src/$f" "$STAGE$PREFIX/share/mediapipe/$f" || return 1
  done
  install -D -m644 "$src/LICENSE" "$STAGE$PREFIX/share/licenses/mediapipe/LICENSE" || return 1
  # The license texts of the code Bazel downloaded and linked into the library
  # and the programs (see the header): their notices go with the binaries.
  # KleidiAI (XNNPACK's ARM kernels) is in the ARM build only, Intel's
  # NEON-to-SSE header in the x86 one only.
  local ext="" lic="$STAGE$PREFIX/share/licenses/mediapipe/third_party"
  for f in "$B"/_work/out/*/external; do [ ! -f "$f/litert/LICENSE" ] || ext="$f"; done
  [ -n "$ext" ] || { echo "Bazel's external repositories not found under $B/_work/out"; return 1; }
  # Which of them code for the target was compiled from (bazel-bin is the
  # target configuration's output; the build machine's tools are elsewhere).
  # Each must be one whose license text is installed below; header-only ones
  # (Eigen, gemmlowp, FP16, FXdiv, TensorFlow, XLA, the OpenCL headers, the NEON-to-SSE
  # header) leave no objects and are installed without this check.
  local known="XNNPACK abseil-cpp~ protobuf~ re2~ litert litert_lm ruy cpuinfo pthreadpool flatbuffers
    com_github_glog_glog com_github_gflags_gflags com_google_sentencepiece farmhash_archive fft2d kissfft
    miniaudio easyexif stblib zlib zlib~ KleidiAI"
  local unknown=""
  echo "external repositories with objects for the target:"
  for f in "$src"/bazel-bin/external/*/; do
    [ -d "$f" ] || continue
    n=$(find "$f" -name '*.o' | wc -l)
    [ "$n" -gt 0 ] || continue
    h=$(basename "$f")
    echo "  $h $n"
    case " $(echo $known) " in *" $h "*) ;; *) unknown="$unknown $h" ;; esac
  done
  [ -z "$unknown" ] || { echo "linked code without an installed license text:$unknown"; return 1; }
  # "~" is Bazel's mark for a module; the installed names go without it.
  for f in XNNPACK/LICENSE abseil-cpp~/LICENSE protobuf~/LICENSE protobuf~/third_party/utf8_range/LICENSE re2~/LICENSE \
           litert/LICENSE litert_lm/LICENSE org_tensorflow/LICENSE xla/LICENSE tsl/LICENSE ruy/LICENSE gemmlowp/LICENSE cpuinfo/LICENSE pthreadpool/LICENSE \
           flatbuffers/LICENSE com_github_glog_glog/COPYING com_github_gflags_gflags/COPYING.txt \
           com_google_sentencepiece/sentencepiece/LICENSE farmhash_archive/COPYING fft2d/readme.txt kissfft/COPYING \
           miniaudio/LICENSE easyexif/LICENSE stblib/LICENSE zlib/LICENSE FP16/LICENSE FXdiv/LICENSE \
           opencl_headers/LICENSE eigen_archive/COPYING.README eigen_archive/COPYING.MPL2 eigen_archive/COPYING.BSD \
           eigen_archive/COPYING.APACHE eigen_archive/COPYING.MINPACK; do
    install -D -m644 "$ext/$f" "$lic/${f/\~/}" || return 1
  done
  if [ "$QNX_CPU" = aarch64 ]; then
    for f in KleidiAI/LICENSES/Apache-2.0.txt KleidiAI/LICENSES/BSD-3-Clause.txt; do
      install -D -m644 "$ext/$f" "$lic/$f" || return 1
    done
  else
    install -D -m644 "$ext/arm_neon_2_x86_sse/LICENSE" "$lic/arm_neon_2_x86_sse/LICENSE" || return 1
  fi
}
