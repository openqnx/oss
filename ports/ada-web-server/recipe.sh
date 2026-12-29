# ada-web-server: AWS, the Ada Web Server: an HTTP/HTTPS/2 and WebSocket server and client
# library with SOAP/WSDL, sessions, the Templates_Parser engine, SMTP, POP and Jabber
# (package AWS.*, project "aws"), and the tools awsres, wsdl2aws, templates2ada, templatespp,
# webxref, aws_password, awsascb. (Not related to Amazon Web Services: those are the aws-c-*
# components.)
#
# TLS through OpenSSL, sockets through GNAT.Sockets (IPv4 and IPv6). Not built: ada2wsdl
# (needs Libadalang), LDAP.
#
# License: the library is GPL-3.0-or-later with the GCC Runtime Library Exception 3.1
# (wrappers.c: GPL-2.0-or-later with the GNAT linking exception): programs that link
# it keep their own license. The tools are GPL-3.0-or-later without the exception.
VERSION=26.0.0
AWS_COMMIT=6bdc8fd1f97a701445a4b6ceb010e0de9df201ce      # tag v26.0.0
TP_COMMIT=cc94ff9833cfe776d462b490aac9727b623742c8        # its templates_parser submodule
BUILDSYS=custom
DEPS="gnat-runtime gprbuild xmlada libgpr gnatcoll-core openssl zlib"
. "$WS/ports/gprbuild/files/ada-env.sh"

_fetch_commit() { # <repository> <commit> <dir>
  git init -q "$3" && git -C "$3" fetch -q --depth 1 "https://github.com/AdaCore/$1.git" "$2" \
    && git -C "$3" checkout -q FETCH_HEAD && rm -rf "$3/.git"
}
do_fetch() {
  rm -rf "$SRCROOT" && mkdir -p "$SRCROOT" || return 1
  _fetch_commit aws $AWS_COMMIT "$SRCROOT" || return 1
  rm -rf "$SRCROOT/templates_parser"
  _fetch_commit templates-parser $TP_COMMIT "$SRCROOT/templates_parser"
}

# The upstream makefiles take the machine's own gcc for the target in several places; the
# recipe does what "make setup build" does for a cross target.
_aws_opts() {
_T="$B/$QNX_TRIPLE"
_OPTS=( -XTGT_DIR="$_T" -XTARGET="$QNX_TRIPLE" -XPRJ_TARGET=UNIX -XPRJ_BUILD=Release
        -XPRJ_SOCKLIB=gnat -XSOCKET=openssl -XSSL_DYNAMIC=false -XPRJ_XMLADA=Installed
        -XPRJ_LAL=Disabled -XPRJ_LDAP=Disabled )
}
do_patch() {
  sed -i '1s,.*,#!/usr/bin/env python3,' "$SRCROOT/tools/awsascb" || return 1
  # upstream gives the shared library no version, and so no soname
  sed -i 's/^   for Library_Name use "aws";/&\n   for Library_Version use "libaws.so.'$VERSION'";/' "$SRCROOT/aws.gpr"
  grep -q 'libaws.so.'$VERSION "$SRCROOT/aws.gpr" || return 1
}
do_configure() {
  _aws_opts
  rm -rf "$B" && cp -a "$S" "$B" && mkdir -p "$_T/projects" "$_T/setup/src" "$_T/common/src" "$_T/host" || return 1
  # aws-os_lib constants: the template through the cross compiler, xoscons on this machine
  ( ada_host_env "$_T/host" && cd "$_T/host" \
    && gnatmake -q -gnat2022 -I"$B/config/setup" "$B/config/setup/xoscons.adb" -o xoscons -bargs -static ) || return 1
  ( ada_env && cd "$_T/setup/src" && cp "$B/config/setup/os_lib-tmplt.c" . \
    && $QNX_TRIPLE-gcc -C -E -D_QNX_SOURCE "-I$STAGE_SYSROOT$PREFIX/include" "-DTARGET=\"$QNX_TRIPLE\"" \
         -DSOCKET_openssl os_lib-tmplt.c > os_lib-tmplt.i \
    && $QNX_TRIPLE-gcc -S os_lib-tmplt.i && "$_T/host/xoscons" os_lib && rm -f os_lib-tmplt.* ) || return 1
  [ -s "$_T/setup/src/os_lib.ads" ] || { echo "!! xoscons wrote no os_lib.ads"; return 1; }
  python3 "$WS/ports/ada-web-server/files/embed-templates.py" wsdl2aws_templates "$_T/common/src" \
    "$B"/tools/wsdl2aws-templates/*.tad[sb] "$B"/tools/wsdl2aws-templates/*.macros || return 1
  cd "$_T/projects" || return 1
  printf 'abstract project AWS_LAL is\n   for Source_Dirs use ();\nend AWS_LAL;\n' > aws_lal.gpr
  printf 'with "xmlada";\nabstract project AWS_XMLADA is\n   for Source_Dirs use ();\nend AWS_XMLADA;\n' > aws_xmlada.gpr
  # zlib is the installed one, by pragma Linker_Options (see the patch): no library project for it
  printf 'abstract project Zlib is\n   for Source_Dirs use ();\n   type Yes_No is ("Yes", "No");\n   Zlib_Activated : Yes_No := "No";\nend Zlib;\n' > "$B/include/zlib/zlib.gpr"
  # SOCKET "std" here only keeps ssl_lib.gpr and crypto_lib.gpr empty (see the patch)
  cat > aws_config.gpr <<'EOG'
abstract project AWS_Config is
   for Source_Dirs use ();
   type Boolean_Type is ("true", "false");
   Zlib_Exists : Boolean_Type := "true";
   type SOCKET_Type is ("std", "openssl", "gnutls");
   SOCKET : SOCKET_Type := "std";
end AWS_Config;
EOG
  cat > aws_lib_shared.gpr <<'EOG'
abstract project AWS_Lib_Shared is
   for Source_Files use ();
   type SSL_Library_Kind is ("relocatable", "static");
   SSL_Library_Type : SSL_Library_Kind := external ("SSL_LIBRARY_TYPE", "relocatable");
   LIB_Path := ".";
   S_SSL_Lib := ""; R_SSL_Lib := ""; S_CRY_Lib := ""; R_CRY_Lib := ""; S_TLS_Lib := ""; R_TLS_Lib := "";
   LIBZ_Path := ".";
end AWS_Lib_Shared;
EOG
}
do_build() {
  _aws_opts; ada_env || return 1; cd "$B" || return 1
  export GPR_PROJECT_PATH="$_T/projects:$GPR_PROJECT_PATH"
  local k
  for k in $ADA_KINDS; do
    ada_lib_build $k aws.gpr "${_OPTS[@]}" -largs -lssl -lcrypto -lz -lsocket || return 1; done
  ada_lib_build static tools/tools.gpr "${_OPTS[@]}" -largs -lsocket
}
do_install() {
  _aws_opts; ada_env || return 1; cd "$B" || return 1
  export GPR_PROJECT_PATH="$_T/projects:$GPR_PROJECT_PATH"
  local k f D="$STAGE$PREFIX/share/doc/ada-web-server"
  for k in $ADA_KINDS; do
    ada_lib_install $k aws.gpr "${_OPTS[@]}" --build-var=AWS_BUILD || return 1; done
  ada_lib_install static tools/tools.gpr "${_OPTS[@]}" --mode=usage --no-project || return 1
  rm -rf "$STAGE$PREFIX/share/gps"
  ada_shlibs_to_libdir && ada_check_installed || return 1
  install -Dm644 -t "$D" "$S/COPYING3" "$S/COPYING.RUNTIME"
}
