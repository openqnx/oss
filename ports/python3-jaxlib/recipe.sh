# jaxlib: the compiled half of JAX -- XLA (the compiler and CPU runtime, with
# the LLVM and MLIR it is built on), its Python bindings (xla_extension), the
# MLIR Python bindings and JAX's LAPACK kernels. Carries QNX's own port:
# qnx-ports/aports extra/jax, the python3-jaxlib 0.4.30 package oss.qnx.com
# ships -- its qnx.patch is patches/0001, unchanged; XLA and the libraries
# under it that need QNX changes (LLVM, gRPC, BoringSSL, FarmHash) come from
# QNX's forks (github.com/qnx-ports), named in the patched workspace files.
# The pure Python half is the python3-jax port.
#
# Built with Bazel 6.5.0, as upstream does. QNX builds its package on QNX;
# here it is a cross build from Linux:
#  - Bazel itself is upstream's release binary for the build machine (do_fetch,
#    checksum pinned; it carries its own Java runtime).
#  - The target platform is //qnx_cross:target (@platforms//os:qnx + the CPU)
#    and its C++ toolchain is the SDP's gcc with QNX's libc++, described in
#    qnx_cross/BUILD, which do_configure writes because it holds this
#    machine's SDP paths (the same description the bazel6 port builds with).
#    --cpu=qnx_x64 / qnx_arm64 is what Bazel on QNX detects for itself and
#    what the BUILD files of QNX's XLA fork select on.
#  - The programs the build runs (protoc, llvm-tblgen, mlir-tblgen, ...) are
#    built for the build machine by Bazel's automatic toolchain (gcc on PATH).
#  - Python: QNX's package replaces the Python interpreter rules_python would
#    download by the installed one (the local repositories @python and
#    @python_qnx; files/ has QNX's five files for them, unchanged). In a cross
#    build that one description is fed from two places: the interpreter and
#    its library are the build machine's Python of the target's version
#    (hosttools), which runs pip and the wheel builder; the headers and
#    libpython are the staged target's.
#  - numpy's C headers: the build takes them from the numpy wheel pip installs
#    for the build machine, whose _numpyconfig.h describes Linux
#    (NPY_HAVE_ENDIAN_H). They are replaced by the staged target numpy's
#    before anything is compiled.
#  - The wheel: Bazel builds //jaxlib/tools:build_wheel and that program lays
#    out the wheel's source tree; the wheel itself is then made by the build
#    venv's setuptools (JAXLIB_RELEASE: version 0.4.30 without a date suffix;
#    patches/0002: the platform tag of the target, nto_<cpu>, as QNX's).
#
# Like QNX's aarch64 package, both architectures are built without oneDNN
# ("MKL"): the SDP's gcc has no OpenMP runtime of its own. No GPU support.
#
# Bazel downloads the external repositories while it builds (XLA, LLVM,
# Abseil, protobuf, gRPC, ..., checksums pinned in the workspace files) and
# pip the build machine's wheels of the requirements lock file. Everything
# Bazel and pip write (output base, repository cache, pip's cache, temporary
# files) stays inside the build directory.
VERSION=0.4.30
TARBALL=https://github.com/jax-ml/jax/archive/refs/tags/jax-v0.4.30.tar.gz
SHA256=55bec6a738d115c0cfd56be3a80a2c3e98cd8618ec4c9b63afa1880ee9f06180
# The commit of the jax-v0.4.30 tag (recorded in jaxlib/version.py).
_JAX_COMMIT=f4158ace933482844c145a6b919bf5dc86e084ba
_BAZEL_URL=https://github.com/bazelbuild/bazel/releases/download/6.5.0/bazel-6.5.0-linux-x86_64
_BAZEL_SHA256=a40ac69263440761199fcb8da47ad4e3f328cbe79ffbf4ecc14e5ba252857307
DEPS="python3 numpy c-ares"
# Python modules are imported, not linked: jaxlib's setup.py names numpy,
# scipy and ml_dtypes.
RUNTIME_DEPS="python3 numpy python3-scipy python3-ml-dtypes"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() {
  local tb="$WS/dist/$(basename "$TARBALL")" bz="$WS/dist/$(basename "$_BAZEL_URL")"
  mkdir -p "$WS/dist" "$SRCROOT"
  [ -f "$bz" ] || curl -fsSL --retry 3 -o "$bz" "$_BAZEL_URL" || return 1
  echo "$_BAZEL_SHA256  $bz" | sha256sum -c --status || { echo "python3-jaxlib: checksum mismatch: $bz"; rm -f "$bz"; return 1; }
  [ -f "$tb" ] || curl -fsSL --retry 3 -o "$tb" "$TARBALL" || return 1
  echo "$SHA256  $tb" | sha256sum -c --status || { echo "python3-jaxlib: checksum mismatch: $tb"; rm -f "$tb"; return 1; }
  tar xf "$tb" -C "$SRCROOT" --strip-components=1
}
do_configure() {
  local cpu bcpu tp d bz="$WS/dist/$(basename "$_BAZEL_URL")" w="$B/src"
  local hostpy="$WS/hosttools/bin/python$QNX_PYV" hostlib="$WS/hosttools/lib/python$QNX_PYV"
  local sp="$STAGE_SYSROOT$PREFIX/lib/python$QNX_PYV/site-packages"
  local f="$WS/ports/python3-jaxlib/files"
  echo "$_BAZEL_SHA256  $bz" | sha256sum -c --status || { echo "no Bazel for the build machine: $bz"; return 1; }
  [ -x "$hostpy" ] && [ -d "$hostlib" ] || { echo "no Python $QNX_PYV for the build machine in hosttools"; return 1; }
  [ -f "$STAGE_SYSROOT$PREFIX/include/python$QNX_PYV/Python.h" ] || { echo "no staged Python headers: build python3 first"; return 1; }
  [ -f "$sp/numpy/_core/include/numpy/_numpyconfig.h" ] || { echo "no staged numpy headers: build numpy first"; return 1; }
  # Bazel leaves directories of an interrupted build without write permission.
  [ ! -d "$B" ] || chmod -R u+w "$B" 2>/dev/null
  rm -rf "$B" && mkdir -p "$B/_host" "$B/_work/home" "$B/_work/tmp" && cp -a "$S/." "$w/" || return 1
  install -m755 "$bz" "$B/_host/bazel" || return 1
  # The changes XLA needs for the SDP's gcc (patches/0003 names the file).
  cp "$f/xla-gcc.patch" "$w/third_party/xla/xla-gcc.patch" || return 1

  # @python and @python_qnx (see the header). bin/ and lib/python3.x are the
  # build machine's interpreter, include/ and libpython the target's.
  mkdir -p "$w/python" "$w/python_qnx/bin" "$w/python_qnx/include" "$w/python_qnx/lib" || return 1
  cp "$f/python_BUILD.bazel" "$w/python/BUILD.bazel" && cp "$f/python_defs.bzl" "$w/python/defs.bzl" \
    && cp "$f/python_WORKSPACE" "$w/python/WORKSPACE" \
    && cp "$f/python_qnx_BUILD.bazel" "$w/python_qnx/BUILD.bazel" \
    && cp "$f/python_qnx_WORKSPACE" "$w/python_qnx/WORKSPACE" || return 1
  ln -s "$hostpy" "$w/python_qnx/bin/python3" && ln -s "$hostpy" "$w/python_qnx/bin/python$QNX_PYV" \
    && ln -s bin/python3 "$w/python_qnx/python" \
    && ln -s "$hostlib" "$w/python_qnx/lib/python$QNX_PYV" \
    && ln -s "$STAGE_SYSROOT$PREFIX/include/python$QNX_PYV" "$w/python_qnx/include/python$QNX_PYV" \
    && ln -s "$STAGE_SYSROOT$PREFIX/lib/libpython3.so" "$w/python_qnx/lib/libpython3.so" \
    && ln -s "$STAGE_SYSROOT$PREFIX/lib/libpython$QNX_PYV.so" "$w/python_qnx/lib/libpython$QNX_PYV.so" || return 1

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
  # .bazelrc ("try-import %workspace%/.bazelrc.user").
  #  - the copts are those of QNX's build, without the two that only clang
  #    knows; -Wno-narrowing is gcc's name for clang's -Wno-c++11-narrowing.
  #    __LITTLE_ENDIAN__ is predefined by clang, which QNX builds with, and
  #    not by gcc: FarmHash's byte order detection falls through to
  #    <endian.h> without it, a header QNX does not have.
  #  - HAVE_SYSEXITS_H for the build machine's programs: QNX's XLA fork
  #    takes it out of LLVM's configuration for every system (QNX has no
  #    <sysexits.h>; there the build machine is QNX too), and LLVM's
  #    ExitCodes.h then stops with #error on any other Unix.
  #  - -lcares as in QNX's build and -lsocket for the BSD socket functions,
  #    each only where something is taken from it (--as-needed; the
  #    extension modules that end up needing them: xla_extension). QNX's
  #    -lomp is for oneDNN, which is not built here.
  #  - no oneDNN (see the header): the defines of QNX's aarch64 build.
  {
    echo "build --platforms=//qnx_cross:target --cpu=$cpu"
    echo "build --incompatible_enable_cc_toolchain_resolution --extra_toolchains=//qnx_cross:toolchain"
    echo "build --crosstool_top=//qnx_cross:suite --host_crosstool_top=@bazel_tools//tools/cpp:toolchain"
    echo "build --action_env=QNX_HOST --action_env=QNX_TARGET"
    echo "build --repo_env=HERMETIC_PYTHON_VERSION=$QNX_PYV --repo_env=TF_NEED_CUDA=0"
    echo "build --@xla//xla/python:enable_gpu=False"
    echo "build --extra_toolchains=@python_qnx//:qnx_py_toolchain"
    echo "build --extra_toolchains=@python_qnx//:qnx_py_toolchain2"
    echo "build --extra_toolchains=@python_qnx//:qnx_py_cc_toolchain"
    echo "build --copt=-DEIGEN_DONT_VECTORIZE=1 --copt=-DFARMHASH_LITTLE_ENDIAN=1 --copt=-D_STRUCT_IOVEC=1"
    echo "build --copt=-Wno-narrowing --copt=-D__LITTLE_ENDIAN__=1"
    echo "build --host_copt=-DHAVE_SYSEXITS_H=1"
    echo "build --linkopt=-L$STAGE_SYSROOT$PREFIX/lib --linkopt=-Wl,--as-needed --linkopt=-lcares --linkopt=-lsocket --linkopt=-Wl,--no-as-needed"
    echo "build --define=build_with_mkl=false --define=enable_mkl=false --define=tensorflow_mkldnn_contraction_kernel=0"
    [ "$QNX_CPU" != aarch64 ] || echo "build --define=with_cross_compiler_support=true --copt=-DOPENSSL_AARCH64=1 --copt=-DOPENSSL_QNX=1"
    # LLVM's Bazel configuration names the JIT's own ("native") target by
    # conditions on Linux, macOS and Windows and falls back to X86 with the
    # triple x86_64-unknown-linux-gnu, which is what QNX on x86_64 gets. On
    # aarch64 that would make XLA's JIT (InitializeNativeTarget, the process
    # triple) an x86 code generator: the AArch64 values, as for Linux. They
    # follow the BUILD file's own -D options on the command line and replace
    # them.
    if [ "$QNX_CPU" = aarch64 ]; then
      printf 'build'
      for d in ASMPARSER:AsmParser ASMPRINTER:AsmPrinter DISASSEMBLER:Disassembler TARGET:Target TARGETINFO:TargetInfo TARGETMC:TargetMC TARGETMCA:TargetMCA; do
        printf ' --copt=-DLLVM_NATIVE_%s=LLVMInitializeAArch64%s' "${d%%:*}" "${d#*:}"
      done
      printf ' --copt=-DLLVM_NATIVE_ARCH=\\"AArch64\\" --copt=-DLLVM_HOST_TRIPLE=\\"aarch64-unknown-linux-gnu\\" --copt=-DLLVM_DEFAULT_TARGET_TRIPLE=\\"aarch64-unknown-linux-gnu\\"\n'
    fi
    echo "build --verbose_failures --jobs=${JOBS:-$(nproc)}"
    echo "build --color=no --curses=no --show_progress_rate_limit=60"
  } > "$w/.bazelrc.user"
}
# Without the target's compiler variables: Bazel's automatic toolchain for the
# build machine reads CC and the like. HOME, TMPDIR and --output_user_root
# keep Bazel's and pip's files inside the build directory. USER: Bazel refuses to
# start without a user name, and a build container need not have one.
_jaxlib_bazel() {
  ( cd "$B/src" && env -u CC -u CXX -u CPP -u AR -u LD -u CFLAGS -u CXXFLAGS -u CPPFLAGS -u LDFLAGS \
      -u BAZEL -u JAVA_HOME -u JAVA_TOOL_OPTIONS -u PYTHONPATH -u PKG_CONFIG_LIBDIR -u PKG_CONFIG_SYSROOT_DIR \
      HOME="$B/_work/home" TMPDIR="$B/_work/tmp" XDG_CACHE_HOME="$B/_work/home/.cache" BAZEL_CXXOPTS=-std=c++17 \
      USER="${USER:-build}" \
      "$B/_host/bazel" --output_user_root="$B/_work/out" "$@" )
}
do_build() {
  local t=//jaxlib/tools:build_wheel ob d rc sp="$STAGE_SYSROOT$PREFIX/lib/python$QNX_PYV/site-packages"
  # 1. Load and analyze only: this downloads the external repositories. It may
  #    fail the first time (as in QNX's build, which runs Bazel twice): the
  #    setuptools copies pip unpacked read a data file with a blank in its
  #    name at import, and Bazel leaves such files out of a program's
  #    runfiles. QNX's build edits that read out, and so does this.
  _jaxlib_bazel build --nobuild "$t" || echo "(first analysis failed; continuing as QNX's build does)"
  ob=$(_jaxlib_bazel info output_base 2>/dev/null) && [ -d "$ob/external" ] || { echo "no Bazel output base"; return 1; }
  for d in "$ob/external/pypi__setuptools/setuptools" "$ob/external/pypi_setuptools/site-packages/setuptools"; do
    [ -f "$d/_vendor/jaraco/text/__init__.py" ] || continue
    sed -i "s|files(__name__).joinpath('Lorem ipsum.txt').read_text(encoding='utf-8')|''|" "$d/_vendor/jaraco/text/__init__.py" || return 1
  done
  # 2. The target's numpy headers in place of the build machine's.
  d="$ob/external/pypi_numpy/site-packages/numpy/_core/include"
  [ -d "$d" ] || { echo "no numpy headers in the pip repository: $d"; _jaxlib_bazel shutdown; return 1; }
  rm -rf "$d" && cp -a "$sp/numpy/_core/include" "$d" || return 1
  # 3. Build. -k: one run shows every source file that does not compile.
  _jaxlib_bazel build -k "$t"; rc=$?
  if [ $rc -eq 0 ]; then
    # 4. The wheel's source tree, laid out by the program just built (its
    #    --editable mode stops before it would run setuptools from the
    #    runfiles), then the wheel.
    rm -rf "$B/wheelsrc" "$B/wheel" && mkdir -p "$B/wheel" \
      && env -u PYTHONPATH HOME="$B/_work/home" TMPDIR="$B/_work/tmp" JAXLIB_TARGET_SYSTEM=QNX \
           "$B/src/bazel-bin/jaxlib/tools/build_wheel" --sources_path="$B/wheelsrc" --editable \
           --output_path="$B/_work/editable" --jaxlib_git_hash="$_JAX_COMMIT" --cpu="$QNX_CPU" \
      && rm -rf "$B/_work/editable" \
      && qnx_py_venv setuptools wheel \
      && ( cd "$B/wheelsrc" && env -u CC -u CXX -u CFLAGS -u LDFLAGS JAXLIB_RELEASE=1 JAX_GIT_HASH="$_JAX_COMMIT" \
             "$B/venv/bin/python" -m build -n -w --outdir "$B/wheel" ); rc=$?
  fi
  _jaxlib_bazel shutdown
  return $rc
}
# The extension modules must be the target's: linked to QNX's libc++, not to
# the build machine's libstdc++.
do_install() {
  local w so n
  w=$(ls "$B"/wheel/jaxlib-"$VERSION"-*-nto_"$QNX_CPU".whl 2>/dev/null) || { echo "no jaxlib wheel for nto_$QNX_CPU in $B/wheel: $(ls "$B/wheel" 2>/dev/null)"; return 1; }
  so="$B/wheelsrc/jaxlib/xla_extension.so"
  n=$("$QNX_HOST/usr/bin/nto$QNX_CPU-readelf" -d "$so" | grep NEEDED) || { echo "$so: not an ELF shared object"; return 1; }
  echo "$n"
  case "$n" in *libstdc++*) echo "$so is linked to libstdc++: built for the build machine"; return 1 ;; esac
  case "$n" in *libc++*) ;; *) echo "$so is not linked to libc++"; return 1 ;; esac
  qnx_py_install || return 1
  # The MLIR extension modules (_mlir.so, _stablehlo.so, ...) need
  # libjaxlib_mlir_capi.so, which lies next to them, and Bazel gives them the
  # run path $ORIGIN (and two $ORIGIN/..._solib_... directories of its own
  # build tree). QNX's loader does not expand $ORIGIN
  # (docs/porting-hazards.md, 98): the library was not found, and because
  # the modules have thread-local storage the failed dlopen() ended Python
  # ("ldd:FATAL: Could not clean up dynamic TLS memory") at
  # "import jaxlib.mlir.ir" -- which "import jax" does. They get the absolute
  # run path of where the package installs, as python3-torch's modules have.
  # chrpath rewrites the string in place (the new one is shorter).
  local d="$PREFIX/lib/python$QNX_PYV/site-packages/jaxlib/mlir/_mlir_libs" f c=0
  for f in "$STAGE$d"/*.so; do
    "$QNX_HOST/usr/bin/nto$QNX_CPU-readelf" -d "$f" | grep -q 'NEEDED.*\[libjaxlib_mlir_capi\.so\]' || continue
    chrpath -r "$d" "$f" >/dev/null || { echo "chrpath failed: $f"; return 1; }
    c=$((c + 1))
  done
  [ $c -gt 0 ] || { echo "no MLIR extension module in $STAGE$d"; return 1; }
  # None of them may be left with a run path the loader cannot use.
  for f in "$STAGE$d"/*.so; do
    [ "${f##*/}" != libjaxlib_mlir_capi.so ] || continue
    if "$QNX_HOST/usr/bin/nto$QNX_CPU-readelf" -d "$f" | grep -E '\((RPATH|RUNPATH)\)' | grep -qF 'ORIGIN'; then echo "$f: run path still has ORIGIN"; return 1; fi
  done
  echo "-- absolute run path $d in $c MLIR extension modules"
}
