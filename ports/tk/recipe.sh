# Tk: the graphical toolkit of Tcl -- wish8.6 (and wish), libtk8.6.so for
# programs that embed it (Python's tkinter), libtkstub8.6.a for extensions
# and the script library (lib/tk8.6: the widgets' bindings, ttk themes,
# dialogs, message catalogues, demos). Same version as the tcl component.
# Tk on Unix draws through Xlib: its windows appear on an X server, which
# on a Wayland desktop is Xwayland.
VERSION=8.6.17
TARBALL=https://downloads.sourceforge.net/sourceforge/tcl/tk8.6.17-src.tar.gz
SHA256=e4982df6f969c08bf9dd858a6891059b4a3f50dc6c87c10abadbbe2fc4838946
BUILDSYS=autotools
SUBDIR=unix
# libxft, fontconfig: antialiased client-side fonts (--enable-xft).
DEPS="tcl libx11 libxft fontconfig xorgproto zlib"
# --with-tcl: the staged tclConfig.sh. --x-includes/--x-libraries: the staged
# Xlib (configure's own search looks in the build machine's directories).
# --disable-xss: there is no libXss here; "tk inactive" then reports -1.
# --disable-rpath: no run path naming the staging directory.
CONF_ARGS_EXTRA=(
  --enable-threads --enable-64bit --enable-shared --enable-xft --disable-xss --disable-rpath
  --with-tcl="$STAGE_SYSROOT$PREFIX/lib"
  --with-x --x-includes="$STAGE_SYSROOT$PREFIX/include" --x-libraries="$STAGE_SYSROOT$PREFIX/lib"
)
# The installed tclConfig.sh describes the installed Tcl (-L$PREFIX/lib, no
# source directory), which is right on the target and wrong while cross
# building: the link line and the private Tcl headers (tclInt.h, installed
# by the tcl component) come from the staging tree instead.
tk_make() {
  make -C "$B" \
    TCL_LIB_SPEC="-L$STAGE_SYSROOT$PREFIX/lib -ltcl8.6" \
    TCL_STUB_LIB_SPEC="-L$STAGE_SYSROOT$PREFIX/lib -ltclstub8.6" \
    TCL_GENERIC_DIR="$STAGE_SYSROOT$PREFIX/include" TCL_PLATFORM_DIR="$STAGE_SYSROOT$PREFIX/include" "$@"
}
do_build() { tk_make -j"$(nproc)" binaries libraries; }
# tkConfig.sh also describes the build tree (TK_BUILD_*, TK_SRC_DIR) and
# carries the staging paths given to configure. In the package each of them
# becomes its installed counterpart, the source directory empty.
tk_fix_config() {
  sed -i "s|$STAGE_SYSROOT$PREFIX|$PREFIX|g" "$1" || return 1
  awk -v ws="$WS" '
    { line[NR] = $0; if (match($0, /^[A-Za-z_]+=/)) { n = substr($0, 1, RLENGTH - 1); val[n] = substr($0, RLENGTH + 1) } }
    END {
      for (i = 1; i <= NR; i++) {
        l = line[i]
        if (index(l, ws) && match(l, /^[A-Za-z_]+=/)) {
          n = substr(l, 1, RLENGTH - 1); q = substr(l, RLENGTH + 1, 1); if (q != "\"" && q != "\047") q = ""
          c = n; sub(/_BUILD_/, "_", c)
          if (c != n && (c in val) && !index(val[c], ws)) l = n "=" val[c]
          else if (n ~ /_SRC_DIR$/) l = n "=" q q
        }
        print l
      }
    }' "$1" > "$1.tmp" && mv "$1.tmp" "$1"
}
# wish: the unversioned name scripts' #! lines use.
do_install() {
  tk_make INSTALL_ROOT="$STAGE" install-binaries install-libraries install-headers install-private-headers install-doc install-demos || return 1
  ln -sf wish8.6 "$STAGE$PREFIX/bin/wish"
  tk_fix_config "$STAGE$PREFIX/lib/tkConfig.sh" || return 1
  # tk.pc's Libs.private has the same staging -L (the Xlib link switches).
  sed -i "s|$STAGE_SYSROOT$PREFIX|$PREFIX|g" "$STAGE$PREFIX/lib/pkgconfig/tk.pc"
}
