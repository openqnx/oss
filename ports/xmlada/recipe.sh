# xmlada: XML/Ada, an XML suite for Ada (Unicode, input sources, SAX, DOM, XML Schema).
# Use it with GPRbuild: with "xmlada"; (or xmlada_dom, xmlada_sax ... for a part of it).
# Shared libraries: -XLIBRARY_TYPE=relocatable; they need gnat-runtime on the target.
#
# License: GPL-3.0-or-later with the GCC Runtime Library Exception 3.1 (all library
# sources): programs that link it keep their own license.
VERSION=26.0.0; GIT=https://github.com/AdaCore/xmlada.git; REF=v26.0.0
BUILDSYS=custom
DEPS="gnat-runtime gprbuild"
. "$WS/ports/gprbuild/files/ada-env.sh"
_PARTS="unicode/xmlada_unicode input_sources/xmlada_input sax/xmlada_sax dom/xmlada_dom schema/xmlada_schema"
do_configure() {
  rm -rf "$B" && cp -a "$S" "$B" || return 1
  # configure only fills in these four values (the version upstream is a placeholder)
  sed -e "s/@PACKAGE_VERSION@/$VERSION/" -e 's/@DEFAULT_LIBRARY_TYPE@/static/' \
      -e 's/@BUILD_TYPE@/Production/' -e 's/@SO_EXT@/.so/' "$S/xmlada_shared.gpr.in" > "$B/xmlada_shared.gpr"
}
do_build() {
  ada_env || return 1; cd "$B" || return 1
  local k p
  # one after the other: gprinstall and the shared kind need the closed library directories
  for k in $ADA_KINDS; do for p in $_PARTS; do ada_lib_build $k $p.gpr || return 1; done; done
}
do_install() {
  ada_env || return 1; cd "$B" || return 1
  local k p
  for k in $ADA_KINDS; do for p in $_PARTS; do
    ada_lib_install $k $p.gpr --build-var=XMLADA_BUILD --install-name=xmlada || return 1; done; done
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$STAGE$PREFIX/share/doc/xmlada" "$S/COPYING3" "$S/COPYING.RUNTIME" "$S/README.md"
}
