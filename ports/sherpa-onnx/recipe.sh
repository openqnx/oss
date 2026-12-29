# sherpa-onnx: speech processing on ONNX Runtime, without a network
# connection -- streaming and non-streaming speech recognition, text to
# speech, voice activity detection, keyword spotting, speaker identification
# and diarization, audio tagging, punctuation, speech enhancement. The C API
# (libsherpa-onnx-c-api), the C++ API (libsherpa-onnx-cxx-api) and the
# command line programs (sherpa-onnx, sherpa-onnx-offline,
# sherpa-onnx-offline-tts, sherpa-onnx-vad, sherpa-onnx-keyword-spotter,
# ...). The models are not part of this component: they are ONNX files from
# the project's model releases.
# ONNX Runtime is the installed component. The other libraries the build
# needs are small and specific to it: upstream's CMake files name one
# archive of each, with its SHA256, and compile it into the libraries
# (static, hidden symbols). They are fetched here, with the source, into
# the places those CMake files look first, so that configuring needs no
# network:
#   kaldi-native-fbank, kaldi_native_io, kaldifst, kaldi-decoder,
#   kaldi-hmm-gmm, simple-sentencepiece, OpenFst (the fork kaldifst is
#   written for)                                        Apache-2.0
#   kissfft BSD-3-Clause, hclust-cpp BSD-2-Clause, Eigen MPL-2.0,
#   utf8proc MIT, nlohmann/json MIT
# Not built: the microphone programs (upstream builds its own PortAudio for
# them, or uses ALSA), the WebSocket server and client, the Python module.
VERSION=2.0.4; GIT=https://github.com/k2-fsa/sherpa-onnx.git; REF=v2.0.4
DEPS="onnxruntime"
# name-in-the-source-tree  URL  SHA256 (the ones cmake/<name>.cmake pins)
SHERPA_ARCHIVES="
kaldi-native-fbank-1.23.3.tar.gz https://github.com/csukuangfj/kaldi-native-fbank/archive/refs/tags/v1.23.3.tar.gz 1f14b426da8701b6e14acf6c72e7517f42710d7239dc2868e6610b8fc46ae4b0
kaldi_native_io-1.23.2.tar.gz https://github.com/csukuangfj/kaldi_native_io/archive/refs/tags/v1.23.2.tar.gz 8c0eadd3aa2d9cafe62e82c2e3075a57bc41cac7e83f9553671413f07b070426
kissfft-febd4caeed32e33ad8b2e0bb5ea77542c40f18ec.zip https://github.com/mborgerding/kissfft/archive/febd4caeed32e33ad8b2e0bb5ea77542c40f18ec.zip 497103e664168ebe39580b757adbe616f6cf85a16572af581ca7bc42d0ab13fd
openfst-1.8.5-2026-11-21.tar.gz https://github.com/csukuangfj/openfst/archive/refs/tags/v1.8.5-2026-11-21.tar.gz 9ea090fd9b17cf4edfbc47ab49f0645d1b70eb48cd21047c1897509c379a9ef1
utf8proc-2.12.0.tar.gz https://github.com/JuliaStrings/utf8proc/archive/refs/tags/v2.12.0.tar.gz f564011d38b2888d583d510b08e69ffa15aa117155db1b9b49ef1dfe1fa25111
kaldifst-1.9.2.tar.gz https://github.com/k2-fsa/kaldifst/archive/refs/tags/v1.9.2.tar.gz 8007cfde794f6c5e287d0e5e22753c1cf3503c9b02512fbcd6dc5d75e5b41fa2
kaldi-decoder-0.6.5.tar.gz https://github.com/k2-fsa/kaldi-decoder/archive/refs/tags/v0.6.5.tar.gz 05ff4b0350eb6e18f670d0c78903b3c5dab436e4321dffd90ef14f26ea6d7c85
kaldi-hmm-gmm-1.4.0.tar.gz https://github.com/csukuangfj/kaldi-hmm-gmm/archive/refs/tags/v1.4.0.tar.gz 8bf0e2e13fe9f2a8d24ac6cc8ec74baba2e7d97dbe75da6b2733b0733b02d59b
simple-sentencepiece-0.7.tar.gz https://github.com/pkufool/simple-sentencepiece/archive/refs/tags/v0.7.tar.gz 1748a822060a35baa9f6609f84efc8eb54dc0e74b9ece3d82367b7119fdc75af
json-3.12.0.tar.gz https://github.com/nlohmann/json/archive/refs/tags/v3.12.0.tar.gz 4b92eb0c06d10683f7447ce9406cb97cd4b453be18d7279320f7b2f025c10187
hclust-cpp-2026-02-25.tar.gz https://github.com/csukuangfj/hclust-cpp/archive/refs/tags/2026-02-25.tar.gz 8f14e024c709d73afb40ae69cb22de4b73dba67cbce40f2e518813da8139ab56
eigen-5.0.1.tar.gz https://gitlab.com/libeigen/eigen/-/archive/5.0.1/eigen-5.0.1.tar.gz e9c326dc8c05cd1e044c71f30f1b2e34a6161a3b6ecf445d56b53ff1669e3dec
"
do_patch() {
  local name url sum tb
  mkdir -p "$WS/dist"
  echo "$SHERPA_ARCHIVES" | while read -r name url sum; do
    [ -n "$name" ] || continue
    tb="$WS/dist/sherpa-onnx-dep-$name"
    [ -f "$tb" ] || curl -fsSL --retry 3 -o "$tb" "$url" || exit 1
    echo "$sum  $tb" | sha256sum -c --status || { echo "checksum mismatch: $tb"; rm -f "$tb"; exit 1; }
    cp "$tb" "$SRCROOT/$name" || exit 1
  done
}
# Where the build looks for the installed ONNX Runtime (cmake/onnxruntime.cmake).
export SHERPA_ONNXRUNTIME_INCLUDE_DIR="$STAGE$PREFIX/include/onnxruntime"
export SHERPA_ONNXRUNTIME_LIB_DIR="$STAGE$PREFIX/lib"
# CMAKE_LINK_LIBRARY_USING_WHOLE_ARCHIVE: the static helper libraries are
# linked whole into the shared ones with $<LINK_LIBRARY:WHOLE_ARCHIVE,...>.
# CMake defines that feature per platform and compiler and has no entry for
# the QNX compiler driver ("Feature 'WHOLE_ARCHIVE' ... is not supported");
# it is given here in the GNU ld form CMake uses on Linux.
CMAKE_ARGS_EXTRA=(
  "-DCMAKE_LINK_LIBRARY_USING_WHOLE_ARCHIVE=LINKER:--whole-archive;<LINK_ITEM>;LINKER:--no-whole-archive"
  -DCMAKE_LINK_LIBRARY_USING_WHOLE_ARCHIVE_SUPPORTED=TRUE
  -DBUILD_SHARED_LIBS=ON
  -DSHERPA_ONNX_USE_PRE_INSTALLED_ONNXRUNTIME_IF_AVAILABLE=ON
  # patches/0001: the onnxruntime component installs these libraries.
  -DSHERPA_ONNX_INSTALL_ONNXRUNTIME=OFF
  -DSHERPA_ONNX_ENABLE_C_API=ON -DSHERPA_ONNX_ENABLE_BINARY=ON
  -DSHERPA_ONNX_ENABLE_TTS=ON -DSHERPA_ONNX_ENABLE_SPEAKER_DIARIZATION=ON
  -DSHERPA_ONNX_ENABLE_PORTAUDIO=OFF -DSHERPA_ONNX_ENABLE_WEBSOCKET=OFF
  -DSHERPA_ONNX_ENABLE_PYTHON=OFF -DSHERPA_ONNX_ENABLE_TESTS=OFF
  -DSHERPA_ONNX_BUILD_C_API_EXAMPLES=OFF -DSHERPA_ONNX_ENABLE_GPU=OFF
)
# sherpa-onnx.pc is installed into the prefix itself: put it where
# pkg-config looks.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  if [ -f "$STAGE$PREFIX/sherpa-onnx.pc" ]; then
    install -d "$STAGE$PREFIX/lib/pkgconfig" && mv "$STAGE$PREFIX/sherpa-onnx.pc" "$STAGE$PREFIX/lib/pkgconfig/sherpa-onnx.pc"
  fi
}
