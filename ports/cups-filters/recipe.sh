# cups-filters: the CUPS filters for everything but macOS -- PDF as the
# print job format: pdftopdf (page handling), pdftoraster and pdftops
# (Poppler's programs), texttopdf (fontconfig), imagetopdf/imagetoraster,
# pwgtopdf, rastertopclx, the PWG/Apple raster and PCLm filters and
# driverless (PPDs for IPP Everywhere printers).
# From 2.0 on this is only the filter programs, their MIME rules and the
# driverless utilities: the filter functions are libcupsfilters, PPD support
# is libppd, and cups-browsed is a component of its own (ports/cups-browsed).
VERSION=2.0.1
TARBALL=https://github.com/OpenPrinting/cups-filters/releases/download/2.0.1/cups-filters-2.0.1.tar.xz
SHA256=39e71de3ce06762b342749f1dc7cba6817738f7bf4d322c1bb9ab10b8569ab80
BUILDSYS=autotools
DEPS="cups libcupsfilters libppd"
RUNTIME_DEPS="cups poppler"
# Off, as before: Ghostscript and MuPDF filters (the Poppler-based pdftops
# and pdftoraster take their place), Foomatic, NLS.
# One program per filter with its own MIME conversion rule, as 1.28 had
# them (cupsd chains them); upstream's new default, the single "universal"
# filter program with its own MIME rules, is not built.
# cups-config: the staged one (it names the target paths: the filters go
# to CUPS's server directory, $PREFIX/lib/cups/filter).
CONF_ARGS_EXTRA=( --disable-static --disable-ghostscript --disable-mutool
                  --disable-foomatic --disable-nls --enable-poppler --enable-driverless
                  --disable-universal-cups-filter --enable-individual-cups-filters
                  --with-ippfind-path="$PREFIX/bin/ippfind"
                  --with-cups-config="$STAGE$PREFIX/bin/cups-config"
                  --with-fontdir="$PREFIX/share/fonts" )
# cupsd starts filters with a clean environment and passes no LD_* variable
# on (see ports/cups): DT_RPATH $PREFIX/lib so the filters find libcups,
# libcupsfilters, libppd. -z stack-size: 8 MiB main stack like ports/cups
# (QNX's default main-thread stack is small).
LDFLAGS_APPEND="-Wl,-rpath,$PREFIX/lib -Wl,--disable-new-dtags -Wl,-z,stack-size=8388608 -Wl,-z,noexecstack"
