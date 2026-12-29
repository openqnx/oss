# sentencepiece: Google's unsupervised text tokenizer and detokenizer (BPE and
# unigram language-model subword units) -- libsentencepiece, its trainer
# library and the spm_train/spm_encode/spm_decode/spm_normalize/
# spm_export_vocab/spm_eval commands.
# QNX's branch (github.com/qnx-ports/sentencepiece, qnx-mediapipe-v0.10.26)
# only adapts v0.1.96 for MediaPipe's build; this port needs no QNX source
# changes (0.2.3 takes the byte order from abseil, not from <endian.h>).
#
# abseil, protobuf and FlatBuffers are the staged components instead of the
# copies sentencepiece can fetch and embed: libsentencepiece.so exports what
# it embeds, and a program that also uses protobuf or abseil would get two
# versions of the same symbols. ports/python3-sentencepiece is the same
# version and is updated together with this component.
VERSION=0.2.3; GIT=https://github.com/google/sentencepiece.git; REF=v0.2.3
# flatbuffers: headers only (the model converter of "SentencePiece Lite",
# which is part of libsentencepiece_train); nothing of it is linked.
DEPS="protobuf abseil flatbuffers"
BUILDSYS=cmake
# protobuf_generate_cpp() runs protoc on the build machine: the host protoc the
# protobuf recipe built (the version its generated code must match).
_host_protoc() { find "$BUILD_DIR/host/protobuf" -maxdepth 1 -name 'protoc*' -type f -perm -u+x | head -1; }
# The schema of the Lite model format is compiled on the build machine too,
# and the generated header refuses FlatBuffers headers of another version
# (FLATBUFFERS_VERSION_* static_assert): a flatc for the build machine, of the
# version the staged headers name, built once and kept in build/host.
_host_flatc() {
  local h="$STAGE_SYSROOT$PREFIX/include/flatbuffers/base.h" v
  v=$(sed -n 's/^#define FLATBUFFERS_VERSION_\(MAJOR\|MINOR\|REVISION\) \([0-9]*\).*/\2/p' "$h" | paste -sd. -)
  [ -n "$v" ] || { echo "no FlatBuffers version in $h: build ports/flatbuffers first" >&2; return 1; }
  local src="$SRC_DIR/flatbuffers-host-v$v" hb="$BUILD_DIR/host/flatbuffers-v$v"
  if [ ! -x "$hb/flatc" ]; then
    [ -f "$src/CMakeLists.txt" ] || { rm -rf "$src"; git clone -q --depth 1 -b "v$v" https://github.com/google/flatbuffers.git "$src" >&2 || return 1; }
    ( unset CC CXX CFLAGS CXXFLAGS LDFLAGS
      cmake -S "$src" -B "$hb" -G Ninja -DCMAKE_BUILD_TYPE=Release -DFLATBUFFERS_BUILD_TESTS=OFF \
        -DFLATBUFFERS_BUILD_FLATLIB=OFF -DFLATBUFFERS_BUILD_FLATHASH=OFF -DFLATBUFFERS_INSTALL=OFF >&2 &&
      cmake --build "$hb" -j"$(nproc)" --target flatc >&2 ) || return 1
  fi
  echo "$hb/flatc"
}
CMAKE_ARGS_EXTRA=(
  -DSPM_ENABLE_SHARED=ON -DSPM_ENABLE_TCMALLOC=OFF -DSPM_BUILD_TEST=OFF
  -DSPM_ABSL_PROVIDER=package -DSPM_PROTOBUF_PROVIDER=package
  # patches/0001: the staged FlatBuffers headers, no download at configure time.
  -DSPM_FLATBUFFERS_PROVIDER=package
  # lite/ builds static libraries and two tools that are not installed; the
  # Lite processor and converter are compiled into libsentencepiece_train
  # from src/ in any case.
  -DSPM_ENABLE_LITE=OFF
  # The SDP's compiler has no libgomp to link: the suffix-array code of the
  # trainer (libsais) runs single-threaded, as before.
  -DCMAKE_DISABLE_FIND_PACKAGE_OpenMP=ON
)
do_configure() {
  local flatc; flatc=$(_host_flatc) || return 1
  echo "using host flatc: $flatc ($("$flatc" --version 2>&1))"
  cmake -S "$S" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -Dabsl_DIR="$STAGE_SYSROOT$PREFIX/lib/cmake/absl" -DProtobuf_PROTOC_EXECUTABLE="$(_host_protoc)" \
    -DSPM_FLATC_EXECUTABLE="$flatc" "${CMAKE_ARGS_EXTRA[@]}"
}
