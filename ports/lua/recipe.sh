VERSION=5.5.1
TARBALL=https://www.lua.org/ftp/lua-5.5.1.tar.gz
SHA256=1c4b4068d67061f2a2231ad2b5422e77acea1487ea9890f6320af614f4373dce
BUILDSYS=custom
# Lua ships a plain Makefile with hardcoded platform recipes and no QNX target;
# build the library directly.
# The library, headers and pkg-config file carry the Lua version in their
# names (liblua5.5.so, include/lua5.5, lua5.5.pc), as Lua 5.4's did
# (liblua5.4.so, ...): Lua's API and bytecode differ between 5.x versions,
# so what is built against one must not pick up another.
do_configure() { :; }
do_build() {
  cd "$B"
  local CC="$QNX_HOST/usr/bin/qcc -V$QCC_TARGET"
  local CFLAGS="-O2 -fPIC -D_QNX_SOURCE -DLUA_USE_POSIX -I$S/src"
  for f in "$S"/src/*.c; do
    case "$(basename "$f")" in lua.c|luac.c) continue ;; esac
    $CC $CFLAGS -c "$f" -o "$(basename "${f%.c}").o" || return 1
  done
  $CC -shared -Wl,-soname,liblua5.5.so.0 -o liblua5.5.so.0.0.0 ./*.o -lm || return 1
  ln -sf liblua5.5.so.0.0.0 liblua5.5.so.0; ln -sf liblua5.5.so.0.0.0 liblua5.5.so
  "$QNX_HOST/usr/bin/nto${QNX_CPU}-ar" rcs liblua5.5.a ./*.o
}
do_install() {
  # Headers in include/lua5.5, as the lua5.1 and lua5.3 components (and
  # Debian) do: in include/ itself this Lua's lua.h shadowed LuaJIT's
  # (include/luajit-2.1) for anything built against LuaJIT -- Neovim compiled
  # its Lua 5.3+ code paths and failed.
  install -d "$STAGE$PREFIX/lib" "$STAGE$PREFIX/include/lua5.5" "$STAGE$PREFIX/lib/pkgconfig"
  install -m644 "$B"/liblua5.5.so.0.0.0 "$B"/liblua5.5.a "$STAGE$PREFIX/lib/"
  cp -a "$B"/liblua5.5.so.0 "$B"/liblua5.5.so "$STAGE$PREFIX/lib/"
  install -m644 "$S"/src/lua.h "$S"/src/luaconf.h "$S"/src/lualib.h "$S"/src/lauxlib.h "$S"/src/lua.hpp "$STAGE$PREFIX/include/lua5.5/"
  cat > "$STAGE$PREFIX/lib/pkgconfig/lua5.5.pc" <<PC
prefix=$PREFIX
libdir=\${prefix}/lib
includedir=\${prefix}/include/lua5.5
Name: Lua
Description: Lua language engine
Version: $VERSION
Libs: -L\${libdir} -llua5.5 -lm
Cflags: -I\${includedir}
PC
}
