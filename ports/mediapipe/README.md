# mediapipe 0.10.26

> MediaPipe perception pipelines with TensorFlow Lite inference on the CPU: the vision tasks' C API and QNX's hand tracking examples, with the QNX port from qnx-ports

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/google-ai-edge/mediapipe/archive/refs/tags/v0.10.26.tar.gz |
| SHA-256 | `51cbd4d538716e3722b55b8412cab9e3713270a6e9a6f09af6b52d357718e6d7` |
| Build system | custom (see recipe) |
| QNX patches | 6 |
| Build dependencies | [`opencv`](../opencv/) [`zlib`](../zlib/) |
| Run-time dependencies | [`opencv`](../opencv/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_mediapipe`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `mediapipe` (programs, shared libraries, run-time data) and `mediapipe-dev` (headers, pkg-config/CMake files, static libraries; needs `mediapipe`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`mediapipe`](https://openqnx.github.io/oss/package/x86_64/mediapipe.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mediapipe.html)) · [`mediapipe-dev`](https://openqnx.github.io/oss/package/x86_64/mediapipe-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/mediapipe-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add mediapipe` (dependencies come along); one version: `apk add mediapipe=<version>` | `apk del mediapipe` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install mediapipe` (dependencies first) | `oss-get remove mediapipe` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`mediapipe-dev` the same way, by its own name (`apk add mediapipe-dev`, `oss-get install mediapipe-dev`, by hand with its own file and list `mediapipe-dev.list`); remove it before `mediapipe`, which it needs.

```sh
# on the QNX target, as root
apk add mediapipe mediapipe-dev
apk add qnx-test-mediapipe && /usr/local/bin/qnx-port-tests/test_mediapipe    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del mediapipe mediapipe-dev qnx-test-mediapipe
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/mediapipe.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/mediapipe.list
rm var/lib/manual/mediapipe.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild mediapipe` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild opencv zlib
```

<details><summary>Full build chain (3)</summary>

[`eigen`](../eigen/) [`opencv`](../opencv/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
URL=https://github.com/google-ai-edge/mediapipe/archive/refs/tags/v0.10.26.tar.gz
mkdir -p dist src/mediapipe
curl -fL -o dist/$(basename $URL) $URL
echo "51cbd4d538716e3722b55b8412cab9e3713270a6e9a6f09af6b52d357718e6d7  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/mediapipe --strip-components=1
```

### 3. Apply the QNX patches

6 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/mediapipe < ports/mediapipe/patches/0001-qnx-support.patch
patch -p1 -d src/mediapipe < ports/mediapipe/patches/0002-bazelrc-options-for-gcc.patch
patch -p1 -d src/mediapipe < ports/mediapipe/patches/0003-c-api-vision-library.patch
patch -p1 -d src/mediapipe < ports/mediapipe/patches/0004-opencv-without-optflow.patch
patch -p1 -d src/mediapipe < ports/mediapipe/patches/0005-glog-qnx-options-for-qnx-only.patch
patch -p1 -d src/mediapipe < ports/mediapipe/patches/0006-image-segmenter-default-locale.patch
```

**[`0001-qnx-support.patch`](patches/0001-qnx-support.patch)** — QNX's own port of MediaPipe 0.10.26 (qnx-ports/mediapipe, branch qnx-v0.10.26, on upstream's v0.10.26): the QNX platform and its two CPUs in the BUILD files, Abseil, glog, cpuinfo and FarmHash taken from QNX's forks, the QNX changes to TensorFlow Lite, XNNPACK, SentencePiece and the audio tools as patches on those repositories (third_party/*.diff), Python 3.14's requirements lock, the Node/TypeScript rules taken out (they download a Node.js that does not exist for QNX), and the QNX examples (mediapipe/examples/qnx: the desktop examples with the camera read through the QNX Sensor Framework and the picture shown through Screen and EGL).

> Left out of QNX's branch: the autoflip and media_sequence examples (copies of the desktop ones its build script skips), the 4 MB test video of the object detection example, and build_qnx_examples.sh, which builds on QNX itself (the recipe does the same for a cross build).

Touches: `.bazelrc`, `WORKSPACE`, `mediapipe/BUILD`, `mediapipe/examples/qnx/BUILD`, `mediapipe/examples/qnx/README.md`, `mediapipe/examples/qnx/__init__.py` … · Upstream status: QNX-specific (from qnx-ports)

**[`0002-bazelrc-options-for-gcc.patch`](patches/0002-bazelrc-options-for-gcc.patch)** — Build options for the SDP's gcc instead of clang.

> QNX's branch is built on QNX with clang, and its .bazelrc carries options
> for that compiler:
>  - --conlyopt=-std=c99 keeps clang from its default C23. gcc 12 defaults to
>    gnu17, which is what the C sources of TensorFlow Lite and its dependencies
>    are written for (strict c99 hides the GNU extensions some of them use).
>  - -Wno-c++11-narrowing and -Wno-invalid-specialization are clang's names;
>    gcc's option for the narrowing conversions is -Wno-narrowing.
>  - --subcommands prints every compiler command line: tens of thousands of
>    long lines in the build log.

Touches: `.bazelrc` · Upstream status: Inappropriate [QNX cross build with gcc]

**[`0003-c-api-vision-library.patch`](patches/0003-c-api-vision-library.patch)** — One shared library with every vision task of the C API.

> Upstream's BUILD files make the C API's shared objects for its own language
> bindings: one per task, and //mediapipe/tasks/c/vision:libvision.so with four
> of the eleven vision tasks. Nothing installs them. The QNX package installs
> one library for C and C++ programs, libmediapipe_vision.so, with all eleven
> tasks (face detector, face landmarker, face stylizer, gesture recognizer,
> hand landmarker, image classifier, image embedder, image segmenter,
> interactive segmenter, object detector, pose landmarker): "libvision.so" in
> the system's library directory would be a name any project could claim.
>
> The library exports the C API only (a linker version script). Upstream's
> targets pass -fvisibility=hidden as a link option, where it does nothing, so
> their shared objects export everything linked into them: 13800 symbols here,
> among them pthreadpool_create, the TfLite* functions, protobuf and Abseil --
> the same names the pthreadpool, xnnpack, tensorflow-lite, protobuf and abseil
> packages export from other versions of that code. A program linked to one of
> those and to this library would have had the two copies call into each other.

Touches: `mediapipe/tasks/c/vision/BUILD`, `mediapipe/tasks/c/vision/libmediapipe_vision.lds` · Upstream status: Inappropriate [packaging]

**[`0004-opencv-without-optflow.patch`](patches/0004-opencv-without-optflow.patch)** — OpenCV without the optflow module.

> With OpenCV 4 on a desktop system, opencv_video_inc.h includes
> <opencv2/optflow.hpp> to give cv::createOptFlow_DualTVL1() back its OpenCV 3
> name. optflow is a module of opencv_contrib, which the opencv package is
> built without, so every file that reads video frames (the examples' main
> programs among them) stopped at the missing header. The one user of that
> function is the TVL1 optical flow calculator, which none of the installed
> programs or the C API library contains. The header is now included only where
> it exists.

Touches: `mediapipe/framework/port/opencv_video_inc.h` · Upstream status: Pending

**[`0005-glog-qnx-options-for-qnx-only.patch`](patches/0005-glog-qnx-options-for-qnx-only.patch)** — glog: QNX options for QNX only, so that the build machine's tools compile.

> QNX's glog (the commit the workspace takes) builds every platform with its
> QNX compiler options: its Bazel file has one branch left. Built on QNX that
> is right, because the programs the build runs are QNX programs too. In a
> cross build those programs (the graph and resource encoders, linked to glog)
> are compiled for Linux, and without Linux's options (HAVE_SYS_SYSCALL_H)
> src/utilities.cc stops with "Must define __NR_gettid for non-x86 platforms".
> The QNX options are now selected by @platforms//os:qnx and every other
> system gets upstream's Linux/macOS options back. Applied to both glog
> repositories of the workspace (with and without gflags).

Touches: `WORKSPACE`, `third_party/com_github_glog_glog_qnx_cross.diff` · Upstream status: Inappropriate [QNX cross build]

**[`0006-image-segmenter-default-locale.patch`](patches/0006-image-segmenter-default-locale.patch)** — image_segmenter_create() crashed when display_names_locale was not set

> image_segmenter.h says of the option "Defaults to English", but the pointer
> went straight into a std::string: with a zero-initialised
> ImageSegmenterOptions that is std::string(NULL), a read of address 0 in
> strlen(), before the model is even looked at. The object detector and the
> classifier options (which the image classifier and the gesture recognizer
> use) already test the pointer and take "en"; do the same here.
>
> Not specific to QNX.

Touches: `mediapipe/tasks/c/vision/image_segmenter/image_segmenter.cc` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/mediapipe; B=build/$QNX_ARCH/mediapipe; mkdir -p $B
```

```bash
do_configure() {
  local cpu bcpu tp d pm="" bz="$WS/dist/$(basename "$_BAZEL_URL")" w="$B/src"
  local pyv="${QNX_PYV:-3.14}"
  local hostpy="$WS/hosttools/bin/python$pyv" hostlib="$WS/hosttools/lib/python$pyv"
  local f="$WS/ports/mediapipe/files" inc="$STAGE_SYSROOT$PREFIX/include" lib="$STAGE_SYSROOT$PREFIX/lib"
  echo "$_BAZEL_SHA256  $bz" | sha256sum -c --status || { echo "no Bazel for the build machine: $bz"; return 1; }
  [ -x "$hostpy" ] && [ -d "$hostlib" ] || { echo "no Python $pyv for the build machine in hosttools"; return 1; }
  [ -f "$inc/opencv4/opencv2/core.hpp" ] || { echo "no staged OpenCV headers: build opencv first"; return 1; }
  # Bazel leaves directories of an interrupted build without write permission.
  [ ! -d "$B" ] || chmod -R u+w "$B" 2>/dev/null
  rm -rf "$B" && mkdir -p "$B/_host" "$B/_work/home" "$B/_work/tmp" "$w" && cp -a "$S/." "$w/" || return 1
  install -m755 "$bz" "$B/_host/bazel" || return 1

  # @python and @python_qnx (see the header): the build machine's interpreter
  # and its library; the target's headers and libpython where they are staged
  # (only Python extension modules would use them, and none is built).
  mkdir -p "$B/_repo/python" "$B/_repo/python_qnx/bin" "$B/_repo/python_qnx/include" "$B/_repo/python_qnx/lib" || return 1
  cp "$f/python_BUILD.bazel" "$B/_repo/python/BUILD.bazel" && cp "$f/python_defs.bzl" "$B/_repo/python/defs.bzl" \
    && cp "$f/python_WORKSPACE" "$B/_repo/python/WORKSPACE" \
    && cp "$f/python_qnx_BUILD.bazel" "$B/_repo/python_qnx/BUILD.bazel" \
    && cp "$f/python_qnx_WORKSPACE" "$B/_repo/python_qnx/WORKSPACE" || return 1
  # The files name Python 3.14, the version QNX's script found installed.
  [ "$pyv" = 3.14 ] || sed -i "s/3\\.14/$pyv/g" "$B/_repo/python/defs.bzl" "$B/_repo/python_qnx/BUILD.bazel" || return 1
  ln -s "$hostpy" "$B/_repo/python_qnx/bin/python3" && ln -s "$hostpy" "$B/_repo/python_qnx/bin/python$pyv" \
    && ln -s bin/python3 "$B/_repo/python_qnx/python" \
    && ln -s "$hostlib" "$B/_repo/python_qnx/lib/python$pyv" || return 1
  [ ! -d "$inc/python$pyv" ] || ln -s "$inc/python$pyv" "$B/_repo/python_qnx/include/python$pyv" || return 1
  for d in libpython3.so "libpython$pyv.so"; do
    [ ! -f "$lib/$d" ] || ln -s "$lib/$d" "$B/_repo/python_qnx/lib/$d" || return 1
  done

  # @linux_opencv: an installed OpenCV 4, as third_party/opencv_linux.BUILD
  # describes one (the libraries by name), but without the headers as files
  # of the repository: the staged include directory is given to the compiler
  # (-isystem in the options below) and declared to Bazel as one of the
  # toolchain's own, like the SDP's.
  mkdir -p "$B/_repo/opencv" && echo 'workspace(name = "linux_opencv")' > "$B/_repo/opencv/WORKSPACE" \
    && cat > "$B/_repo/opencv/BUILD.bazel" <<'EOF' || return 1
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
EOF

  # The QNX platform and the SDP's gcc as its C++ toolchain. gcc, not g++, is
  # the driver for compiling and linking, as in every Bazel Unix toolchain: the
  # C++ library is named for the link (libc++, QNX's). The SDP's gcc reads
  # QNX_HOST and QNX_TARGET (--action_env below). Headers it finds by itself
  # are declared by directory: Bazel checks every included file against that
  # list.
  if [ "$QNX_CPU" = aarch64 ]; then cpu=qnx_arm64 bcpu=aarch64; else cpu=qnx_x64 bcpu=x86_64; fi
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
  cat > "$w/qnx_cross/BUILD" <<EOF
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
    cxx_flags = ["-std=c++17"],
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
  # The build's options, read by every Bazel command through the workspace's
  # .bazelrc ("try-import %workspace%/.user.bazelrc").
  #  - -c opt and MEDIAPIPE_DISABLE_GPU=1 as in QNX's build script, and its
  #    Python options with the build machine's interpreter.
  #  - __LITTLE_ENDIAN__ is predefined by clang, which QNX builds with, and
  #    not by gcc: FarmHash's byte order detection falls through to
  #    <endian.h> without it, a header QNX does not have.
  #  - OpenCV: the staged headers, and the staged library directory for
  #    -l:libopencv_*.so and, with -rpath-link, for the libraries those are
  #    linked to.
  #  - XNNPACK's AVX-VNNI-INT8 kernels need -mavxvnniint8, which the SDP's
  #    gcc 12 does not know (gcc 13 does); XNNPACK picks its kernels by the
  #    CPU at run time and has the AVX-VNNI and AVX2 ones for the same work.
  #  - -lsocket for the BSD socket functions, only where something is taken
  #    from it (--as-needed).
  {
    echo "build --platforms=//qnx_cross:target --cpu=$cpu"
    echo "build --incompatible_enable_cc_toolchain_resolution --extra_toolchains=//qnx_cross:toolchain"
    echo "build --crosstool_top=//qnx_cross:suite --host_crosstool_top=@bazel_tools//tools/cpp:toolchain"
    echo "build --action_env=QNX_HOST --action_env=QNX_TARGET"
    echo "build -c opt --define=MEDIAPIPE_DISABLE_GPU=1"
    echo "build --repo_env=HERMETIC_PYTHON_VERSION=$pyv --repo_env=TF_PYTHON_VERSION=$pyv"
    echo "build --action_env=PYTHON_BIN_PATH=$hostpy --repo_env=PYTHON_BIN_PATH=$hostpy --repo_env=BAZEL_CXXOPTS=-std=c++17"
    echo "build --override_repository=python=$B/_repo/python --override_repository=python_qnx=$B/_repo/python_qnx"
    echo "build --override_repository=linux_opencv=$B/_repo/opencv"
    echo "build --extra_toolchains=@python_qnx//:qnx_py_toolchain"
    echo "build --extra_toolchains=@python_qnx//:qnx_py_toolchain2"
    echo "build --extra_toolchains=@python_qnx//:qnx_py_cc_toolchain"
    echo "build --copt=-D__LITTLE_ENDIAN__=1"
    echo "build --copt=-isystem$inc/opencv4"
    echo "build --linkopt=-L$lib --linkopt=-Wl,-rpath-link,$lib"
    echo "build --define=xnn_enable_avxvnniint8=false"
    echo "build --linkopt=-Wl,--as-needed --linkopt=-lsocket --linkopt=-Wl,--no-as-needed"
    echo "build --jobs=${JOBS:-$(nproc)}"
    echo "build --color=no --curses=no --show_progress_rate_limit=60"
  } > "$w/.user.bazelrc"
}
```

```bash
do_build() {
  local rc
  _mp_bazel build -k $_MP_TARGETS; rc=$?
  _mp_bazel shutdown
  return $rc
}
```

```bash
do_install() {
  local bin="$B/src/bazel-bin/mediapipe" src="$B/src" f n h
  local so="$bin/tasks/c/vision/libmediapipe_vision.so"
  for f in "$so" "$bin/examples/qnx/hand_tracking/hand_tracking_cpu" \
           "$bin/examples/qnx/hand_tracking/hand_tracking_tflite" "$bin/examples/qnx/hello_world/hello_world"; do
    n=$("$QNX_HOST/usr/bin/nto$QNX_CPU-readelf" -d "$f" | grep NEEDED) || { echo "$f: not an ELF file"; return 1; }
    echo "$f:"; echo "$n"
    case "$n" in *libstdc++*) echo "$f is linked to libstdc++: built for the build machine"; return 1 ;; esac
    case "$n" in *libc++*) ;; *) echo "$f is not linked to libc++"; return 1 ;; esac
  done
  install -d "$STAGE$PREFIX/lib" "$STAGE$PREFIX/bin" || return 1
  # (Bazel's outputs are read-only: install sets the mode.)
  install -m755 "$so" "$STAGE$PREFIX/lib/libmediapipe_vision.so" || return 1
  install -m755 "$bin/examples/qnx/hand_tracking/hand_tracking_cpu" "$STAGE$PREFIX/bin/mediapipe_hand_tracking_cpu" \
    && install -m755 "$bin/examples/qnx/hand_tracking/hand_tracking_tflite" "$STAGE$PREFIX/bin/mediapipe_hand_tracking_tflite" \
    && install -m755 "$bin/examples/qnx/hello_world/hello_world" "$STAGE$PREFIX/bin/mediapipe_hello_world" || return 1
  # The C API's headers, under the paths they include each other by. Not the
  # *_converter.h files: those are the library's own C++ glue. Not the text
  # tasks' headers: their functions are not in the vision library.
  ( cd "$src" && find mediapipe/tasks/c -name '*.h' ! -name '*_converter.h' ! -path '*/test/*' \
      ! -path 'mediapipe/tasks/c/text/*' ) | while read -r h; do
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
  for f in "$B"/_work/out/*/external; do [ ! -f "$f/org_tensorflow/LICENSE" ] || ext="$f"; done
  [ -n "$ext" ] || { echo "Bazel's external repositories not found under $B/_work/out"; return 1; }
  # Which of them code for the target was compiled from (bazel-bin is the
  # target configuration's output; the build machine's tools are elsewhere).
  # Each must be one whose license text is installed below; header-only ones
  # (Eigen, gemmlowp, FP16, FXdiv, the NEON-to-SSE header) leave no objects
  # and are installed without this check.
  local known="org_tensorflow XNNPACK com_google_absl com_google_protobuf com_github_glog_glog
    com_github_gflags_gflags flatbuffers ruy cpuinfo pthreadpool farmhash_archive fft2d stblib zlib KleidiAI"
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
  for f in org_tensorflow/LICENSE XNNPACK/LICENSE com_google_absl/LICENSE com_google_protobuf/LICENSE \
           com_github_glog_glog/COPYING com_github_gflags_gflags/COPYING.txt flatbuffers/LICENSE \
           ruy/LICENSE gemmlowp/LICENSE cpuinfo/LICENSE pthreadpool/LICENSE farmhash_archive/COPYING \
           fft2d/readme.txt FP16/LICENSE FXdiv/LICENSE stblib/LICENSE zlib/LICENSE \
           eigen_archive/COPYING.README eigen_archive/COPYING.MPL2 eigen_archive/COPYING.BSD \
           eigen_archive/COPYING.APACHE eigen_archive/COPYING.MINPACK; do
    install -D -m644 "$ext/$f" "$lic/$f" || return 1
  done
  if [ "$QNX_CPU" = aarch64 ]; then
    for f in KleidiAI/LICENSES/Apache-2.0.txt KleidiAI/LICENSES/BSD-3-Clause.txt; do
      install -D -m644 "$ext/$f" "$lic/$f" || return 1
    done
  else
    install -D -m644 "$ext/arm_neon_2_x86_sse/LICENSE" "$lic/arm_neon_2_x86_sse/LICENSE" || return 1
  fi
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- MediaPipe 0.10.26: Google's framework for perception pipelines (graphs of calculators over camera frames, with TensorFlow Lite inference), with QNX's own port (qnx-ports/mediapipe, branch qnx-v0.10.26; patches/0001). CPU inference only: built with MEDIAPIPE_DISABLE_GPU=1, as QNX's build script does for its *_cpu examples. Installed: - lib/libmediapipe_vision.so and include/mediapipe/tasks/c: the C API of the MediaPipe Tasks for vision (hand landmarker, gesture recognizer, face detector and landmarker, pose landmarker, image classifier, embedder and segmenter, object detector, ...; patches/0003). - bin/mediapipe_hand_tracking_cpu: QNX's hand tracking example. Camera frames from the QNX Sensor Framework (--camera_unit), the result on a Screen window or in a video file (--output_video_path). - bin/mediapipe_hand_tracking_tflite: the same graph run once over a video file, no camera and no window. - bin/mediapipe_hello_world: a graph of two pass-through calculators; needs no model and no hardware. - share/mediapipe: the graph descriptions the two hand tracking programs are started with (--calculator_graph_config_file) and the label file of the handedness classifier, laid out as the graphs name them (mediapipe/graphs/..., mediapipe/modules/...). No model file is installed. The hand tracking programs read mediapipe/modules/palm_detection/palm_detection_full.tflite and mediapipe/modules/hand_landmark/hand_landmark_full.tflite relative to the directory they are started in (or --resource_root_dir); the C API takes the path of a .task model bundle in its options. Built with Bazel 6.5.0, as upstream does. QNX builds on QNX; here it is a cross build from Linux, set up like the python3-jaxlib port: - Bazel itself is upstream's release binary for the build machine (do_fetch, checksum pinned; it carries its own Java runtime). - The target platform is //qnx_cross:target (@platforms//os:qnx + the CPU) and its C++ toolchain is the SDP's gcc with QNX's libc++, described in qnx_cross/BUILD, which do_configure writes because it holds this machine's SDP paths. --cpu=qnx_x64 / qnx_arm64 is what Bazel on QNX detects for itself and what QNX's patches to TensorFlow Lite and XNNPACK select on. - The programs the build runs (protoc, the graph and resource encoders) are built for the build machine by Bazel's automatic toolchain (gcc on PATH). - Python: the workspace sets up TensorFlow's Python rules even for C++ targets. QNX's build replaces the interpreter rules_python would download by the installed one (the repositories @python and @python_qnx; files/ has their description, from QNX's build script). Here the interpreter is the build machine's Python of that version (hosttools). No Python module is built. - OpenCV is the opencv package (the workspace's @linux_opencv: the staged headers, the shared libraries by name). Everything else the workspace names is downloaded by Bazel while it builds, with the checksums pinned there, and linked statically: TensorFlow Lite at the commit MediaPipe is written against, XNNPACK, Abseil, protobuf, glog, gflags, FlatBuffers, Eigen, ruy, cpuinfo, pthreadpool, FarmHash, ... -- the BUILD files reach into those source trees, so the packaged versions of them cannot stand in. zlib is there twice: Bazel's own copy is linked in statically like the rest, and QNX's link options also name the system's libz (NEEDED libz.so.1). The two model files the example targets list as data are downloaded too and stay in the build directory. do_install lists the downloaded repositories that objects for the target were compiled from and stops at one whose license text it does not install. Everything Bazel writes (output base, repository cache, temporary files) stays inside the build directory.
- For --crosstool_top: Bazel 6 still analyzes the suite that option names for the target's --cpu, also when the toolchain itself comes from toolchain resolution, and the automatic one (@local_config_cc) knows the build machine's CPU only.
- Without the target's compiler variables: Bazel's automatic toolchain for the build machine reads CC and the like. HOME, TMPDIR and --output_user_root keep Bazel's files inside the build directory. USER: Bazel refuses to start without a user name, and a build container need not have one.
- -k: one run shows every source file that does not compile.
- The programs and the library must be the target's: linked to QNX's libc++, not to the build machine's libstdc++.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH mediapipe`.

### 5. What it installs

60 files under `/usr/local`: 1 shared-library entries, 3 programs, 28 headers.

```
/usr/local/lib/libmediapipe_vision.so
/usr/local/bin/mediapipe_hand_tracking_cpu
/usr/local/bin/mediapipe_hand_tracking_tflite
/usr/local/bin/mediapipe_hello_world
```

The complete list is `stage/<arch>/.manifest/mediapipe` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa mediapipe
ls dists/8.0/*/ | grep '^mediapipe-'
```

This writes `mediapipe-<ver>-r0.tar.gz` (run time) and `mediapipe-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add mediapipe
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/mediapipe-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/mediapipe-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_mediapipe`](../../tests/src/) links mediapipe the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-mediapipe`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-mediapipe
/usr/local/bin/qnx-port-tests/test_mediapipe
```

```
== mediapipe ==
  ok   ...
