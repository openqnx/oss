VERSION=1.17.1; GIT=https://invent.kde.org/sdk/clazy.git; REF=v1.17.1
# clazy: KDE's static analyzer for Qt and C++ code -- ClazyPlugin.so, which
# the ported clang loads (the "clazy" wrapper runs clang++ with it), and
# clazy-standalone, a clang tool that runs the checks on a source file or a
# compile_commands.json. Built against the llvm component (LLVM/Clang 22,
# linked to its shared libclang-cpp and libLLVM).
# QNX's package list names clazy 1.16; 1.16.x supports LLVM 19 to 21 only
# ("Make project compile with LLVM22" is in 1.17), and the llvm component is
# 22.1.8, so the 1.17.1 release is used.
# clazy's FindLLVM asks llvm-config (a QNX program here, which cannot run on
# the build machine) where LLVM is. A stand-in llvm-config written into the
# build directory answers for the staged LLVM: its version, include and
# library directories, and libLLVM.so as the library to link (LLVM is built
# with LLVM_LINK_LLVM_DYLIB).
# The clang-tidy plugin is not built: clang-tidy (clang-tools-extra) is not
# part of the llvm component.
DEPS="llvm"
BUILDSYS=custom
do_configure() {
  local L="$STAGE_SYSROOT$PREFIX" lv
  lv=$(sed -n 's/^set(LLVM_PACKAGE_VERSION \(.*\))/\1/p' "$L/lib/cmake/llvm/LLVMConfigVersion.cmake" "$L/lib/cmake/llvm/LLVMConfig.cmake" | head -1)
  [ -n "$lv" ] || { echo "no LLVM version in $L/lib/cmake/llvm"; return 1; }
  cat > "$B/llvm-config" <<EOF
#!/bin/sh
# Stand-in for the staged (QNX) llvm-config, for clazy's FindLLVM.
for a in "\$@"; do case "\$a" in
  --version) echo "$lv" ;;
  --includedir) echo "$L/include" ;;
  --libdir) echo "$L/lib" ;;
  --cppflags) echo "-I$L/include -D_GNU_SOURCE -D__STDC_CONSTANT_MACROS -D__STDC_FORMAT_MACROS -D__STDC_LIMIT_MACROS" ;;
  --ldflags) echo "-L$L/lib" ;;
  --libs) echo "-lLLVM" ;;
  --libfiles) echo "$L/lib/libLLVM.so" ;;
  --system-libs) echo "" ;;
  --prefix) echo "$L" ;;
  --bindir) echo "$L/bin" ;;
esac; done
EOF
  chmod +x "$B/llvm-config"
  cmake -S "$S" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DCMAKE_CXX_FLAGS="$QNX_PREFIX_MAP_FLAGS" \
    -DLLVM_CONFIG_EXECUTABLE="$B/llvm-config" -DCLAZY_BUILD_CLANG_TIDY=OFF
}
do_build() { cmake --build "$B" -j"$(nproc)"; }
do_install() { DESTDIR="$STAGE" cmake --install "$B"; }
