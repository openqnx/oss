VERSION=2.18.4; GIT=https://gitlab.freedesktop.org/fontconfig/fontconfig.git; REF=2.18.4
DEPS="freetype expat"
BUILDSYS=meson
# fc-cache, fc-list, fc-match, fc-query, ...: needed to build the font cache
# after installing fonts and to inspect the configuration on the target.
MESON_ARGS_EXTRA=( -Ddoc=disabled -Dtests=disabled -Dtools=enabled
                   -Dnls=enabled -Dcache-build=disabled -Diconv=disabled )
# fontconfig 2.18 requires meson >= 1.11, newer than the build image's default
HOSTTOOLS_NEW=1
