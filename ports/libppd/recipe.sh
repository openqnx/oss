# libppd: PPD (PostScript Printer Description) file support as a library --
# what CUPS 2.x has inside libcups and CUPS 3 drops: reading PPDs, options
# and constraints, PPD <-> IPP attribute conversion, generating PPDs for
# driverless (IPP Everywhere, AirPrint) printers, the PPD-aware filter
# functions (pdftops, rastertops, imagetops ...) and the ppdc PPD compiler
# library. Split out of cups-filters with 2.0; cups-filters 2 builds on it.
VERSION=2.1.1
TARBALL=https://github.com/OpenPrinting/libppd/releases/download/2.1.1/libppd-2.1.1.tar.xz
SHA256=3fa341cc03964046d2bf6b161d80c1b4b2e20609f38d860bcaa11cb70c1285e4
BUILDSYS=autotools
DEPS="cups libcupsfilters zlib"
RUNTIME_DEPS="cups poppler"
# PDF to PostScript: Poppler's pdftops program, as in the cups-filters 1.28
# port (Ghostscript, mutool, pdftocairo and acroread off). The ppdc
# utilities and testppdfile stay off (upstream's default): CUPS 2.4 installs
# programs of those names. cups-config: the staged one (configure only
# looks for it on PATH otherwise; it names the target paths).
CONF_ARGS_EXTRA=( --disable-static --enable-shared --disable-ghostscript --disable-mutool
                  --disable-pdftocairo --disable-acroread --disable-nls
                  --with-pdftops=pdftops --with-pdftops-path="$PREFIX/bin/pdftops"
                  --with-ippfind-path="$PREFIX/bin/ippfind"
                  --with-cups-config="$STAGE$PREFIX/bin/cups-config" )
# DT_RPATH $PREFIX/lib: see ports/libcupsfilters.
LDFLAGS_APPEND="-Wl,-rpath,$PREFIX/lib -Wl,--disable-new-dtags"
