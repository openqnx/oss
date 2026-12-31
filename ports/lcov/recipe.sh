# lcov: LCOV, the front end to gcov coverage data: lcov and geninfo collect
# and combine coverage data into tracefiles (.info), genhtml renders them as
# an HTML report with annotated source; gendesc and the *2lcov converters
# (LLVM, Python, Cobertura XML, JaCoCo, HTML) come along.
#
# Perl scripts and one module: nothing is compiled. "make install" as
# upstream, with:
#  - VERSION/RELEASE given on the command line. The Makefile asks
#    bin/get_version.sh, which runs "git describe" first -- inside a larger
#    git work tree that would answer with that repository's tag; the release
#    archive's own .version says 2.6 / 0.
#  - the "doc" stamp touched: the release archive ships the generated man
#    pages and HTML manual (docs/_build), so Sphinx is not run again.
#  - LCOV_NO_XS=1: the optional C++ accelerator (lib/LcovUtil) is not built.
#    Its Makefile.PL loads lcovutil.pm -- and with it DateTime, Capture::Tiny
#    and Devel::StackTrace -- into the build machine's perl and probes the
#    build machine's g++, neither of which fits a cross build. lcovutil.pm
#    uses its pure Perl data containers when the extension is absent (the
#    documented fallback: same results, slower on large data sets).
# After the install:
#  - "#!/usr/bin/env perl|python3" becomes the target's interpreter, as in
#    the other Perl and Python components (upstream's fix.pl leaves the env
#    form alone on purpose);
#  - share/lcov/tests (upstream's regression suite, 3.4 MB) is left out: it
#    drives gcc, gcov, git and bash and is of use only in a source checkout;
#  - share/lcov/html (the Sphinx-rendered HTML manual) is left out: it
#    bundles third-party files under their own licences (jQuery, the Font
#    Awesome, Lato and Roboto Slab fonts, the Sphinx theme) without their
#    licence texts. The same manual is installed as man pages;
#  - perl2lcov and genpng, with their man pages, are left out: perl2lcov
#    needs Devel::Cover and genpng needs GD.pm, neither of which is packaged
#    here, and without its module neither tool gets as far as --help.
#    genhtml loads genpng for --frames (the overview image), so that one
#    option is not usable.
#
# Patch 0001: --parallel works without Linux's /proc/self/stat.
#
# Run time: perl with Capture::Tiny, DateTime, Devel::StackTrace and
# Date::Parse (TimeDate); JSON::PP and the rest are part of perl.
# Optional, found at run time when used: a gcov for "lcov --capture" /
# geninfo (e.g. "--gcov-tool llvm-cov --gcov-tool gcov" with the llvm
# component; coverage data collected elsewhere needs none), python3 for
# py2lcov/xml2lcov and the spreadsheet script, git
# for the gitblame/gitdiff scripts, Memory::Process (not packaged) for the
# --memory limit of parallel runs.
# The system-wide configuration is read from $LCOV_HOME/etc/lcovrc only when
# LCOV_HOME is set; etc/lcovrc is upstream's commented sample.
VERSION=2.6
TARBALL=https://github.com/linux-test-project/lcov/releases/download/v2.6/lcov-2.6.tar.gz
SHA256=67a45db99b8ef0260c3fac9a2e3749fd8fa350a15e235dd3c29b356d97755c75
DEPS="perl"
# gzip: run for compressed tracefiles and between the processes of --parallel.
RUNTIME_DEPS="perl perl-capture-tiny perl-datetime perl-devel-stacktrace perl-timedate gzip"
BUILDSYS=custom
# The Makefile cleans example/ and tests/ and writes its stamp in the source
# directory: work on a copy.
do_configure() { mkdir -p "$B" && cp -a "$S/." "$B/"; }
do_build() { :; }
do_install() {
  local f
  touch "$B/doc" && \
  make -C "$B" install DESTDIR="$STAGE" PREFIX="$PREFIX" VERSION="$VERSION" RELEASE=0 LCOV_NO_XS=1 || return 1
  rm -rf "$STAGE$PREFIX/share/lcov/tests" "$STAGE$PREFIX/share/lcov/html"
  rm -f "$STAGE$PREFIX/bin/perl2lcov" "$STAGE$PREFIX/bin/genpng" \
        "$STAGE$PREFIX/share/man/man1/perl2lcov.1" "$STAGE$PREFIX/share/man/man1/genpng.1"
  for f in "$STAGE$PREFIX"/bin/* "$STAGE$PREFIX"/share/lcov/support-scripts/*; do
    [ -f "$f" ] || continue
    sed -i -e "1s|^#! */usr/bin/env perl\$|#!$PREFIX/bin/perl|" \
           -e "1s|^#! */usr/bin/env python3\$|#!$PREFIX/bin/python3|" "$f" || return 1
  done
  # Every tool must have come out with the release's version string.
  grep -q "^our \$VERSION = \"$VERSION-0\";" "$STAGE$PREFIX/lib/lcov/lcovutil.pm" || { echo "lcovutil.pm: unexpected version"; return 1; }
}
