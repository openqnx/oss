# nanopb: Protocol Buffers for small systems in plain C -- the runtime
# (pb_encode, pb_decode, pb_common: a few kilobytes, no dynamic memory unless
# asked for) and the generator that turns a .proto file into the .pb.c/.pb.h
# descriptors the runtime works from. Microcontroller firmware speaks it;
# with this the QNX side of such a link uses the same generated code.
#
# Built: libprotobuf-nanopb (shared and static), the headers in
# include/nanopb, the CMake package, and the generator -- the Python module
# nanopb.generator with the commands nanopb_generator and protoc-gen-nanopb
# (the protoc plugin behind "protoc --nanopb_out=").
# The generator is Python: it needs python3 with the protobuf module
# (ports/python3-protobuf) and runs protoc (ports/protobuf) to parse .proto
# files, on the target as on any other machine.
VERSION=0.4.9.3; GIT=https://github.com/nanopb/nanopb.git; REF=nanopb-0.4.9.3
DEPS="protobuf python3 python3-protobuf"
# Not linked: the generator imports google.protobuf and starts protoc.
RUNTIME_DEPS="python3 python3-protobuf protobuf"
BUILDSYS=cmake
source "$WS/scripts/lib/pywheel.sh"   # QNX_PYV, the target's Python version
# nanopb_pb2.py (the generator's own options, nanopb.proto) is generated
# during the build by protoc, which must run on the build machine and be the
# release of the target's protobuf runtime (gencode is refused by an older
# runtime): the protobuf recipe's host protoc.
# nanopb_PYTHON_INSTDIR_OVERRIDE: the module goes to the target's
# site-packages (relative to the prefix); without it CMake asks the build
# machine's Python for its own directory.
do_configure() {
  local protoc="$BUILD_DIR/host/protobuf/protoc"
  [ -x "$protoc" ] || { echo "host protoc missing: build the protobuf component first ($protoc)"; return 1; }
  cmake -S "$S" -B "$B" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -DBUILD_SHARED_LIBS=ON -DBUILD_STATIC_LIBS=ON \
    -Dnanopb_BUILD_RUNTIME=ON -Dnanopb_BUILD_GENERATOR=ON \
    -Dnanopb_PROTOC_PATH="$protoc" \
    -Dnanopb_PYTHON_INSTDIR_OVERRIDE="$PREFIX/lib/python$QNX_PYV/site-packages"
}
do_build() { cmake --build "$B" -j"$(nproc)"; }
# The three commands start with "#!/usr/bin/env python3"; the target's Python
# is $PREFIX/bin/python3. -B: protoc-gen-nanopb and nanopb_generator import
# the nanopb_generator.py next to them, and Python would otherwise leave a
# __pycache__ directory in $PREFIX/bin that no package owns.
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  local f
  for f in nanopb_generator nanopb_generator.py protoc-gen-nanopb; do
    sed -i "1s|^#!.*|#!$PREFIX/bin/python3 -B|" "$STAGE$PREFIX/bin/$f" || return 1
  done || return 1
  # nanopb.proto imports it, and upstream's CMake files leave it out: protoc finds
  # it beside nanopb.proto (the protobuf package has the .proto files in its -dev part).
  f=generator/proto/google/protobuf/descriptor.proto
  install -Dm644 "$S/$f" "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/nanopb/$f"
}
