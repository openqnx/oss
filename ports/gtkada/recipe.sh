# gtkada: GtkAda, the Ada binding of GTK 3 (packages Gtk.*, Gdk.*, Glib.*, Pango.*, Cairo.* and
# the GtkAda.* extensions: canvas view, multi-document interface, file selection, ...; project
# "gtkada"), and the tool gtkada-dialog.
#
# License: GPL-3.0-or-later with the GCC Runtime Library Exception 3.1: programs that link it
# keep their own license. GTK itself is LGPL-2.1-or-later.
VERSION=26.0.0; GIT=https://github.com/AdaCore/gtkada.git; REF=v26.0.0
BUILDSYS=custom
DEPS="gnat-runtime gprbuild gtk3 gettext"
. "$WS/ports/gprbuild/files/ada-env.sh"

# Upstream's configure looks for a native GNAT and runs a GTK test program; it only fills in
# gtkada_shared.gpr, which is done here.
do_configure() {
  rm -rf "$B" && cp -a "$S" "$B" && cd "$B" && ada_env || return 1
  local l libs=""
  for l in $("${PKG_CONFIG:-pkg-config}" --libs-only-l gtk+-3.0 gmodule-2.0); do
    case ", $libs," in *"\"$l\""*) ;; *) libs="$libs${libs:+, }\"$l\"";; esac; done
  [ -n "$libs" ] || { echo "!! pkg-config knows no gtk+-3.0"; return 1; }
  sed -e 's/@BUILD_TYPE@/Production/' -e 's/@NEED_OBJECTIVE_C@/no/' -e 's/@DEFAULT_LIBRARY_TYPE@/static/' \
      -e 's/@SO_EXT@/.so/' -e "s/@PACKAGE_VERSION@/$VERSION/" -e 's/ & (@GTK_CFLAGS_GPR@)//' \
      -e "s/@GTK_LIBS_GPR@/$libs/" -e 's/@OBJC@//' gtkada_shared.gpr.in > gtkada_shared.gpr || return 1
  ! grep -n '@' gtkada_shared.gpr || return 1
  # no guesses at include and library directories: they would be written into the installed project
  cat > gtk.gpr <<'EOG'
abstract project Gtk is
   Gtk_Default_Include := ();
   Gtk_Default_Libs    := ();
   GL_Default_Include  := ();
   GL_Default_Libs     := ();
end Gtk;
EOG
  $QNX_TRIPLE-gnatprep -DGETTEXT_INTL=True -DHAVE_GETTEXT=True src/gtkada-intl.gpb src/gtkada-intl.adb || return 1
  # static-pic and relocatable share one object directory upstream; keep them apart
  sed -i -e '/when "static-pic" | "relocatable" =>/,/when "static" =>/{
      s,"obj/gtkada/relocatable","obj/gtkada/" \& GtkAda_Shared.Library_Kind,
      s,"lib/gtkada/relocatable","lib/gtkada/" \& GtkAda_Shared.Library_Kind,}' src/gtkada.gpr
}
do_build() {
  ada_env && cd "$B" || return 1
  local k inc; inc=$("${PKG_CONFIG:-pkg-config}" --cflags-only-I gtk+-3.0) || return 1
  for k in $ADA_KINDS; do ada_lib_build $k src/gtkada.gpr -cargs:C $inc || return 1; done
  ada_lib_build relocatable src/tools/tools.gpr -cargs:C $inc
}
do_install() {
  ada_env && cd "$B" || return 1
  local k
  for k in $ADA_KINDS; do
    ada_lib_install $k src/gtkada.gpr --install-name=gtkada --build-var=GTKADA_BUILD || return 1; done
  ada_lib_install relocatable src/tools/tools.gpr --mode=usage --no-project || return 1
  rm -rf "$STAGE$PREFIX/share/gps"
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$STAGE$PREFIX/share/doc/gtkada" "$S/COPYING3" "$S/COPYING.RUNTIME"
}
