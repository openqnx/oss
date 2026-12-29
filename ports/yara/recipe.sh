# yara: pattern matching for malware research and file classification:
# rules (text, hex and regular-expression strings plus a boolean condition)
# are compiled and matched against files or memory buffers. libyara, the
# yara scanner and the yarac rule compiler.
VERSION=4.6.0; GIT=https://github.com/VirusTotal/yara.git; REF=v4.6.0
# openssl: the hash module (md5/sha1/sha256 of ranges) and the Authenticode
# signature parsing of the pe module. jansson: the cuckoo module (rules over a
# Cuckoo sandbox report). file: the magic module (libmagic file types; needs
# the magic database of the file component at run time).
DEPS="openssl jansson file"
BUILDSYS=autotools
# Modules beyond the default set (pe, elf, math, time, string, console, hash):
# cuckoo, magic, dotnet, macho, dex.
# Scanning the memory of a running process (yara <pid>) is not available:
# libyara has process-memory backends for Linux, the BSDs, macOS and Windows
# only, and configure selects "none" for QNX. Files, directories and memory
# buffers are scanned as everywhere.
CONF_ARGS_EXTRA=( --with-crypto --enable-cuckoo --enable-magic
                  --enable-dotnet --enable-macho --enable-dex )
# AM_PROG_LEX looks for a target libfl to link and, finding none in a cross
# build, gives up on flex; the lexers need no library (%option noyywrap).
CONF_ENV=( ac_cv_lib_lex="none needed" )
# The git tree carries the generated parsers and lexers next to their .y/.l
# sources with the time of the checkout: make them the newer files, so that
# make uses them as a release tarball would and does not run the build
# machine's bison and flex (whichever versions it has) over the grammars.
do_patch() {
  sleep 1
  touch "$SRCROOT"/libyara/grammar.c "$SRCROOT"/libyara/grammar.h \
        "$SRCROOT"/libyara/hex_grammar.c "$SRCROOT"/libyara/hex_grammar.h \
        "$SRCROOT"/libyara/re_grammar.c "$SRCROOT"/libyara/re_grammar.h \
        "$SRCROOT"/libyara/lexer.c "$SRCROOT"/libyara/hex_lexer.c "$SRCROOT"/libyara/re_lexer.c
}