PASS mediapipe
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_mediapipe` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_mediapipe`](../../tests/src/) -- a program linked against mediapipe the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - image embedder created from the model in a buffer
   - inference over a picture of one colour succeeds
   - one embedding of four float values
   - mean red, green, blue and mean + 1 computed
   - image embedder closed
   - live stream without callback gives NULL
   - its message is about the callback
   - its status is INVALID_ARGUMENT
   - a buffer that is no model gives NULL
   - with an error message
   - mediapipe_hello_world exits 0
   - ten packets through the graph
   - hand_tracking_cpu --helpfull lists --camera_unit
   - hand_tracking_cpu --helpfull lists --calculator_graph_config_file
   - hand_tracking_cpu --helpfull lists --output_video_path
   - hand_tracking_tflite --helpfull lists --input_side_packets
   - hand_tracking_tflite fails without its graph file
   - and says so
   - hand_tracking_cpu fails without its graph file
   - hand landmarker created from the given model
   - detection over a grey picture succeeds
   - and finds no hand
   - hand landmarker closed

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mediapipe 0.10.26-r0 | ❌ FAIL | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/mediapipe-0.10.26-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mediapipe 0.10.26-r1 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/aarch64le/mediapipe-0.10.26-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mediapipe 0.10.26-r0 | ❌ FAIL | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/mediapipe-0.10.26-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | mediapipe 0.10.26-r1 | ✅ PASS | 2026-12-30 | [log](../../tests/logs/8.0.6/x86_64/mediapipe-0.10.26-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.10.26**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add mediapipe=<version>`), sources in `ported/mediapipe/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates mediapipe`; port one with `scripts/port-update mediapipe`.

<details><summary>recipe.sh</summary>

```bash
# MediaPipe 0.10.26: Google's framework for perception pipelines (graphs of
# calculators over camera frames, with TensorFlow Lite inference), with QNX's
# own port (qnx-ports/mediapipe, branch qnx-v0.10.26; patches/0001). CPU
# inference only: built with MEDIAPIPE_DISABLE_GPU=1, as QNX's build script
# does for its *_cpu examples.
#
# Installed:
#  - lib/libmediapipe_vision.so and include/mediapipe/tasks/c: the C API of
#    the MediaPipe Tasks for vision (hand landmarker, gesture recognizer, face
#    detector and landmarker, pose landmarker, image classifier, embedder and
#    segmenter, object detector, ...; patches/0003).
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
# Built with Bazel 6.5.0, as upstream does. QNX builds on QNX; here it is a
# cross build from Linux, set up like the python3-jaxlib port:
#  - Bazel itself is upstream's release binary for the build machine (do_fetch,
#    checksum pinned; it carries its own Java runtime).
#  - The target platform is //qnx_cross:target (@platforms//os:qnx + the CPU)
#    and its C++ toolchain is the SDP's gcc with QNX's libc++, described in
#    qnx_cross/BUILD, which do_configure writes because it holds this
#    machine's SDP paths. --cpu=qnx_x64 / qnx_arm64 is what Bazel on QNX
#    detects for itself and what QNX's patches to TensorFlow Lite and XNNPACK
#    select on.
#  - The programs the build runs (protoc, the graph and resource encoders)
#    are built for the build machine by Bazel's automatic toolchain (gcc on
#    PATH).
#  - Python: the workspace sets up TensorFlow's Python rules even for C++
#    targets. QNX's build replaces the interpreter rules_python would download
#    by the installed one (the repositories @python and @python_qnx; files/
#    has their description, from QNX's build script). Here the
#    interpreter is the build machine's Python of that version (hosttools).
#    No Python module is built.
#  - OpenCV is the opencv package (the workspace's @linux_opencv: the staged
#    headers, the shared libraries by name). Everything else the
#    workspace names is downloaded by Bazel while it builds, with the
#    checksums pinned there, and linked statically: TensorFlow Lite at the
#    commit MediaPipe is written against, XNNPACK, Abseil, protobuf, glog,
#    gflags, FlatBuffers, Eigen, ruy, cpuinfo, pthreadpool, FarmHash, ... --
#    the BUILD files reach into those source trees, so the packaged versions
#    of them cannot stand in. zlib is there twice: Bazel's own copy is linked
#    in statically like the rest, and QNX's link options also name the
#    system's libz (NEEDED libz.so.1). The two model files the example
#    targets list as data are downloaded too and stay in the build directory.
#    do_install lists the downloaded repositories that objects for the target
#    were compiled from and stops at one whose license text it does not
#    install.
# Everything Bazel writes (output base, repository cache, temporary files)
# stays inside the build directory.
VERSION=0.10.26
TARBALL=https://github.com/google-ai-edge/mediapipe/archive/refs/tags/v0.10.26.tar.gz
SHA256=51cbd4d538716e3722b55b8412cab9e3713270a6e9a6f09af6b52d357718e6d7
_BAZEL_URL=https://github.com/bazelbuild/bazel/releases/download/6.5.0/bazel-6.5.0-linux-x86_64
_BAZEL_SHA256=a40ac69263440761199fcb8da47ad4e3f328cbe79ffbf4ecc14e5ba252857307
DEPS="opencv zlib"
BUILDSYS=custom
_MP_TARGETS="//mediapipe/tasks/c/vision:libmediapipe_vision.so
//mediapipe/examples/qnx/hand_tracking:hand_tracking_cpu
//mediapipe/examples/qnx/hand_tracking:hand_tracking_tflite
//mediapipe/examples/qnx/hello_world:hello_world"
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
  local pyv="${QNX_PYV:-3.14}"
  local hostpy="$WS/hosttools/bin/python$pyv" hostlib="$WS/hosttools/lib/python$pyv"
  local f="$WS/ports/mediapipe/files" inc="$STAGE_SYSROOT$PREFIX/include" lib="$STAGE_SYSROOT$PREFIX/lib"
  echo "$_BAZEL_SHA256  $bz" | sha256sum -c --status || { echo "no Bazel for the build machine: $bz"; return 1; }
  [ -x "$hostpy" ] && [ -d "$hostlib" ] || { echo "no Python $pyv for the build machine in hosttools"; return 1; }
  [ -f "$inc/opencv4/opencv2/core.hpp" ] || { echo "no staged OpenCV headers: build opencv first"; return 1; }
  # Bazel leaves directories of an interrupted build without write permission.
  [ ! -d "$B" ] || chmod -R u+w "$B" 2>/dev/null
  rm -rf "$B" && mkdir -p "$B/_host" "$B/_work/home" "$B/_work/tmp" "$w" && cp -a "$S/." "$w/" || return 1
  install -m755 "$bz" "$B/_host/bazel" || return 1

  # @python and @python_qnx (see the header): the build machine's interpreter
  # and its library; the target's headers and libpython where they are staged
  # (only Python extension modules would use them, and none is built).
  mkdir -p "$B/_repo/python" "$B/_repo/python_qnx/bin" "$B/_repo/python_qnx/include" "$B/_repo/python_qnx/lib" || return 1
  cp "$f/python_BUILD.bazel" "$B/_repo/python/BUILD.bazel" && cp "$f/python_defs.bzl" "$B/_repo/python/defs.bzl" \
    && cp "$f/python_WORKSPACE" "$B/_repo/python/WORKSPACE" \
    && cp "$f/python_qnx_BUILD.bazel" "$B/_repo/python_qnx/BUILD.bazel" \
    && cp "$f/python_qnx_WORKSPACE" "$B/_repo/python_qnx/WORKSPACE" || return 1
  # The files name Python 3.14, the version QNX's script found installed.
  [ "$pyv" = 3.14 ] || sed -i "s/3\\.14/$pyv/g" "$B/_repo/python/defs.bzl" "$B/_repo/python_qnx/BUILD.bazel" || return 1
  ln -s "$hostpy" "$B/_repo/python_qnx/bin/python3" && ln -s "$hostpy" "$B/_repo/python_qnx/bin/python$pyv" \
    && ln -s bin/python3 "$B/_repo/python_qnx/python" \
    && ln -s "$hostlib" "$B/_repo/python_qnx/lib/python$pyv" || return 1
  [ ! -d "$inc/python$pyv" ] || ln -s "$inc/python$pyv" "$B/_repo/python_qnx/include/python$pyv" || return 1
  for d in libpython3.so "libpython$pyv.so"; do
    [ ! -f "$lib/$d" ] || ln -s "$lib/$d" "$B/_repo/python_qnx/lib/$d" || return 1
  done

  # @linux_opencv: an installed OpenCV 4, as third_party/opencv_linux.BUILD
  # describes one (the libraries by name), but without the headers as files
  # of the repository: the staged include directory is given to the compiler
  # (-isystem in the options below) and declared to Bazel as one of the
  # toolchain's own, like the SDP's.
  mkdir -p "$B/_repo/opencv" && echo 'workspace(name = "linux_opencv")' > "$B/_repo/opencv/WORKSPACE" \
    && cat > "$B/_repo/opencv/BUILD.bazel" <<'EOF' || return 1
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
EOF

  # The QNX platform and the SDP's gcc as its C++ toolchain. gcc, not g++, is
  # the driver for compiling and linking, as in every Bazel Unix toolchain: the
  # C++ library is named for the link (libc++, QNX's). The SDP's gcc reads
  # QNX_HOST and QNX_TARGET (--action_env below). Headers it finds by itself
  # are declared by directory: Bazel checks every included file against that
  # list.
  if [ "$QNX_CPU" = aarch64 ]; then cpu=qnx_arm64 bcpu=aarch64; else cpu=qnx_x64 bcpu=x86_64; fi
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
  cat > "$w/qnx_cross/BUILD" <<EOF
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
    cxx_flags = ["-std=c++17"],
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
  # The build's options, read by every Bazel command through the workspace's
  # .bazelrc ("try-import %workspace%/.user.bazelrc").
  #  - -c opt and MEDIAPIPE_DISABLE_GPU=1 as in QNX's build script, and its
  #    Python options with the build machine's interpreter.
  #  - __LITTLE_ENDIAN__ is predefined by clang, which QNX builds with, and
  #    not by gcc: FarmHash's byte order detection falls through to
  #    <endian.h> without it, a header QNX does not have.
  #  - OpenCV: the staged headers, and the staged library directory for
  #    -l:libopencv_*.so and, with -rpath-link, for the libraries those are
  #    linked to.
  #  - XNNPACK's AVX-VNNI-INT8 kernels need -mavxvnniint8, which the SDP's
  #    gcc 12 does not know (gcc 13 does); XNNPACK picks its kernels by the
  #    CPU at run time and has the AVX-VNNI and AVX2 ones for the same work.
  #  - -lsocket for the BSD socket functions, only where something is taken
  #    from it (--as-needed).
  {
    echo "build --platforms=//qnx_cross:target --cpu=$cpu"
    echo "build --incompatible_enable_cc_toolchain_resolution --extra_toolchains=//qnx_cross:toolchain"
    echo "build --crosstool_top=//qnx_cross:suite --host_crosstool_top=@bazel_tools//tools/cpp:toolchain"
    echo "build --action_env=QNX_HOST --action_env=QNX_TARGET"
    echo "build -c opt --define=MEDIAPIPE_DISABLE_GPU=1"
    echo "build --repo_env=HERMETIC_PYTHON_VERSION=$pyv --repo_env=TF_PYTHON_VERSION=$pyv"
    echo "build --action_env=PYTHON_BIN_PATH=$hostpy --repo_env=PYTHON_BIN_PATH=$hostpy --repo_env=BAZEL_CXXOPTS=-std=c++17"
    echo "build --override_repository=python=$B/_repo/python --override_repository=python_qnx=$B/_repo/python_qnx"
    echo "build --override_repository=linux_opencv=$B/_repo/opencv"
    echo "build --extra_toolchains=@python_qnx//:qnx_py_toolchain"
    echo "build --extra_toolchains=@python_qnx//:qnx_py_toolchain2"
    echo "build --extra_toolchains=@python_qnx//:qnx_py_cc_toolchain"
    echo "build --copt=-D__LITTLE_ENDIAN__=1"
    echo "build --copt=-isystem$inc/opencv4"
    echo "build --linkopt=-L$lib --linkopt=-Wl,-rpath-link,$lib"
    echo "build --define=xnn_enable_avxvnniint8=false"
    echo "build --linkopt=-Wl,--as-needed --linkopt=-lsocket --linkopt=-Wl,--no-as-needed"
    echo "build --jobs=${JOBS:-$(nproc)}"
    echo "build --color=no --curses=no --show_progress_rate_limit=60"
  } > "$w/.user.bazelrc"
}
# Without the target's compiler variables: Bazel's automatic toolchain for the
# build machine reads CC and the like. HOME, TMPDIR and --output_user_root
# keep Bazel's files inside the build directory. USER: Bazel refuses to start
# without a user name, and a build container need not have one.
_mp_bazel() {
  ( cd "$B/src" && env -u CC -u CXX -u CPP -u AR -u LD -u CFLAGS -u CXXFLAGS -u CPPFLAGS -u LDFLAGS \
      -u BAZEL -u JAVA_HOME -u JAVA_TOOL_OPTIONS -u PYTHONPATH -u PKG_CONFIG_LIBDIR -u PKG_CONFIG_SYSROOT_DIR \
      HOME="$B/_work/home" TMPDIR="$B/_work/tmp" XDG_CACHE_HOME="$B/_work/home/.cache" BAZEL_CXXOPTS=-std=c++17 \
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
  local so="$bin/tasks/c/vision/libmediapipe_vision.so"
  for f in "$so" "$bin/examples/qnx/hand_tracking/hand_tracking_cpu" \
           "$bin/examples/qnx/hand_tracking/hand_tracking_tflite" "$bin/examples/qnx/hello_world/hello_world"; do
    n=$("$QNX_HOST/usr/bin/nto$QNX_CPU-readelf" -d "$f" | grep NEEDED) || { echo "$f: not an ELF file"; return 1; }
    echo "$f:"; echo "$n"
    case "$n" in *libstdc++*) echo "$f is linked to libstdc++: built for the build machine"; return 1 ;; esac
    case "$n" in *libc++*) ;; *) echo "$f is not linked to libc++"; return 1 ;; esac
  done
  install -d "$STAGE$PREFIX/lib" "$STAGE$PREFIX/bin" || return 1
  # (Bazel's outputs are read-only: install sets the mode.)
  install -m755 "$so" "$STAGE$PREFIX/lib/libmediapipe_vision.so" || return 1
  install -m755 "$bin/examples/qnx/hand_tracking/hand_tracking_cpu" "$STAGE$PREFIX/bin/mediapipe_hand_tracking_cpu" \
    && install -m755 "$bin/examples/qnx/hand_tracking/hand_tracking_tflite" "$STAGE$PREFIX/bin/mediapipe_hand_tracking_tflite" \
    && install -m755 "$bin/examples/qnx/hello_world/hello_world" "$STAGE$PREFIX/bin/mediapipe_hello_world" || return 1
  # The C API's headers, under the paths they include each other by. Not the
  # *_converter.h files: those are the library's own C++ glue. Not the text
  # tasks' headers: their functions are not in the vision library.
  ( cd "$src" && find mediapipe/tasks/c -name '*.h' ! -name '*_converter.h' ! -path '*/test/*' \
      ! -path 'mediapipe/tasks/c/text/*' ) | while read -r h; do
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
  for f in "$B"/_work/out/*/external; do [ ! -f "$f/org_tensorflow/LICENSE" ] || ext="$f"; done
  [ -n "$ext" ] || { echo "Bazel's external repositories not found under $B/_work/out"; return 1; }
  # Which of them code for the target was compiled from (bazel-bin is the
  # target configuration's output; the build machine's tools are elsewhere).
  # Each must be one whose license text is installed below; header-only ones
  # (Eigen, gemmlowp, FP16, FXdiv, the NEON-to-SSE header) leave no objects
  # and are installed without this check.
  local known="org_tensorflow XNNPACK com_google_absl com_google_protobuf com_github_glog_glog
    com_github_gflags_gflags flatbuffers ruy cpuinfo pthreadpool farmhash_archive fft2d stblib zlib KleidiAI"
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
  for f in org_tensorflow/LICENSE XNNPACK/LICENSE com_google_absl/LICENSE com_google_protobuf/LICENSE \
           com_github_glog_glog/COPYING com_github_gflags_gflags/COPYING.txt flatbuffers/LICENSE \
           ruy/LICENSE gemmlowp/LICENSE cpuinfo/LICENSE pthreadpool/LICENSE farmhash_archive/COPYING \
           fft2d/readme.txt FP16/LICENSE FXdiv/LICENSE stblib/LICENSE zlib/LICENSE \
           eigen_archive/COPYING.README eigen_archive/COPYING.MPL2 eigen_archive/COPYING.BSD \
           eigen_archive/COPYING.APACHE eigen_archive/COPYING.MINPACK; do
    install -D -m644 "$ext/$f" "$lic/$f" || return 1
  done
  if [ "$QNX_CPU" = aarch64 ]; then
    for f in KleidiAI/LICENSES/Apache-2.0.txt KleidiAI/LICENSES/BSD-3-Clause.txt; do
      install -D -m644 "$ext/$f" "$lic/$f" || return 1
    done
  else
    install -D -m644 "$ext/arm_neon_2_x86_sse/LICENSE" "$lic/arm_neon_2_x86_sse/LICENSE" || return 1
  fi
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
