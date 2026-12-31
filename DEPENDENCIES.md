# Dependencies

Two kinds, by whether anything else from this repository is needed:

| Kind | Meaning | Components |
|---|---|---|
| 🟢 **Standalone** | builds with the QNX SDP alone and runs on a stock QNX image -- port it on its own | **413** |
| 🔴 **Dependent** | needs other components built first (listed per component, in build order) | **1156** |

Dependent components split further by what they need at run time (537 run on their own once built). Each component's README (`ports/<name>/README.md`) walks through porting it by hand from the upstream source -- download, QNX patches, configure, build, install, package, test -- with its dependencies first when it has any.

Every component is in exactly one of three classes. The class is computed by `scripts/gen-dependency-index` from the recipes *and* from the binaries the build installed (their `DT_NEEDED` entries), so it describes what actually happens on the target, not only what the recipe declares.

| Class | Build | Run on the target | Components |
|---|---|---|---|
| **[Standalone](#standalone)** | QNX SDP only | stock QNX image, nothing else | **413** |
| **[Runtime-standalone](#runtime-standalone)** | needs other components first | on its own | **537** |
| **[Dependent](#dependent)** | needs other components first | needs other components installed | **619** |
| not classified | not built | | 3 |

Libraries that ship with the QNX SDP target (libc, libm, libsocket, libregex, libc++, the eventfd/epoll shims, ...) are part of every QNX 8.0 system and are never counted as dependencies.

On a target, `oss-get install <component>` installs the run-time closure automatically; the *runtime* column below is what it pulls in.

Machine-readable: [`ports/dependencies.json`](ports/dependencies.json).

## Standalone

413 components. Clone the upstream source, apply the patches in `ports/<name>/patches/`, build with the QNX toolchain files -- nothing else from this repository has to be built first, and the result runs on a stock QNX 8.0 target.

✅ = built against an *empty* staging tree by `scripts/verify-standalone`, proving the build cannot have picked anything up from other components.

| Component | Version | Build system | Verified alone | Used by |
|---|---|---|---|---|
| [`7zip`](ports/7zip/) | 26.07 | custom | – | 1 |
| [`abseil`](ports/abseil/) | 20260817.0 | cmake | – | 11 |
| [`acado`](ports/acado/) | 1.2.2_beta | cmake | – | 0 |
| [`acados`](ports/acados/) | 0.6.2 | cmake | – | 0 |
| [`ada`](ports/ada/) | 4.1.1 | cmake | – | 1 |
| [`adwaita-fonts`](ports/adwaita-fonts/) | 49.0 | custom | – | 1 |
| [`aml`](ports/aml/) | 1.0.0 | meson | – | 2 |
| [`aom`](ports/aom/) | 3.15.3 | cmake | – | 3 |
| [`apriltag`](ports/apriltag/) | 3.4.5 | cmake | – | 0 |
| [`asio`](ports/asio/) | 1-40-0 | custom | – | 3 |
| [`autoconf`](ports/autoconf/) | 2.73 | autotools | – | 0 |
| [`automake`](ports/automake/) | 1.20 | autotools | – | 0 |
| [`aws-c-common`](ports/aws-c-common/) | 1.0.8 | cmake | – | 5 |
| [`bacnet-stack`](ports/bacnet-stack/) | 1.8.0 | cmake | – | 0 |
| [`bash-completion`](ports/bash-completion/) | 2.19.0 | autotools | – | 1 |
| [`bdwgc`](ports/bdwgc/) | 8.2.12 | autotools | – | 1 |
| [`benchmark`](ports/benchmark/) | 1.10.0 | cmake | – | 1 |
| [`bison`](ports/bison/) | 3.8.2 | autotools | – | 0 |
| [`boringssl`](ports/boringssl/) | 0.20261208.0 | cmake | – | 0 |
| [`box2d`](ports/box2d/) | 3.2.0 | cmake | – | 0 |
| [`brotli`](ports/brotli/) | 1.2.1 | cmake | – | 15 |
| [`btop`](ports/btop/) | 1.4.8 | cmake | – | 0 |
| [`bullet3`](ports/bullet3/) | 3.25 | cmake | – | 3 |
| [`busybox`](ports/busybox/) | 1.38.0 | custom | – | 0 |
| [`bzip2`](ports/bzip2/) | 1.0.8 | custom | – | 21 |
| [`c-ares`](ports/c-ares/) | 1.34.9 | cmake | – | 9 |
| [`ca-certificates`](ports/ca-certificates/) | 20261020 | custom | – | 1 |
| [`capicxx-core-runtime`](ports/capicxx-core-runtime/) | 3.2.4 | cmake | – | 1 |
| [`capstone`](ports/capstone/) | 5.0.9 | cmake | – | 2 |
| [`casadi`](ports/casadi/) | 3.8.2 | cmake | – | 0 |
| [`catch2`](ports/catch2/) | 3.16.1 | cmake | – | 0 |
| [`cereal`](ports/cereal/) | 1.3.2 | cmake | – | 1 |
| [`check`](ports/check/) | 0.15.2 | cmake | – | 0 |
| [`chrony`](ports/chrony/) | 4.9 | custom | – | 1 |
| [`chrpath`](ports/chrpath/) | 0.18 | autotools | – | 0 |
| [`cjson`](ports/cjson/) | 1.7.19 | cmake | – | 1 |
| [`clapack`](ports/clapack/) | 3.2.1 | cmake | – | 0 |
| [`cli11`](ports/cli11/) | 2.7.2 | cmake | – | 1 |
| [`cmocka`](ports/cmocka/) | 2.0.5 | cmake | – | 0 |
| [`compiler-rt`](ports/compiler-rt/) | 22.1.8 | cmake | – | 0 |
| [`console_bridge`](ports/console_bridge/) | 1.0.2 | cmake | – | 4 |
| [`coolprop`](ports/coolprop/) | 8.2.0 | cmake | – | 0 |
| [`cpio`](ports/cpio/) | 2.15 | autotools | – | 0 |
| [`cpputest`](ports/cpputest/) | 4.0 | cmake | – | 0 |
| [`cpuid`](ports/cpuid/) | 20260503 | custom | – | 0 |
| [`cpuinfo`](ports/cpuinfo/) | 0-git-20260730 | cmake | – | 2 |
| [`cronie`](ports/cronie/) | 1.8.0 | autotools | – | 0 |
| [`csmith`](ports/csmith/) | 2.3.0 | cmake | – | 0 |
| [`cunit`](ports/cunit/) | 2.1-3 | custom | – | 0 |
| [`cxxopts`](ports/cxxopts/) | 3.3.1 | cmake | – | 0 |
| [`cyclonedds`](ports/cyclonedds/) | 0.10.5 | cmake | – | 1 |
| [`datefudge`](ports/datefudge/) | 1.27 | custom | – | 0 |
| [`dav1d`](ports/dav1d/) | 1.6.0 | meson | – | 3 |
| [`davici`](ports/davici/) | 1.7 | autotools | – | 0 |
| [`dhcpcd`](ports/dhcpcd/) | 10.5.3 | custom | – | 0 |
| [`diffutils`](ports/diffutils/) | 3.12 | autotools | – | 0 |
| [`dmidecode`](ports/dmidecode/) | 3.7 | custom | – | 0 |
| [`dnsmasq`](ports/dnsmasq/) | 2.93test4 | custom | – | 0 |
| [`dnssec-root`](ports/dnssec-root/) | 20241105 | custom | – | 0 |
| [`docbook-xml`](ports/docbook-xml/) | 4.5 | custom | – | 0 |
| [`docbook-xsl`](ports/docbook-xsl/) | 1.79.2 | custom | – | 0 |
| [`doctest`](ports/doctest/) | 2.5.3 | cmake | – | 0 |
| [`dos2unix`](ports/dos2unix/) | 7.5.8 | custom | – | 0 |
| [`double-conversion`](ports/double-conversion/) | 3.4.0 | cmake | – | 1 |
| [`duckdb`](ports/duckdb/) | 2.0.1 | cmake | – | 0 |
| [`duktape`](ports/duktape/) | 2.7.0 | custom | – | 0 |
| [`ed`](ports/ed/) | 1.22.6 | autotools | – | 0 |
| [`eigen`](ports/eigen/) | 5.0.1 | cmake | – | 23 |
| [`encodings`](ports/encodings/) | 1.1.0 | autotools | – | 0 |
| [`entr`](ports/entr/) | 5.9 | custom | – | 0 |
| [`espeak-ng`](ports/espeak-ng/) | 1.52.0 | cmake | – | 1 |
| [`executorch`](ports/executorch/) | 1.7.0 | custom | – | 0 |
| [`expat`](ports/expat/) | 2.11.0 | cmake | – | 23 |
| [`extra-cmake-modules`](ports/extra-cmake-modules/) | 6.33.0 | cmake | – | 5 |
| [`fakeroot`](ports/fakeroot/) | 2.1.4 | autotools | – | 0 |
| [`farmhash`](ports/farmhash/) | 1.1-git-20190513 | autotools | – | 0 |
| [`fast-float`](ports/fast-float/) | 9.0.2 | cmake | – | 1 |
| [`fastcdr`](ports/fastcdr/) | 2.5.0 | cmake | – | 3 |
| [`fastfetch`](ports/fastfetch/) | 2.73.1 | cmake | – | 0 |
| [`fdk-aac`](ports/fdk-aac/) | 3.0.0 | cmake | – | 1 |
| [`fft2d`](ports/fft2d/) | 2006.12.28 | custom | – | 0 |
| [`fftw`](ports/fftw/) | 3.3.10 | autotools | – | 4 |
| [`findutils`](ports/findutils/) | 4.11.0 | autotools | – | 0 |
| [`flatbuffers`](ports/flatbuffers/) | 26.12.11 | cmake | – | 2 |
| [`flex`](ports/flex/) | 2.7.27 | autotools | – | 0 |
| [`flutter-engine`](ports/flutter-engine/) | 3.50.4 | custom | – | 4 |
| [`fmt`](ports/fmt/) | 12.2.1 | cmake | – | 10 |
| [`font-cantarell`](ports/font-cantarell/) | 0.303.1 | custom | – | 1 |
| [`font-dejavu`](ports/font-dejavu/) | 2.37 | custom | – | 2 |
| [`font-hack`](ports/font-hack/) | 3.003 | custom | – | 1 |
| [`font-inconsolata`](ports/font-inconsolata/) | 3.000 | custom | – | 1 |
| [`font-inter`](ports/font-inter/) | 4.1 | custom | – | 1 |
| [`font-liberation`](ports/font-liberation/) | 2.1.5 | custom | – | 1 |
| [`font-noto`](ports/font-noto/) | 2026.12.01 | custom | – | 0 |
| [`font-noto-emoji`](ports/font-noto-emoji/) | 2.051 | custom | – | 1 |
| [`font-noto-sans`](ports/font-noto-sans/) | 2.015 | custom | – | 0 |
| [`font-noto-sans-cjk`](ports/font-noto-sans-cjk/) | 2.004 | custom | – | 1 |
| [`font-noto-sans-mono`](ports/font-noto-sans-mono/) | 2.014 | custom | – | 0 |
| [`font-noto-serif`](ports/font-noto-serif/) | 2.015 | custom | – | 0 |
| [`font-noto-serif-cjk`](ports/font-noto-serif-cjk/) | 2.003 | custom | – | 0 |
| [`font-util`](ports/font-util/) | 1.4.2 | autotools | – | 1 |
| [`foonathan_memory`](ports/foonathan_memory/) | 0.7-4 | cmake | – | 1 |
| [`fp16`](ports/fp16/) | 0-git-20260620 | cmake | – | 0 |
| [`fping`](ports/fping/) | 5.6 | autotools | – | 0 |
| [`freeimage`](ports/freeimage/) | 3.18.0 | custom | – | 2 |
| [`fribidi`](ports/fribidi/) | 1.0.18 | meson | – | 10 |
| [`fxdiv`](ports/fxdiv/) | 0-git-20200417 | cmake | – | 2 |
| [`g3log`](ports/g3log/) | 2.6.2 | cmake | – | 0 |
| [`gdbm`](ports/gdbm/) | 1.26 | autotools | – | 3 |
| [`gemmlowp`](ports/gemmlowp/) | 0-git-20231103 | custom | – | 0 |
| [`geographiclib`](ports/geographiclib/) | 2.8 | cmake | – | 2 |
| [`geoip`](ports/geoip/) | 1.6.12 | autotools | – | 0 |
| [`geos`](ports/geos/) | 3.15.1 | cmake | – | 1 |
| [`gflags`](ports/gflags/) | 2.3.1 | cmake | – | 5 |
| [`giflib`](ports/giflib/) | 6.1.3 | custom | – | 5 |
| [`gklib`](ports/gklib/) | 5.1.1-git-20230326 | cmake | – | 1 |
| [`glm`](ports/glm/) | 1.0.3 | cmake | – | 0 |
| [`gloo`](ports/gloo/) | 0_git20261104 | cmake | – | 0 |
| [`gmp`](ports/gmp/) | 6.3.0 | autotools | – | 14 |
| [`gnat-runtime`](ports/gnat-runtime/) | 14.3.0 | custom | – | 11 |
| [`gnome-themes-extra`](ports/gnome-themes-extra/) | 3.28 | custom | – | 0 |
| [`go`](ports/go/) | 1.27.5 | custom | – | 7 |
| [`googletest`](ports/googletest/) | 1.18.0 | cmake | – | 0 |
| [`gperf`](ports/gperf/) | 3.3 | autotools | – | 0 |
| [`graphite2`](ports/graphite2/) | 1.3.15 | cmake | – | 2 |
| [`gsl`](ports/gsl/) | 2.9 | autotools | – | 0 |
| [`gsm`](ports/gsm/) | 1.0.24 | custom | – | 1 |
| [`gumbo-parser`](ports/gumbo-parser/) | 0.14.1 | meson | – | 1 |
| [`gz-cmake`](ports/gz-cmake/) | 5.2.0 | cmake | – | 13 |
| [`gzip`](ports/gzip/) | 1.15 | autotools | – | 0 |
| [`hailort`](ports/hailort/) | 4.14.0 | cmake | – | 0 |
| [`help2man`](ports/help2man/) | 1.49.3 | autotools | – | 0 |
| [`hicolor-icon-theme`](ports/hicolor-icon-theme/) | 0.18 | meson | – | 3 |
| [`highway`](ports/highway/) | 1.4.0 | cmake | – | 1 |
| [`highwayhash`](ports/highwayhash/) | 0_git20240418 | cmake | – | 1 |
| [`http-parser`](ports/http-parser/) | 2.9.4 | custom | – | 0 |
| [`hunspell-en`](ports/hunspell-en/) | 2026.02.25 | custom | – | 0 |
| [`hwdata`](ports/hwdata/) | 0.414 | custom | – | 0 |
| [`hwloc`](ports/hwloc/) | 2.16.0 | autotools | – | 0 |
| [`hyphen`](ports/hyphen/) | 2.8.8 | autotools | – | 1 |
| [`i2c-tools`](ports/i2c-tools/) | 4.4 | custom | – | 1 |
| [`iceoryx`](ports/iceoryx/) | 2.95.8 | cmake | – | 0 |
| [`icu`](ports/icu/) | 79.1 | custom | – | 10 |
| [`imath`](ports/imath/) | 3.2.3 | cmake | – | 1 |
| [`intltool`](ports/intltool/) | 0.51.0 | autotools | – | 3 |
| [`iperf2`](ports/iperf2/) | 2.2.2 | autotools | – | 0 |
| [`iso-codes`](ports/iso-codes/) | 4.18.0 | autotools | – | 2 |
| [`isotp-c`](ports/isotp-c/) | 1.9.6 | custom | – | 0 |
| [`jansson`](ports/jansson/) | 2.15.1 | cmake | – | 7 |
| [`java-common`](ports/java-common/) | 1.0 | custom | – | 1 |
| [`jemalloc`](ports/jemalloc/) | 5.4.0 | autotools | – | 0 |
| [`json-c`](ports/json-c/) | 0.19-20260627 | cmake | – | 1 |
| [`jsoncpp`](ports/jsoncpp/) | 1.9.8 | cmake | – | 1 |
| [`kineto`](ports/kineto/) | 0-git-20250214 | cmake | – | 0 |
| [`kleidiai`](ports/kleidiai/) | 1.35.0 | cmake | – | 0 |
| [`lely-core`](ports/lely-core/) | 3.2.0 | autotools | – | 0 |
| [`lib60870`](ports/lib60870/) | 2.4.1 | cmake | – | 0 |
| [`libaec`](ports/libaec/) | 1.1.8 | cmake | – | 2 |
| [`libasyncns`](ports/libasyncns/) | 0.8 | autotools | – | 0 |
| [`libb2`](ports/libb2/) | 0.98.1 | autotools | – | 0 |
| [`libcanard`](ports/libcanard/) | 5.0.0 | custom | – | 0 |
| [`libcbor`](ports/libcbor/) | 0.15.2 | cmake | – | 0 |
| [`libccd`](ports/libccd/) | 2.1 | cmake | – | 3 |
| [`libconfig`](ports/libconfig/) | 1.8.3 | cmake | – | 0 |
| [`libconfuse`](ports/libconfuse/) | 3.4 | autotools | – | 2 |
| [`libdaemon`](ports/libdaemon/) | 0.14 | autotools | – | 1 |
| [`libde265`](ports/libde265/) | 1.1.3 | cmake | – | 1 |
| [`libdeflate`](ports/libdeflate/) | 1.27 | cmake | – | 3 |
| [`libdisplay-info`](ports/libdisplay-info/) | 0.4.0 | meson | – | 0 |
| [`libdrm-headers`](ports/libdrm-headers/) | 2.4.129 | custom | – | 5 |
| [`libdvdread`](ports/libdvdread/) | 7.1.1 | meson | – | 5 |
| [`libev`](ports/libev/) | 4.33 | autotools | – | 0 |
| [`libevents`](ports/libevents/) | 0_git20260928 | cmake | – | 1 |
| [`libexif`](ports/libexif/) | 0.6.26 | autotools | – | 2 |
| [`libfdt`](ports/libfdt/) | 1.8.1 | meson | – | 0 |
| [`libffi`](ports/libffi/) | 3.8.3 | autotools | – | 10 |
| [`libfyaml`](ports/libfyaml/) | 0.9.6 | cmake | – | 1 |
| [`libhevc`](ports/libhevc/) | 1.8.8 | cmake | – | 0 |
| [`libiconv`](ports/libiconv/) | 1.19.1 | autotools | – | 41 |
| [`libiec61850`](ports/libiec61850/) | 1.6.3 | cmake | – | 0 |
| [`libinih`](ports/libinih/) | 58 | meson | – | 1 |
| [`libjpeg-turbo`](ports/libjpeg-turbo/) | 3.2.2 | cmake | – | 41 |
| [`libjson`](ports/libjson/) | 0.8-git-20260512 | custom | – | 1 |
| [`libmd`](ports/libmd/) | 1.3.0 | autotools | – | 1 |
| [`libmetal`](ports/libmetal/) | 2026.10.1 | cmake | – | 1 |
| [`libmicrohttpd`](ports/libmicrohttpd/) | 1.0.11 | autotools | – | 0 |
| [`libmodbus`](ports/libmodbus/) | 3.2.0 | autotools | – | 0 |
| [`libnfc`](ports/libnfc/) | 1.8.0 | cmake | – | 0 |
| [`libogg`](ports/libogg/) | 1.3.6 | cmake | – | 13 |
| [`libpaper`](ports/libpaper/) | 2.3.1 | autotools | – | 2 |
| [`libpcap`](ports/libpcap/) | 1.11.1 | autotools | – | 9 |
| [`libpipeline`](ports/libpipeline/) | 1.5.8 | autotools | – | 1 |
| [`libplist`](ports/libplist/) | 2.9.1 | autotools | – | 6 |
| [`libretro-2048`](ports/libretro-2048/) | 0-git-20260819 | custom | – | 1 |
| [`libretro-fake08`](ports/libretro-fake08/) | 0-git-20260613 | custom | – | 1 |
| [`libretro-mrboom`](ports/libretro-mrboom/) | 0-git-20260625 | custom | – | 1 |
| [`libretro-retro8`](ports/libretro-retro8/) | 0-git-20260912 | custom | – | 1 |
| [`libretro-samples`](ports/libretro-samples/) | 0-git-20221110 | custom | – | 1 |
| [`libsamplerate`](ports/libsamplerate/) | 0.2.2 | cmake | – | 1 |
| [`libsass`](ports/libsass/) | 3.6.6 | autotools | – | 1 |
| [`libscfg`](ports/libscfg/) | 0.2.0 | meson | – | 1 |
| [`libserialport`](ports/libserialport/) | 0.1.2 | autotools | – | 1 |
| [`libsfdo`](ports/libsfdo/) | 0.1.4 | meson | – | 1 |
| [`libsodium`](ports/libsodium/) | 1.0.23 | autotools | – | 5 |
| [`libtasn1`](ports/libtasn1/) | 4.21.0 | autotools | – | 3 |
| [`libtommath`](ports/libtommath/) | 1.3.0 | cmake | – | 1 |
| [`libtool`](ports/libtool/) | 2.6.2 | autotools | – | 3 |
| [`libucontext`](ports/libucontext/) | 1.5.2 | meson | – | 0 |
| [`libunibreak`](ports/libunibreak/) | 8.0.1 | autotools | – | 0 |
| [`libunwind`](ports/libunwind/) | 1.8.3 | autotools | – | 0 |
| [`libusb`](ports/libusb/) | 1.0.30 | autotools | – | 16 |
| [`libutempter`](ports/libutempter/) | 1.2.3 | custom | – | 0 |
| [`libuuid`](ports/libuuid/) | 2.42.4 | autotools | – | 6 |
| [`libuv`](ports/libuv/) | 1.53.0 | cmake | – | 7 |
| [`libvpx`](ports/libvpx/) | 1.17.0 | custom | – | 2 |
| [`libvterm`](ports/libvterm/) | 0.3.3 | custom | – | 0 |
| [`libxcrypt`](ports/libxcrypt/) | 4.5.2 | autotools | – | 14 |
| [`libxcvt`](ports/libxcvt/) | 0.1.3 | meson | – | 1 |
| [`libxo`](ports/libxo/) | 2.3.0 | autotools | – | 0 |
| [`libyaml`](ports/libyaml/) | 0.2.7 | cmake | – | 7 |
| [`lief`](ports/lief/) | 1.0.0 | cmake | – | 1 |
| [`linux-headers-input-codes`](ports/linux-headers-input-codes/) | 6.12 | custom | – | 9 |
| [`lmbench`](ports/lmbench/) | 3.0-git-20261120 | custom | – | 0 |
| [`lmdb`](ports/lmdb/) | 1.0.2 | custom | – | 1 |
| [`log4cpp`](ports/log4cpp/) | 1.1.6 | autotools | – | 0 |
| [`lua`](ports/lua/) | 5.5.1 | custom | – | 2 |
| [`lua5.1`](ports/lua5.1/) | 5.1.5 | custom | – | 1 |
| [`lua5.2`](ports/lua5.2/) | 5.2.4 | custom | – | 2 |
| [`lua5.3`](ports/lua5.3/) | 5.3.6 | custom | – | 2 |
| [`luajit`](ports/luajit/) | 2.1.c6ffc141 | custom | – | 4 |
| [`luarocks`](ports/luarocks/) | 3.13.0 | custom | – | 0 |
| [`lxde-icon-theme`](ports/lxde-icon-theme/) | 0.5.2 | autotools | – | 2 |
| [`lz4`](ports/lz4/) | 1.12.0 | cmake | – | 20 |
| [`lzip`](ports/lzip/) | 1.26 | autotools | – | 0 |
| [`lzo`](ports/lzo/) | 2.10 | autotools | – | 4 |
| [`magic_enum`](ports/magic_enum/) | 0.10.0 | cmake | – | 0 |
| [`make`](ports/make/) | 4.4.1 | autotools | – | 1 |
| [`masscan`](ports/masscan/) | 1.3.2 | custom | – | 0 |
| [`mate-common`](ports/mate-common/) | 1.28.0 | autotools | – | 0 |
| [`mavlink`](ports/mavlink/) | 0_git20261227 | custom | – | 1 |
| [`mbedtls`](ports/mbedtls/) | 4.3.0 | cmake | – | 0 |
| [`md4c`](ports/md4c/) | 0.6.0 | cmake | – | 0 |
| [`memtester`](ports/memtester/) | 4.7.1 | custom | – | 0 |
| [`mimalloc`](ports/mimalloc/) | 3.7.3 | cmake | – | 0 |
| [`miniz`](ports/miniz/) | 3.1.2 | cmake | – | 0 |
| [`mnn`](ports/mnn/) | 3.6.2 | cmake | – | 0 |
| [`mpg123`](ports/mpg123/) | 1.34.1 | autotools | – | 3 |
| [`msgpack-c`](ports/msgpack-c/) | 6.1.0 | cmake | – | 1 |
| [`mujoco`](ports/mujoco/) | 4.2.0 | cmake | – | 0 |
| [`mupdf`](ports/mupdf/) | 1.28.7 | custom | – | 0 |
| [`muslflt`](ports/muslflt/) | 1.0-git-20240802 | custom | – | 0 |
| [`nanoflann`](ports/nanoflann/) | 2.1.1 | cmake | – | 1 |
| [`nanomq`](ports/nanomq/) | 0.25.7 | cmake | – | 0 |
| [`nanomsg`](ports/nanomsg/) | 1.3.0 | cmake | – | 0 |
| [`nanosvg`](ports/nanosvg/) | 0-git-20260709 | cmake | – | 1 |
| [`nasm`](ports/nasm/) | 2.16.03 | custom | – | 0 |
| [`ncurses`](ports/ncurses/) | 6.6 | autotools | – | 47 |
| [`netcat-openbsd`](ports/netcat-openbsd/) | 1.239 | custom | – | 0 |
| [`netmap`](ports/netmap/) | 14.0-git-20261027 | custom | – | 0 |
| [`nghttp3`](ports/nghttp3/) | 1.20.0 | cmake | – | 2 |
| [`ninja`](ports/ninja/) | 1.13.2 | cmake | – | 1 |
| [`nlohmann_json`](ports/nlohmann_json/) | 3.12.0 | cmake | – | 9 |
| [`nlopt`](ports/nlopt/) | 2.11.0 | cmake | – | 0 |
| [`nng`](ports/nng/) | 2.1.0 | cmake | – | 0 |
| [`npth`](ports/npth/) | 1.8 | autotools | – | 1 |
| [`nspr`](ports/nspr/) | 4.39 | autotools | – | 1 |
| [`nsync`](ports/nsync/) | 1.30.0 | cmake | – | 0 |
| [`ntttcp-for-linux`](ports/ntttcp-for-linux/) | 1.4.0-git-20230613 | cmake | – | 0 |
| [`octomap`](ports/octomap/) | 2.0.1 | cmake | – | 5 |
| [`ode`](ports/ode/) | 0.16.6 | cmake | – | 1 |
| [`onednn`](ports/onednn/) | 3.15 | cmake | – | 0 |
| [`onetbb`](ports/onetbb/) | 2023.3.0 | cmake | – | 3 |
| [`oniguruma`](ports/oniguruma/) | 6.9.10 | cmake | – | 3 |
| [`open1722`](ports/open1722/) | 0.9.8 | cmake | – | 0 |
| [`openal-soft`](ports/openal-soft/) | 1.25.2 | cmake | – | 0 |
| [`openblas`](ports/openblas/) | 0.3.34 | cmake | – | 8 |
| [`opencl-headers`](ports/opencl-headers/) | 2026.12.21 | cmake | – | 5 |
| [`openh264`](ports/openh264/) | 2.7.0 | meson | – | 3 |
| [`openmp`](ports/openmp/) | 22.1.8 | cmake | – | 3 |
| [`openpam`](ports/openpam/) | 20250531 | autotools | – | 2 |
| [`openrc`](ports/openrc/) | 0.64.4 | meson | – | 0 |
| [`openresolv`](ports/openresolv/) | 3.17.4 | custom | – | 0 |
| [`openssl`](ports/openssl/) | 4.1.1 | custom | – | 95 |
| [`openttd-opengfx`](ports/openttd-opengfx/) | 8.0 | custom | – | 0 |
| [`openttd-openmsx`](ports/openttd-openmsx/) | 0.4.2 | custom | – | 0 |
| [`openttd-opensfx`](ports/openttd-opensfx/) | 1.0.3 | custom | – | 0 |
| [`opus`](ports/opus/) | 1.6.1 | cmake | – | 6 |
| [`orc`](ports/orc/) | 0.4.44 | meson | – | 1 |
| [`osqp`](ports/osqp/) | 1.0.0 | cmake | – | 1 |
| [`patch`](ports/patch/) | 2.8.1 | autotools | – | 0 |
| [`patchelf`](ports/patchelf/) | 0.19.3 | autotools | – | 0 |
| [`pax-utils`](ports/pax-utils/) | 1.3.9 | meson | – | 0 |
| [`pciutils`](ports/pciutils/) | 3.15.0 | custom | – | 0 |
| [`pcre`](ports/pcre/) | 8.45 | autotools | – | 0 |
| [`pdfium`](ports/pdfium/) | 0-git-84a8011 | custom | – | 0 |
| [`picocom`](ports/picocom/) | 3.1 | custom | – | 0 |
| [`picosha2`](ports/picosha2/) | 1.0.1-git-20250712 | cmake | – | 2 |
| [`piper-voice-en-us-joe`](ports/piper-voice-en-us-joe/) | 1.0.0 | custom | – | 0 |
| [`pkgconf`](ports/pkgconf/) | 3.0.12 | meson | – | 1 |
| [`portaudio`](ports/portaudio/) | 19.7.0 | cmake | – | 2 |
| [`protobuf-c`](ports/protobuf-c/) | 1.5.2 | cmake | – | 1 |
| [`protozero`](ports/protozero/) | 1.8.2 | cmake | – | 2 |
| [`psmisc`](ports/psmisc/) | 23.7 | custom | – | 0 |
| [`pstree`](ports/pstree/) | 2.40 | custom | – | 0 |
| [`psychrolib`](ports/psychrolib/) | 2.5.0 | custom | – | 0 |
| [`pthread-stubs`](ports/pthread-stubs/) | 0.5 | autotools | – | 1 |
| [`ptpd`](ports/ptpd/) | 2.3.1 | autotools | – | 0 |
| [`publicsuffix-list`](ports/publicsuffix-list/) | 20261223 | custom | – | 0 |
| [`pugixml`](ports/pugixml/) | 1.16 | cmake | – | 4 |
| [`pybind11`](ports/pybind11/) | 3.1.0 | cmake | – | 3 |
| [`qhull`](ports/qhull/) | 8.0.2 | cmake | – | 3 |
| [`qnx-fancontrol`](ports/qnx-fancontrol/) | 1.0 | custom | – | 0 |
| [`qnx-posix-publish-subscribe`](ports/qnx-posix-publish-subscribe/) | 1.1.0 | meson | – | 0 |
| [`qnx-resmon`](ports/qnx-resmon/) | 1.0 | custom | – | 0 |
| [`qnx-rpi-samples`](ports/qnx-rpi-samples/) | 0-git-20261210 | custom | – | 0 |
| [`qnx-sensors`](ports/qnx-sensors/) | 1.0 | custom | – | 0 |
| [`qnx-socketcan`](ports/qnx-socketcan/) | 1.0 | custom | – | 4 |
| [`quickjs-ng`](ports/quickjs-ng/) | 0.19.0 | cmake | – | 0 |
| [`rapidjson`](ports/rapidjson/) | 1.1.0-24b5e7a | cmake | – | 4 |
| [`raspi-utils`](ports/raspi-utils/) | 0-git-20261222 | cmake | – | 0 |
| [`re2c`](ports/re2c/) | 4.6 | autotools | – | 0 |
| [`rhash`](ports/rhash/) | 1.4.7 | custom | – | 0 |
| [`rtklib`](ports/rtklib/) | 2.5.1 | cmake | – | 0 |
| [`ruckig`](ports/ruckig/) | 0.19.4 | cmake | – | 1 |
| [`rust`](ports/rust/) | 1.100.1 | custom | – | 30 |
| [`scdoc`](ports/scdoc/) | 1.11.3 | custom | – | 0 |
| [`sed`](ports/sed/) | 4.10 | autotools | – | 0 |
| [`silkit`](ports/silkit/) | 5.0.9 | cmake | – | 1 |
| [`simdjson`](ports/simdjson/) | 5.6.0 | cmake | – | 1 |
| [`simdutf`](ports/simdutf/) | 9.6.0 | cmake | – | 1 |
| [`skalibs`](ports/skalibs/) | 2.16.0.0 | custom | – | 0 |
| [`sleef`](ports/sleef/) | 3.9.0 | cmake | – | 0 |
| [`smartmontools`](ports/smartmontools/) | 7.5 | autotools | – | 0 |
| [`snappy`](ports/snappy/) | 1.3.1 | cmake | – | 6 |
| [`soapysdr`](ports/soapysdr/) | soapy-sdr-0.9.0 | cmake | – | 0 |
| [`soxr`](ports/soxr/) | 0.1.3 | cmake | – | 1 |
| [`speexdsp`](ports/speexdsp/) | 1.2.1 | autotools | – | 3 |
| [`spirv-headers`](ports/spirv-headers/) | 1.4.370.0 | cmake | – | 3 |
| [`sshpass`](ports/sshpass/) | 1.10 | autotools | – | 0 |
| [`stringencoders`](ports/stringencoders/) | 3.10.3-git-20180306 | autotools | – | 0 |
| [`svt-av1`](ports/svt-av1/) | 4.3.0 | cmake | – | 1 |
| [`tahu`](ports/tahu/) | 1.0.23 | custom | – | 0 |
| [`tdb`](ports/tdb/) | 1.4.16 | custom | – | 1 |
| [`tensorflow-lite`](ports/tensorflow-lite/) | 2.22.1 | custom | – | 0 |
| [`tesseract-data-eng`](ports/tesseract-data-eng/) | 4.1.0 | custom | – | 0 |
| [`time`](ports/time/) | 1.10 | autotools | – | 0 |
| [`tinymembench`](ports/tinymembench/) | 0.4 | custom | – | 0 |
| [`tinyxml`](ports/tinyxml/) | 2.6.2 | custom | – | 0 |
| [`tinyxml2`](ports/tinyxml2/) | 11.0.0 | cmake | – | 18 |
| [`tl-expected`](ports/tl-expected/) | 1.3.1 | cmake | – | 2 |
| [`tllist`](ports/tllist/) | 1.1.0 | meson | – | 3 |
| [`tomlplusplus`](ports/tomlplusplus/) | 3.5.3 | cmake | – | 0 |
| [`toybox`](ports/toybox/) | 0.8.15 | custom | – | 0 |
| [`tree`](ports/tree/) | 2.3.2 | custom | – | 0 |
| [`tree-sitter`](ports/tree-sitter/) | 0.27.3 | cmake | – | 2 |
| [`tree-sitter-bash`](ports/tree-sitter-bash/) | 0.25.1 | custom | – | 0 |
| [`tree-sitter-c`](ports/tree-sitter-c/) | 0.24.2 | custom | – | 0 |
| [`tree-sitter-cmake`](ports/tree-sitter-cmake/) | 0.7.7 | custom | – | 0 |
| [`tree-sitter-cpp`](ports/tree-sitter-cpp/) | 0.23.4 | custom | – | 0 |
| [`tree-sitter-lua`](ports/tree-sitter-lua/) | 0.5.0 | custom | – | 0 |
| [`tree-sitter-make`](ports/tree-sitter-make/) | 1.1.1 | custom | – | 0 |
| [`tree-sitter-markdown`](ports/tree-sitter-markdown/) | 0.5.4 | custom | – | 0 |
| [`tree-sitter-python`](ports/tree-sitter-python/) | 0.25.0 | custom | – | 0 |
| [`tree-sitter-query`](ports/tree-sitter-query/) | 0.8.0 | custom | – | 0 |
| [`tree-sitter-vim`](ports/tree-sitter-vim/) | 0.8.1 | custom | – | 0 |
| [`tree-sitter-vimdoc`](ports/tree-sitter-vimdoc/) | 4.3.0 | custom | – | 0 |
| [`trompeloeil`](ports/trompeloeil/) | 50 | cmake | – | 0 |
| [`tsl-robin-map`](ports/tsl-robin-map/) | 1.4.1 | cmake | – | 1 |
| [`tzdata`](ports/tzdata/) | 2026f | custom | – | 2 |
| [`uchardet`](ports/uchardet/) | 0.0.8 | cmake | – | 1 |
| [`unibilium`](ports/unibilium/) | 2.1.4 | cmake | – | 2 |
| [`unifdef`](ports/unifdef/) | 2.12 | custom | – | 0 |
| [`unity`](ports/unity/) | 2.7.0 | cmake | – | 0 |
| [`unzip`](ports/unzip/) | 6.0 | custom | – | 0 |
| [`urdfdom_headers`](ports/urdfdom_headers/) | 3.0.1 | cmake | – | 4 |
| [`uriparser`](ports/uriparser/) | 1.0.3 | cmake | – | 1 |
| [`urw-base35-fonts`](ports/urw-base35-fonts/) | 20200910 | custom | – | 0 |
| [`usrsctp`](ports/usrsctp/) | 0.9.5.0 | meson | – | 1 |
| [`utf8proc`](ports/utf8proc/) | 2.12.0 | cmake | – | 5 |
| [`uthash`](ports/uthash/) | 2.4.0 | custom | – | 0 |
| [`util-macros`](ports/util-macros/) | 1.20.2 | autotools | – | 0 |
| [`uvgrtp`](ports/uvgrtp/) | 4.0.2 | cmake | – | 0 |
| [`vidstab`](ports/vidstab/) | 1.1.2 | cmake | – | 0 |
| [`vulkan-tools`](ports/vulkan-tools/) | 1.4.370.0 | cmake | – | 0 |
| [`wakaama`](ports/wakaama/) | 20260526 | custom | – | 0 |
| [`webrtc`](ports/webrtc/) | m132-afaf497 | custom | – | 1 |
| [`which`](ports/which/) | 2.26 | autotools | – | 0 |
| [`whisper.cpp`](ports/whisper.cpp/) | 1.9.6 | cmake | – | 0 |
| [`wlr-protocols`](ports/wlr-protocols/) | 0-git-20250702 | custom | – | 1 |
| [`wolfssl`](ports/wolfssl/) | 5.7.6 | cmake | – | 0 |
| [`x264`](ports/x264/) | stable | custom | – | 2 |
| [`x265`](ports/x265/) | 4.2 | cmake | – | 3 |
| [`xcb-proto`](ports/xcb-proto/) | 1.17.0 | autotools | – | 1 |
| [`xdg-utils`](ports/xdg-utils/) | 1.2.1 | autotools | – | 1 |
| [`xkeyboard-config`](ports/xkeyboard-config/) | 2.49 | meson | – | 3 |
| [`xmlto`](ports/xmlto/) | 0.0.29 | autotools | – | 0 |
| [`xorgproto`](ports/xorgproto/) | 2026.1 | meson | – | 30 |
| [`xsimd`](ports/xsimd/) | 14.3.0 | cmake | – | 3 |
| [`xtl`](ports/xtl/) | 0.8.2 | cmake | – | 2 |
| [`xtrans`](ports/xtrans/) | 1.6.0 | autotools | – | 6 |
| [`xvidcore`](ports/xvidcore/) | 1.3.7 | custom | – | 0 |
| [`xxhash`](ports/xxhash/) | 0.8.4 | cmake | – | 6 |
| [`yaml-cpp`](ports/yaml-cpp/) | 0.9.0 | cmake | – | 3 |
| [`z3`](ports/z3/) | 5.5.0 | cmake | – | 1 |
| [`zenoh-pico`](ports/zenoh-pico/) | 1.10.2 | cmake | – | 1 |
| [`zerotier-one`](ports/zerotier-one/) | 1.16.2 | custom | – | 0 |
| [`zimg`](ports/zimg/) | 3.0.6 | autotools | – | 1 |
| [`zip`](ports/zip/) | 3.0 | custom | – | 1 |
| [`zlib`](ports/zlib/) | 1.4 | cmake | – | 150 |
| [`zlib-ng`](ports/zlib-ng/) | 2.3.3 | cmake | – | 0 |
| [`zserio`](ports/zserio/) | 2.20.1 | cmake | – | 0 |
| [`zstd`](ports/zstd/) | 1.6.0 | cmake | – | 43 |
| [`zxing-cpp`](ports/zxing-cpp/) | 3.2.3 | cmake | – | 0 |

## Runtime-standalone

537 components. They need other components at *build* time -- header-only libraries (Eigen, nlohmann_json, ...), static archives, or generators -- but what they install loads nothing from this tree. Build the listed chain first (`qnxbuild` does it); deploy the component alone.

| Component | Version | Needs to build | Full build chain |
|---|---|---|---|
| [`adwaita-icon-theme`](ports/adwaita-icon-theme/) | 51.0 | hicolor-icon-theme | 1 |
| [`alire`](ports/alire/) | 2.1.1 | gnat-runtime gprbuild | 2 |
| [`amqp-cpp`](ports/amqp-cpp/) | 4.3.27 | openssl | 1 |
| [`apr`](ports/apr/) | 1.7.6 | libxcrypt | 1 |
| [`asciidoc`](ports/asciidoc/) | 10.2.1 | python3 | 15 |
| [`aspell-en`](ports/aspell-en/) | 2026.02.25 | aspell | 2 |
| [`bazel6`](ports/bazel6/) | 6.6.0 | openjdk25 | 34 |
| [`candb`](ports/candb/) | 0.1-git-20210625 | tl-expected | 1 |
| [`cgal`](ports/cgal/) | 6.2.1 | gmp mpfr boost | 10 |
| [`computelibrary`](ports/computelibrary/) | 53.3.3 | opencl-headers | 1 |
| [`cppzmq`](ports/cppzmq/) | 4.11.0 | libzmq | 2 |
| [`cython`](ports/cython/) | 3.3.2 | python3 | 15 |
| [`dlt-daemon`](ports/dlt-daemon/) | 3.0.0 | zlib libjson | 2 |
| [`ensmallen`](ports/ensmallen/) | 3.11.2 | armadillo | 2 |
| [`fd`](ports/fd/) | 10.5.2 | rust | 1 |
| [`flutter-counter-example`](ports/flutter-counter-example/) | 1.0 | flutter-engine qnx-flutter-wayland | 21 |
| [`flutter-hmi-demo`](ports/flutter-hmi-demo/) | 1.0 | flutter-engine qnx-flutter-wayland | 21 |
| [`fzf`](ports/fzf/) | 0.77.0 | go | 1 |
| [`gemini-cli`](ports/gemini-cli/) | 0.74.1 | nodejs | 15 |
| [`gh`](ports/gh/) | 2.108.0 | go | 1 |
| [`glances`](ports/glances/) | 5.0.1 | python3 psutil python3-requests python3-shtab python3-jinja2 | 20 |
| [`glfw`](ports/glfw/) | 3.5.1 | wayland libxkbcommon linux-headers-input-codes | 19 |
| [`glib-typelibs`](ports/glib-typelibs/) | 2.90.3 | glib | 9 |
| [`gprbuild`](ports/gprbuild/) | 26.0.0 | gnat-runtime | 1 |
| [`gsettings-desktop-schemas`](ports/gsettings-desktop-schemas/) | 51.0 | glib | 9 |
| [`gyp`](ports/gyp/) | 0.23.0 | python3 python3-packaging python3-setuptools | 17 |
| [`hyperfine`](ports/hyperfine/) | 2.0.0 | rust | 1 |
| [`icon-naming-utils`](ports/icon-naming-utils/) | 0.8.90 | perl-xml-simple | 3 |
| [`itstool`](ports/itstool/) | 2.0.7 | python3 libxml2 | 16 |
| [`java-cacerts`](ports/java-cacerts/) | 1.1 | ca-certificates | 1 |
| [`just`](ports/just/) | 1.60.0 | rust | 1 |
| [`kiss-icp`](ports/kiss-icp/) | 1.3.0 | eigen sophus onetbb tsl-robin-map | 4 |
| [`lazygit`](ports/lazygit/) | 0.69.0 | go | 1 |
| [`lcms2`](ports/lcms2/) | 2.17 | zlib | 1 |
| [`lcov`](ports/lcov/) | 2.6 | perl | 2 |
| [`libebml`](ports/libebml/) | 1.4.7 | taglib | 2 |
| [`libepoxy`](ports/libepoxy/) | 1.5.10 | libx11 | 8 |
| [`libice`](ports/libice/) | 1.1.2 | xorgproto xtrans | 2 |
| [`libmavlike`](ports/libmavlike/) | 0.1.0-git-20260928 | tinyxml2 picosha2 | 2 |
| [`libosmium`](ports/libosmium/) | 2.23.1 | protozero expat zlib bzip2 lz4 boost | 11 |
| [`libusb-compat`](ports/libusb-compat/) | 0.1.9 | libusb | 1 |
| [`libwebp`](ports/libwebp/) | 1.6.0 | libpng libjpeg-turbo giflib | 4 |
| [`libxau`](ports/libxau/) | 1.0.12 | xorgproto | 1 |
| [`libxdmcp`](ports/libxdmcp/) | 1.1.5 | xorgproto | 1 |
| [`libxlsxwriter`](ports/libxlsxwriter/) | 1.2.5 | zlib | 1 |
| [`libxshmfence`](ports/libxshmfence/) | 1.3.3 | xorgproto | 1 |
| [`lua-compat53`](ports/lua-compat53/) | 0.15.1 | lua5.1 lua5.2 lua5.3 | 3 |
| [`lua-lpeg`](ports/lua-lpeg/) | 1.1.0 | luajit | 1 |
| [`mcap-cpp`](ports/mcap-cpp/) | 2.1.3 | lz4 zstd | 2 |
| [`meson`](ports/meson/) | 1.13.1 | python3 | 15 |
| [`mythes`](ports/mythes/) | 1.2.4 | hunspell | 2 |
| [`nanopb`](ports/nanopb/) | 0.4.9.3 | protobuf python3 python3-protobuf | 18 |
| [`native-toolchain`](ports/native-toolchain/) | 1.0 | llvm binutils pkgconf make | 21 |
| [`nghttp2`](ports/nghttp2/) | 1.72.0 | zlib openssl | 2 |
| [`npm`](ports/npm/) | 11.11.0 | nodejs | 15 |
| [`open-amp`](ports/open-amp/) | 2026.10.1 | libmetal | 1 |
| [`opencl-icd-loader`](ports/opencl-icd-loader/) | 2026.12.21 | opencl-headers | 1 |
| [`openjpeg`](ports/openjpeg/) | 2.5.4 | zlib libpng libtiff lcms2 | 13 |
| [`orocos-kdl`](ports/orocos-kdl/) | 1.5.4 | eigen | 1 |
| [`oss-desktop`](ports/oss-desktop/) | 2.0 | oss-desktop-core oss-desktop-theme oss-desktop-preferences oss-desktop-utilities oss-desktop-applications oss-desktop-developer oss-desktop-graphics oss-desktop-extras oss-desktop-flutter | 318 |
| [`oss-desktop-applications`](ports/oss-desktop-applications/) | 2.0 | epiphany parole geany-plugins abiword gnumeric | 137 |
| [`oss-desktop-core`](ports/oss-desktop-core/) | 2.0 | oss-greeter labwc swaybg xfce4-panel oss-network-plugin xfce4-alsa-plugin xfce4-session xfce4-settings xfce4-terminal thunar xfce4-appfinder xfconf garcon exo tumbler dbus libnotify xwayland xkeyboard-config xdg-utils shared-mime-info desktop-file-utils gsettings-desktop-schemas glib-networking gnome-keyring dconf xfce4-notifyd xfdesktop swayidle swaylock tzdata librsvg adwaita-icon-theme hicolor-icon-theme lxde-icon-theme font-dejavu | 156 |
| [`oss-desktop-developer`](ports/oss-desktop-developer/) | 2.0 | native-toolchain cmake ninja meson python3 python3-pip python3-setuptools python3-wheel python3-virtualenv numpy pygame git gdb nodejs npm | 88 |
| [`oss-desktop-extras`](ports/oss-desktop-extras/) | 2.0 | webrtc-screencast gtk-vnc openssh sudo | 72 |
| [`oss-desktop-flutter`](ports/oss-desktop-flutter/) | 2.0 | flutter-engine qnx-flutter-wayland flutter-counter-example flutter-hmi-demo | 23 |
| [`oss-desktop-graphics`](ports/oss-desktop-graphics/) | 2.0 | gstreamer gst-plugins-base gst-plugins-good gst-plugins-bad gst-plugins-ugly gst-libav ffmpeg mesa | 106 |
| [`oss-desktop-preferences`](ports/oss-desktop-preferences/) | 2.0 | cups cups-filters cups-browsed ippusbxd avahi chrony tzdata libpaper | 44 |
| [`oss-desktop-theme`](ports/oss-desktop-theme/) | 2.0 | adwaita-icon-theme hicolor-icon-theme lxde-icon-theme adwaita-fonts font-dejavu font-liberation font-cantarell font-inter font-hack font-inconsolata font-noto-sans-cjk font-noto-emoji fontconfig | 19 |
| [`oss-desktop-utilities`](ports/oss-desktop-utilities/) | 2.0 | geany gthumb mate-calc htop ffmpegthumbnailer 7zip zip nano evince xdg-user-dirs xfce4-genmon-plugin xfce4-cpugraph-plugin xarchiver mousepad xfce4-taskmanager xfce4-screenshooter oss-software | 132 |
| [`pcre2`](ports/pcre2/) | 10.50 | zlib bzip2 | 2 |
| [`perl-b-cow`](ports/perl-b-cow/) | 0.007 | perl | 2 |
| [`perl-b-hooks-endofscope`](ports/perl-b-hooks-endofscope/) | 0.28 | perl | 2 |
| [`perl-capture-tiny`](ports/perl-capture-tiny/) | 0.50 | perl | 2 |
| [`perl-class-data-inheritable`](ports/perl-class-data-inheritable/) | 0.10 | perl | 2 |
| [`perl-class-inspector`](ports/perl-class-inspector/) | 1.37_01 | perl | 2 |
| [`perl-class-singleton`](ports/perl-class-singleton/) | 1.6 | perl | 2 |
| [`perl-clone`](ports/perl-clone/) | 0.53 | perl | 2 |
| [`perl-cpan-requirements-dynamic`](ports/perl-cpan-requirements-dynamic/) | 0.003 | perl | 2 |
| [`perl-datetime`](ports/perl-datetime/) | 1.70 | perl | 2 |
| [`perl-datetime-locale`](ports/perl-datetime-locale/) | 1.47 | perl | 2 |
| [`perl-datetime-timezone`](ports/perl-datetime-timezone/) | 2.73 | perl | 2 |
| [`perl-devel-stacktrace`](ports/perl-devel-stacktrace/) | 2.05 | perl | 2 |
| [`perl-dist-checkconflicts`](ports/perl-dist-checkconflicts/) | 0.11 | perl | 2 |
| [`perl-encode-locale`](ports/perl-encode-locale/) | 1.05 | perl | 2 |
| [`perl-error`](ports/perl-error/) | 0.17032 | perl | 2 |
| [`perl-eval-closure`](ports/perl-eval-closure/) | 0.14 | perl | 2 |
| [`perl-exception-class`](ports/perl-exception-class/) | 1.46 | perl | 2 |
| [`perl-extutils-config`](ports/perl-extutils-config/) | 0.010 | perl | 2 |
| [`perl-extutils-hascompiler`](ports/perl-extutils-hascompiler/) | 0.025 | perl | 2 |
| [`perl-extutils-helpers`](ports/perl-extutils-helpers/) | 0.028 | perl | 2 |
| [`perl-extutils-installpaths`](ports/perl-extutils-installpaths/) | 0.015 | perl | 2 |
| [`perl-fcgi`](ports/perl-fcgi/) | 0.82 | perl | 2 |
| [`perl-file-listing`](ports/perl-file-listing/) | 6.16 | perl | 2 |
| [`perl-file-sharedir`](ports/perl-file-sharedir/) | 1.118 | perl | 2 |
| [`perl-file-sharedir-install`](ports/perl-file-sharedir-install/) | 0.14 | perl | 2 |
| [`perl-html-parser`](ports/perl-html-parser/) | 3.87 | perl | 2 |
| [`perl-html-tagset`](ports/perl-html-tagset/) | 3.24 | perl | 2 |
| [`perl-http-cookiejar`](ports/perl-http-cookiejar/) | 0.014 | perl | 2 |
| [`perl-http-cookies`](ports/perl-http-cookies/) | 6.12 | perl | 2 |
| [`perl-http-daemon`](ports/perl-http-daemon/) | 6.17 | perl | 2 |
| [`perl-http-date`](ports/perl-http-date/) | 6.08 | perl | 2 |
| [`perl-http-message`](ports/perl-http-message/) | 7.04 | perl | 2 |
| [`perl-http-negotiate`](ports/perl-http-negotiate/) | 6.01 | perl | 2 |
| [`perl-io-html`](ports/perl-io-html/) | 1.004 | perl | 2 |
| [`perl-io-socket-ssl`](ports/perl-io-socket-ssl/) | 2.100 | perl | 2 |
| [`perl-io-tty`](ports/perl-io-tty/) | 1.31 | perl | 2 |
| [`perl-libwww`](ports/perl-libwww/) | 6.83 | perl | 2 |
| [`perl-lwp-mediatypes`](ports/perl-lwp-mediatypes/) | 6.05 | perl | 2 |
| [`perl-mime-base32`](ports/perl-mime-base32/) | 1.303 | perl | 2 |
| [`perl-module-build`](ports/perl-module-build/) | 0.4234 | perl | 2 |
| [`perl-module-build-tiny`](ports/perl-module-build-tiny/) | 0.053 | perl | 2 |
| [`perl-module-implementation`](ports/perl-module-implementation/) | 0.09 | perl | 2 |
| [`perl-module-runtime`](ports/perl-module-runtime/) | 0.018 | perl | 2 |
| [`perl-mozilla-ca`](ports/perl-mozilla-ca/) | 20261204 | perl | 2 |
| [`perl-mro-compat`](ports/perl-mro-compat/) | 0.15 | perl | 2 |
| [`perl-namespace-autoclean`](ports/perl-namespace-autoclean/) | 0.31 | perl | 2 |
| [`perl-namespace-clean`](ports/perl-namespace-clean/) | 0.27 | perl | 2 |
| [`perl-net-http`](ports/perl-net-http/) | 6.24 | perl | 2 |
| [`perl-package-stash`](ports/perl-package-stash/) | 0.40 | perl | 2 |
| [`perl-params-validationcompiler`](ports/perl-params-validationcompiler/) | 0.31 | perl | 2 |
| [`perl-protocol-websocket`](ports/perl-protocol-websocket/) | 0.26 | perl | 2 |
| [`perl-role-tiny`](ports/perl-role-tiny/) | 2.002005 | perl | 2 |
| [`perl-specio`](ports/perl-specio/) | 0.53 | perl | 2 |
| [`perl-sub-exporter-progressive`](ports/perl-sub-exporter-progressive/) | 0.001013 | perl | 2 |
| [`perl-sub-quote`](ports/perl-sub-quote/) | 2.006009 | perl | 2 |
| [`perl-test-deep`](ports/perl-test-deep/) | 1.205 | perl | 2 |
| [`perl-test-fatal`](ports/perl-test-fatal/) | 0.019 | perl | 2 |
| [`perl-test-leaktrace`](ports/perl-test-leaktrace/) | 0.17 | perl | 2 |
| [`perl-test-needs`](ports/perl-test-needs/) | 0.002010 | perl | 2 |
| [`perl-test-requires`](ports/perl-test-requires/) | 0.11 | perl | 2 |
| [`perl-test-requiresinternet`](ports/perl-test-requiresinternet/) | 0.05 | perl | 2 |
| [`perl-test-warnings`](ports/perl-test-warnings/) | 0.038 | perl | 2 |
| [`perl-timedate`](ports/perl-timedate/) | 2.40 | perl | 2 |
| [`perl-try-tiny`](ports/perl-try-tiny/) | 0.32 | perl | 2 |
| [`perl-uri`](ports/perl-uri/) | 5.40 | perl | 2 |
| [`perl-www-robotrules`](ports/perl-www-robotrules/) | 6.03 | perl | 2 |
| [`perl-xml-simple`](ports/perl-xml-simple/) | 2.25 | perl | 2 |
| [`pixman`](ports/pixman/) | 0.46.4 | libpng | 2 |
| [`pnpm`](ports/pnpm/) | 10.34.9 | nodejs | 15 |
| [`psutil`](ports/psutil/) | 7.2.2 | python3 | 15 |
| [`pthreadpool`](ports/pthreadpool/) | 0-git-20260909 | fxdiv | 1 |
| [`python3-absl-py`](ports/python3-absl-py/) | 2.5.1 | python3 | 15 |
| [`python3-accelerate`](ports/python3-accelerate/) | 1.16.0 | python3 numpy python3-packaging psutil python3-pyyaml python3-torch python3-huggingface-hub python3-safetensors | 45 |
| [`python3-aiofile`](ports/python3-aiofile/) | 3.14.0 | python3 python3-caio | 18 |
| [`python3-aiohappyeyeballs`](ports/python3-aiohappyeyeballs/) | 2.7.1 | python3 | 15 |
| [`python3-aiohttp`](ports/python3-aiohttp/) | 3.14.5 | python3 python3-aiohappyeyeballs python3-aiosignal python3-attrs python3-frozenlist python3-multidict python3-propcache python3-yarl | 23 |
| [`python3-aiosignal`](ports/python3-aiosignal/) | 1.4.0 | python3 python3-frozenlist | 16 |
| [`python3-aiosqlite`](ports/python3-aiosqlite/) | 0.22.1 | python3 | 15 |
| [`python3-annotated-doc`](ports/python3-annotated-doc/) | 0.0.7 | python3 | 15 |
| [`python3-annotated-types`](ports/python3-annotated-types/) | 0.9.0 | python3 | 15 |
| [`python3-anthropic`](ports/python3-anthropic/) | 2.25.0 | python3 python3-anyio python3-docstring-parser python3-httpx2 python3-jiter python3-opentelemetry-api python3-pydantic python3-sniffio python3-typing-extensions | 32 |
| [`python3-anyio`](ports/python3-anyio/) | 4.17.0 | python3 python3-idna python3-typing-extensions | 17 |
| [`python3-appdirs`](ports/python3-appdirs/) | 1.4.4 | python3 | 15 |
| [`python3-argcomplete`](ports/python3-argcomplete/) | 3.9.3 | python3 | 15 |
| [`python3-argon2-cffi`](ports/python3-argon2-cffi/) | 25.1.0 | python3 python3-argon2-cffi-bindings | 18 |
| [`python3-argon2-cffi-bindings`](ports/python3-argon2-cffi-bindings/) | 26.2.0 | python3 python3-cffi | 17 |
| [`python3-argparse-addons`](ports/python3-argparse-addons/) | 0.12.0 | python3 | 15 |
| [`python3-arrow`](ports/python3-arrow/) | 1.4.0 | python3 python3-dateutil python3-tzdata | 17 |
| [`python3-astor`](ports/python3-astor/) | 0.8.1 | python3 | 15 |
| [`python3-asttokens`](ports/python3-asttokens/) | 3.0.2 | python3 | 15 |
| [`python3-async-generator`](ports/python3-async-generator/) | 1.10 | python3 | 15 |
| [`python3-async-lru`](ports/python3-async-lru/) | 2.5.0 | python3 | 15 |
| [`python3-attrs`](ports/python3-attrs/) | 26.1.0 | python3 | 15 |
| [`python3-babel`](ports/python3-babel/) | 2.19.0 | python3 | 15 |
| [`python3-bcrypt`](ports/python3-bcrypt/) | 5.1.0 | python3 rust | 16 |
| [`python3-beartype`](ports/python3-beartype/) | 0.23.1 | python3 | 15 |
| [`python3-beautifulsoup4`](ports/python3-beautifulsoup4/) | 4.15.0 | python3 python3-soupsieve python3-typing-extensions | 17 |
| [`python3-beniget`](ports/python3-beniget/) | 0.5.1 | python3 python3-gast | 16 |
| [`python3-bitstruct`](ports/python3-bitstruct/) | 8.24.0 | python3 | 15 |
| [`python3-blinker`](ports/python3-blinker/) | 1.9.0 | python3 | 15 |
| [`python3-boto3`](ports/python3-boto3/) | 1.45.10 | python3 python3-botocore python3-s3transfer python3-jmespath | 21 |
| [`python3-botocore`](ports/python3-botocore/) | 1.45.10 | python3 python3-jmespath python3-dateutil python3-urllib3 | 19 |
| [`python3-bracex`](ports/python3-bracex/) | 3.4 | python3 | 15 |
| [`python3-build`](ports/python3-build/) | 1.6.1 | python3 python3-packaging python3-pyproject-hooks | 17 |
| [`python3-cachetools`](ports/python3-cachetools/) | 8.0.5 | python3 | 15 |
| [`python3-caio`](ports/python3-caio/) | 1.0.1 | python3 python3-maturin rust | 17 |
| [`python3-calver`](ports/python3-calver/) | 2025.10.20 | python3 | 15 |
| [`python3-can`](ports/python3-can/) | 4.7.0 | python3 python3-wrapt python3-packaging python3-typing-extensions qnx-socketcan | 19 |
| [`python3-can-isotp`](ports/python3-can-isotp/) | 2.0.7 | python3 python3-can | 20 |
| [`python3-can-j1939`](ports/python3-can-j1939/) | 2.0.12 | python3 python3-can numpy | 22 |
| [`python3-canmatrix`](ports/python3-canmatrix/) | 1.3.4 | python3 python3-attrs python3-click | 17 |
| [`python3-cantools`](ports/python3-cantools/) | 46.0.0 | python3 python3-bitstruct python3-can python3-textparser python3-argparse-addons python3-crccheck | 24 |
| [`python3-capstone`](ports/python3-capstone/) | 5.0.9 | python3 capstone | 16 |
| [`python3-catkin-pkg`](ports/python3-catkin-pkg/) | 1.1.1 | python3 python3-dateutil python3-docutils python3-packaging python3-pyparsing | 20 |
| [`python3-cattrs`](ports/python3-cattrs/) | 26.2.1 | python3 python3-attrs python3-typing-extensions | 17 |
| [`python3-certifi`](ports/python3-certifi/) | 2026.11.20 | python3 | 15 |
| [`python3-charset-normalizer`](ports/python3-charset-normalizer/) | 3.5.3 | python3 | 15 |
| [`python3-click`](ports/python3-click/) | 8.5.1 | python3 | 15 |
| [`python3-cloudpickle`](ports/python3-cloudpickle/) | 3.1.3 | python3 | 15 |
| [`python3-colcon-argcomplete`](ports/python3-colcon-argcomplete/) | 0.3.3 | python3 python3-argcomplete python3-colcon-core | 29 |
| [`python3-colcon-bash`](ports/python3-colcon-bash/) | 0.5.0 | python3 python3-colcon-core | 28 |
| [`python3-colcon-cd`](ports/python3-colcon-cd/) | 0.1.1 | python3 python3-colcon-core python3-colcon-package-information | 29 |
| [`python3-colcon-cmake`](ports/python3-colcon-cmake/) | 0.2.30 | python3 python3-colcon-core python3-colcon-library-path python3-colcon-test-result python3-packaging | 30 |
| [`python3-colcon-common-extensions`](ports/python3-colcon-common-extensions/) | 0.3.0 | python3 python3-colcon-argcomplete python3-colcon-bash python3-colcon-cd python3-colcon-cmake python3-colcon-core python3-colcon-defaults python3-colcon-devtools python3-colcon-library-path python3-colcon-metadata python3-colcon-notification python3-colcon-output python3-colcon-package-information python3-colcon-package-selection python3-colcon-parallel-executor python3-colcon-powershell python3-colcon-python-setup-py python3-colcon-recursive-crawl python3-colcon-ros python3-colcon-test-result python3-colcon-zsh | 55 |
| [`python3-colcon-core`](ports/python3-colcon-core/) | 0.21.4 | python3 python3-distlib python3-empy python3-packaging python3-pytest python3-pytest-cov python3-pytest-repeat python3-pytest-rerunfailures python3-setuptools | 27 |
| [`python3-colcon-defaults`](ports/python3-colcon-defaults/) | 0.2.9 | python3 python3-colcon-core python3-pyyaml | 29 |
| [`python3-colcon-devtools`](ports/python3-colcon-devtools/) | 0.3.0 | python3 python3-colcon-core python3-packaging | 28 |
| [`python3-colcon-library-path`](ports/python3-colcon-library-path/) | 0.2.1 | python3 python3-colcon-core | 28 |
| [`python3-colcon-metadata`](ports/python3-colcon-metadata/) | 0.3.1 | python3 python3-colcon-core python3-pyyaml | 29 |
| [`python3-colcon-notification`](ports/python3-colcon-notification/) | 0.3.3 | python3 python3-colcon-core | 28 |
| [`python3-colcon-output`](ports/python3-colcon-output/) | 0.2.15 | python3 python3-colcon-core | 28 |
| [`python3-colcon-package-information`](ports/python3-colcon-package-information/) | 0.4.1 | python3 python3-colcon-core python3-packaging | 28 |
| [`python3-colcon-package-selection`](ports/python3-colcon-package-selection/) | 0.2.10 | python3 python3-colcon-core | 28 |
| [`python3-colcon-parallel-executor`](ports/python3-colcon-parallel-executor/) | 0.4.0 | python3 python3-colcon-core | 28 |
| [`python3-colcon-pkg-config`](ports/python3-colcon-pkg-config/) | 0.1.0 | python3 python3-colcon-core | 28 |
| [`python3-colcon-powershell`](ports/python3-colcon-powershell/) | 0.5.0 | python3 python3-colcon-core | 28 |
| [`python3-colcon-python-setup-py`](ports/python3-colcon-python-setup-py/) | 0.2.9 | python3 python3-colcon-core python3-setuptools | 28 |
| [`python3-colcon-recursive-crawl`](ports/python3-colcon-recursive-crawl/) | 0.2.3 | python3 python3-colcon-core | 28 |
| [`python3-colcon-ros`](ports/python3-colcon-ros/) | 0.5.0 | python3 python3-catkin-pkg python3-colcon-cmake python3-colcon-core python3-colcon-pkg-config python3-colcon-python-setup-py python3-colcon-recursive-crawl | 39 |
| [`python3-colcon-test-result`](ports/python3-colcon-test-result/) | 0.3.8 | python3 python3-colcon-core | 28 |
| [`python3-colcon-zsh`](ports/python3-colcon-zsh/) | 0.5.0 | python3 python3-colcon-core | 28 |
| [`python3-colorzero`](ports/python3-colorzero/) | 2.0 | python3 | 15 |
| [`python3-comm`](ports/python3-comm/) | 0.2.3 | python3 | 15 |
| [`python3-coverage`](ports/python3-coverage/) | 7.18.1 | python3 | 15 |
| [`python3-cparser`](ports/python3-cparser/) | 3.12 | python3 | 15 |
| [`python3-cppy`](ports/python3-cppy/) | 1.3.1 | python3 python3-setuptools | 16 |
| [`python3-crccheck`](ports/python3-crccheck/) | 1.3.1 | python3 | 15 |
| [`python3-curio`](ports/python3-curio/) | 1.6_git20251221 | python3 | 15 |
| [`python3-cycler`](ports/python3-cycler/) | 0.12.1 | python3 | 15 |
| [`python3-cyclopts`](ports/python3-cyclopts/) | 5.10.0 | python3 python3-attrs python3-docstring-parser python3-rich python3-rich-rst | 22 |
| [`python3-dateutil`](ports/python3-dateutil/) | 4.0.0 | python3 python3-tzdata | 16 |
| [`python3-debugpy`](ports/python3-debugpy/) | 1.8.23 | python3 | 15 |
| [`python3-decorator`](ports/python3-decorator/) | 5.3.2 | python3 | 15 |
| [`python3-deepagents`](ports/python3-deepagents/) | 0.7.58 | python3 python3-bracex python3-langchain python3-langchain-anthropic python3-langchain-core python3-langgraph python3-langsmith python3-packaging python3-wcmatch | 62 |
| [`python3-defusedxml`](ports/python3-defusedxml/) | 0.7.1 | python3 | 15 |
| [`python3-diffusers`](ports/python3-diffusers/) | 0.44.0 | python3 python3-filelock python3-huggingface-hub numpy python3-regex python3-requests python3-safetensors python3-pillow | 53 |
| [`python3-distlib`](ports/python3-distlib/) | 0.4.5 | python3 | 15 |
| [`python3-distro`](ports/python3-distro/) | 1.9.0 | python3 | 15 |
| [`python3-dnspython`](ports/python3-dnspython/) | 2.9.2 | python3 | 15 |
| [`python3-docstring-parser`](ports/python3-docstring-parser/) | 0.18.0 | python3 | 15 |
| [`python3-docutils`](ports/python3-docutils/) | 0.23.2 | python3 | 15 |
| [`python3-editables`](ports/python3-editables/) | 0.6 | python3 | 15 |
| [`python3-email-validator`](ports/python3-email-validator/) | 2.4.0 | python3 python3-dnspython python3-idna | 17 |
| [`python3-empy`](ports/python3-empy/) | 4.2.1 | python3 | 15 |
| [`python3-exceptiongroup`](ports/python3-exceptiongroup/) | 1.3.2 | python3 | 15 |
| [`python3-execnet`](ports/python3-execnet/) | 2.1.2 | python3 | 15 |
| [`python3-executing`](ports/python3-executing/) | 2.3.0 | python3 | 15 |
| [`python3-fastapi`](ports/python3-fastapi/) | 0.170.5 | python3 python3-annotated-doc python3-anyio python3-opentelemetry-api python3-pydantic python3-starlette python3-typing-extensions python3-typing-inspection | 27 |
| [`python3-fastjsonschema`](ports/python3-fastjsonschema/) | 2.22.3 | python3 | 15 |
| [`python3-fastmcp`](ports/python3-fastmcp/) | 4.2.12 | python3 python3-fastmcp-slim python3-aiofile python3-anyio python3-cachetools python3-certifi python3-cyclopts python3-email-validator python3-exceptiongroup python3-griffelib python3-httpx2 python3-joserfc python3-jsonref python3-jsonschema python3-jsonschema-path python3-mcp python3-mcp-types python3-openapi-pydantic python3-opentelemetry-api python3-packaging python3-platformdirs python3-py-key-value-aio python3-pydantic python3-pydantic-settings python3-pyperclip python3-python-dotenv python3-python-multipart python3-pyyaml python3-rich python3-starlette python3-truststore python3-typing-extensions python3-uncalled-for python3-uvicorn python3-watchfiles python3-websockets | 77 |
| [`python3-fastmcp-slim`](ports/python3-fastmcp-slim/) | 4.2.12 | python3 python3-exceptiongroup python3-mcp-types python3-platformdirs python3-pydantic python3-pydantic-settings python3-email-validator python3-python-dotenv python3-rich python3-typing-extensions | 35 |
| [`python3-filelock`](ports/python3-filelock/) | 4.7.0 | python3 | 15 |
| [`python3-flake8`](ports/python3-flake8/) | 7.5.0 | python3 python3-mccabe python3-pycodestyle python3-pyflakes | 18 |
| [`python3-flake8-blind-except`](ports/python3-flake8-blind-except/) | 0.2.1 | python3 python3-flake8 | 19 |
| [`python3-flake8-builtins`](ports/python3-flake8-builtins/) | 3.2.0 | python3 python3-flake8 | 19 |
| [`python3-flake8-class-newline`](ports/python3-flake8-class-newline/) | 1.6.0 | python3 python3-flake8 | 19 |
| [`python3-flake8-comprehensions`](ports/python3-flake8-comprehensions/) | 3.17.0 | python3 python3-flake8 | 19 |
| [`python3-flake8-deprecated`](ports/python3-flake8-deprecated/) | 2.4.0 | python3 python3-flake8 | 19 |
| [`python3-flake8-docstrings`](ports/python3-flake8-docstrings/) | 1.7.0 | python3 python3-flake8 python3-pydocstyle | 21 |
| [`python3-flake8-import-order`](ports/python3-flake8-import-order/) | 0.19.2 | python3 python3-pycodestyle python3-setuptools python3-flake8 | 20 |
| [`python3-flake8-quotes`](ports/python3-flake8-quotes/) | 3.4.0 | python3 python3-flake8 python3-setuptools | 20 |
| [`python3-flaky`](ports/python3-flaky/) | 3.8.1 | python3 python3-pytest | 20 |
| [`python3-flask`](ports/python3-flask/) | 3.1.3 | python3 python3-blinker python3-click python3-itsdangerous python3-jinja2 python3-markupsafe python3-werkzeug | 21 |
| [`python3-flatbuffers`](ports/python3-flatbuffers/) | 26.12.11 | python3 | 15 |
| [`python3-flexcache`](ports/python3-flexcache/) | 0.3 | python3 python3-typing-extensions | 16 |
| [`python3-flexparser`](ports/python3-flexparser/) | 0.4 | python3 python3-typing-extensions | 16 |
| [`python3-flit-core`](ports/python3-flit-core/) | 4.2.0 | python3 | 15 |
| [`python3-fonttools`](ports/python3-fonttools/) | 4.69.1 | python3 | 15 |
| [`python3-fqdn`](ports/python3-fqdn/) | 1.6.0 | python3 | 15 |
| [`python3-frozenlist`](ports/python3-frozenlist/) | 1.8.0 | python3 | 15 |
| [`python3-fs`](ports/python3-fs/) | 2.4.16 | python3 python3-appdirs python3-setuptools python3-six | 18 |
| [`python3-fsspec`](ports/python3-fsspec/) | 2026.9.0 | python3 | 15 |
| [`python3-gast`](ports/python3-gast/) | 0.7.0 | python3 | 15 |
| [`python3-gpep517`](ports/python3-gpep517/) | 23 | python3 python3-installer | 16 |
| [`python3-gpiozero`](ports/python3-gpiozero/) | 2.0.1.post3 | python3 python3-colorzero | 16 |
| [`python3-gpiozero-qnx`](ports/python3-gpiozero-qnx/) | 1.0 | python3 python3-gpiozero | 17 |
| [`python3-greenlet`](ports/python3-greenlet/) | 3.5.6 | python3 | 15 |
| [`python3-griffelib`](ports/python3-griffelib/) | 2.5.0 | python3 | 15 |
| [`python3-h11`](ports/python3-h11/) | 0.16.0 | python3 | 15 |
| [`python3-hatch-fancy-pypi-readme`](ports/python3-hatch-fancy-pypi-readme/) | 25.1.0 | python3 python3-hatchling | 20 |
| [`python3-hatch-vcs`](ports/python3-hatch-vcs/) | 0.5.0 | python3 python3-hatchling python3-setuptools_scm | 23 |
| [`python3-hatchling`](ports/python3-hatchling/) | 1.33.0 | python3 python3-packaging python3-pathspec python3-pluggy python3-trove-classifiers | 19 |
| [`python3-httpcore`](ports/python3-httpcore/) | 1.0.9 | python3 python3-h11 python3-certifi | 17 |
| [`python3-httpcore2`](ports/python3-httpcore2/) | 2.18.4 | python3 python3-h11 python3-truststore | 17 |
| [`python3-httptools`](ports/python3-httptools/) | 0.9.0 | python3 | 15 |
| [`python3-httpx`](ports/python3-httpx/) | 0.29.0 | python3 python3-anyio python3-certifi python3-httpcore python3-idna | 21 |
| [`python3-httpx2`](ports/python3-httpx2/) | 2.18.4 | python3 python3-anyio python3-httpcore2 python3-idna python3-truststore | 21 |
| [`python3-huggingface-hub`](ports/python3-huggingface-hub/) | 2.8.0 | python3 python3-click python3-filelock python3-fsspec python3-httpx2 python3-packaging python3-pyyaml python3-tqdm python3-typing-extensions | 28 |
| [`python3-hypothesis`](ports/python3-hypothesis/) | 6.179.0 | python3 python3-sortedcontainers python3-maturin rust | 18 |
| [`python3-idna`](ports/python3-idna/) | 3.22 | python3 | 15 |
| [`python3-ifaddr`](ports/python3-ifaddr/) | 0.2.0 | python3 | 15 |
| [`python3-iniconfig`](ports/python3-iniconfig/) | 2.3.1 | python3 | 15 |
| [`python3-installer`](ports/python3-installer/) | 1.1.0 | python3 | 15 |
| [`python3-invoke`](ports/python3-invoke/) | 3.0.4 | python3 | 15 |
| [`python3-ipykernel`](ports/python3-ipykernel/) | 7.4.0 | python3 python3-comm python3-debugpy python3-ipython python3-jupyter-client python3-jupyter-core python3-matplotlib-inline python3-nest-asyncio2 python3-packaging python3-pyzmq python3-tornado python3-traitlets | 45 |
| [`python3-ipython`](ports/python3-ipython/) | 9.19.1 | python3 python3-decorator python3-ipython-pygments-lexers python3-jedi python3-matplotlib-inline python3-pexpect python3-prompt-toolkit python3-pygments python3-stack-data python3-traitlets | 30 |
| [`python3-ipython-pygments-lexers`](ports/python3-ipython-pygments-lexers/) | 1.2.0 | python3 python3-pygments | 16 |
| [`python3-isoduration`](ports/python3-isoduration/) | 20.11.0 | python3 python3-arrow | 18 |
| [`python3-itsdangerous`](ports/python3-itsdangerous/) | 2.2.0 | python3 | 15 |
| [`python3-jax`](ports/python3-jax/) | 0.4.30 | python3 | 15 |
| [`python3-jedi`](ports/python3-jedi/) | 0.20.2 | python3 python3-parso | 16 |
| [`python3-jinja2`](ports/python3-jinja2/) | 3.1.6 | python3 python3-markupsafe | 16 |
| [`python3-jiter`](ports/python3-jiter/) | 0.21.0 | python3 python3-maturin rust | 17 |
| [`python3-jmespath`](ports/python3-jmespath/) | 1.1.0 | python3 | 15 |
| [`python3-joblib`](ports/python3-joblib/) | 1.6.0 | python3 python3-cloudpickle | 16 |
| [`python3-joserfc`](ports/python3-joserfc/) | 1.8.0 | python3 python3-cryptography | 20 |
| [`python3-json5`](ports/python3-json5/) | 0.18.0 | python3 | 15 |
| [`python3-jsonpatch`](ports/python3-jsonpatch/) | 1.49 | python3 python3-jsonpointer | 16 |
| [`python3-jsonpointer`](ports/python3-jsonpointer/) | 3.13 | python3 | 15 |
| [`python3-jsonref`](ports/python3-jsonref/) | 1.1.0 | python3 | 15 |
| [`python3-jsonschema`](ports/python3-jsonschema/) | 4.26.0 | python3 python3-attrs python3-jsonschema-specifications python3-referencing python3-rpds-py | 21 |
| [`python3-jsonschema-path`](ports/python3-jsonschema-path/) | 0.5.0 | python3 python3-attrs python3-pathable python3-pyyaml python3-referencing | 22 |
| [`python3-jsonschema-specifications`](ports/python3-jsonschema-specifications/) | 2025.9.1 | python3 python3-referencing | 20 |
| [`python3-jupyter-builder`](ports/python3-jupyter-builder/) | 1.4.0 | python3 python3-jupyter-core python3-traitlets | 18 |
| [`python3-jupyter-client`](ports/python3-jupyter-client/) | 8.10.0 | python3 python3-dateutil python3-jupyter-core python3-pyzmq python3-tornado python3-traitlets python3-typing-extensions | 25 |
| [`python3-jupyter-core`](ports/python3-jupyter-core/) | 5.9.1 | python3 python3-platformdirs python3-traitlets | 17 |
| [`python3-jupyter-events`](ports/python3-jupyter-events/) | 0.12.1 | python3 python3-click python3-rich python3-jsonschema python3-packaging python3-python-json-logger python3-pyyaml python3-referencing python3-rfc3339-validator python3-rfc3986-validator python3-traitlets python3-fqdn python3-idna python3-isoduration python3-jsonpointer python3-rfc3987-syntax python3-uri-template python3-webcolors | 45 |
| [`python3-jupyter-lsp`](ports/python3-jupyter-lsp/) | 2.3.1 | python3 python3-jupyter-server | 79 |
| [`python3-jupyter-server`](ports/python3-jupyter-server/) | 2.21.3 | python3 python3-anyio python3-argon2-cffi python3-jinja2 python3-jupyter-client python3-jupyter-core python3-jupyter-events python3-jupyter-server-terminals python3-nbconvert python3-nbformat python3-packaging python3-prometheus-client python3-pyzmq python3-send2trash python3-terminado python3-tornado python3-traitlets python3-websocket-client | 78 |
| [`python3-jupyter-server-terminals`](ports/python3-jupyter-server-terminals/) | 0.5.4 | python3 python3-terminado | 18 |
| [`python3-jupyterlab`](ports/python3-jupyterlab/) | 4.7.0 | python3 python3-async-lru python3-httpx2 python3-ipykernel python3-jinja2 python3-jupyter-builder python3-jupyter-core python3-jupyter-lsp python3-jupyter-server python3-jupyterlab-server python3-notebook-shim python3-packaging python3-tornado python3-traitlets | 108 |
| [`python3-jupyterlab-pygments`](ports/python3-jupyterlab-pygments/) | 0.3.0 | python3 | 15 |
| [`python3-jupyterlab-server`](ports/python3-jupyterlab-server/) | 2.29.0 | python3 python3-babel python3-jinja2 python3-json5 python3-jsonschema python3-jupyter-server python3-packaging python3-requests | 82 |
| [`python3-kiwisolver`](ports/python3-kiwisolver/) | 1.5.1 | python3 | 15 |
| [`python3-langchain`](ports/python3-langchain/) | 1.7.1 | python3 python3-langchain-core python3-langgraph python3-pydantic | 54 |
| [`python3-langchain-anthropic`](ports/python3-langchain-anthropic/) | 1.9.3 | python3 python3-anthropic python3-langchain-core python3-pydantic | 53 |
| [`python3-langchain-core`](ports/python3-langchain-core/) | 1.9.8 | python3 python3-certifi python3-httpx python3-jsonpatch python3-jsonpointer python3-langchain-protocol python3-langsmith python3-packaging python3-pydantic python3-pyyaml python3-tenacity python3-typing-extensions python3-uuid-utils | 48 |
| [`python3-langchain-ollama`](ports/python3-langchain-ollama/) | 1.2.0 | python3 python3-langchain-core python3-ollama | 50 |
| [`python3-langchain-openai`](ports/python3-langchain-openai/) | 1.8.11 | python3 python3-certifi python3-langchain-core python3-openai python3-tiktoken | 53 |
| [`python3-langchain-protocol`](ports/python3-langchain-protocol/) | 0.0.22 | python3 python3-typing-extensions | 16 |
| [`python3-langchain-text-splitters`](ports/python3-langchain-text-splitters/) | 1.2.0 | python3 python3-langchain-core | 49 |
| [`python3-langgraph`](ports/python3-langgraph/) | 1.3.6 | python3 python3-langchain-core python3-langgraph-checkpoint python3-langgraph-prebuilt python3-langgraph-sdk python3-pydantic python3-xxhash | 53 |
| [`python3-langgraph-checkpoint`](ports/python3-langgraph-checkpoint/) | 4.4.2 | python3 python3-langchain-core python3-ormsgpack | 50 |
| [`python3-langgraph-prebuilt`](ports/python3-langgraph-prebuilt/) | 1.2.0 | python3 python3-langchain-core python3-langgraph-checkpoint | 51 |
| [`python3-langgraph-sdk`](ports/python3-langgraph-sdk/) | 0.4.17 | python3 python3-httpx python3-langchain-core python3-langchain-protocol python3-meteorjson python3-websockets | 49 |
| [`python3-langsmith`](ports/python3-langsmith/) | 0.18.4 | python3 python3-anyio python3-distro python3-httpx2 python3-meteorjson python3-packaging python3-pydantic python3-requests python3-requests-toolbelt python3-sniffio python3-typing-extensions python3-uuid-utils python3-websockets python3-xxhash python3-zstandard | 39 |
| [`python3-lark`](ports/python3-lark/) | 1.3.1 | python3 | 15 |
| [`python3-lief`](ports/python3-lief/) | 1.0.0 | python3 lief | 16 |
| [`python3-looseversion`](ports/python3-looseversion/) | 1.3.0 | python3 | 15 |
| [`python3-markdown-it-py`](ports/python3-markdown-it-py/) | 4.4.0 | python3 python3-mdurl | 16 |
| [`python3-markupsafe`](ports/python3-markupsafe/) | 3.0.4 | python3 | 15 |
| [`python3-matplotlib-inline`](ports/python3-matplotlib-inline/) | 0.2.2 | python3 python3-traitlets | 16 |
| [`python3-maturin`](ports/python3-maturin/) | 1.17.3 | rust | 1 |
| [`python3-mcap`](ports/python3-mcap/) | 1.7.0 | python3 python3-lz4 python3-zstandard | 18 |
| [`python3-mcap-protobuf-support`](ports/python3-mcap-protobuf-support/) | 0.6.0 | python3 python3-mcap python3-protobuf | 20 |
| [`python3-mcap-ros2-support`](ports/python3-mcap-ros2-support/) | 0.7.0 | python3 python3-mcap | 19 |
| [`python3-mccabe`](ports/python3-mccabe/) | 0.7.0 | python3 | 15 |
| [`python3-mcp`](ports/python3-mcp/) | 2.4.1 | python3 python3-anyio python3-cryptography python3-httpx2 python3-jsonschema python3-mcp-types python3-opentelemetry-api python3-pydantic python3-pyjwt python3-python-multipart python3-sse-starlette python3-starlette python3-typing-extensions python3-typing-inspection python3-uvicorn | 44 |
| [`python3-mcp-types`](ports/python3-mcp-types/) | 2.4.1 | python3 python3-pydantic python3-typing-extensions | 22 |
| [`python3-mdurl`](ports/python3-mdurl/) | 0.1.2 | python3 | 15 |
| [`python3-meson-python`](ports/python3-meson-python/) | 0.22.1 | python3 meson python3-packaging python3-pyproject-metadata | 18 |
| [`python3-meteorjson`](ports/python3-meteorjson/) | 3.13.0 | python3 python3-maturin rust | 17 |
| [`python3-mistune`](ports/python3-mistune/) | 3.4.0 | python3 | 15 |
| [`python3-ml-dtypes`](ports/python3-ml-dtypes/) | 0.7.0 | numpy | 17 |
| [`python3-mpmath`](ports/python3-mpmath/) | 1.3.0 | python3 | 15 |
| [`python3-msgpack`](ports/python3-msgpack/) | 1.2.4 | python3 | 15 |
| [`python3-multidict`](ports/python3-multidict/) | 7.3.0 | python3 | 15 |
| [`python3-mypy-extensions`](ports/python3-mypy-extensions/) | 1.2.0 | python3 | 15 |
| [`python3-narwhals`](ports/python3-narwhals/) | 2.31.0 | python3 | 15 |
| [`python3-nbclient`](ports/python3-nbclient/) | 0.11.0 | python3 python3-jupyter-client python3-jupyter-core python3-nbformat python3-traitlets | 35 |
| [`python3-nbconvert`](ports/python3-nbconvert/) | 7.18.0 | python3 python3-beautifulsoup4 python3-defusedxml python3-jinja2 python3-jupyter-core python3-jupyterlab-pygments python3-markupsafe python3-mistune python3-nbclient python3-nbformat python3-packaging python3-pandocfilters python3-pygments python3-traitlets python3-turbohtml | 47 |
| [`python3-nbformat`](ports/python3-nbformat/) | 5.11.1 | python3 python3-fastjsonschema python3-jsonschema python3-jupyter-core python3-traitlets | 26 |
| [`python3-nest-asyncio2`](ports/python3-nest-asyncio2/) | 1.7.4 | python3 | 15 |
| [`python3-netifaces`](ports/python3-netifaces/) | 0.11.0 | python3 | 15 |
| [`python3-networkx`](ports/python3-networkx/) | 3.7 | python3 | 15 |
| [`python3-notebook`](ports/python3-notebook/) | 7.7.0 | python3 python3-jupyter-builder python3-jupyter-server python3-jupyterlab python3-jupyterlab-server python3-notebook-shim python3-tornado | 109 |
| [`python3-notebook-shim`](ports/python3-notebook-shim/) | 0.2.4 | python3 python3-jupyter-server | 79 |
| [`python3-obd`](ports/python3-obd/) | 0.7.3 | python3 python3-pyserial python3-pint | 21 |
| [`python3-ollama`](ports/python3-ollama/) | 0.6.5 | python3 python3-httpx python3-pydantic | 28 |
| [`python3-openai`](ports/python3-openai/) | 3.76.1 | python3 python3-anyio python3-httpx2 python3-jiter python3-pydantic python3-sniffio python3-typing-extensions | 30 |
| [`python3-openapi-pydantic`](ports/python3-openapi-pydantic/) | 0.6.0 | python3 python3-pydantic | 22 |
| [`python3-opentelemetry-api`](ports/python3-opentelemetry-api/) | 1.46.2 | python3 python3-typing-extensions | 16 |
| [`python3-opentelemetry-sdk`](ports/python3-opentelemetry-sdk/) | 1.46.2 | python3 python3-opentelemetry-api python3-opentelemetry-semantic-conventions python3-typing-extensions | 18 |
| [`python3-opentelemetry-semantic-conventions`](ports/python3-opentelemetry-semantic-conventions/) | 0.67b2 | python3 python3-opentelemetry-api python3-typing-extensions | 17 |
| [`python3-opt-einsum`](ports/python3-opt-einsum/) | 3.4.0 | python3 | 15 |
| [`python3-orjson`](ports/python3-orjson/) | 3.13.0 | python3 python3-maturin rust | 17 |
| [`python3-ormsgpack`](ports/python3-ormsgpack/) | 1.13.1 | python3 python3-maturin rust | 17 |
| [`python3-packaging`](ports/python3-packaging/) | 26.4 | python3 | 15 |
| [`python3-paho-mqtt`](ports/python3-paho-mqtt/) | 2.2.0 | python3 | 15 |
| [`python3-pandocfilters`](ports/python3-pandocfilters/) | 1.5.1 | python3 | 15 |
| [`python3-paramiko`](ports/python3-paramiko/) | 5.1.0 | python3 python3-bcrypt python3-cryptography python3-invoke python3-pynacl | 24 |
| [`python3-parso`](ports/python3-parso/) | 0.8.8 | python3 | 15 |
| [`python3-pathable`](ports/python3-pathable/) | 0.6.0 | python3 | 15 |
| [`python3-pathspec`](ports/python3-pathspec/) | 1.1.1 | python3 | 15 |
| [`python3-pathvalidate`](ports/python3-pathvalidate/) | 3.3.1 | python3 | 15 |
| [`python3-pefile`](ports/python3-pefile/) | 2024.8.26 | python3 | 15 |
| [`python3-pexpect`](ports/python3-pexpect/) | 4.9.0 | python3 python3-ptyprocess | 16 |
| [`python3-pint`](ports/python3-pint/) | 0.26.2 | python3 python3-flexcache python3-flexparser python3-platformdirs python3-typing-extensions | 19 |
| [`python3-pip`](ports/python3-pip/) | 26.3.1 | python3 | 15 |
| [`python3-platformdirs`](ports/python3-platformdirs/) | 4.16.0 | python3 | 15 |
| [`python3-pluggy`](ports/python3-pluggy/) | 1.7.0 | python3 | 15 |
| [`python3-ply`](ports/python3-ply/) | 3.11 | python3 | 15 |
| [`python3-pretend`](ports/python3-pretend/) | 1.0.9 | python3 | 15 |
| [`python3-prometheus-client`](ports/python3-prometheus-client/) | 0.27.0 | python3 | 15 |
| [`python3-prompt-toolkit`](ports/python3-prompt-toolkit/) | 3.0.53 | python3 python3-wcwidth | 16 |
| [`python3-propcache`](ports/python3-propcache/) | 0.5.4 | python3 | 15 |
| [`python3-protobuf`](ports/python3-protobuf/) | 7.37.1 | python3 | 15 |
| [`python3-psycopg`](ports/python3-psycopg/) | 3.3.11 | python3 | 15 |
| [`python3-ptyprocess`](ports/python3-ptyprocess/) | 0.7.0 | python3 | 15 |
| [`python3-pure-eval`](ports/python3-pure-eval/) | 0.2.4 | python3 | 15 |
| [`python3-py`](ports/python3-py/) | 1.11.0 | python3 | 15 |
| [`python3-py-key-value-aio`](ports/python3-py-key-value-aio/) | 0.5.0 | python3 python3-beartype python3-typing-extensions | 17 |
| [`python3-pycodestyle`](ports/python3-pycodestyle/) | 2.15.0 | python3 | 15 |
| [`python3-pydantic`](ports/python3-pydantic/) | 2.14.4 | python3 python3-pydantic-core python3-annotated-types python3-typing-inspection python3-typing-extensions | 21 |
| [`python3-pydantic-core`](ports/python3-pydantic-core/) | 2.50.5 | python3 python3-maturin rust python3-typing-extensions | 18 |
| [`python3-pydantic-settings`](ports/python3-pydantic-settings/) | 2.16.4 | python3 python3-pydantic python3-python-dotenv python3-typing-extensions python3-typing-inspection | 24 |
| [`python3-pydbus`](ports/python3-pydbus/) | 0.6.0 | python3 python3-gobject3 | 37 |
| [`python3-pydocstyle`](ports/python3-pydocstyle/) | 6.3.0 | python3 python3-snowballstemmer | 16 |
| [`python3-pyelftools`](ports/python3-pyelftools/) | 0.33 | python3 | 15 |
| [`python3-pyflakes`](ports/python3-pyflakes/) | 4.1.0 | python3 | 15 |
| [`python3-pygments`](ports/python3-pygments/) | 2.21.1 | python3 | 15 |
| [`python3-pyjwt`](ports/python3-pyjwt/) | 2.15.1 | python3 | 15 |
| [`python3-pymodbus`](ports/python3-pymodbus/) | 3.17.0 | python3 python3-pyserial | 16 |
| [`python3-pyparsing`](ports/python3-pyparsing/) | 3.3.4 | python3 | 15 |
| [`python3-pyperclip`](ports/python3-pyperclip/) | 1.11.0 | python3 | 15 |
| [`python3-pyproject-hooks`](ports/python3-pyproject-hooks/) | 1.3.3 | python3 | 15 |
| [`python3-pyproject-metadata`](ports/python3-pyproject-metadata/) | 0.12.1 | python3 python3-packaging | 16 |
| [`python3-pyqt-builder`](ports/python3-pyqt-builder/) | 1.22.0 | python3 python3-packaging python3-sip | 18 |
| [`python3-pyqt6-sip`](ports/python3-pyqt6-sip/) | 13.13.2 | python3 | 15 |
| [`python3-pysdl2`](ports/python3-pysdl2/) | 0.9.17 | python3 sdl2 | 16 |
| [`python3-pyserial`](ports/python3-pyserial/) | 3.5 | python3 | 15 |
| [`python3-pytest`](ports/python3-pytest/) | 9.2.0 | python3 python3-iniconfig python3-packaging python3-pluggy python3-pygments | 19 |
| [`python3-pytest-cov`](ports/python3-pytest-cov/) | 7.1.0 | python3 python3-pytest python3-coverage python3-pluggy | 21 |
| [`python3-pytest-mock`](ports/python3-pytest-mock/) | 3.17.0 | python3 python3-pytest | 20 |
| [`python3-pytest-repeat`](ports/python3-pytest-repeat/) | 0.9.4 | python3 python3-pytest | 20 |
| [`python3-pytest-rerunfailures`](ports/python3-pytest-rerunfailures/) | 16.7 | python3 python3-packaging python3-pytest | 20 |
| [`python3-pytest-tornasync`](ports/python3-pytest-tornasync/) | 0.6.0.post2 | python3 python3-pytest python3-tornado | 21 |
| [`python3-pytest-xdist`](ports/python3-pytest-xdist/) | 3.9.0 | python3 python3-execnet python3-pytest | 21 |
| [`python3-python-discovery`](ports/python3-python-discovery/) | 1.9.16 | python3 python3-filelock | 16 |
| [`python3-python-dotenv`](ports/python3-python-dotenv/) | 1.2.5 | python3 python3-click | 16 |
| [`python3-python-json-logger`](ports/python3-python-json-logger/) | 4.2.0 | python3 | 15 |
| [`python3-python-multipart`](ports/python3-python-multipart/) | 0.0.37 | python3 | 15 |
| [`python3-pytokens`](ports/python3-pytokens/) | 0.4.1 | python3 | 15 |
| [`python3-pytz`](ports/python3-pytz/) | 2026.6 | python3 | 15 |
| [`python3-pyyaml`](ports/python3-pyyaml/) | 6.0.5 | python3 | 15 |
| [`python3-referencing`](ports/python3-referencing/) | 0.37.0 | python3 python3-attrs python3-rpds-py | 19 |
| [`python3-regex`](ports/python3-regex/) | 2026.12.32 | python3 | 15 |
| [`python3-requests`](ports/python3-requests/) | 2.34.2 | python3 | 15 |
| [`python3-requests-toolbelt`](ports/python3-requests-toolbelt/) | 1.0.0 | python3 python3-requests | 16 |
| [`python3-rfc3339-validator`](ports/python3-rfc3339-validator/) | 0.1.4 | python3 python3-six | 16 |
| [`python3-rfc3986-validator`](ports/python3-rfc3986-validator/) | 0.1.1 | python3 | 15 |
| [`python3-rfc3987-syntax`](ports/python3-rfc3987-syntax/) | 1.1.0 | python3 python3-lark | 16 |
| [`python3-rich`](ports/python3-rich/) | 15.0.0 | python3 python3-markdown-it-py python3-pygments | 18 |
| [`python3-rich-rst`](ports/python3-rich-rst/) | 2.2.0 | python3 python3-pygments python3-rich | 19 |
| [`python3-rosdistro`](ports/python3-rosdistro/) | 1.1.0 | python3 python3-packaging python3-pyyaml python3-setuptools python3-catkin-pkg python3-rospkg | 25 |
| [`python3-rospkg`](ports/python3-rospkg/) | 1.6.3 | python3 python3-catkin-pkg python3-pyyaml python3-distro | 23 |
| [`python3-rpds-py`](ports/python3-rpds-py/) | 2026.12.2 | python3 python3-maturin rust | 17 |
| [`python3-s3transfer`](ports/python3-s3transfer/) | 0.19.5 | python3 python3-botocore | 20 |
| [`python3-safetensors`](ports/python3-safetensors/) | 0.8.0 | python3 python3-maturin rust | 17 |
| [`python3-scapy`](ports/python3-scapy/) | 2.8.0 | python3 | 15 |
| [`python3-scikit-build`](ports/python3-scikit-build/) | 1.0.1 | python3 python3-scikit-build-core python3-setuptools | 19 |
| [`python3-scikit-build-core`](ports/python3-scikit-build-core/) | 1.2.1 | python3 python3-packaging python3-pathspec | 17 |
| [`python3-semantic-version`](ports/python3-semantic-version/) | 2.10.0 | python3 | 15 |
| [`python3-send2trash`](ports/python3-send2trash/) | 2.2.0 | python3 | 15 |
| [`python3-sentence-transformers`](ports/python3-sentence-transformers/) | 6.3.0 | python3 python3-transformers python3-tokenizers python3-huggingface-hub python3-torch numpy python3-scikit-learn python3-scipy python3-typing-extensions python3-tqdm | 66 |
| [`python3-setuptools`](ports/python3-setuptools/) | 84.2.1 | python3 | 15 |
| [`python3-setuptools-rust`](ports/python3-setuptools-rust/) | 1.14.0 | python3 python3-setuptools python3-semantic-version | 17 |
| [`python3-setuptools_scm`](ports/python3-setuptools_scm/) | 10.3.4 | python3 python3-packaging python3-setuptools python3-vcs-versioning | 18 |
| [`python3-shellingham`](ports/python3-shellingham/) | 1.5.4 | python3 | 15 |
| [`python3-shtab`](ports/python3-shtab/) | 1.14.2 | python3 | 15 |
| [`python3-sip`](ports/python3-sip/) | 6.17.5 | python3 python3-packaging python3-setuptools | 17 |
| [`python3-six`](ports/python3-six/) | 1.17.0 | python3 | 15 |
| [`python3-smbus2`](ports/python3-smbus2/) | 0.6.1 | python3 | 15 |
| [`python3-sniffio`](ports/python3-sniffio/) | 1.3.1 | python3 | 15 |
| [`python3-snowballstemmer`](ports/python3-snowballstemmer/) | 3.2.1 | python3 | 15 |
| [`python3-sortedcontainers`](ports/python3-sortedcontainers/) | 2.4.0 | python3 | 15 |
| [`python3-sounddevice`](ports/python3-sounddevice/) | 0.5.6 | python3 portaudio python3-cffi | 18 |
| [`python3-soundfile`](ports/python3-soundfile/) | 0.14.0 | python3 libsndfile python3-cffi numpy python3-typing-extensions | 25 |
| [`python3-soupsieve`](ports/python3-soupsieve/) | 4.1.6 | python3 | 15 |
| [`python3-spidev-qnx`](ports/python3-spidev-qnx/) | 1.0 | python3 | 15 |
| [`python3-sqlalchemy`](ports/python3-sqlalchemy/) | 2.1.10 | python3 python3-typing-extensions python3-greenlet | 17 |
| [`python3-sse-starlette`](ports/python3-sse-starlette/) | 5.0.1 | python3 python3-anyio python3-starlette | 19 |
| [`python3-stack-data`](ports/python3-stack-data/) | 0.6.3 | python3 python3-executing python3-asttokens python3-pure-eval | 18 |
| [`python3-starlette`](ports/python3-starlette/) | 1.11.2 | python3 python3-anyio | 18 |
| [`python3-sympy`](ports/python3-sympy/) | 1.14.0 | python3 python3-mpmath | 16 |
| [`python3-tenacity`](ports/python3-tenacity/) | 9.2.1 | python3 | 15 |
| [`python3-terminado`](ports/python3-terminado/) | 0.19.0 | python3 python3-ptyprocess python3-tornado | 17 |
| [`python3-textparser`](ports/python3-textparser/) | 0.26.2 | python3 | 15 |
| [`python3-threadpoolctl`](ports/python3-threadpoolctl/) | 3.8.0 | python3 | 15 |
| [`python3-tiktoken`](ports/python3-tiktoken/) | 0.14.0 | python3 rust python3-regex python3-requests | 18 |
| [`python3-time-machine`](ports/python3-time-machine/) | 3.6.0 | python3 | 15 |
| [`python3-tokenizers`](ports/python3-tokenizers/) | 0.23.3 | python3 python3-maturin rust | 17 |
| [`python3-tomli`](ports/python3-tomli/) | 2.5.0 | python3 | 15 |
| [`python3-torch`](ports/python3-torch/) | 2.16.0 | pytorch python3 numpy python3-typing-extensions python3-sympy python3-networkx python3-jinja2 python3-fsspec python3-filelock python3-setuptools | 29 |
| [`python3-torchaudio`](ports/python3-torchaudio/) | 2.11.1 | python3-torch pytorch python3 | 30 |
| [`python3-tornado`](ports/python3-tornado/) | 6.6.2 | python3 | 15 |
| [`python3-tqdm`](ports/python3-tqdm/) | 4.70.2 | python3 | 15 |
| [`python3-traitlets`](ports/python3-traitlets/) | 5.16.1 | python3 | 15 |
| [`python3-transformers`](ports/python3-transformers/) | 5.27.1 | python3 python3-huggingface-hub numpy python3-packaging python3-pyyaml python3-regex python3-tokenizers python3-typer python3-safetensors python3-tqdm | 47 |
| [`python3-trove-classifiers`](ports/python3-trove-classifiers/) | 2026.9.21.13 | python3 | 15 |
| [`python3-truststore`](ports/python3-truststore/) | 0.10.5 | python3 | 15 |
| [`python3-typeguard`](ports/python3-typeguard/) | 4.8.0 | python3 python3-typing-extensions | 16 |
| [`python3-typer`](ports/python3-typer/) | 0.32.0 | python3 python3-pydantic python3-shellingham python3-rich python3-annotated-doc | 28 |
| [`python3-typing-extensions`](ports/python3-typing-extensions/) | 4.16.0 | python3 | 15 |
| [`python3-typing-inspection`](ports/python3-typing-inspection/) | 0.4.5 | python3 python3-typing-extensions | 16 |
| [`python3-tzdata`](ports/python3-tzdata/) | 2026.6 | python3 | 15 |
| [`python3-udsoncan`](ports/python3-udsoncan/) | 1.26.1 | python3 python3-can-isotp | 21 |
| [`python3-uncalled-for`](ports/python3-uncalled-for/) | 0.8.0 | python3 | 15 |
| [`python3-uri-template`](ports/python3-uri-template/) | 1.3.0 | python3 | 15 |
| [`python3-urllib3`](ports/python3-urllib3/) | 2.8.1 | python3 | 15 |
| [`python3-urwid`](ports/python3-urwid/) | 5.4.0 | python3 python3-wcwidth | 16 |
| [`python3-uuid-utils`](ports/python3-uuid-utils/) | 1.3.0 | python3 python3-maturin rust | 17 |
| [`python3-uvicorn`](ports/python3-uvicorn/) | 0.58.0 | python3 python3-click python3-h11 | 17 |
| [`python3-vcs-versioning`](ports/python3-vcs-versioning/) | 2.6.0 | python3 python3-packaging | 16 |
| [`python3-versioneer`](ports/python3-versioneer/) | 0.30 | python3 | 15 |
| [`python3-virtualenv`](ports/python3-virtualenv/) | 21.19.0 | python3 python3-distlib python3-filelock python3-platformdirs python3-packaging python3-python-discovery | 20 |
| [`python3-watchfiles`](ports/python3-watchfiles/) | 1.3.0 | python3 python3-maturin rust | 17 |
| [`python3-wcmatch`](ports/python3-wcmatch/) | 13.0.2 | python3 python3-bracex | 16 |
| [`python3-wcwidth`](ports/python3-wcwidth/) | 0.9.6 | python3 | 15 |
| [`python3-webcolors`](ports/python3-webcolors/) | 26.12.1 | python3 | 15 |
| [`python3-websocket-client`](ports/python3-websocket-client/) | 1.9.2 | python3 | 15 |
| [`python3-websockets`](ports/python3-websockets/) | 17.4 | python3 | 15 |
| [`python3-werkzeug`](ports/python3-werkzeug/) | 3.1.9 | python3 python3-markupsafe | 16 |
| [`python3-wheel`](ports/python3-wheel/) | 0.48.0 | python3 python3-packaging | 16 |
| [`python3-wrapt`](ports/python3-wrapt/) | 2.5.2 | python3 | 15 |
| [`python3-yarl`](ports/python3-yarl/) | 1.25.1 | python3 python3-idna python3-multidict python3-propcache | 18 |
| [`python3-z3-solver`](ports/python3-z3-solver/) | 5.5.0 | python3 z3 | 16 |
| [`python3-zeroconf`](ports/python3-zeroconf/) | 0.154.1 | python3 python3-ifaddr | 16 |
| [`pythran`](ports/pythran/) | 0.19.0 | python3 python3-ply python3-setuptools python3-gast python3-beniget numpy | 21 |
| [`qt6-translations`](ports/qt6-translations/) | 6.8.1 | qt6 | 95 |
| [`rclone`](ports/rclone/) | 1.76.1 | go | 1 |
| [`restic`](ports/restic/) | 0.20.0 | go | 1 |
| [`retropie`](ports/retropie/) | 0.3 | retroarch emulationstation openttd libretro-2048 libretro-samples libretro-mrboom libretro-retro8 libretro-fake08 | 57 |
| [`ripgrep`](ports/ripgrep/) | 16.0.0 | rust | 1 |
| [`ruff`](ports/ruff/) | 0.17.8 | rust | 1 |
| [`ruy`](ports/ruy/) | 0-git-20240321 | cpuinfo | 1 |
| [`s-tui`](ports/s-tui/) | 1.5.1 | python3 psutil python3-urwid | 18 |
| [`scons`](ports/scons/) | 4.11.1 | python3 | 15 |
| [`sdl2-compat`](ports/sdl2-compat/) | 2.32.76 | sdl3 | 34 |
| [`shfmt`](ports/shfmt/) | 3.15.0 | go | 1 |
| [`sophus`](ports/sophus/) | 1.24.6 | eigen | 1 |
| [`spirv-tools`](ports/spirv-tools/) | 1.4.370.0 | spirv-headers | 1 |
| [`sqlite-vec`](ports/sqlite-vec/) | 0.1.9 | sqlite | 2 |
| [`sqlite_orm`](ports/sqlite_orm/) | 1.10 | sqlite | 2 |
| [`starship`](ports/starship/) | 1.28.1 | rust | 1 |
| [`thonny`](ports/thonny/) | 5.0.1 | python3 python3-tkinter python3-jedi python3-packaging python3-setuptools python3-pyserial python3-docutils python3-asttokens python3-send2trash python3-wheel | 41 |
| [`tokei`](ports/tokei/) | 15.0.0 | rust | 1 |
| [`vcstool`](ports/vcstool/) | 0.3.0 | python3 python3-pyyaml python3-setuptools | 17 |
| [`wayland-protocols`](ports/wayland-protocols/) | 1.50 | wayland | 17 |
| [`xtensor`](ports/xtensor/) | 0.28.0 | xtl xsimd | 2 |
| [`xz`](ports/xz/) | 5.8.5 | gettext | 4 |
| [`yq`](ports/yq/) | 4.55.1 | go | 1 |
| [`yt-dlp`](ports/yt-dlp/) | 2026.12.12 | python3 | 15 |
| [`zenoh-c`](ports/zenoh-c/) | 1.10.2 | rust | 1 |
| [`zenoh-cpp`](ports/zenoh-cpp/) | 1.10.2 | zenoh-c zenoh-pico | 3 |
| [`zenoh-router`](ports/zenoh-router/) | 1.10.2 | rust | 1 |
| [`zoxide`](ports/zoxide/) | 0.11.0 | rust | 1 |

## Dependent

619 components. Both the build and the target need other components. *Runtime* is the set of components whose shared libraries these binaries load -- the packages `oss-get` installs with it.

| Component | Version | Needs to build | Needs at run time | Run-time closure |
|---|---|---|---|---|
| [`abiword`](ports/abiword/) | 3.0.8 | glib gtk3 librsvg libgsf wv libxslt libxml2 fribidi boost libpng libjpeg-turbo cairo pango enchant libgcrypt libgpg-error | at-spi2-core cairo enchant fontconfig fribidi gdk-pixbuf gettext glib goffice gtk3 harfbuzz libgcrypt libgsf libjpeg-turbo libpng librsvg libx11 libxml2 libxslt pango wv zlib | 68 |
| [`abuild`](ports/abuild/) | 3.17.0 | openssl zlib apk-tools | openssl zlib | 2 |
| [`ada-web-server`](ports/ada-web-server/) | 26.0.0 | gnat-runtime gprbuild xmlada libgpr gnatcoll-core openssl zlib | gnat-runtime gnatcoll-core openssl xmlada zlib | 6 |
| [`apk-tools`](ports/apk-tools/) | 3.0.8 | openssl zlib zstd | openssl zlib zstd | 3 |
| [`appstream`](ports/appstream/) | 1.2.4 | glib curl libxml2 libfyaml libxmlb zstd wayland bash-completion | curl gettext glib libfyaml libxml2 libxmlb zstd | 21 |
| [`apr-util`](ports/apr-util/) | 1.6.6 | apr expat openssl sqlite libiconv libxcrypt | apr expat libiconv libxcrypt openssl sqlite | 7 |
| [`aria2`](ports/aria2/) | 1.37.0 | gnutls nettle gmp c-ares libssh2 libxml2 sqlite zlib | c-ares gmp gnutls libssh2 libxml2 nettle sqlite zlib | 19 |
| [`armadillo`](ports/armadillo/) | 15.8.1 | openblas | openblas | 1 |
| [`arp-scan`](ports/arp-scan/) | 1.10.0 | libpcap | libpcap | 1 |
| [`arrow`](ports/arrow/) | 27.0.0 | boost thrift openssl zlib zstd lz4 snappy brotli bzip2 re2 abseil utf8proc xsimd rapidjson uriparser | abseil brotli bzip2 lz4 openssl re2 snappy thrift uriparser utf8proc zlib zstd | 13 |
| [`aspell`](ports/aspell/) | 0.60.8.3 | ncurses | ncurses | 1 |
| [`assimp`](ports/assimp/) | 6.0.6 | zlib | zlib | 1 |
| [`at-spi2-core`](ports/at-spi2-core/) | 2.58.9 | glib dbus libxml2 libx11 libxtst | dbus gettext glib libx11 libxi libxtst | 17 |
| [`avahi`](ports/avahi/) | 0.9-rc5 | dbus expat libdaemon gobject-introspection | dbus expat libdaemon | 3 |
| [`avrdude`](ports/avrdude/) | 8.3 | libusb libusb-compat hidapi libftdi libserialport elfutils readline ncurses | hidapi libftdi libserialport libusb libusb-compat ncurses readline | 9 |
| [`avro-cpp`](ports/avro-cpp/) | 1.12.2 | fmt zlib snappy zstd | snappy zlib zstd | 3 |
| [`aws-c-auth`](ports/aws-c-auth/) | 1.2.1 | aws-c-http aws-c-sdkutils | aws-c-cal aws-c-common aws-c-compression aws-c-http aws-c-io aws-c-sdkutils openssl s2n-tls | 8 |
| [`aws-c-cal`](ports/aws-c-cal/) | 1.0.0 | aws-c-common openssl | aws-c-common openssl | 2 |
| [`aws-c-compression`](ports/aws-c-compression/) | 1.0.0 | aws-c-common | aws-c-common | 1 |
| [`aws-c-event-stream`](ports/aws-c-event-stream/) | 1.0.0 | aws-c-io aws-checksums | aws-c-cal aws-c-common aws-c-io aws-checksums openssl s2n-tls | 6 |
| [`aws-c-http`](ports/aws-c-http/) | 1.3.3 | aws-c-io aws-c-compression | aws-c-cal aws-c-common aws-c-compression aws-c-io openssl s2n-tls | 6 |
| [`aws-c-io`](ports/aws-c-io/) | 1.1.5 | aws-c-common aws-c-cal s2n-tls | aws-c-cal aws-c-common openssl s2n-tls | 4 |
| [`aws-c-mqtt`](ports/aws-c-mqtt/) | 1.1.5 | aws-c-http | aws-c-cal aws-c-common aws-c-compression aws-c-http aws-c-io openssl s2n-tls | 7 |
| [`aws-c-s3`](ports/aws-c-s3/) | 1.5.3 | aws-c-auth aws-checksums | aws-c-auth aws-c-cal aws-c-common aws-c-compression aws-c-http aws-c-io aws-c-sdkutils aws-checksums openssl s2n-tls | 10 |
| [`aws-c-sdkutils`](ports/aws-c-sdkutils/) | 1.0.1 | aws-c-common | aws-c-common | 1 |
| [`aws-checksums`](ports/aws-checksums/) | 1.0.1 | aws-c-common | aws-c-common | 1 |
| [`aws-crt-cpp`](ports/aws-crt-cpp/) | 0.44.9 | aws-c-auth aws-c-mqtt aws-c-event-stream aws-c-s3 | aws-c-auth aws-c-cal aws-c-common aws-c-compression aws-c-event-stream aws-c-http aws-c-io aws-c-mqtt aws-c-s3 aws-c-sdkutils aws-checksums openssl s2n-tls | 13 |
| [`azure-iot-sdk-c`](ports/azure-iot-sdk-c/) | LTS_10_2026 | openssl curl | curl openssl | 14 |
| [`bash`](ports/bash/) | 5.3.9 | ncurses readline libiconv | libiconv ncurses readline | 3 |
| [`bat`](ports/bat/) | 0.27.0 | rust oniguruma | oniguruma | 1 |
| [`bc`](ports/bc/) | 1.08.2 | readline | ncurses readline | 2 |
| [`behaviortree-cpp`](ports/behaviortree-cpp/) | 4.11.2 | tinyxml2 libzmq cppzmq sqlite nlohmann_json | libzmq sqlite tinyxml2 | 5 |
| [`binutils`](ports/binutils/) | 2.47 | zlib zstd msgpack-c | flex msgpack-c zlib zstd | 4 |
| [`bmon`](ports/bmon/) | 5.0 | libconfuse ncurses | libconfuse ncurses | 2 |
| [`boost`](ports/boost/) | 1.89.0 | zlib bzip2 xz | bzip2 libiconv xz zlib | 4 |
| [`c-blosc`](ports/c-blosc/) | 1.21.7 | lz4 zlib zstd | lz4 zlib zstd | 3 |
| [`cairo`](ports/cairo/) | 1.18.6 | pixman freetype fontconfig libpng zlib glib libx11 libxext libxrender lzo | fontconfig freetype glib libpng libx11 libxext libxrender lzo pixman zlib | 22 |
| [`can-utils`](ports/can-utils/) | 2026.12 | qnx-socketcan | qnx-socketcan | 1 |
| [`cannelloni`](ports/cannelloni/) | 2.1.3 | qnx-socketcan | qnx-socketcan | 1 |
| [`canopennode`](ports/canopennode/) | 4.0 | qnx-socketcan | qnx-socketcan | 1 |
| [`capicxx-someip-runtime`](ports/capicxx-someip-runtime/) | 3.2.4 | capicxx-core-runtime vsomeip | capicxx-core-runtime vsomeip | 7 |
| [`capnproto`](ports/capnproto/) | 1.6.1 | zlib openssl | openssl zlib | 2 |
| [`cartographer`](ports/cartographer/) | 2.0.0 | abseil boost ceres-solver eigen glog gflags lua5.3 protobuf cairo | abseil boost cairo ceres-solver gflags glog lua5.3 protobuf | 33 |
| [`ccache`](ports/ccache/) | 4.14.4 | zstd xxhash | xxhash zstd | 2 |
| [`ceres-solver`](ports/ceres-solver/) | 2.2.0 | eigen glog gflags | gflags glog metis | 4 |
| [`civetweb`](ports/civetweb/) | 1.16 | openssl | openssl | 1 |
| [`clazy`](ports/clazy/) | 1.17.1 | llvm | llvm | 4 |
| [`clinfo`](ports/clinfo/) | 3.1.26.09.26 | opencl-headers opencl-icd-loader | opencl-icd-loader | 1 |
| [`cmake`](ports/cmake/) | 4.5.2 | openssl zlib curl libuv | curl libiconv libuv openssl zlib | 15 |
| [`coal`](ports/coal/) | 3.0.4 | eigen boost assimp octomap qhull zlib | assimp boost octomap qhull zlib | 8 |
| [`coreutils`](ports/coreutils/) | 9.13 | gmp libiconv | gmp libiconv | 2 |
| [`cpp-httplib`](ports/cpp-httplib/) | 0.73.0 | openssl zlib brotli zstd | brotli openssl zlib zstd | 4 |
| [`cppcheck`](ports/cppcheck/) | 2.23.1 | pcre2 | pcre2 | 1 |
| [`cpr`](ports/cpr/) | 1.15.1 | curl openssl | curl openssl | 14 |
| [`ctags`](ports/ctags/) | 6.2.1 | libxml2 jansson libyaml pcre2 libiconv | jansson libiconv libxml2 libyaml pcre2 | 6 |
| [`cups`](ports/cups/) | 2.4.21 | openssl zlib avahi libiconv libxcrypt | avahi libiconv libxcrypt openssl zlib | 8 |
| [`cups-browsed`](ports/cups-browsed/) | 2.1.1 | cups libcupsfilters libppd glib | avahi cups gettext glib libcupsfilters libiconv libppd libxcrypt openssl zlib | 30 |
| [`cups-filters`](ports/cups-filters/) | 2.0.1 | cups libcupsfilters libppd | avahi cups libcupsfilters libiconv libppd libxcrypt openssl zlib | 27 |
| [`curl`](ports/curl/) | 8.24.0 | openssl zlib nghttp2 c-ares brotli zstd nghttp3 ngtcp2 | brotli c-ares libidn2 nghttp2 nghttp3 ngtcp2 openssl zlib zstd | 13 |
| [`cyrus-sasl`](ports/cyrus-sasl/) | 2.1.28 | openssl gdbm libxcrypt | gdbm libxcrypt openssl | 3 |
| [`dartsim`](ports/dartsim/) | 6.20.6 | eigen fmt spdlog libccd fcl octomap assimp ode bullet3 tinyxml2 urdfdom urdfdom_headers console_bridge | assimp bullet3 fcl fmt libccd octomap ode tinyxml2 urdfdom | 11 |
| [`dbus`](ports/dbus/) | 1.16.6 | expat | expat | 1 |
| [`dbus-glib`](ports/dbus-glib/) | 0.116 | dbus glib expat | dbus expat gettext glib | 10 |
| [`dconf`](ports/dconf/) | 51.0 | glib dbus | glib | 8 |
| [`delta`](ports/delta/) | 0.26.3 | rust oniguruma libgit2 zlib sqlite | libgit2 oniguruma sqlite | 6 |
| [`desktop-file-utils`](ports/desktop-file-utils/) | 0.29 | glib | gettext glib | 8 |
| [`dfu-util`](ports/dfu-util/) | 0.11 | libusb | libusb | 1 |
| [`dialog`](ports/dialog/) | 1.3-20260721 | ncurses | ncurses | 1 |
| [`dlib`](ports/dlib/) | 20.1 | openblas libpng zlib libjpeg-turbo giflib libwebp sqlite | giflib libjpeg-turbo libpng libwebp openblas sqlite zlib | 7 |
| [`doxygen`](ports/doxygen/) | 1.19.0 | libiconv | libiconv | 1 |
| [`dump1090`](ports/dump1090/) | 0-git-20261221 | rtl-sdr | rtl-sdr | 2 |
| [`e2fsprogs`](ports/e2fsprogs/) | 1.47.4 | libuuid libarchive file | libuuid | 1 |
| [`ecal`](ports/ecal/) | 6.1.2 | protobuf abseil asio spdlog fmt tinyxml2 yaml-cpp hdf5 zlib libaec curl | abseil curl fmt hdf5 libaec protobuf spdlog tinyxml2 yaml-cpp zlib | 22 |
| [`elfutils`](ports/elfutils/) | 0.193 | zlib | zlib | 1 |
| [`elvis`](ports/elvis/) | 2.2.1-git-20240226 | ncurses | ncurses | 1 |
| [`emacs`](ports/emacs/) | 31.1 | ncurses gnutls libxml2 zlib dbus lcms2 sqlite tree-sitter | dbus gmp gnutls lcms2 libxml2 ncurses sqlite tree-sitter zlib | 20 |
| [`embree`](ports/embree/) | 4.5.0 | onetbb | onetbb | 1 |
| [`emulationstation`](ports/emulationstation/) | 2.11-git-20241212 | sdl2 freeimage freetype curl pugixml rapidjson nanosvg vlc | curl freeimage freetype pugixml sdl2 vlc | 33 |
| [`enca`](ports/enca/) | 1.22 | – | libiconv | 1 |
| [`enchant`](ports/enchant/) | 2.8.23 | glib aspell | aspell gettext glib | 9 |
| [`epiphany`](ports/epiphany/) | 43.1 | webkitgtk gtk3 libhandy libportal gcr libsecret json-glib sqlite nettle libarchive gsettings-desktop-schemas iso-codes libdazzle | at-spi2-core cairo gcr gdk-pixbuf gettext glib gmp gtk3 json-glib libarchive libdazzle libhandy libportal libsecret libsoup libxml2 nettle pango sqlite webkitgtk | 86 |
| [`evince`](ports/evince/) | 48.7 | glib gtk3 gdk-pixbuf cairo libhandy libxml2 poppler libtiff libarchive libsecret dbus gsettings-desktop-schemas zlib libspectre | at-spi2-core cairo gdk-pixbuf gettext glib gtk3 libarchive libhandy libsecret libspectre libtiff libxml2 pango poppler zlib | 68 |
| [`exiv2`](ports/exiv2/) | 0.28.9 | zlib expat brotli libinih | brotli expat libiconv libinih zlib | 5 |
| [`exo`](ports/exo/) | 4.20.0 | glib gtk3 libxfce4util libxfce4ui | at-spi2-core cairo gdk-pixbuf gettext glib gtk3 harfbuzz libxfce4ui libxfce4util pango zlib | 49 |
| [`faiss`](ports/faiss/) | 1.16.1 | openblas openmp | openblas openmp | 2 |
| [`fastdds`](ports/fastdds/) | 2.14.8 | fastcdr foonathan_memory tinyxml2 openssl | fastcdr foonathan_memory openssl tinyxml2 | 4 |
| [`fcft`](ports/fcft/) | 3.4.1 | tllist fontconfig freetype harfbuzz utf8proc pixman | fontconfig freetype harfbuzz pixman utf8proc | 19 |
| [`fcitx5`](ports/fcitx5/) | 5.1.25 | extra-cmake-modules libuv dbus expat zlib libuuid gettext libxkbcommon iso-codes xkeyboard-config nlohmann_json cairo pango gdk-pixbuf librsvg glib wayland wayland-protocols enchant libxcb xcb-util xcb-util-keysyms xcb-util-wm xcb-imdkit libxkbcommon-x11 libxkbfile | cairo dbus enchant expat gdk-pixbuf gettext glib librsvg libuuid libuv libxcb libxkbcommon libxkbcommon-x11 libxkbfile pango wayland xcb-imdkit xcb-util xcb-util-keysyms xcb-util-wm zlib | 46 |
| [`fcitx5-gtk`](ports/fcitx5-gtk/) | 5.1.8 | glib gtk3 gtk4 cairo pango gdk-pixbuf graphene libxkbcommon libx11 extra-cmake-modules | at-spi2-core cairo gdk-pixbuf gettext glib graphene gtk3 gtk4 harfbuzz libx11 libxkbcommon pango zlib | 52 |
| [`fcitx5-hangul`](ports/fcitx5-hangul/) | 5.1.11 | fcitx5 libhangul extra-cmake-modules | fcitx5 libhangul | 48 |
| [`fcitx5-qt`](ports/fcitx5-qt/) | 5.1.17 | qt6 qt6-wayland wayland fcitx5 libxkbcommon gettext extra-cmake-modules | fcitx5 libxkbcommon qt6 qt6-wayland wayland | 98 |
| [`fcl`](ports/fcl/) | 0.7.0 | eigen libccd octomap | libccd octomap | 2 |
| [`ffmpeg`](ports/ffmpeg/) | 7.1.1 | zlib bzip2 xz opus libvorbis libogg dav1d openh264 x264 x265 libvpx libtheora lame | bzip2 dav1d lame libiconv libtheora libvorbis libvpx openh264 opus x264 x265 xz zlib | 15 |
| [`ffmpegthumbnailer`](ports/ffmpegthumbnailer/) | 2.4.3 | ffmpeg libpng libjpeg-turbo | ffmpeg libjpeg-turbo libpng zlib | 18 |
| [`file`](ports/file/) | 5.48 | zlib bzip2 xz zstd | bzip2 xz zlib zstd | 4 |
| [`fio`](ports/fio/) | 3.43 | zlib | zlib | 1 |
| [`flac`](ports/flac/) | 1.5.0 | libogg | libogg | 1 |
| [`flann`](ports/flann/) | 1.9.2 | lz4 | lz4 | 1 |
| [`fluent-bit`](ports/fluent-bit/) | 5.2.2 | openssl c-ares libyaml | c-ares libyaml openssl | 3 |
| [`fluidsynth`](ports/fluidsynth/) | 2.6.4 | libsndfile readline | libsndfile readline | 7 |
| [`folly`](ports/folly/) | 2026.12.28.00 | boost fast-float fmt gflags glog libevent openssl zlib zstd lz4 xz bzip2 libsodium | boost bzip2 fmt gflags glog libevent libsodium lz4 openssl xz zlib zstd | 13 |
| [`fontconfig`](ports/fontconfig/) | 2.19.0 | freetype expat | expat freetype gettext | 10 |
| [`fontenc`](ports/fontenc/) | 1.1.8 | xorgproto zlib | zlib | 1 |
| [`foot`](ports/foot/) | 1.29.0 | pixman wayland wayland-protocols libxkbcommon fontconfig utf8proc tllist fcft ncurses linux-headers-input-codes | fcft fontconfig libxkbcommon pixman utf8proc wayland | 23 |
| [`freerdp`](ports/freerdp/) | 3.35.1 | openssl zlib ffmpeg jansson libjpeg-turbo libx11 libxext libxkbfile libxcursor libxinerama libxi libxrender libxrandr libxfixes | ffmpeg icu jansson libice libsm libx11 libxcursor libxext libxfixes libxi libxinerama libxkbfile libxrandr libxrender openssl uriparser zlib | 34 |
| [`freetype`](ports/freetype/) | 2-15-0 | zlib bzip2 libpng brotli | brotli bzip2 libpng zlib | 4 |
| [`frei0r-plugins`](ports/frei0r-plugins/) | 3.10.0 | cairo opencv freetype | cairo opencv | 27 |
| [`fuzzel`](ports/fuzzel/) | 1.15.1 | pixman wayland wayland-protocols libxkbcommon fontconfig tllist fcft libpng linux-headers-input-codes | fcft fontconfig libpng libxkbcommon pixman wayland | 23 |
| [`g2o`](ports/g2o/) | 20241228_git | eigen fmt spdlog suitesparse openblas metis | fmt metis openblas spdlog suitesparse | 6 |
| [`garcon`](ports/garcon/) | 4.20.0 | glib gtk3 libxfce4util libxfce4ui | at-spi2-core cairo gdk-pixbuf gettext glib gtk3 harfbuzz libxfce4ui libxfce4util pango zlib | 49 |
| [`gawk`](ports/gawk/) | 5.4.2 | readline ncurses | readline | 2 |
| [`gcr`](ports/gcr/) | 3.41.2 | glib libgcrypt p11-kit libsecret gtk3 | cairo gdk-pixbuf gettext glib gtk3 libgcrypt p11-kit pango | 49 |
| [`gcr4`](ports/gcr4/) | 4.4.1 | glib libgcrypt p11-kit gtk4 | gettext glib gtk4 libgcrypt p11-kit pango | 44 |
| [`gd`](ports/gd/) | 2.3.3 | zlib libpng libjpeg-turbo libtiff libwebp freetype fontconfig libavif libheif | fontconfig freetype libavif libheif libjpeg-turbo libpng libtiff libwebp zlib | 26 |
| [`gdal`](ports/gdal/) | 3.13.4 | proj geos libtiff libjpeg-turbo libpng zlib libdeflate zstd xz json-c expat sqlite curl | curl expat geos json-c libdeflate libjpeg-turbo libpng libtiff proj sqlite xz zlib zstd | 25 |
| [`gdb`](ports/gdb/) | 14.2 | gmp mpfr ncurses readline expat zlib libiconv xxhash xz zstd | expat gmp libiconv mpfr ncurses readline xxhash xz zlib zstd | 10 |
| [`gdk-pixbuf`](ports/gdk-pixbuf/) | 2.44.8 | glib libpng libjpeg-turbo | gettext glib libjpeg-turbo libpng | 10 |
| [`geany`](ports/geany/) | 2.1 | glib gtk3 | at-spi2-core cairo gdk-pixbuf gettext glib gtk3 harfbuzz pango zlib | 46 |
| [`geany-plugins`](ports/geany-plugins/) | 2.1 | geany | at-spi2-core cairo gdk-pixbuf geany gettext glib gtk3 harfbuzz pango zlib | 47 |
| [`gettext`](ports/gettext/) | 1.0 | ncurses libiconv libunistring | libiconv libunistring ncurses | 3 |
| [`ghostscript`](ports/ghostscript/) | 10.08.1 | freetype libpng libjpeg-turbo libtiff openjpeg zlib brotli fontconfig cups libpaper | avahi brotli cups fontconfig freetype libiconv libjpeg-turbo libpaper libpng libtiff libxcrypt openjpeg openssl zlib | 24 |
| [`git`](ports/git/) | 2.98.0 | zlib openssl curl expat pcre2 perl perl-error libiconv | curl expat libiconv openssl pcre2 zlib | 16 |
| [`glib`](ports/glib/) | 2.90.3 | libffi pcre2 gettext zlib | gettext libffi libiconv pcre2 zlib | 7 |
| [`glib-networking`](ports/glib-networking/) | 2.90.1 | glib gnutls libproxy | gettext glib gnutls libproxy | 24 |
| [`glog`](ports/glog/) | 0.7.1 | gflags | gflags | 1 |
| [`glslang`](ports/glslang/) | 1.4.370.0 | spirv-tools spirv-headers | spirv-tools | 1 |
| [`gnat`](ports/gnat/) | 14.3.0 | gnat-runtime gprbuild gmp mpfr mpc libiconv zlib zstd | gmp libiconv mpc mpfr zlib zstd | 6 |
| [`gnatcoll-bindings`](ports/gnatcoll-bindings/) | 26.0.0 | gnat-runtime gprbuild xmlada libgpr gnatcoll-core gmp libiconv python3 readline ncurses zlib xz zstd | gmp gnat-runtime gnatcoll-core libiconv python3 readline xz zlib zstd | 21 |
| [`gnatcoll-core`](ports/gnatcoll-core/) | 26.0.0 | gnat-runtime gprbuild xmlada libgpr | gnat-runtime libgpr xmlada | 3 |
| [`gnatcoll-db`](ports/gnatcoll-db/) | 26.0.0 | gnat-runtime gprbuild xmlada libgpr gnatcoll-core gnatcoll-bindings sqlite postgresql | gnat-runtime gnatcoll-bindings gnatcoll-core libgpr libiconv postgresql sqlite xmlada | 27 |
| [`gnome-keyring`](ports/gnome-keyring/) | 51.1 | glib gcr libgcrypt libgpg-error p11-kit | gcr gettext glib libgcrypt | 50 |
| [`gnumeric`](ports/gnumeric/) | 1.12.63 | glib gtk3 goffice libgsf libxml2 pango cairo zlib intltool gettext | at-spi2-core cairo fribidi gdk-pixbuf gettext glib goffice gtk3 harfbuzz libgsf libxml2 pango zlib | 63 |
| [`gnupg`](ports/gnupg/) | 2.5.25 | libgpg-error libgcrypt libassuan libksba npth gnutls sqlite zlib bzip2 readline libiconv | bzip2 gnutls libassuan libgcrypt libgpg-error libiconv libksba npth readline sqlite zlib | 23 |
| [`gnutls`](ports/gnutls/) | 3.8.14 | nettle gmp libtasn1 libunistring libidn2 zlib brotli zstd | brotli gmp libidn2 libtasn1 libunistring nettle unbound zlib zstd | 14 |
| [`gobject-introspection`](ports/gobject-introspection/) | 1.86.0 | glib libffi python3 | glib libffi | 8 |
| [`godot`](ports/godot/) | 4.4.1 | freetype harfbuzz graphite2 libogg libtheora libpng libvorbis libwebp opus pcre2 zlib zstd brotli libxkbcommon | brotli bzip2 freetype gettext glib graphite2 harfbuzz libiconv libogg libpng libtheora libvorbis libwebp libxkbcommon pcre2 zlib zstd | 22 |
| [`goffice`](ports/goffice/) | 0.10.63 | glib libgsf libxml2 pango cairo gdk-pixbuf libxslt gtk3 librsvg intltool gettext | at-spi2-core cairo gdk-pixbuf gettext glib gtk3 harfbuzz libgsf librsvg libspectre libxml2 libxslt pango zlib | 62 |
| [`gpgme`](ports/gpgme/) | 2.3.1 | libgpg-error libassuan | libassuan libgpg-error | 6 |
| [`gpsd`](ports/gpsd/) | 3.28 | ncurses | ncurses | 1 |
| [`graphene`](ports/graphene/) | 1.10.8 | glib | glib | 8 |
| [`graphicsmagick`](ports/graphicsmagick/) | 1.3.46 | libpng libjpeg-turbo libtiff libwebp libjxl freetype libxml2 zlib bzip2 xz zstd lcms2 libzip | bzip2 freetype lcms2 libheif libjpeg-turbo libjxl libpng libtiff libwebp libxml2 libzip xz zlib zstd | 25 |
| [`graphviz`](ports/graphviz/) | 16.1.3 | gd cairo pango expat zlib libtool freetype fontconfig libwebp poppler glib libx11 libxrender gdk-pixbuf librsvg | cairo expat gd gdk-pixbuf gettext glib harfbuzz librsvg libtool libwebp libx11 libxrender pango poppler zlib | 51 |
| [`grep`](ports/grep/) | 3.12 | pcre2 libiconv | pcre2 | 1 |
| [`grim`](ports/grim/) | 1.5.0 | wayland wayland-protocols pixman libpng libjpeg-turbo | libjpeg-turbo libpng pixman wayland | 6 |
| [`groff`](ports/groff/) | 1.25.0 | libiconv | libiconv | 1 |
| [`grpc`](ports/grpc/) | 1.86.1 | zlib openssl c-ares abseil protobuf re2 | abseil c-ares openssl protobuf re2 zlib | 6 |
| [`gspell`](ports/gspell/) | 1.14.6 | glib gtk3 enchant icu | enchant gettext glib gtk3 icu pango | 48 |
| [`gst-libav`](ports/gst-libav/) | 1.28.10 | gst-plugins-base ffmpeg | ffmpeg glib gst-plugins-base gstreamer | 25 |
| [`gst-plugins-bad`](ports/gst-plugins-bad/) | 1.28.10 | gst-plugins-base x265 openh264 aom svt-av1 fdk-aac libwebp openssl pango cairo wayland wayland-protocols libdrm-headers libsrtp srt fluidsynth libopenmpt libdvdnav libdvdread libnice usrsctp | aom fdk-aac fluidsynth gettext glib gst-plugins-base gstreamer libdvdnav libdvdread libnice libopenmpt libsrtp libwebp openh264 openssl srt svt-av1 usrsctp wayland x265 | 36 |
| [`gst-plugins-base`](ports/gst-plugins-base/) | 1.28.10 | gstreamer orc libogg libvorbis opus libtheora zlib | gettext glib gstreamer libogg libtheora libvorbis opus orc zlib | 14 |
| [`gst-plugins-good`](ports/gst-plugins-good/) | 1.28.10 | gst-plugins-base flac libpng libjpeg-turbo libvpx lame zlib cairo libsoup gdk-pixbuf bzip2 gtk3 taglib mpg123 libcaca speex wavpack | bzip2 cairo flac gdk-pixbuf gettext glib gst-plugins-base gstreamer gtk3 lame libcaca libjpeg-turbo libpng libvpx mpg123 orc speex taglib wavpack zlib | 62 |
| [`gst-plugins-ugly`](ports/gst-plugins-ugly/) | 1.28.10 | gst-plugins-base x264 libcdio libdvdread | gettext glib gst-plugins-base gstreamer libcdio libdvdread x264 | 18 |
| [`gst-rtsp-server`](ports/gst-rtsp-server/) | 1.28.10 | gst-plugins-base | glib gst-plugins-base gstreamer | 15 |
| [`gstreamer`](ports/gstreamer/) | 1.28.10 | glib libxml2 | gettext glib | 8 |
| [`gthumb`](ports/gthumb/) | 3.12.12 | glib gtk3 gdk-pixbuf libjpeg-turbo libpng libtiff libwebp lcms2 exiv2 libsecret json-glib | cairo exiv2 gdk-pixbuf gettext glib gtk3 lcms2 libjpeg-turbo libpng libtiff libwebp pango zlib | 53 |
| [`gtk-layer-shell`](ports/gtk-layer-shell/) | 0.10.1 | glib gtk3 wayland wayland-protocols | glib gtk3 wayland | 46 |
| [`gtk-vnc`](ports/gtk-vnc/) | 1.6.1 | glib gtk3 gdk-pixbuf cairo gnutls libgcrypt zlib libx11 | cairo gdk-pixbuf gettext glib gmp gnutls gtk3 libx11 zlib | 54 |
| [`gtk3`](ports/gtk3/) | 3.24.52 | glib cairo pango gdk-pixbuf at-spi2-core libepoxy wayland wayland-protocols libxkbcommon fribidi harfbuzz fontconfig libx11 libxext libxi libxrandr libxcursor libxfixes libxcomposite libxdamage libxinerama | at-spi2-core cairo fontconfig fribidi gdk-pixbuf gettext glib harfbuzz libepoxy libx11 libxcomposite libxcursor libxdamage libxext libxfixes libxi libxinerama libxkbcommon libxrandr pango wayland | 45 |
| [`gtk4`](ports/gtk4/) | 4.16.13 | glib graphene cairo pango gdk-pixbuf harfbuzz fribidi libepoxy wayland wayland-protocols libxkbcommon libpng libjpeg-turbo libtiff | cairo fontconfig fribidi gdk-pixbuf gettext glib graphene harfbuzz libepoxy libjpeg-turbo libpng libtiff libxkbcommon pango wayland | 40 |
| [`gtkada`](ports/gtkada/) | 26.0.0 | gnat-runtime gprbuild gtk3 gettext | at-spi2-core cairo gdk-pixbuf gettext glib gnat-runtime gtk3 harfbuzz pango zlib | 47 |
| [`gtksourceview4`](ports/gtksourceview4/) | 4.8.4 | glib gtk3 libxml2 fribidi pango | at-spi2-core cairo fribidi gdk-pixbuf gettext glib gtk3 libxml2 pango | 46 |
| [`gtsam`](ports/gtsam/) | 4.3.0 | boost eigen | boost suitesparse | 7 |
| [`gvfs`](ports/gvfs/) | 1.62.0 | glib gsettings-desktop-schemas dbus libsoup libxml2 libsecret gcr4 samba libarchive gettext | gcr4 gettext glib libarchive libsecret libsoup libxml2 samba | 64 |
| [`gz-common`](ports/gz-common/) | 7.4.0 | gz-cmake gz-utils gz-math tinyxml2 libuuid gdal ffmpeg assimp spdlog | assimp ffmpeg fmt gdal gz-math gz-utils libuuid spdlog tinyxml2 zlib | 46 |
| [`gz-fuel-tools`](ports/gz-fuel-tools/) | 11.0.2 | gz-cmake gz-utils gz-math gz-common gz-msgs curl jsoncpp libyaml libzip tinyxml2 | abseil curl fmt gz-common gz-math gz-msgs gz-utils jsoncpp libuuid libyaml libzip protobuf spdlog tinyxml2 | 53 |
| [`gz-gui`](ports/gz-gui/) | 10.2.0 | gz-cmake gz-utils gz-math gz-common gz-plugin gz-msgs gz-transport gz-rendering protobuf tinyxml2 qt6 | abseil fmt gz-common gz-math gz-msgs gz-plugin gz-rendering gz-transport gz-utils libuuid protobuf qt6 spdlog tinyxml2 | 95 |
| [`gz-math`](ports/gz-math/) | 9.3.0 | gz-cmake gz-utils eigen | gz-utils | 3 |
| [`gz-msgs`](ports/gz-msgs/) | 12.1.0 | gz-cmake gz-utils gz-math protobuf tinyxml2 | abseil gz-math gz-utils protobuf tinyxml2 | 8 |
| [`gz-physics`](ports/gz-physics/) | 9.6.1 | gz-cmake gz-utils gz-math gz-plugin gz-common sdformat eigen bullet3 dartsim | assimp bullet3 dartsim fcl fmt gz-common gz-math gz-plugin gz-utils libccd libuuid octomap ode sdformat spdlog tinyxml2 urdfdom zlib | 57 |
| [`gz-plugin`](ports/gz-plugin/) | 4.0.0 | gz-cmake gz-utils | gz-utils | 3 |
| [`gz-rendering`](ports/gz-rendering/) | 10.1.0 | gz-cmake gz-utils gz-math gz-common gz-plugin eigen ogre-next mesa | fmt gz-common gz-math gz-plugin gz-utils libuuid ogre-next spdlog | 51 |
| [`gz-sensors`](ports/gz-sensors/) | 10.2.0 | gz-cmake gz-utils gz-math gz-common gz-msgs gz-transport gz-rendering sdformat protobuf eigen | abseil fmt gz-common gz-math gz-msgs gz-rendering gz-transport gz-utils libuuid protobuf sdformat spdlog tinyxml2 | 61 |
| [`gz-sim`](ports/gz-sim/) | 10.7.0 | gz-cmake gz-utils gz-math gz-common gz-plugin gz-msgs gz-transport sdformat gz-fuel-tools gz-physics gz-rendering gz-sensors gz-gui protobuf tinyxml2 qt6 libwebsockets | abseil ffmpeg fmt gz-common gz-fuel-tools gz-gui gz-math gz-msgs gz-physics gz-plugin gz-rendering gz-sensors gz-transport gz-utils libuuid libwebsockets openssl protobuf qt6 sdformat spdlog tinyxml2 | 112 |
| [`gz-transport`](ports/gz-transport/) | 15.2.1 | gz-cmake gz-utils gz-msgs protobuf libzmq cppzmq libuuid sqlite | abseil gz-math gz-msgs gz-utils libsodium libuuid libzmq protobuf sqlite tinyxml2 | 13 |
| [`gz-utils`](ports/gz-utils/) | 4.0.0 | gz-cmake cli11 spdlog | fmt spdlog | 2 |
| [`hackrf`](ports/hackrf/) | 2026.01.3 | libusb fftw | fftw libusb | 2 |
| [`haproxy`](ports/haproxy/) | 3.4.11 | openssl pcre2 lua libxcrypt | libxcrypt lua openssl pcre2 | 4 |
| [`harfbuzz`](ports/harfbuzz/) | 15.2.0 | freetype glib icu graphite2 libpng zlib | freetype glib graphite2 icu libpng zlib | 14 |
| [`hdf5`](ports/hdf5/) | 2.3.1 | zlib libaec | libaec zlib | 2 |
| [`hidapi`](ports/hidapi/) | 0.16.0 | libusb | libiconv libusb | 2 |
| [`hiredis`](ports/hiredis/) | 1.5.1 | openssl | openssl | 1 |
| [`htop`](ports/htop/) | 3.5.3 | ncurses | ncurses | 1 |
| [`hunspell`](ports/hunspell/) | 1.7.6 | libiconv | libiconv | 1 |
| [`iftop`](ports/iftop/) | 1.0pre4 | libpcap ncurses | libpcap ncurses | 2 |
| [`imagemagick`](ports/imagemagick/) | 7.1.2-39 | libpng libjpeg-turbo libtiff libwebp libjxl libheif openjpeg openexr freetype fontconfig libraqm libxml2 zlib bzip2 xz zstd lcms2 libzip libtool opencl-headers opencl-icd-loader | bzip2 fontconfig freetype imath lcms2 libheif libjpeg-turbo libjxl libpng libraqm libtiff libtool libwebp libxml2 libzip openexr openjpeg xz zlib zstd | 43 |
| [`imgui`](ports/imgui/) | 1.93.1 | sdl2 sdl3 | sdl2 sdl3 | 15 |
| [`inetutils`](ports/inetutils/) | 2.8 | ncurses readline libxcrypt | libxcrypt ncurses readline | 3 |
| [`iperf3`](ports/iperf3/) | 3.22.2 | openssl | openssl | 1 |
| [`ippusbxd`](ports/ippusbxd/) | 1.34 | libusb avahi libxml2 cups | avahi cups libusb libxml2 | 11 |
| [`javascriptcore`](ports/javascriptcore/) | 2.54.6 | icu | icu | 1 |
| [`jq`](ports/jq/) | 1.8.2 | oniguruma | oniguruma | 1 |
| [`json-glib`](ports/json-glib/) | 1.10.8 | glib | gettext glib | 8 |
| [`kanshi`](ports/kanshi/) | 1.9.0 | wayland libscfg | libscfg wayland | 3 |
| [`krb5`](ports/krb5/) | 1.22.5 | openssl e2fsprogs | e2fsprogs openssl | 3 |
| [`ktx-software`](ports/ktx-software/) | 4.4.2 | zstd | zstd | 1 |
| [`labwc`](ports/labwc/) | 0.20.4 | wlroots wayland wayland-protocols libxkbcommon glib cairo pango libxml2 libsfdo libpng | cairo glib libpng libsfdo libxkbcommon libxml2 pango pixman wayland wlroots | 35 |
| [`labwc-tweaks`](ports/labwc-tweaks/) | 0.3.0 | qt6 glib libxml2 gettext | gettext glib libxml2 qt6 | 72 |
| [`lame`](ports/lame/) | 4.1 | mpg123 | mpg123 | 1 |
| [`lanelet2`](ports/lanelet2/) | 1.2.3 | ros2 boost eigen geographiclib pugixml | boost geographiclib pugixml | 7 |
| [`lcm`](ports/lcm/) | 1.5.3 | glib | glib | 8 |
| [`ldns`](ports/ldns/) | 1.9.2 | openssl libpcap | libpcap openssl | 2 |
| [`leptonica`](ports/leptonica/) | 1.87.0 | zlib libpng libjpeg-turbo libtiff giflib libwebp openjpeg | giflib libjpeg-turbo libpng libtiff libwebp openjpeg zlib | 9 |
| [`less`](ports/less/) | 691 | ncurses | ncurses | 1 |
| [`leveldb`](ports/leveldb/) | 1.23 | snappy | snappy | 1 |
| [`libadwaita`](ports/libadwaita/) | 1.6.10 | glib gtk4 fribidi appstream | appstream fribidi gettext glib graphene gtk4 pango | 51 |
| [`libarchive`](ports/libarchive/) | 3.8.12 | zlib bzip2 xz zstd openssl libxml2 expat lz4 | bzip2 libb2 libiconv libxml2 lz4 openssl xz zlib zstd | 9 |
| [`libass`](ports/libass/) | 0.17.5 | freetype fribidi harfbuzz fontconfig | fontconfig freetype fribidi harfbuzz libiconv libunibreak | 19 |
| [`libassuan`](ports/libassuan/) | 3.0.2 | libgpg-error | libgpg-error | 5 |
| [`libavif`](ports/libavif/) | 1.4.2 | aom dav1d libyuv | aom dav1d | 2 |
| [`libbluray`](ports/libbluray/) | 1.5.2 | freetype fontconfig libxml2 | fontconfig freetype libxml2 | 12 |
| [`libcaca`](ports/libcaca/) | 0.99.beta20 | ncurses zlib | ncurses zlib | 2 |
| [`libcamera`](ports/libcamera/) | 0.8.0+rpt20261104 | libyaml | libyaml | 1 |
| [`libcanberra`](ports/libcanberra/) | 0.30 | glib libtool libvorbis libogg gstreamer gst-plugins-base gtk3 libx11 | at-spi2-core cairo gdk-pixbuf gettext glib gstreamer gtk3 harfbuzz libtool libvorbis libx11 pango zlib | 50 |
| [`libcdio`](ports/libcdio/) | 2.4.0 | libiconv | libiconv | 1 |
| [`libcdio-paranoia`](ports/libcdio-paranoia/) | 2.0.2 | libcdio | libcdio libiconv | 2 |
| [`libcoap`](ports/libcoap/) | 4.3.5a | openssl | openssl | 1 |
| [`libcupsfilters`](ports/libcupsfilters/) | 2.2.1 | cups pdfio fontconfig freetype lcms2 libjpeg-turbo libpng libtiff zlib libexif | cups fontconfig lcms2 libexif libjpeg-turbo libpng libtiff pdfio | 25 |
| [`libdatrie`](ports/libdatrie/) | 0.2.14 | – | libiconv | 1 |
| [`libdazzle`](ports/libdazzle/) | 3.44.0 | glib gtk3 | cairo gdk-pixbuf gettext glib gtk3 pango | 46 |
| [`libdecor`](ports/libdecor/) | 0.2.5 | wayland wayland-protocols cairo pango dbus gtk3 linux-headers-input-codes | cairo dbus glib gtk3 pango wayland | 46 |
| [`libdvdnav`](ports/libdvdnav/) | 7.0.0 | libdvdread | libdvdread | 1 |
| [`libedit`](ports/libedit/) | 20240808-3.1 | ncurses | ncurses | 1 |
| [`libetpan`](ports/libetpan/) | 2.0.1 | openssl zlib libiconv | libiconv openssl zlib | 3 |
| [`libevent`](ports/libevent/) | 2.1.12 | openssl | openssl | 1 |
| [`libftdi`](ports/libftdi/) | 1.5 | libusb libconfuse | libconfuse libusb | 2 |
| [`libgcrypt`](ports/libgcrypt/) | 1.12.5 | libgpg-error | libgpg-error | 5 |
| [`libgit2`](ports/libgit2/) | 2.0.0 | openssl zlib pcre2 | openssl pcre2 zlib | 3 |
| [`libgme`](ports/libgme/) | 0.6.6 | zlib | zlib | 1 |
| [`libgpg-error`](ports/libgpg-error/) | 1.62 | gettext | gettext | 4 |
| [`libgpr`](ports/libgpr/) | 26.0.0 | gnat-runtime gprbuild xmlada | gnat-runtime xmlada | 2 |
| [`libgsf`](ports/libgsf/) | 1.14.62 | glib libxml2 zlib bzip2 | bzip2 gettext glib libxml2 zlib | 10 |
| [`libhandy`](ports/libhandy/) | 1.8.3 | glib gtk3 | at-spi2-core cairo fribidi gdk-pixbuf gettext glib gtk3 pango | 46 |
| [`libhangul`](ports/libhangul/) | 0.2.0 | libiconv | libiconv | 1 |
| [`libheif`](ports/libheif/) | 1.23.7 | libde265 x265 aom dav1d openh264 libjpeg-turbo openjpeg openjph libwebp libpng libtiff zlib | aom dav1d libde265 libjpeg-turbo libpng libtiff libwebp openh264 openjpeg openjph x264 x265 zlib | 15 |
| [`libical`](ports/libical/) | 4.0.9 | – | icu | 1 |
| [`libidn2`](ports/libidn2/) | 2.3.8 | libunistring gettext | gettext libiconv libunistring | 4 |
| [`libimobiledevice`](ports/libimobiledevice/) | 1.4.0 | readline ncurses libplist libimobiledevice-glue libusbmuxd libtatsu openssl | libimobiledevice-glue libplist libtatsu libusbmuxd openssl readline | 19 |
| [`libimobiledevice-glue`](ports/libimobiledevice-glue/) | 1.4.0 | libplist | libplist | 1 |
| [`libjwt`](ports/libjwt/) | 3.8.0 | jansson openssl | jansson openssl | 2 |
| [`libjxl`](ports/libjxl/) | 0.13.0 | brotli highway lcms2 libpng giflib libjpeg-turbo | brotli highway lcms2 | 3 |
| [`libksba`](ports/libksba/) | 1.9.3 | libgpg-error | libgpg-error | 5 |
| [`libmatroska`](ports/libmatroska/) | 1.7.2 | libebml | libebml | 1 |
| [`libmtp`](ports/libmtp/) | 1.1.23 | libusb libgcrypt libiconv | libgcrypt libiconv libusb | 7 |
| [`libnice`](ports/libnice/) | 0.1.24 | glib openssl gstreamer | glib gstreamer openssl | 10 |
| [`libnotify`](ports/libnotify/) | 0.8.9 | glib gdk-pixbuf | gdk-pixbuf glib | 11 |
| [`libopenmpt`](ports/libopenmpt/) | 0.8.11 | zlib mpg123 libogg libvorbis portaudio libsndfile flac | flac libogg libsndfile libvorbis mpg123 portaudio zlib | 8 |
| [`libpanel`](ports/libpanel/) | 1.10.4 | glib gtk4 libadwaita | cairo gettext glib graphene gtk4 libadwaita | 52 |
| [`libplacebo`](ports/libplacebo/) | 7.387.0 | lcms2 | lcms2 | 1 |
| [`libpng`](ports/libpng/) | 1.6.59 | zlib | zlib | 1 |
| [`libportal`](ports/libportal/) | 0.11.0 | glib gtk3 | glib gtk3 | 46 |
| [`libppd`](ports/libppd/) | 2.1.1 | cups libcupsfilters zlib | avahi cups libcupsfilters libiconv libxcrypt openssl zlib | 26 |
| [`libproxy`](ports/libproxy/) | 0.5.12 | glib curl | curl glib | 17 |
| [`libpsl`](ports/libpsl/) | 0.23.3 | libidn2 libunistring libiconv | libiconv libidn2 libunistring | 5 |
| [`libraqm`](ports/libraqm/) | 0.11.0 | freetype harfbuzz fribidi | freetype fribidi harfbuzz | 16 |
| [`librdkafka`](ports/librdkafka/) | 2.16.0 | openssl zlib zstd lz4 curl | curl lz4 openssl zlib zstd | 15 |
| [`librealsense`](ports/librealsense/) | 2.59.2 | libusb nlohmann_json sqlite libdeflate yaml-cpp | libdeflate libusb sqlite | 4 |
| [`librevenge`](ports/librevenge/) | 0.0.5 | boost zlib | zlib | 1 |
| [`librsvg`](ports/librsvg/) | 2.60.3 | rust glib cairo pango freetype harfbuzz libxml2 gdk-pixbuf | cairo gdk-pixbuf glib libxml2 pango | 32 |
| [`libsecret`](ports/libsecret/) | 0.21.8.2 | glib libgcrypt | glib libgcrypt | 10 |
| [`libshumate`](ports/libshumate/) | 1.7.1 | glib cairo sqlite gtk4 libsoup json-glib protobuf-c | cairo gdk-pixbuf gettext glib graphene gtk4 json-glib libsoup pango protobuf-c sqlite | 48 |
| [`libsixel`](ports/libsixel/) | 1.10.5 | libjpeg-turbo libpng | libjpeg-turbo libpng | 3 |
| [`libsm`](ports/libsm/) | 1.2.6 | libice xorgproto xtrans | libice | 1 |
| [`libsndfile`](ports/libsndfile/) | 1.2.2 | libogg libvorbis flac opus | flac libogg libvorbis opus | 4 |
| [`libsoup`](ports/libsoup/) | 3.8.2 | glib libxml2 sqlite nghttp2 libpsl brotli zstd | brotli gettext glib libpsl nghttp2 sqlite zlib zstd | 14 |
| [`libspectre`](ports/libspectre/) | 0.2.12 | ghostscript | ghostscript | 25 |
| [`libsrtp`](ports/libsrtp/) | 2.8.3 | openssl | openssl | 1 |
| [`libssh`](ports/libssh/) | 0.11.5 | openssl zlib | openssl zlib | 2 |
| [`libssh2`](ports/libssh2/) | 1.11.1 | openssl zlib | openssl zlib | 2 |
| [`libtatsu`](ports/libtatsu/) | 1.2.0 | libplist curl | curl libplist | 15 |
| [`libtermkey`](ports/libtermkey/) | 0.22 | unibilium | unibilium | 1 |
| [`libthai`](ports/libthai/) | 0.1.30 | libdatrie | libdatrie | 2 |
| [`libtheora`](ports/libtheora/) | 1.2.0 | libogg libvorbis | libogg | 1 |
| [`libtiff`](ports/libtiff/) | 4.7.2 | zlib xz zstd libjpeg-turbo libwebp | libjpeg-turbo libwebp xz zlib zstd | 5 |
| [`libtomcrypt`](ports/libtomcrypt/) | 1.18.2 | libtommath | libtommath | 1 |
| [`libunistring`](ports/libunistring/) | 1.5 | – | libiconv | 1 |
| [`libusbmuxd`](ports/libusbmuxd/) | 2.1.1 | libplist libimobiledevice-glue | libimobiledevice-glue libplist | 2 |
| [`libuvc`](ports/libuvc/) | 0.0.10 | libusb libjpeg-turbo | libjpeg-turbo libusb | 2 |
| [`libvalkey`](ports/libvalkey/) | 0.6.0 | openssl | openssl | 1 |
| [`libvncserver`](ports/libvncserver/) | 0.9.15 | zlib lzo libjpeg-turbo libpng gnutls openssl sdl2 | cyrus-sasl gnutls libjpeg-turbo libpng lzo openssl sdl2 zlib | 22 |
| [`libvorbis`](ports/libvorbis/) | 1.3.7 | libogg | libogg | 1 |
| [`libwebsockets`](ports/libwebsockets/) | 5.1.0 | openssl zlib | openssl | 1 |
| [`libwpd`](ports/libwpd/) | 0.10.3 | librevenge | librevenge | 2 |
| [`libx11`](ports/libx11/) | 1.8.14 | libxcb xorgproto xtrans | libxcb | 3 |
| [`libxaw`](ports/libxaw/) | 1.0.16 | libx11 libxext libxt libxmu libxpm xorgproto | libx11 libxext libxmu libxpm libxt | 10 |
| [`libxcb`](ports/libxcb/) | 1.17.0 | xcb-proto libxau libxdmcp xtrans pthread-stubs | libxau libxdmcp | 2 |
| [`libxcomposite`](ports/libxcomposite/) | 0.4.7 | libx11 libxfixes xorgproto | libx11 | 4 |
| [`libxcursor`](ports/libxcursor/) | 1.2.3 | libx11 libxrender libxfixes xorgproto | libx11 libxfixes libxrender | 6 |
| [`libxdamage`](ports/libxdamage/) | 1.1.7 | libx11 libxfixes xorgproto | libx11 libxfixes | 5 |
| [`libxext`](ports/libxext/) | 1.3.7 | libx11 xorgproto | libx11 | 4 |
| [`libxfce4ui`](ports/libxfce4ui/) | 4.20.3 | glib gtk3 libxfce4util xfconf libepoxy | at-spi2-core cairo gdk-pixbuf gettext glib gtk3 harfbuzz libxfce4util pango xfconf zlib | 48 |
| [`libxfce4util`](ports/libxfce4util/) | 4.20.1 | glib | gettext glib | 8 |
| [`libxfce4windowing`](ports/libxfce4windowing/) | 4.20.7 | glib gtk3 wayland wayland-protocols | at-spi2-core cairo gdk-pixbuf gettext glib gtk3 harfbuzz pango wayland zlib | 46 |
| [`libxfixes`](ports/libxfixes/) | 6.0.2 | libx11 xorgproto | libx11 | 4 |
| [`libxfont2`](ports/libxfont2/) | 2.0.10 | freetype zlib fontenc xorgproto xtrans | fontenc freetype zlib | 6 |
| [`libxft`](ports/libxft/) | 2.3.9 | libx11 libxrender freetype fontconfig xorgproto | fontconfig freetype libx11 libxrender | 16 |
| [`libxi`](ports/libxi/) | 1.8.4 | libx11 libxext libxfixes xorgproto | libx11 libxext | 5 |
| [`libxinerama`](ports/libxinerama/) | 1.1.6 | libx11 libxext xorgproto | libx11 libxext | 5 |
| [`libxkbcommon`](ports/libxkbcommon/) | 1.8.1 | libxml2 | libxml2 | 2 |
| [`libxkbcommon-x11`](ports/libxkbcommon-x11/) | 1.8.1 | libxkbcommon libxcb | libxcb libxkbcommon | 6 |
| [`libxkbfile`](ports/libxkbfile/) | 1.2.0 | libx11 xorgproto | libx11 | 4 |
| [`libxml2`](ports/libxml2/) | 2.15.4 | zlib python3 | zlib | 1 |
| [`libxml2-utils`](ports/libxml2-utils/) | 2.15.4 | libxml2 zlib | libxml2 zlib | 2 |
| [`libxmlb`](ports/libxmlb/) | 0.3.30 | glib xz zstd | glib xz zstd | 10 |
| [`libxmu`](ports/libxmu/) | 1.3.1 | libx11 libxext libxt xorgproto | libx11 libxext libxt | 8 |
| [`libxpm`](ports/libxpm/) | 3.5.20 | libx11 libxext libxt xorgproto | libx11 libxext libxt | 8 |
| [`libxrandr`](ports/libxrandr/) | 1.5.5 | libx11 libxext libxrender xorgproto | libx11 libxext libxrender | 6 |
| [`libxrender`](ports/libxrender/) | 0.9.13 | libx11 xorgproto | libx11 | 4 |
| [`libxscrnsaver`](ports/libxscrnsaver/) | 1.2.5 | libx11 libxext xorgproto | libx11 libxext | 5 |
| [`libxslt`](ports/libxslt/) | 1.1.45 | libxml2 zlib | libxml2 | 2 |
| [`libxt`](ports/libxt/) | 1.3.1 | libx11 libsm libice xorgproto | libice libsm libx11 | 6 |
| [`libxtst`](ports/libxtst/) | 1.2.6 | libx11 libxext libxfixes libxi xorgproto | libx11 libxext libxi | 6 |
| [`libyuv`](ports/libyuv/) | stable | libjpeg-turbo | libjpeg-turbo | 1 |
| [`libzip`](ports/libzip/) | 1.12.1 | zlib bzip2 xz zstd openssl | bzip2 openssl xz zlib zstd | 5 |
| [`libzmq`](ports/libzmq/) | 4.3.5 | libsodium | libsodium | 1 |
| [`lighttpd`](ports/lighttpd/) | 1.4.85 | openssl pcre2 zlib | libxcrypt openssl pcre2 zlib | 4 |
| [`liquid-dsp`](ports/liquid-dsp/) | 1.8.4 | fftw | fftw | 1 |
| [`litehtml`](ports/litehtml/) | 0.10 | gumbo-parser | gumbo-parser | 1 |
| [`llama.cpp`](ports/llama.cpp/) | 1.2.0 | – | openssl | 1 |
| [`lldpd`](ports/lldpd/) | 1.0.23 | libevent | libevent | 2 |
| [`llvm`](ports/llvm/) | 22.1.8 | zlib zstd libffi libxml2 | libxml2 zlib zstd | 3 |
| [`lnav`](ports/lnav/) | 0.14.1 | pcre2 sqlite curl libarchive libunistring bzip2 zlib | bzip2 curl libarchive libunistring pcre2 sqlite zlib | 22 |
| [`log4cxx`](ports/log4cxx/) | 1.8.0 | apr apr-util expat libiconv | apr apr-util expat libiconv | 8 |
| [`luv`](ports/luv/) | 1.53.0-1 | libuv luajit | libuv | 1 |
| [`lvgl`](ports/lvgl/) | 9.6.1 | sdl2 libjpeg-turbo | libjpeg-turbo sdl2 | 3 |
| [`lynx`](ports/lynx/) | 2.9.2 | ncurses openssl zlib brotli bzip2 libidn2 libiconv | brotli bzip2 libiconv libidn2 ncurses openssl zlib | 9 |
| [`m4`](ports/m4/) | 1.4.21 | libiconv | libiconv | 1 |
| [`maelstrom`](ports/maelstrom/) | 3.0.7-git-20251116 | sdl2 sdl2-net | sdl2 sdl2-net | 3 |
| [`mame`](ports/mame/) | 0.281 | sdl2 sdl2-ttf fontconfig freetype zlib | fontconfig sdl2 sdl2-ttf zlib | 19 |
| [`man-db`](ports/man-db/) | 2.13.3 | libpipeline gdbm groff libiconv zlib | gdbm libiconv libpipeline zlib | 4 |
| [`mariadb-connector-c`](ports/mariadb-connector-c/) | 3.4.12 | openssl zlib zstd curl krb5 | curl krb5 openssl zlib zstd | 17 |
| [`mate-calc`](ports/mate-calc/) | 1.28.0 | glib gtk3 libxml2 gmp mpfr mpc | at-spi2-core cairo gdk-pixbuf gettext glib gmp gtk3 harfbuzz libxml2 mpc mpfr pango zlib | 49 |
| [`mavsdk`](ports/mavsdk/) | 4.8.0 | asio mavlink tinyxml2 nlohmann_json fmt curl xz picosha2 libmavlike libevents | curl fmt tinyxml2 xz | 17 |
| [`mc`](ports/mc/) | 4.8.33 | glib gettext ncurses libssh2 | gettext glib libssh2 ncurses | 10 |
| [`mediapipe`](ports/mediapipe/) | 1.5.0 | opencv | opencv | 5 |
| [`mender`](ports/mender/) | 5.2.1 | boost dbus libarchive lmdb openssl | boost dbus libarchive lmdb openssl | 14 |
| [`mesa`](ports/mesa/) | 26.3.3 | llvm wayland wayland-protocols zlib zstd expat | expat llvm spirv-tools wayland zlib zstd | 8 |
| [`metis`](ports/metis/) | 5.2.1 | gklib | gklib | 1 |
| [`micro-xrce-dds-agent`](ports/micro-xrce-dds-agent/) | 3.0.2 | fastcdr spdlog | fastcdr fmt spdlog | 3 |
| [`minicom`](ports/minicom/) | 2.11.1 | ncurses libiconv | libiconv ncurses | 2 |
| [`minisign`](ports/minisign/) | 2.0.1 | libsodium | libsodium | 1 |
| [`mkfontscale`](ports/mkfontscale/) | 1.2.4 | freetype fontenc zlib | fontenc freetype zlib | 6 |
| [`mkvtoolnix`](ports/mkvtoolnix/) | 104.0 | libebml libmatroska qt6 boost gmp fmt pugixml nlohmann_json taglib zlib libogg libvorbis flac libdvdread gettext | boost flac fmt gettext gmp libdvdread libebml libiconv libmatroska libogg libvorbis pugixml qt6 zlib | 78 |
| [`mlpack`](ports/mlpack/) | 4.9.0 | armadillo ensmallen cereal | armadillo | 2 |
| [`mosh`](ports/mosh/) | 1.4.0 | protobuf ncurses openssl zlib | abseil libutempter ncurses openssl protobuf zlib | 6 |
| [`mosquitto`](ports/mosquitto/) | 2.1.4 | openssl cjson | cjson libedit libmicrohttpd openssl sqlite | 7 |
| [`mousepad`](ports/mousepad/) | 0.6.5 | glib gtk3 gtksourceview4 libxfce4ui gspell | gettext glib gspell gtk3 gtksourceview4 libxfce4ui pango | 53 |
| [`mpc`](ports/mpc/) | 1.4.1 | gmp mpfr | gmp mpfr | 2 |
| [`mpfr`](ports/mpfr/) | 4.2.2 | gmp | gmp | 1 |
| [`mpv`](ports/mpv/) | 0.42.0 | ffmpeg libass libplacebo lua5.2 zlib libiconv lcms2 zimg libjpeg-turbo curl wayland wayland-protocols libxkbcommon linux-headers-input-codes sdl2 mujs uchardet rubberband libsixel libbluray libdvdnav libdvdread libcdio libcdio-paranoia | curl ffmpeg fftw lcms2 libass libbluray libcdio libcdio-paranoia libdvdnav libdvdread libiconv libjpeg-turbo libplacebo libsamplerate libsixel libxkbcommon lua5.2 mujs rubberband sdl2 uchardet wayland zimg zlib | 64 |
| [`mtr`](ports/mtr/) | 0.97 | ncurses jansson | jansson ncurses | 2 |
| [`mtr-gtk`](ports/mtr-gtk/) | 0.97 | gtk3 glib jansson ncurses mtr | at-spi2-core cairo gdk-pixbuf gettext glib gtk3 harfbuzz jansson ncurses pango zlib | 47 |
| [`mujs`](ports/mujs/) | 1.3.7 | readline | readline | 2 |
| [`nano`](ports/nano/) | 8.7.1 | ncurses zlib file | file ncurses zlib | 6 |
| [`nats-c`](ports/nats-c/) | 3.15.0 | – | openssl | 1 |
| [`ncdu`](ports/ncdu/) | 1.22 | ncurses | ncurses | 1 |
| [`ncnn`](ports/ncnn/) | 20261020 | openmp | openmp | 1 |
| [`ncurses-ada`](ports/ncurses-ada/) | 6.6 | gnat-runtime gprbuild ncurses | gnat-runtime ncurses | 2 |
| [`neatvnc`](ports/neatvnc/) | 1.0.4 | aml pixman zlib libjpeg-turbo gnutls nettle gmp libdrm-headers | aml gmp gnutls libjpeg-turbo nettle pixman zlib | 18 |
| [`neon`](ports/neon/) | 0.37.1 | openssl expat zlib | expat openssl zlib | 3 |
| [`neovim`](ports/neovim/) | 0.13.0 | luajit libuv utf8proc tree-sitter unibilium luv libiconv gettext | gettext libiconv luv tree-sitter unibilium utf8proc | 9 |
| [`net-snmp`](ports/net-snmp/) | 5.9.5.2 | openssl zlib ncurses libpcap | libpcap ncurses openssl | 3 |
| [`nettle`](ports/nettle/) | 4.0 | gmp | gmp | 1 |
| [`nginx`](ports/nginx/) | 1.31.11 | openssl pcre2 zlib libxcrypt | libxcrypt openssl pcre2 zlib | 4 |
| [`ngrep`](ports/ngrep/) | 1.49.0 | libpcap pcre2 | libpcap pcre2 | 2 |
| [`ngtcp2`](ports/ngtcp2/) | 1.27.1 | openssl | openssl | 1 |
| [`nload`](ports/nload/) | 0.7.4 | ncurses | ncurses | 1 |
| [`nnn`](ports/nnn/) | 5.3 | ncurses | ncurses | 1 |
| [`nodejs`](ports/nodejs/) | 26.15.1 | libuv ada brotli zlib openssl c-ares nghttp2 simdjson simdutf sqlite zstd icu libffi rust | ada brotli c-ares icu libffi libuv nghttp2 openssl simdjson simdutf sqlite zlib zstd | 13 |
| [`nss`](ports/nss/) | 3.131.1 | nspr sqlite zlib | nspr sqlite zlib | 3 |
| [`ntp`](ports/ntp/) | 4.2.8p18 | libevent libedit | libedit libevent | 4 |
| [`ntpsec`](ports/ntpsec/) | 1.2.6 | openssl | openssl | 1 |
| [`numpy`](ports/numpy/) | 2.5.5 | python3 openblas | openblas python3 | 17 |
| [`nuspell`](ports/nuspell/) | 5.1.9 | icu | icu | 1 |
| [`ogre-next`](ports/ogre-next/) | 2.3.3 | mesa freetype zlib rapidjson freeimage | freeimage freetype | 6 |
| [`ompl`](ports/ompl/) | 2.0.3 | boost eigen | boost | 5 |
| [`onnx`](ports/onnx/) | 1.24.0 | protobuf | abseil protobuf | 3 |
| [`onnxruntime`](ports/onnxruntime/) | 1.32.0 | protobuf | libiconv zlib | 2 |
| [`open62541`](ports/open62541/) | 1.5.11 | openssl | openssl | 1 |
| [`opencv`](ports/opencv/) | 4.14.0 | zlib eigen | libavif zlib | 4 |
| [`openexr`](ports/openexr/) | 3.5.5 | imath libdeflate openjph | imath libdeflate openjph zstd | 9 |
| [`openjdk25`](ports/openjdk25/) | 25.0.2+10 | zlib libjpeg-turbo giflib libpng lcms2 freetype fontconfig cups java-common java-cacerts | freetype lcms2 libiconv libjpeg-turbo zlib | 8 |
| [`openjph`](ports/openjph/) | 0.33.0 | libtiff | libtiff | 6 |
| [`openldap`](ports/openldap/) | 2.7.2 | openssl cyrus-sasl libxcrypt | cyrus-sasl libuuid libxcrypt openssl | 5 |
| [`openocd`](ports/openocd/) | 0.12.0 | libusb hidapi libftdi capstone | capstone hidapi libftdi libusb | 6 |
| [`openssh`](ports/openssh/) | 10.7p2 | openssl zlib libxcrypt | libmd libxcrypt openssl zlib | 4 |
| [`opentelemetry-cpp`](ports/opentelemetry-cpp/) | 1.30.0 | protobuf grpc abseil curl nlohmann_json zlib openssl c-ares re2 | abseil c-ares curl grpc openssl protobuf re2 zlib | 18 |
| [`openttd`](ports/openttd/) | 16.0 | sdl2 zlib xz libpng freetype fontconfig curl lzo opusfile soxr | curl freetype libogg libpng lzo opus opusfile sdl2 soxr xz zlib | 24 |
| [`openvino`](ports/openvino/) | 2026.5.1 | onetbb protobuf onnx flatbuffers pugixml snappy nlohmann_json gflags zlib computelibrary | abseil computelibrary gflags onetbb onnx protobuf pugixml snappy | 9 |
| [`openvpn`](ports/openvpn/) | 2.7.10 | openssl lzo lz4 | lz4 lzo openssl | 3 |
| [`opusfile`](ports/opusfile/) | 0.12 | opus libogg openssl | libogg openssl opus | 3 |
| [`osmium-tool`](ports/osmium-tool/) | 1.19.1 | libosmium protozero boost zlib bzip2 expat lz4 nlohmann_json | boost bzip2 expat lz4 zlib | 7 |
| [`oss-greeter`](ports/oss-greeter/) | 1.0 | gtk3 gtk-layer-shell openpam | at-spi2-core cairo gdk-pixbuf gettext glib gtk-layer-shell gtk3 harfbuzz openpam pango zlib | 48 |
| [`oss-network-plugin`](ports/oss-network-plugin/) | 1.0 | gtk3 glib xfce4-panel | at-spi2-core cairo gdk-pixbuf gettext glib gtk3 harfbuzz libxfce4util pango xfce4-panel zlib | 54 |
| [`oss-software`](ports/oss-software/) | 1.0 | gtk3 glib json-glib | at-spi2-core cairo gdk-pixbuf gettext glib gtk3 harfbuzz json-glib pango zlib | 47 |
| [`p11-kit`](ports/p11-kit/) | 0.26.6 | libffi libtasn1 | libffi | 1 |
| [`paho.mqtt.c`](ports/paho.mqtt.c/) | 1.3.17 | openssl | openssl | 1 |
| [`paho.mqtt.cpp`](ports/paho.mqtt.cpp/) | 1.7.0 | paho.mqtt.c | openssl paho.mqtt.c | 2 |
| [`pandas`](ports/pandas/) | 3.1.2 | numpy python3-dateutil python3-tzdata | python3 | 16 |
| [`pango`](ports/pango/) | 1.58.3 | glib harfbuzz fribidi cairo fontconfig freetype libxft | cairo fontconfig freetype fribidi glib harfbuzz libx11 libxft libxrender | 28 |
| [`parole`](ports/parole/) | 4.20.1 | glib gtk3 dbus dbus-glib libxfce4util libxfce4ui xfconf gstreamer gst-plugins-base taglib libnotify | cairo dbus dbus-glib gdk-pixbuf gettext glib gst-plugins-base gstreamer gtk3 libnotify libxfce4ui libxfce4util taglib xfconf | 59 |
| [`pcl`](ports/pcl/) | 1.15.1 | boost eigen flann | boost flann lz4 | 7 |
| [`pdfio`](ports/pdfio/) | 1.6.7 | zlib libpng | libpng zlib | 2 |
| [`perfetto`](ports/perfetto/) | 60.0 | zlib sqlite zstd | sqlite zlib zstd | 3 |
| [`perl`](ports/perl/) | 5.44.0 | libxcrypt | libxcrypt | 1 |
| [`perl-net-ssleay`](ports/perl-net-ssleay/) | 2.00 | perl openssl zlib | openssl zlib | 2 |
| [`perl-xml-parser`](ports/perl-xml-parser/) | 2.61 | perl expat perl-file-sharedir-install | expat | 1 |
| [`picotool`](ports/picotool/) | 2.3.1 | libusb | libusb | 1 |
| [`pigz`](ports/pigz/) | 2.8 | zlib | zlib | 1 |
| [`pinentry`](ports/pinentry/) | 1.3.3 | libassuan libgpg-error ncurses libiconv | libassuan libgpg-error libiconv ncurses | 6 |
| [`pinocchio`](ports/pinocchio/) | 4.2.0 | eigen boost urdfdom urdfdom_headers console_bridge tinyxml2 coal octomap | boost coal octomap urdfdom | 12 |
| [`piper`](ports/piper/) | 1.9.3 | espeak-ng onnxruntime | espeak-ng onnxruntime | 4 |
| [`pistache`](ports/pistache/) | 0.4.26 | libevent rapidjson openssl | libevent openssl | 2 |
| [`pocl`](ports/pocl/) | 7.2 | llvm zlib zstd opencl-headers opencl-icd-loader | llvm opencl-icd-loader zlib zstd | 5 |
| [`poco`](ports/poco/) | 1.15.4 | openssl zlib pcre2 utf8proc expat | expat openssl pcre2 utf8proc zlib | 5 |
| [`poppler`](ports/poppler/) | 26.12.0 | freetype fontconfig cairo glib libjpeg-turbo libpng libtiff openjpeg lcms2 zlib harfbuzz | brotli cairo fontconfig freetype gettext glib harfbuzz lcms2 libiconv libjpeg-turbo libpng libtiff openjpeg zlib | 33 |
| [`postgresql`](ports/postgresql/) | 19.0 | openssl zlib lz4 zstd icu libxml2 libxslt readline libuuid | icu libuuid libxml2 libxslt lz4 openssl readline zlib zstd | 10 |
| [`pqiv`](ports/pqiv/) | 2.13.3 | glib gtk3 gdk-pixbuf cairo | at-spi2-core cairo gdk-pixbuf gettext glib gtk3 harfbuzz libx11 pango zlib | 46 |
| [`proj`](ports/proj/) | 9.9.1 | sqlite libtiff curl | curl libtiff sqlite | 19 |
| [`protobuf`](ports/protobuf/) | 37.1 | zlib abseil | abseil zlib | 2 |
| [`pv`](ports/pv/) | 1.12.7 | ncurses | ncurses | 1 |
| [`pygame`](ports/pygame/) | 2.6.1_git20251005 | python3 numpy sdl2 sdl2-image sdl2-ttf sdl2-mixer freetype libpng libjpeg-turbo | freetype libjpeg-turbo libpng sdl2 sdl2-image sdl2-mixer sdl2-ttf | 37 |
| [`python3`](ports/python3/) | 3.14.0 | zlib openssl libffi expat bzip2 xz sqlite ncurses readline gdbm zstd | bzip2 expat gdbm gettext libffi libuuid ncurses openssl readline sqlite xz zlib zstd | 15 |
| [`python3-cairo`](ports/python3-cairo/) | 1.29.2 | python3 cairo | cairo python3 | 31 |
| [`python3-cffi`](ports/python3-cffi/) | 2.1.1 | python3 libffi python3-cparser | libffi | 1 |
| [`python3-contourpy`](ports/python3-contourpy/) | 1.4.0 | numpy | python3 | 16 |
| [`python3-cryptography`](ports/python3-cryptography/) | 51.0.1 | python3 python3-maturin rust openssl python3-cffi | openssl | 1 |
| [`python3-dbus`](ports/python3-dbus/) | 1.5.1 | python3 dbus glib | dbus glib python3 | 19 |
| [`python3-gobject3`](ports/python3-gobject3/) | 3.58.2 | python3 glib libffi cairo python3-cairo glib-typelibs | cairo glib libffi python3 | 31 |
| [`python3-grpcio`](ports/python3-grpcio/) | 1.86.1 | python3 python3-typing-extensions zlib openssl c-ares re2 abseil | abseil c-ares openssl re2 zlib | 5 |
| [`python3-h5py`](ports/python3-h5py/) | 3.16.0 | python3 hdf5 numpy | hdf5 | 3 |
| [`python3-jaxlib`](ports/python3-jaxlib/) | 0.4.30 | python3 numpy c-ares | c-ares | 1 |
| [`python3-lxml`](ports/python3-lxml/) | 6.2.1 | python3 libxml2 libxslt zlib | libxml2 libxslt zlib | 3 |
| [`python3-lz4`](ports/python3-lz4/) | 4.4.5 | python3 lz4 | lz4 | 1 |
| [`python3-matplotlib`](ports/python3-matplotlib/) | 3.11.2 | numpy freetype libraqm qhull python3-contourpy python3-cycler python3-fonttools python3-kiwisolver python3-packaging python3-pillow python3-pyparsing python3-dateutil | freetype libraqm python3 qhull | 27 |
| [`python3-onnxruntime`](ports/python3-onnxruntime/) | 1.32.0 | python3 numpy zlib libiconv python3-packaging python3-protobuf | libiconv zlib | 2 |
| [`python3-opencv`](ports/python3-opencv/) | 4.14.0 | opencv python3 numpy | opencv python3 | 20 |
| [`python3-openvino`](ports/python3-openvino/) | 2026.5.1 | openvino python3 numpy pybind11 | onetbb openvino pugixml | 10 |
| [`python3-pillow`](ports/python3-pillow/) | 13.0.0 | python3 zlib libjpeg-turbo freetype libtiff libwebp lcms2 openjpeg libraqm | freetype lcms2 libjpeg-turbo libraqm libtiff libwebp openjpeg zlib | 24 |
| [`python3-psycopg-c`](ports/python3-psycopg-c/) | 3.3.11 | python3 postgresql | postgresql | 11 |
| [`python3-pyarrow`](ports/python3-pyarrow/) | 27.0.0 | python3 numpy arrow | arrow | 14 |
| [`python3-pycups`](ports/python3-pycups/) | 2.0.4 | python3 cups libiconv | cups libiconv | 9 |
| [`python3-pynacl`](ports/python3-pynacl/) | 1.6.2 | python3 libsodium python3-cffi | libsodium | 1 |
| [`python3-pyqt6`](ports/python3-pyqt6/) | 6.12.2 | python3 python3-pyqt6-sip qt6 | libxkbcommon python3 qt6 | 75 |
| [`python3-pyzmq`](ports/python3-pyzmq/) | 27.3.0 | python3 libzmq | libsodium libzmq | 2 |
| [`python3-qnx-apis`](ports/python3-qnx-apis/) | 0.0.1 | python3 numpy opencv python3-opencv | opencv | 5 |
| [`python3-scikit-learn`](ports/python3-scikit-learn/) | 1.10.0 | numpy openmp | openmp python3 | 17 |
| [`python3-scipy`](ports/python3-scipy/) | 1.18.1 | numpy openblas pythran pybind11 | openblas python3 | 17 |
| [`python3-sentencepiece`](ports/python3-sentencepiece/) | 0.2.3 | python3 sentencepiece protobuf abseil | abseil protobuf sentencepiece | 4 |
| [`python3-smbus`](ports/python3-smbus/) | 4.4 | python3 i2c-tools | i2c-tools | 1 |
| [`python3-tflite-runtime`](ports/python3-tflite-runtime/) | 2.22.1 | python3 numpy pybind11 | python3 | 16 |
| [`python3-tkinter`](ports/python3-tkinter/) | 3.14.0 | python3 tcl tk | tcl tk | 19 |
| [`python3-torchvision`](ports/python3-torchvision/) | 0.29.2 | python3-torch pytorch python3 numpy python3-pillow libpng libjpeg-turbo libwebp | libjpeg-turbo libpng libwebp | 4 |
| [`python3-turbohtml`](ports/python3-turbohtml/) | 1.19.0 | python3 | python3 | 16 |
| [`python3-uvloop`](ports/python3-uvloop/) | 0.24.0 | python3 libuv | libuv | 1 |
| [`python3-xxhash`](ports/python3-xxhash/) | 4.1.0 | python3 xxhash | xxhash | 1 |
| [`python3-zstandard`](ports/python3-zstandard/) | 0.26.0 | python3 zstd | zstd | 1 |
| [`pytorch`](ports/pytorch/) | 2.16.0 | python3 protobuf openblas | abseil openblas protobuf | 4 |
| [`qdirstat`](ports/qdirstat/) | 2.0.1 | qt6 zlib gettext | gettext qt6 zlib | 72 |
| [`qnx-flutter-wayland`](ports/qnx-flutter-wayland/) | 0.3 | flutter-engine wayland wayland-protocols libxkbcommon | flutter-engine libxkbcommon wayland | 6 |
| [`qpdf`](ports/qpdf/) | 12.4.4 | zlib libjpeg-turbo openssl | libjpeg-turbo openssl zlib | 3 |
| [`qpid-proton`](ports/qpid-proton/) | 0.41.1 | libuv openssl | jsoncpp libuv openssl opentelemetry-cpp | 21 |
| [`qt6`](ports/qt6/) | 6.8.1 | zlib libpng libjpeg-turbo freetype harfbuzz pcre2 openssl icu double-conversion ffmpeg fontconfig gstreamer gst-plugins-base gst-plugins-bad libtiff libwebp zstd wayland libxkbcommon postgresql mariadb-connector-c krb5 | brotli double-conversion ffmpeg fontconfig freetype glib gst-plugins-bad gst-plugins-base gstreamer harfbuzz icu krb5 libjpeg-turbo libpng libtiff libwebp libxkbcommon mariadb-connector-c openssl pcre2 postgresql zlib zstd | 71 |
| [`qt6-3d`](ports/qt6-3d/) | 6.8.1 | qt6 | libxkbcommon qt6 | 72 |
| [`qt6-datavis3d`](ports/qt6-datavis3d/) | 6.8.1 | qt6 | qt6 | 72 |
| [`qt6-graphs`](ports/qt6-graphs/) | 6.8.1 | qt6 | libxkbcommon qt6 | 72 |
| [`qt6-httpserver`](ports/qt6-httpserver/) | 6.8.1 | qt6 | qt6 | 72 |
| [`qt6-location`](ports/qt6-location/) | 6.8.1 | qt6 qt6-positioning | libxkbcommon qt6 qt6-positioning | 73 |
| [`qt6-lottie`](ports/qt6-lottie/) | 6.8.1 | qt6 | libxkbcommon qt6 | 72 |
| [`qt6-mqtt`](ports/qt6-mqtt/) | 6.8.1 | qt6 | qt6 | 72 |
| [`qt6-networkauth`](ports/qt6-networkauth/) | 6.8.1 | qt6 | qt6 | 72 |
| [`qt6-positioning`](ports/qt6-positioning/) | 6.8.1 | qt6 | libxkbcommon qt6 | 72 |
| [`qt6-quickeffectmaker`](ports/qt6-quickeffectmaker/) | 6.8.1 | qt6 | libxkbcommon qt6 | 72 |
| [`qt6-remoteobjects`](ports/qt6-remoteobjects/) | 6.8.1 | qt6 | qt6 | 72 |
| [`qt6-scxml`](ports/qt6-scxml/) | 6.8.1 | qt6 | libxkbcommon qt6 | 72 |
| [`qt6-sensors`](ports/qt6-sensors/) | 6.8.1 | qt6 | qt6 | 72 |
| [`qt6-wayland`](ports/qt6-wayland/) | 6.8.1 | qt6 wayland | libxkbcommon qt6 wayland | 72 |
| [`qt6-webchannel`](ports/qt6-webchannel/) | 6.8.1 | qt6 | qt6 | 72 |
| [`quake3`](ports/quake3/) | 1.36-git-20261226 | sdl2 | sdl2 | 2 |
| [`rabbitmq-c`](ports/rabbitmq-c/) | 0.18.2 | – | openssl | 1 |
| [`radare2`](ports/radare2/) | 6.2.6 | zlib lz4 xxhash | lz4 xxhash | 2 |
| [`raylib`](ports/raylib/) | 6.2 | sdl2 | sdl2 | 2 |
| [`re2`](ports/re2/) | 2026-12-08 | abseil | abseil | 1 |
| [`readline`](ports/readline/) | 8.3.001 | ncurses | ncurses | 1 |
| [`redis`](ports/redis/) | 8.12.2 | openssl | openssl | 1 |
| [`restbed`](ports/restbed/) | 5.0.0 | openssl asio | openssl | 1 |
| [`retroarch`](ports/retroarch/) | 1.15-git-20230408 | sdl2 freetype zlib fontconfig fribidi libass openssl | fontconfig freetype fribidi libass libxkbcommon openssl zlib | 23 |
| [`riegeli`](ports/riegeli/) | 0_git20261218 | abseil protobuf brotli zstd snappy xz zlib bzip2 lz4 highwayhash | abseil brotli bzip2 highwayhash lz4 protobuf snappy xz zlib zstd | 10 |
| [`rlwrap`](ports/rlwrap/) | 0.48 | readline ncurses | ncurses readline | 2 |
| [`rocksdb`](ports/rocksdb/) | 11.14.0 | lz4 zlib zstd | lz4 zlib zstd | 3 |
| [`ros2`](ports/ros2/) | jazzy | python3 numpy opencv curl lz4 fastcdr fastdds cyclonedds console_bridge libyaml yaml-cpp zstd benchmark tinyxml2 | benchmark console_bridge curl cyclonedds fastcdr fastdds lz4 opencv python3 sqlite tinyxml2 yaml-cpp zstd | 36 |
| [`ros2-jazzy-control`](ports/ros2-jazzy-control/) | 20260128 | ros2 eigen boost tinyxml2 fmt tl-expected curl openssl | console_bridge curl fastcdr fmt orocos-kdl python3 tinyxml2 | 28 |
| [`ros2-jazzy-moveit2`](ports/ros2-jazzy-moveit2/) | 20260128 | ros2 ros2-jazzy-control ompl ruckig fcl libccd octomap bullet3 osqp qhull assimp boost eigen tinyxml2 fmt | assimp boost bullet3 console_bridge fastcdr fcl fmt octomap ompl openssl orocos-kdl osqp python3 qhull ruckig tinyxml2 | 31 |
| [`ros2-jazzy-nav2`](ports/ros2-jazzy-nav2/) | 20260128 | ros2 ros2-jazzy-control boost eigen tinyxml2 geographiclib graphicsmagick xtensor xtl xsimd nanoflann nlohmann_json libzmq cppzmq sqlite libuuid ceres-solver suitesparse ompl glog opencv | ceres-solver console_bridge fastcdr geographiclib glog graphicsmagick libuuid libzmq ompl opencv orocos-kdl python3 sqlite tinyxml2 yaml-cpp | 54 |
| [`ros2-rviz`](ports/ros2-rviz/) | 14.1.24 | ros2 qt6 assimp freetype zlib eigen orocos-kdl | assimp console_bridge freetype orocos-kdl qt6 tinyxml2 yaml-cpp | 77 |
| [`rsync`](ports/rsync/) | 3.5.3 | zstd lz4 xxhash openssl | libiconv libidn2 lz4 openssl xxhash zstd | 9 |
| [`rtl-sdr`](ports/rtl-sdr/) | 2.0.3 | libusb | libusb | 1 |
| [`rubberband`](ports/rubberband/) | 4.0.0 | fftw libsamplerate libsndfile | fftw libsamplerate libsndfile | 7 |
| [`ruby`](ports/ruby/) | 3.4.13 | zlib openssl libyaml libffi gmp libxcrypt | gmp libffi libxcrypt libyaml openssl zlib | 6 |
| [`s2n-tls`](ports/s2n-tls/) | 1.7.17 | openssl | openssl | 1 |
| [`samba`](ports/samba/) | 4.25.4 | gnutls tdb libiconv icu zlib libxcrypt | gnutls icu libiconv libxcrypt readline tdb zlib | 19 |
| [`sane-airscan`](ports/sane-airscan/) | 0.99.38 | sane-backends avahi gnutls libxml2 libjpeg-turbo libpng libtiff | avahi gnutls libjpeg-turbo libpng libtiff libxml2 | 24 |
| [`sane-backends`](ports/sane-backends/) | 1.4.0 | libusb libjpeg-turbo libpng libtiff avahi curl libxml2 gettext libiconv zlib | avahi curl libjpeg-turbo libpng libtiff libusb libxml2 | 25 |
| [`sassc`](ports/sassc/) | 3.6.2 | libsass | libsass | 1 |
| [`screen`](ports/screen/) | 5.0.4 | ncurses libxcrypt | libxcrypt ncurses | 2 |
| [`sdformat`](ports/sdformat/) | 16.1.0 | gz-cmake gz-utils gz-math tinyxml2 urdfdom urdfdom_headers | gz-math gz-utils tinyxml2 urdfdom | 7 |
| [`sdl2`](ports/sdl2/) | 2.32.10 | libiconv | libiconv | 1 |
| [`sdl2-image`](ports/sdl2-image/) | 2.8.12 | sdl2 libpng libjpeg-turbo libtiff libwebp libavif libjxl | libavif libtiff libwebp sdl2 | 11 |
| [`sdl2-mixer`](ports/sdl2-mixer/) | 2.8.2 | sdl2 opusfile wavpack fluidsynth | fluidsynth opusfile sdl2 wavpack | 13 |
| [`sdl2-net`](ports/sdl2-net/) | 2.4.0 | sdl2 | sdl2 | 2 |
| [`sdl2-ttf`](ports/sdl2-ttf/) | 2.24.0 | sdl2 freetype harfbuzz | freetype harfbuzz sdl2 | 16 |
| [`sdl3`](ports/sdl3/) | 3.4.22 | libx11 libxext libxcursor libxi libxfixes libxrandr libxrender libxscrnsaver libxkbcommon libiconv libxtst | libiconv libx11 libxcursor libxext libxfixes libxi libxrandr libxrender libxscrnsaver libxtst | 13 |
| [`sdl3-image`](ports/sdl3-image/) | 3.4.10 | sdl3 libpng libjpeg-turbo libtiff libwebp libavif libjxl | libavif libjpeg-turbo libjxl libpng libtiff libwebp sdl3 zlib | 28 |
| [`sdl3-mixer`](ports/sdl3-mixer/) | 3.2.6 | sdl3 opusfile wavpack fluidsynth | fluidsynth opusfile sdl3 wavpack | 25 |
| [`sdl3-net`](ports/sdl3-net/) | 3.2.0 | sdl3 | sdl3 | 14 |
| [`sdl3-ttf`](ports/sdl3-ttf/) | 3.2.2 | sdl3 freetype harfbuzz | freetype harfbuzz sdl3 | 28 |
| [`sentencepiece`](ports/sentencepiece/) | 0.2.3 | protobuf abseil flatbuffers | abseil protobuf | 3 |
| [`shaderc`](ports/shaderc/) | 2026.5 | glslang spirv-tools spirv-headers | glslang spirv-tools | 2 |
| [`shared-mime-info`](ports/shared-mime-info/) | 2.4 | glib libxml2 | glib libxml2 | 9 |
| [`sherpa-onnx`](ports/sherpa-onnx/) | 2.0.4 | onnxruntime | onnxruntime | 3 |
| [`silkit-adapters-tap`](ports/silkit-adapters-tap/) | 1.2.1 | silkit | silkit | 1 |
| [`slurp`](ports/slurp/) | 1.5.0 | wayland wayland-protocols cairo libxkbcommon | cairo libxkbcommon wayland | 26 |
| [`socat`](ports/socat/) | 1.8.1.3 | openssl readline | openssl readline | 3 |
| [`soem`](ports/soem/) | 2.0.1 | libpcap | libpcap | 1 |
| [`sox`](ports/sox/) | 14.9.0.2 | lame gsm flac libogg libvorbis opus opusfile libsndfile wavpack libpng zlib file fftw speexdsp | fftw file flac gsm lame libogg libpng libsndfile libvorbis opus opusfile speexdsp wavpack zlib | 20 |
| [`spdlog`](ports/spdlog/) | 1.17.0 | fmt | fmt | 1 |
| [`speex`](ports/speex/) | 1.2.1 | libogg speexdsp | libogg speexdsp | 2 |
| [`sqlite`](ports/sqlite/) | 3.51.3 | zlib | zlib | 1 |
| [`srt`](ports/srt/) | 1.5.7 | openssl | openssl | 1 |
| [`sscep`](ports/sscep/) | 0.10.0 | openssl | openssl | 1 |
| [`stable-diffusion.cpp`](ports/stable-diffusion.cpp/) | 0_git20261227 | openssl | openssl | 1 |
| [`stress-ng`](ports/stress-ng/) | 0.22.03 | zlib | zlib | 1 |
| [`strongswan`](ports/strongswan/) | 6.2.0 | openssl | openssl | 1 |
| [`stunnel`](ports/stunnel/) | 5.83 | openssl | openssl | 1 |
| [`sudo`](ports/sudo/) | 1.9.17p2 | libxcrypt openssl zlib | libxcrypt openssl zlib | 3 |
| [`suitesparse`](ports/suitesparse/) | 7.14.1 | openblas | openblas | 1 |
| [`swaybg`](ports/swaybg/) | 1.2.2 | wayland wayland-protocols cairo gdk-pixbuf glib | cairo gdk-pixbuf glib wayland | 26 |
| [`swayidle`](ports/swayidle/) | 1.9.1 | wayland wayland-protocols | wayland | 2 |
| [`swaylock`](ports/swaylock/) | 1.8.6 | wayland wayland-protocols libxkbcommon cairo gdk-pixbuf openpam | cairo gdk-pixbuf glib libxkbcommon openpam wayland | 29 |
| [`swig`](ports/swig/) | 4.5.1 | pcre2 | pcre2 | 1 |
| [`sysbench`](ports/sysbench/) | 1.0.20-git-20250309 | luajit | luajit | 1 |
| [`taglib`](ports/taglib/) | 2.3.2 | zlib | zlib | 1 |
| [`tar`](ports/tar/) | 1.35 | libiconv | libiconv | 1 |
| [`tcl`](ports/tcl/) | 8.6.17 | zlib | zlib | 1 |
| [`tcpdump`](ports/tcpdump/) | 4.99.7 | libpcap | libpcap | 1 |
| [`tcpreplay`](ports/tcpreplay/) | 4.6.4 | libpcap | libpcap | 1 |
| [`tesseract`](ports/tesseract/) | 5.5.6 | leptonica libarchive libtiff | leptonica libarchive | 17 |
| [`texinfo`](ports/texinfo/) | 7.3 | ncurses | ncurses | 1 |
| [`tftp-hpa`](ports/tftp-hpa/) | 7.2 | readline ncurses | ncurses readline | 2 |
| [`thorvg`](ports/thorvg/) | 1.2.0 | libjpeg-turbo libpng zlib | libjpeg-turbo libpng | 3 |
| [`thrift`](ports/thrift/) | 0.25.0 | boost openssl zlib libevent | libevent openssl zlib | 3 |
| [`thunar`](ports/thunar/) | 4.20.11 | glib gtk3 libxfce4util libxfce4ui xfconf exo pango gdk-pixbuf libnotify libexif pcre2 xfce4-panel | at-spi2-core cairo exo gdk-pixbuf gettext glib gtk3 harfbuzz libexif libice libnotify libsm libx11 libxfce4ui libxfce4util pango pcre2 xfce4-panel xfconf zlib | 58 |
| [`tig`](ports/tig/) | 2.6.1 | ncurses readline pcre2 libiconv | libiconv ncurses pcre2 readline | 4 |
| [`tk`](ports/tk/) | 8.6.17 | tcl libx11 libxft fontconfig xorgproto zlib | fontconfig libx11 libxft tcl zlib | 18 |
| [`tmux`](ports/tmux/) | 3.8a | libevent ncurses | libevent ncurses | 3 |
| [`ttyplot`](ports/ttyplot/) | 1.9.1 | ncurses | ncurses | 1 |
| [`tumbler`](ports/tumbler/) | 4.20.2 | glib dbus gdk-pixbuf libgsf ffmpegthumbnailer libpng freetype libxfce4util curl gst-plugins-base gstreamer | cairo curl ffmpegthumbnailer freetype gdk-pixbuf gettext glib gst-plugins-base gstreamer libgsf libjpeg-turbo libpng libxfce4util poppler | 61 |
| [`unbound`](ports/unbound/) | 1.26.3 | openssl expat | expat openssl | 2 |
| [`up-core-api`](ports/up-core-api/) | 1.6.0-alpha.7 | protobuf | abseil protobuf | 3 |
| [`up-cpp`](ports/up-cpp/) | 1.0.1 | protobuf up-core-api | abseil protobuf up-core-api | 4 |
| [`up-transport-zenoh-cpp`](ports/up-transport-zenoh-cpp/) | 1.0.0-git-20250319 | zenoh-cpp zenoh-c up-cpp up-core-api protobuf spdlog | abseil fmt protobuf spdlog up-core-api up-cpp zenoh-c | 8 |
| [`urdfdom`](ports/urdfdom/) | 6.0.2 | urdfdom_headers console_bridge tinyxml2 | console_bridge tinyxml2 | 2 |
| [`usbmuxd`](ports/usbmuxd/) | 1.1.1 | libusb libplist libimobiledevice-glue libimobiledevice | libimobiledevice libplist libusb | 21 |
| [`usbutils`](ports/usbutils/) | 020 | libusb libiconv | libiconv libusb | 2 |
| [`uxplay`](ports/uxplay/) | 1.73.7 | openssl libplist gstreamer gst-plugins-base avahi dbus libx11 libxext libsm libice | avahi dbus gettext glib gst-plugins-base gstreamer libice libplist libsm libx11 libxext openssl | 28 |
| [`vala`](ports/vala/) | 0.56.19 | glib gettext | gettext glib | 8 |
| [`valkey`](ports/valkey/) | 9.2.2 | openssl | openssl | 1 |
| [`vim`](ports/vim/) | 9.2.1629 | ncurses libiconv libsodium | cairo gettext glib harfbuzz libcanberra libiconv libsodium ncurses pango pixman wayland zlib | 52 |
| [`virtualgl`](ports/virtualgl/) | 3.1.5 | libx11 libxext libjpeg-turbo | libjpeg-turbo libx11 libxext | 6 |
| [`vlc`](ports/vlc/) | 3.0.24 | bzip2 libiconv lz4 openssl xz zstd libbluray fluidsynth | fluidsynth libbluray libiconv xz | 21 |
| [`vsomeip`](ports/vsomeip/) | 3.8.0 | boost | boost | 5 |
| [`vte`](ports/vte/) | 0.78.7 | gtk3 gtk4 pcre2 fribidi icu glib gnutls lz4 | at-spi2-core cairo fribidi gdk-pixbuf gettext glib gnutls graphene gtk3 gtk4 icu lz4 pango pcre2 | 60 |
| [`vulkanscenegraph`](ports/vulkanscenegraph/) | 1.1.18 | glslang spirv-tools | glslang spirv-tools | 2 |
| [`w3m`](ports/w3m/) | 0.5.3+git20230121 | bdwgc ncurses openssl zlib | bdwgc ncurses openssl zlib | 4 |
| [`wavpack`](ports/wavpack/) | 5.9.0 | – | libiconv | 1 |
| [`wayland`](ports/wayland/) | 1.26.0 | libffi expat libxml2 | libffi | 1 |
| [`wayvnc`](ports/wayvnc/) | 0.10.2 | neatvnc aml wayland pixman libxkbcommon jansson libdrm-headers linux-headers-input-codes | aml jansson libxkbcommon neatvnc pixman wayland | 24 |
| [`webkitgtk`](ports/webkitgtk/) | 2.54.6 | gtk3 glib cairo fontconfig freetype libgcrypt libtasn1 harfbuzz icu libjpeg-turbo libepoxy libxml2 libpng sqlite zlib libwebp libxslt libsoup gstreamer gst-plugins-base hyphen woff2 libx11 wayland wayland-protocols libxkbcommon at-spi2-core gst-plugins-bad lcms2 libavif libjxl libsecret expat | at-spi2-core cairo expat fontconfig freetype gdk-pixbuf gettext glib gst-plugins-base gstreamer gtk3 harfbuzz hyphen icu lcms2 libavif libepoxy libgcrypt libgpg-error libjpeg-turbo libjxl libpng libsecret libsoup libtasn1 libwebp libxml2 libxslt pango sqlite zlib | 72 |
| [`webp-pixbuf-loader`](ports/webp-pixbuf-loader/) | 0.2.7 | glib gdk-pixbuf libwebp | gdk-pixbuf glib libwebp | 12 |
| [`webrtc-screencast`](ports/webrtc-screencast/) | 1.1 | webrtc wayland wlr-protocols libxkbcommon | libxkbcommon wayland | 5 |
| [`wget`](ports/wget/) | 1.25.0 | gnutls libidn2 zlib pcre2 libpsl | gnutls libiconv libpsl libunistring nettle pcre2 zlib | 17 |
| [`wireshark`](ports/wireshark/) | 5.0.1 | glib libgcrypt c-ares pcre2 libxml2 speexdsp libpcap zlib zstd lz4 snappy brotli nghttp2 nghttp3 xxhash lua gnutls libssh | brotli c-ares glib gnutls libgcrypt libpcap libssh libxml2 lua lz4 nghttp2 nghttp3 pcre2 snappy speexdsp xxhash zlib zstd | 31 |
| [`wl-clipboard`](ports/wl-clipboard/) | 2.3.0 | wayland wayland-protocols | wayland | 2 |
| [`wlr-randr`](ports/wlr-randr/) | 0.5.0 | wayland | wayland | 2 |
| [`wlroots`](ports/wlroots/) | 0.20.3 | wayland wayland-protocols pixman libxkbcommon lcms2 libdrm-headers linux-headers-input-codes | lcms2 libxkbcommon pixman wayland | 7 |
| [`woff2`](ports/woff2/) | 1.0.3 | brotli | brotli | 1 |
| [`wv`](ports/wv/) | 1.2.9 | glib libgsf zlib libpng | gettext glib libgsf libpng libxml2 zlib | 12 |
| [`wvkbd`](ports/wvkbd/) | 0.21.1 | wayland wayland-protocols libxkbcommon cairo pango linux-headers-input-codes | cairo gettext glib harfbuzz libxkbcommon pango wayland | 32 |
| [`xarchiver`](ports/xarchiver/) | 0.5.4.27 | glib gtk3 intltool gettext | at-spi2-core cairo gdk-pixbuf gettext glib gtk3 harfbuzz pango zlib | 46 |
| [`xcb-imdkit`](ports/xcb-imdkit/) | 1.0.11 | libxcb xcb-util xcb-util-keysyms extra-cmake-modules | libxcb xcb-util | 4 |
| [`xcb-util`](ports/xcb-util/) | 0.4.1 | libxcb | libxcb | 3 |
| [`xcb-util-keysyms`](ports/xcb-util-keysyms/) | 0.4.1 | libxcb xorgproto | libxcb | 3 |
| [`xcb-util-wm`](ports/xcb-util-wm/) | 0.4.2 | libxcb | libxcb | 3 |
| [`xdg-desktop-portal`](ports/xdg-desktop-portal/) | 1.22.2 | glib json-glib gdk-pixbuf gstreamer gst-plugins-base dbus gettext | gdk-pixbuf gettext glib gst-plugins-base gstreamer json-glib | 19 |
| [`xdg-desktop-portal-gtk`](ports/xdg-desktop-portal-gtk/) | 1.15.3 | xdg-desktop-portal glib gtk3 gsettings-desktop-schemas fontconfig dbus gettext | fontconfig gdk-pixbuf gettext glib gtk3 | 46 |
| [`xdg-user-dirs`](ports/xdg-user-dirs/) | 0.20 | gettext libiconv | gettext libiconv | 4 |
| [`xfce4-alsa-plugin`](ports/xfce4-alsa-plugin/) | 0.4.0 | gtk3 xfce4-panel | gettext glib gtk3 xfce4-panel | 54 |
| [`xfce4-appfinder`](ports/xfce4-appfinder/) | 4.20.0 | glib gtk3 libxfce4util libxfce4ui xfconf garcon | cairo garcon gdk-pixbuf glib gtk3 libxfce4ui libxfce4util xfconf | 50 |
| [`xfce4-cpugraph-plugin`](ports/xfce4-cpugraph-plugin/) | 1.3.1 | glib gtk3 libxfce4util libxfce4ui xfconf xfce4-panel | cairo gettext glib gtk3 libxfce4ui libxfce4util xfce4-panel xfconf | 54 |
| [`xfce4-dev-tools`](ports/xfce4-dev-tools/) | 4.21.4 | glib | glib | 8 |
| [`xfce4-genmon-plugin`](ports/xfce4-genmon-plugin/) | 4.3.1 | glib gtk3 libxfce4util libxfce4ui xfconf xfce4-panel | glib gtk3 libxfce4ui libxfce4util pango xfce4-panel xfconf | 54 |
| [`xfce4-notifyd`](ports/xfce4-notifyd/) | 0.9.7 | glib gtk3 libxfce4util libxfce4ui xfconf xfce4-panel libnotify sqlite gtk-layer-shell wayland libcanberra | at-spi2-core cairo gdk-pixbuf gettext glib gtk-layer-shell gtk3 libcanberra libnotify libxfce4ui libxfce4util sqlite xfce4-panel xfconf | 61 |
| [`xfce4-panel`](ports/xfce4-panel/) | 4.20.9 | glib gtk3 libxfce4util libxfce4ui xfconf garcon exo libxfce4windowing gtk-layer-shell wayland wayland-protocols | at-spi2-core cairo exo garcon gdk-pixbuf gettext glib gtk-layer-shell gtk3 libxfce4ui libxfce4util libxfce4windowing pango wayland xfconf | 53 |
| [`xfce4-screenshooter`](ports/xfce4-screenshooter/) | 1.11.4 | glib gtk3 libxfce4util libxfce4ui xfconf xfce4-panel exo gtk-layer-shell wayland wayland-protocols | cairo exo gdk-pixbuf glib gtk-layer-shell gtk3 libxfce4ui libxfce4util pango wayland xfce4-panel xfconf | 54 |
| [`xfce4-session`](ports/xfce4-session/) | 4.20.5 | glib gtk3 libxfce4util libxfce4ui xfconf libxfce4windowing gtk-layer-shell | at-spi2-core cairo gdk-pixbuf gettext glib gtk-layer-shell gtk3 harfbuzz libxfce4ui libxfce4util libxfce4windowing pango xfconf zlib | 51 |
| [`xfce4-settings`](ports/xfce4-settings/) | 4.20.5 | glib gtk3 libxfce4util libxfce4ui xfconf garcon exo libxfce4windowing gtk-layer-shell | at-spi2-core cairo exo garcon gdk-pixbuf gettext glib gtk-layer-shell gtk3 libxfce4ui libxfce4util pango wayland xfconf | 52 |
| [`xfce4-taskmanager`](ports/xfce4-taskmanager/) | 1.6.1 | glib gtk3 cairo libxmu libxfce4util libxfce4ui xfconf | cairo gettext glib gtk3 libxfce4ui libxfce4util xfconf | 49 |
| [`xfce4-terminal`](ports/xfce4-terminal/) | 1.1.5 | glib gtk3 libxfce4util libxfce4ui xfconf vte pcre2 gtk-layer-shell | at-spi2-core cairo gdk-pixbuf glib gtk-layer-shell gtk3 libutempter libxfce4ui libxfce4util pango pcre2 vte xfconf | 66 |
| [`xfconf`](ports/xfconf/) | 4.20.0 | glib libxfce4util dbus | gettext glib libxfce4util | 9 |
| [`xfdesktop`](ports/xfdesktop/) | 4.20.3 | glib gtk3 libxfce4util libxfce4ui xfconf exo garcon libxfce4windowing thunar libnotify libyaml gtk-layer-shell wayland | cairo exo garcon gdk-pixbuf gettext glib gtk-layer-shell gtk3 libnotify libxfce4ui libxfce4util libxfce4windowing libyaml pango thunar xfconf | 60 |
| [`xkbcomp`](ports/xkbcomp/) | 1.5.0 | libx11 libxkbfile xorgproto | libx11 libxkbfile | 5 |
| [`xmlada`](ports/xmlada/) | 26.0.0 | gnat-runtime gprbuild | gnat-runtime | 1 |
| [`xnnpack`](ports/xnnpack/) | 0-git-20260909 | cpuinfo pthreadpool fxdiv | pthreadpool | 1 |
| [`xsltproc`](ports/xsltproc/) | 1.1.45 | libxslt libxml2 | libxml2 libxslt | 3 |
| [`xterm`](ports/xterm/) | 415 | libx11 libxt libxmu libxaw libxpm libxft libxext libxrender libxinerama libice libsm fontconfig freetype ncurses xorgproto | fontconfig freetype libice libx11 libxaw libxext libxft libxinerama libxmu libxpm libxt ncurses | 25 |
| [`xwayland`](ports/xwayland/) | 26.1.0 | wayland wayland-protocols pixman xorgproto xtrans libxau libxdmcp libxfont2 libxkbfile libxcvt libxshmfence libdrm-headers linux-headers-input-codes libmd xkbcomp xkeyboard-config font-util | libmd libxau libxcvt libxfont2 pixman wayland | 13 |
| [`yara`](ports/yara/) | 4.6.0 | openssl jansson file | file jansson openssl | 7 |
| [`yubico-c-client`](ports/yubico-c-client/) | 2.15 | curl | curl | 14 |
| [`zenity`](ports/zenity/) | 4.2.2 | glib gtk4 libadwaita | gettext glib gtk4 libadwaita pango | 52 |
| [`zsh`](ports/zsh/) | 5.9.2 | ncurses pcre2 libiconv | libiconv ncurses | 2 |

## Consistency

| Component | Run-time dependency not declared in DEPS | Unresolved soname | Linked by the -dev name |
|---|---|---|---|
| [`abiword`](ports/abiword/) | goffice | – | – |
| [`avrdude`](ports/avrdude/) | – | libelf.so.1 | – |
| [`binutils`](ports/binutils/) | flex | – | – |
| [`ceres-solver`](ports/ceres-solver/) | metis | – | – |
| [`cmake`](ports/cmake/) | libiconv | – | – |
| [`curl`](ports/curl/) | libidn2 | – | – |
| [`enca`](ports/enca/) | libiconv | – | – |
| [`exiv2`](ports/exiv2/) | libiconv | – | – |
| [`fontconfig`](ports/fontconfig/) | gettext | – | – |
| [`freerdp`](ports/freerdp/) | icu libice libsm uriparser | – | – |
| [`gnutls`](ports/gnutls/) | unbound | – | – |
| [`goffice`](ports/goffice/) | libspectre | – | – |
| [`graphicsmagick`](ports/graphicsmagick/) | libheif | – | – |
| [`gtsam`](ports/gtsam/) | suitesparse | – | – |
| [`gz-rendering`](ports/gz-rendering/) | – | libEGL_mesa.so.1 libGLESv2_mesa.so.2 | – |
| [`hidapi`](ports/hidapi/) | libiconv | – | – |
| [`libarchive`](ports/libarchive/) | libb2 | – | – |
| [`libass`](ports/libass/) | libunibreak | – | – |
| [`libdatrie`](ports/libdatrie/) | libiconv | – | – |
| [`libheif`](ports/libheif/) | x264 | – | – |
| [`libical`](ports/libical/) | icu | – | – |
| [`libunistring`](ports/libunistring/) | libiconv | – | – |
| [`libvncserver`](ports/libvncserver/) | cyrus-sasl | – | – |
| [`lighttpd`](ports/lighttpd/) | libxcrypt | – | – |
| [`llama.cpp`](ports/llama.cpp/) | openssl | – | – |
| [`mesa`](ports/mesa/) | spirv-tools | – | – |
| [`mosh`](ports/mosh/) | libutempter | – | – |
| [`mosquitto`](ports/mosquitto/) | libedit libmicrohttpd sqlite | – | – |
| [`nats-c`](ports/nats-c/) | openssl | – | – |
| [`ogre-next`](ports/ogre-next/) | – | libEGL_mesa.so.1 | – |
| [`onnxruntime`](ports/onnxruntime/) | libiconv | – | – |
| [`opencv`](ports/opencv/) | libavif | – | – |
| [`openldap`](ports/openldap/) | libuuid | – | – |
| [`openssh`](ports/openssh/) | libmd | – | – |
| [`python3`](ports/python3/) | libuuid | – | – |
| [`python3-torch`](ports/python3-torch/) | – | libc10.so libtorch.so libtorch_cpu.so | – |
| [`python3-torchaudio`](ports/python3-torchaudio/) | – | libc10.so libtorch.so libtorch_cpu.so | – |
| [`python3-torchvision`](ports/python3-torchvision/) | – | libc10.so libtorch.so libtorch_cpu.so | – |
| [`qpid-proton`](ports/qpid-proton/) | jsoncpp opentelemetry-cpp | – | – |
| [`rabbitmq-c`](ports/rabbitmq-c/) | openssl | – | – |
| [`retroarch`](ports/retroarch/) | libxkbcommon | – | – |
| [`ros2-jazzy-control`](ports/ros2-jazzy-control/) | orocos-kdl | libaction_msgs__rosidl_generator_c.so libaction_msgs__rosidl_typesupport_c.so libaction_msgs__rosidl_typesupport_cpp.so libaction_msgs__rosidl_typesupport_fastrtps_c.so libaction_msgs__rosidl_typesupport_introspection_c.so libament_index_cpp.so libbuiltin_interfaces__rosidl_generator_c.so libbuiltin_interfaces__rosidl_generator_py.so libbuiltin_interfaces__rosidl_typesupport_c.so libbuiltin_interfaces__rosidl_typesupport_fastrtps_c.so libbuiltin_interfaces__rosidl_typesupport_fastrtps_cpp.so libbuiltin_interfaces__rosidl_typesupport_introspection_c.so libbuiltin_interfaces__rosidl_typesupport_introspection_cpp.so libclass_loader.so libdiagnostic_msgs__rosidl_typesupport_cpp.so libgeometry_msgs__rosidl_generator_c.so libgeometry_msgs__rosidl_generator_py.so libgeometry_msgs__rosidl_typesupport_c.so libgeometry_msgs__rosidl_typesupport_cpp.so libgeometry_msgs__rosidl_typesupport_fastrtps_c.so libgeometry_msgs__rosidl_typesupport_fastrtps_cpp.so libgeometry_msgs__rosidl_typesupport_introspection_c.so libgeometry_msgs__rosidl_typesupport_introspection_cpp.so libkdl_parser.so liblibstatistics_collector.so liblifecycle_msgs__rosidl_generator_c.so liblifecycle_msgs__rosidl_generator_py.so liblifecycle_msgs__rosidl_typesupport_c.so liblifecycle_msgs__rosidl_typesupport_fastrtps_c.so liblifecycle_msgs__rosidl_typesupport_fastrtps_cpp.so liblifecycle_msgs__rosidl_typesupport_introspection_c.so liblifecycle_msgs__rosidl_typesupport_introspection_cpp.so libnav_msgs__rosidl_typesupport_cpp.so librcl.so librcl_action.so librcl_interfaces__rosidl_typesupport_cpp.so librclcpp.so librclcpp_action.so librclcpp_lifecycle.so librcpputils.so librcutils.so librmw.so librosidl_dynamic_typesupport.so librosidl_runtime_c.so librosidl_typesupport_c.so librosidl_typesupport_cpp.so librosidl_typesupport_fastrtps_c.so librosidl_typesupport_fastrtps_cpp.so librosidl_typesupport_introspection_c.so librosidl_typesupport_introspection_cpp.so libsensor_msgs__rosidl_generator_c.so libsensor_msgs__rosidl_generator_py.so libsensor_msgs__rosidl_typesupport_c.so libsensor_msgs__rosidl_typesupport_cpp.so libsensor_msgs__rosidl_typesupport_fastrtps_c.so libsensor_msgs__rosidl_typesupport_fastrtps_cpp.so libsensor_msgs__rosidl_typesupport_introspection_c.so libsensor_msgs__rosidl_typesupport_introspection_cpp.so libservice_msgs__rosidl_generator_c.so libservice_msgs__rosidl_generator_py.so libservice_msgs__rosidl_typesupport_c.so libservice_msgs__rosidl_typesupport_fastrtps_c.so libservice_msgs__rosidl_typesupport_fastrtps_cpp.so libservice_msgs__rosidl_typesupport_introspection_c.so libservice_msgs__rosidl_typesupport_introspection_cpp.so libstatistics_msgs__rosidl_typesupport_cpp.so libstd_msgs__rosidl_generator_c.so libstd_msgs__rosidl_generator_py.so libstd_msgs__rosidl_typesupport_c.so libstd_msgs__rosidl_typesupport_cpp.so libstd_msgs__rosidl_typesupport_fastrtps_c.so libstd_msgs__rosidl_typesupport_fastrtps_cpp.so libstd_msgs__rosidl_typesupport_introspection_c.so libstd_msgs__rosidl_typesupport_introspection_cpp.so libstd_srvs__rosidl_typesupport_cpp.so libtf2.so libtf2_eigen_kdl.so libtf2_msgs__rosidl_typesupport_cpp.so libtf2_ros.so libtrajectory_msgs__rosidl_generator_c.so libtrajectory_msgs__rosidl_generator_py.so libtrajectory_msgs__rosidl_typesupport_c.so libtrajectory_msgs__rosidl_typesupport_cpp.so libtrajectory_msgs__rosidl_typesupport_fastrtps_c.so libtrajectory_msgs__rosidl_typesupport_fastrtps_cpp.so libtrajectory_msgs__rosidl_typesupport_introspection_c.so libtrajectory_msgs__rosidl_typesupport_introspection_cpp.so libunique_identifier_msgs__rosidl_generator_c.so libunique_identifier_msgs__rosidl_generator_py.so libunique_identifier_msgs__rosidl_typesupport_c.so libunique_identifier_msgs__rosidl_typesupport_fastrtps_c.so libunique_identifier_msgs__rosidl_typesupport_fastrtps_cpp.so libunique_identifier_msgs__rosidl_typesupport_introspection_c.so libunique_identifier_msgs__rosidl_typesupport_introspection_cpp.so liburdf.so | – |
| [`ros2-jazzy-moveit2`](ports/ros2-jazzy-moveit2/) | orocos-kdl | libaction_msgs__rosidl_generator_c.so libaction_msgs__rosidl_typesupport_c.so libaction_msgs__rosidl_typesupport_cpp.so libaction_msgs__rosidl_typesupport_fastrtps_c.so libaction_msgs__rosidl_typesupport_introspection_c.so libament_index_cpp.so libbackward.so libbuiltin_interfaces__rosidl_generator_c.so libbuiltin_interfaces__rosidl_generator_py.so libbuiltin_interfaces__rosidl_typesupport_c.so libbuiltin_interfaces__rosidl_typesupport_fastrtps_c.so libbuiltin_interfaces__rosidl_typesupport_fastrtps_cpp.so libbuiltin_interfaces__rosidl_typesupport_introspection_c.so libbuiltin_interfaces__rosidl_typesupport_introspection_cpp.so libclass_loader.so libcontrol_msgs__rosidl_typesupport_cpp.so libcontroller_manager_msgs__rosidl_typesupport_cpp.so libgeometry_msgs__rosidl_generator_c.so libgeometry_msgs__rosidl_generator_py.so libgeometry_msgs__rosidl_typesupport_c.so libgeometry_msgs__rosidl_typesupport_cpp.so libgeometry_msgs__rosidl_typesupport_fastrtps_c.so libgeometry_msgs__rosidl_typesupport_fastrtps_cpp.so libgeometry_msgs__rosidl_typesupport_introspection_c.so libgeometry_msgs__rosidl_typesupport_introspection_cpp.so libkdl_parser.so liblibstatistics_collector.so librcl.so librcl_action.so librclcpp.so librclcpp_action.so librcpputils.so librcutils.so librealtime_tools.so libresource_retriever.so librmw.so librmw_implementation.so librosidl_dynamic_typesupport.so librosidl_runtime_c.so librosidl_typesupport_c.so librosidl_typesupport_cpp.so librosidl_typesupport_fastrtps_c.so librosidl_typesupport_fastrtps_cpp.so librosidl_typesupport_introspection_c.so librosidl_typesupport_introspection_cpp.so librsl.so libsensor_msgs__rosidl_generator_c.so libsensor_msgs__rosidl_generator_py.so libsensor_msgs__rosidl_typesupport_c.so libsensor_msgs__rosidl_typesupport_cpp.so libsensor_msgs__rosidl_typesupport_fastrtps_c.so libsensor_msgs__rosidl_typesupport_fastrtps_cpp.so libsensor_msgs__rosidl_typesupport_introspection_c.so libsensor_msgs__rosidl_typesupport_introspection_cpp.so libservice_msgs__rosidl_generator_c.so libservice_msgs__rosidl_generator_py.so libservice_msgs__rosidl_typesupport_c.so libservice_msgs__rosidl_typesupport_fastrtps_c.so libservice_msgs__rosidl_typesupport_fastrtps_cpp.so libservice_msgs__rosidl_typesupport_introspection_c.so libservice_msgs__rosidl_typesupport_introspection_cpp.so libshape_msgs__rosidl_generator_c.so libshape_msgs__rosidl_generator_py.so libshape_msgs__rosidl_typesupport_c.so libshape_msgs__rosidl_typesupport_fastrtps_c.so libshape_msgs__rosidl_typesupport_fastrtps_cpp.so libshape_msgs__rosidl_typesupport_introspection_c.so libshape_msgs__rosidl_typesupport_introspection_cpp.so libstatistics_msgs__rosidl_typesupport_cpp.so libstd_msgs__rosidl_generator_c.so libstd_msgs__rosidl_generator_py.so libstd_msgs__rosidl_typesupport_c.so libstd_msgs__rosidl_typesupport_cpp.so libstd_msgs__rosidl_typesupport_fastrtps_c.so libstd_msgs__rosidl_typesupport_fastrtps_cpp.so libstd_msgs__rosidl_typesupport_introspection_c.so libstd_msgs__rosidl_typesupport_introspection_cpp.so libstd_srvs__rosidl_typesupport_cpp.so libtf2.so libtf2_eigen_kdl.so libtf2_msgs__rosidl_typesupport_cpp.so libtf2_ros.so libtrajectory_msgs__rosidl_generator_c.so libtrajectory_msgs__rosidl_generator_py.so libtrajectory_msgs__rosidl_typesupport_c.so libtrajectory_msgs__rosidl_typesupport_cpp.so libtrajectory_msgs__rosidl_typesupport_fastrtps_c.so libtrajectory_msgs__rosidl_typesupport_fastrtps_cpp.so libtrajectory_msgs__rosidl_typesupport_introspection_c.so libtrajectory_msgs__rosidl_typesupport_introspection_cpp.so libunique_identifier_msgs__rosidl_generator_c.so libunique_identifier_msgs__rosidl_generator_py.so libunique_identifier_msgs__rosidl_typesupport_c.so libunique_identifier_msgs__rosidl_typesupport_fastrtps_c.so libunique_identifier_msgs__rosidl_typesupport_fastrtps_cpp.so libunique_identifier_msgs__rosidl_typesupport_introspection_c.so libunique_identifier_msgs__rosidl_typesupport_introspection_cpp.so liburdf.so liburdfdom_world.so.4.0 libvisualization_msgs__rosidl_typesupport_cpp.so | – |
| [`ros2-jazzy-nav2`](ports/ros2-jazzy-nav2/) | orocos-kdl | libaction_msgs__rosidl_generator_c.so libaction_msgs__rosidl_typesupport_c.so libaction_msgs__rosidl_typesupport_cpp.so libaction_msgs__rosidl_typesupport_fastrtps_c.so libaction_msgs__rosidl_typesupport_introspection_c.so libament_index_cpp.so libbackward.so libbuiltin_interfaces__rosidl_generator_c.so libbuiltin_interfaces__rosidl_generator_py.so libbuiltin_interfaces__rosidl_typesupport_c.so libbuiltin_interfaces__rosidl_typesupport_fastrtps_c.so libbuiltin_interfaces__rosidl_typesupport_fastrtps_cpp.so libbuiltin_interfaces__rosidl_typesupport_introspection_c.so libbuiltin_interfaces__rosidl_typesupport_introspection_cpp.so libclass_loader.so libcv_bridge.so libdiagnostic_msgs__rosidl_generator_c.so libdiagnostic_msgs__rosidl_typesupport_c.so libdiagnostic_msgs__rosidl_typesupport_fastrtps_c.so libdiagnostic_msgs__rosidl_typesupport_introspection_c.so libdiagnostic_updater.so libgeometry_msgs__rosidl_generator_c.so libgeometry_msgs__rosidl_generator_py.so libgeometry_msgs__rosidl_typesupport_c.so libgeometry_msgs__rosidl_typesupport_cpp.so libgeometry_msgs__rosidl_typesupport_fastrtps_c.so libgeometry_msgs__rosidl_typesupport_fastrtps_cpp.so libgeometry_msgs__rosidl_typesupport_introspection_c.so libgeometry_msgs__rosidl_typesupport_introspection_cpp.so liblaser_geometry.so liblibstatistics_collector.so liblifecycle_msgs__rosidl_typesupport_cpp.so libmap_msgs__rosidl_typesupport_cpp.so libmessage_filters.so libnav_msgs__rosidl_generator_c.so libnav_msgs__rosidl_generator_py.so libnav_msgs__rosidl_typesupport_c.so libnav_msgs__rosidl_typesupport_cpp.so libnav_msgs__rosidl_typesupport_fastrtps_c.so libnav_msgs__rosidl_typesupport_fastrtps_cpp.so libnav_msgs__rosidl_typesupport_introspection_c.so libnav_msgs__rosidl_typesupport_introspection_cpp.so librcl.so librcl_action.so librcl_interfaces__rosidl_typesupport_cpp.so librclcpp.so librclcpp_action.so librclcpp_lifecycle.so librcpputils.so librcutils.so librmw.so librosidl_dynamic_typesupport.so librosidl_runtime_c.so librosidl_typesupport_c.so librosidl_typesupport_cpp.so librosidl_typesupport_fastrtps_c.so librosidl_typesupport_fastrtps_cpp.so librosidl_typesupport_introspection_c.so librosidl_typesupport_introspection_cpp.so libsensor_msgs__rosidl_typesupport_cpp.so libservice_msgs__rosidl_generator_c.so libservice_msgs__rosidl_generator_py.so libservice_msgs__rosidl_typesupport_c.so libservice_msgs__rosidl_typesupport_fastrtps_c.so libservice_msgs__rosidl_typesupport_fastrtps_cpp.so libservice_msgs__rosidl_typesupport_introspection_c.so libservice_msgs__rosidl_typesupport_introspection_cpp.so libstatistics_msgs__rosidl_typesupport_cpp.so libstd_msgs__rosidl_generator_c.so libstd_msgs__rosidl_generator_py.so libstd_msgs__rosidl_typesupport_c.so libstd_msgs__rosidl_typesupport_cpp.so libstd_msgs__rosidl_typesupport_fastrtps_c.so libstd_msgs__rosidl_typesupport_fastrtps_cpp.so libstd_msgs__rosidl_typesupport_introspection_c.so libstd_msgs__rosidl_typesupport_introspection_cpp.so libstd_srvs__rosidl_typesupport_cpp.so libtf2.so libtf2_msgs__rosidl_typesupport_cpp.so libtf2_ros.so libunique_identifier_msgs__rosidl_generator_c.so libunique_identifier_msgs__rosidl_generator_py.so libunique_identifier_msgs__rosidl_typesupport_c.so libunique_identifier_msgs__rosidl_typesupport_fastrtps_c.so libunique_identifier_msgs__rosidl_typesupport_fastrtps_cpp.so libunique_identifier_msgs__rosidl_typesupport_introspection_c.so libunique_identifier_msgs__rosidl_typesupport_introspection_cpp.so libvisualization_msgs__rosidl_typesupport_cpp.so | – |
| [`ros2-rviz`](ports/ros2-rviz/) | – | libament_index_cpp.so libclass_loader.so libgeometry_msgs__rosidl_typesupport_cpp.so libimage_transport.so liblaser_geometry.so liblibstatistics_collector.so libmap_msgs__rosidl_typesupport_cpp.so libmessage_filters.so libnav_msgs__rosidl_typesupport_cpp.so libpoint_cloud_transport.so librcl.so librclcpp.so librcpputils.so librcutils.so libresource_retriever.so librmw.so libsensor_msgs__rosidl_typesupport_cpp.so libstatistics_msgs__rosidl_typesupport_cpp.so libstd_msgs__rosidl_typesupport_cpp.so libstd_srvs__rosidl_typesupport_cpp.so libtf2.so libtf2_msgs__rosidl_typesupport_cpp.so libtf2_ros.so liburdf.so libvisualization_msgs__rosidl_typesupport_cpp.so | – |
| [`rsync`](ports/rsync/) | libiconv libidn2 | – | – |
| [`samba`](ports/samba/) | readline | – | – |
| [`thunar`](ports/thunar/) | libice libsm | – | – |
| [`tumbler`](ports/tumbler/) | cairo poppler | – | – |
| [`vim`](ports/vim/) | cairo gettext glib harfbuzz libcanberra pango pixman wayland zlib | – | – |
| [`wavpack`](ports/wavpack/) | libiconv | – | – |
| [`xfce4-terminal`](ports/xfce4-terminal/) | libutempter | – | – |

## Blocked

1 components tried and not buildable for QNX as things stand (`STATUS=blocked`; each recipe's comment says what stops it): [`weston`](ports/weston/)

## Not classified

No install manifest (not built in this tree): [`gnat-cross`](ports/gnat-cross/), [`go-cross`](ports/go-cross/), [`hailo8-pcie-driver`](ports/hailo8-pcie-driver/)

---
<sub>Generated by <code>scripts/gen-dependency-index</code>. Edit recipes, not this file.</sub>
