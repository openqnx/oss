# fcitx5 5.1.25

> Input method framework: daemon, libraries, keyboard engine, Wayland and X11 (XIM) front ends, candidate window

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/fcitx/fcitx5.git (tag `5.1.25`) |
| Build system | CMake |
| QNX patches | 8 |
| Build dependencies | [`extra-cmake-modules`](../extra-cmake-modules/) [`libuv`](../libuv/) [`dbus`](../dbus/) [`expat`](../expat/) [`zlib`](../zlib/) [`libuuid`](../libuuid/) [`gettext`](../gettext/) [`libxkbcommon`](../libxkbcommon/) [`iso-codes`](../iso-codes/) [`xkeyboard-config`](../xkeyboard-config/) [`nlohmann_json`](../nlohmann_json/) [`cairo`](../cairo/) [`pango`](../pango/) [`gdk-pixbuf`](../gdk-pixbuf/) [`librsvg`](../librsvg/) [`glib`](../glib/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`enchant`](../enchant/) [`libxcb`](../libxcb/) [`xcb-util`](../xcb-util/) [`xcb-util-keysyms`](../xcb-util-keysyms/) [`xcb-util-wm`](../xcb-util-wm/) [`xcb-imdkit`](../xcb-imdkit/) [`libxkbcommon-x11`](../libxkbcommon-x11/) [`libxkbfile`](../libxkbfile/) |
| Run-time dependencies | [`cairo`](../cairo/) [`dbus`](../dbus/) [`enchant`](../enchant/) [`expat`](../expat/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`librsvg`](../librsvg/) [`libuuid`](../libuuid/) [`libuv`](../libuv/) [`libxcb`](../libxcb/) [`libxkbcommon`](../libxkbcommon/) [`libxkbcommon-x11`](../libxkbcommon-x11/) [`libxkbfile`](../libxkbfile/) [`pango`](../pango/) [`wayland`](../wayland/) [`xcb-imdkit`](../xcb-imdkit/) [`xcb-util`](../xcb-util/) [`xcb-util-keysyms`](../xcb-util-keysyms/) [`xcb-util-wm`](../xcb-util-wm/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_fcitx5`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `fcitx5` (programs, shared libraries, run-time data) and `fcitx5-dev` (headers, pkg-config/CMake files, static libraries; needs `fcitx5`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`fcitx5`](https://openqnx.github.io/oss/package/x86_64/fcitx5.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/fcitx5.html)) · [`fcitx5-dev`](https://openqnx.github.io/oss/package/x86_64/fcitx5-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/fcitx5-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add fcitx5` (dependencies come along); one version: `apk add fcitx5=<version>` | `apk del fcitx5` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install fcitx5` (dependencies first) | `oss-get remove fcitx5` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`fcitx5-dev` the same way, by its own name (`apk add fcitx5-dev`, `oss-get install fcitx5-dev`, by hand with its own file and list `fcitx5-dev.list`); remove it before `fcitx5`, which it needs.

```sh
# on the QNX target, as root
apk add fcitx5 fcitx5-dev
apk add qnx-test-fcitx5 && /usr/local/bin/qnx-port-tests/test_fcitx5    # its on-target test, from tests-8.0.6-<arch>
apk del fcitx5 fcitx5-dev qnx-test-fcitx5
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/fcitx5.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/fcitx5.list
rm var/lib/manual/fcitx5.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild fcitx5` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (63 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild extra-cmake-modules libuv dbus expat zlib libuuid gettext libxkbcommon iso-codes xkeyboard-config nlohmann_json cairo pango gdk-pixbuf librsvg glib wayland wayland-protocols enchant libxcb xcb-util xcb-util-keysyms xcb-util-wm xcb-imdkit libxkbcommon-x11 libxkbfile
```

<details><summary>Full build chain (63)</summary>

[`aspell`](../aspell/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`cairo`](../cairo/) [`dbus`](../dbus/) [`enchant`](../enchant/) [`expat`](../expat/) [`extra-cmake-modules`](../extra-cmake-modules/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdbm`](../gdbm/) [`gdk-pixbuf`](../gdk-pixbuf/) [`gettext`](../gettext/) [`glib`](../glib/) [`graphite2`](../graphite2/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`iso-codes`](../iso-codes/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`librsvg`](../librsvg/) [`libunistring`](../libunistring/) [`libuuid`](../libuuid/) [`libuv`](../libuv/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxdmcp`](../libxdmcp/) [`libxext`](../libxext/) [`libxft`](../libxft/) [`libxkbcommon`](../libxkbcommon/) [`libxkbcommon-x11`](../libxkbcommon-x11/) [`libxkbfile`](../libxkbfile/) [`libxml2`](../libxml2/) [`libxrender`](../libxrender/) [`lzo`](../lzo/) [`ncurses`](../ncurses/) [`nlohmann_json`](../nlohmann_json/) [`openssl`](../openssl/) [`pango`](../pango/) [`pcre2`](../pcre2/) [`pixman`](../pixman/) [`pthread-stubs`](../pthread-stubs/) [`python3`](../python3/) [`readline`](../readline/) [`rust`](../rust/) [`sqlite`](../sqlite/) [`wayland`](../wayland/) [`wayland-protocols`](../wayland-protocols/) [`xcb-imdkit`](../xcb-imdkit/) [`xcb-proto`](../xcb-proto/) [`xcb-util`](../xcb-util/) [`xcb-util-keysyms`](../xcb-util-keysyms/) [`xcb-util-wm`](../xcb-util-wm/) [`xkeyboard-config`](../xkeyboard-config/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 5.1.25 --recurse-submodules --shallow-submodules \
    https://github.com/fcitx/fcitx5.git src/fcitx5
```

### 3. Apply the QNX patches

8 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/fcitx5 < ports/fcitx5/patches/0001-qnx-endian-net-netbyte.patch
patch -p1 -d src/fcitx5 < ports/fcitx5/patches/0002-qnx-process-name-exefile.patch
patch -p1 -d src/fcitx5 < ports/fcitx5/patches/0003-qnx-wayland-shm-anon.patch
patch -p1 -d src/fcitx5 < ports/fcitx5/patches/0004-spell-dict-cross-build.patch
patch -p1 -d src/fcitx5 < ports/fcitx5/patches/0005-cmake-packages-relocatable.patch
patch -p1 -d src/fcitx5 < ports/fcitx5/patches/0006-classicui-x11-without-cairo-xcb.patch
patch -p1 -d src/fcitx5 < ports/fcitx5/patches/0007-yoga-no-werror.patch
patch -p1 -d src/fcitx5 < ports/fcitx5/patches/0008-ibusfrontend-coroutine-gcc12.patch
```

**[`0001-qnx-endian-net-netbyte.patch`](patches/0001-qnx-endian-net-netbyte.patch)** — QNX: byte order helpers from <net/netbyte.h>

> endian_p.h takes htole16() ... be64toh() from <endian.h> on Linux and from
> <sys/endian.h> everywhere else that is not macOS or Windows. QNX has
> neither header; the same set is declared in <net/netbyte.h>.

Touches: `src/lib/fcitx-utils/endian_p.h` · Upstream status: QNX-specific

**[`0002-qnx-process-name-exefile.patch`](patches/0002-qnx-process-name-exefile.patch)** — QNX: the name of a process from /proc/<pid>/exefile

> getProcessName() reads the symbolic link /proc/<pid>/exe. QNX's process
> file system has no such link: /proc/<pid>/exefile is a file whose content
> is the path of the program. The name is used to tell the programs that
> connect through XIM and the IBus front end apart (per-program settings).

Touches: `src/lib/fcitx-utils/misc.cpp` · Upstream status: QNX-specific

**[`0003-qnx-wayland-shm-anon.patch`](patches/0003-qnx-wayland-shm-anon.patch)** — QNX: wl_shm buffers from shm_open(SHM_ANON), sized with ftruncate()

> The buffers of the Wayland candidate window and menus come from
> memfd_create() on Linux and shm_open(SHM_ANON) on FreeBSD; everything else
> falls back to a temporary file in XDG_RUNTIME_DIR, which is then sized with
> posix_fallocate(). QNX has no memfd_create() (and no <sys/syscall.h>), but
> its shm_open(SHM_ANON) creates the same kind of unnamed shared memory
> object, which lives as long as a descriptor or mapping of it does and can
> be passed to the compositor. Such an object is sized with ftruncate();
> posix_fallocate() is for files of a file system.

Touches: `src/ui/classic/buffer.cpp` · Upstream status: QNX-specific

**[`0004-spell-dict-cross-build.patch`](patches/0004-spell-dict-cross-build.patch)** — Cross builds: compile the English spell dictionary with a build-machine program

> en_dict.fscd is compiled at build time by comp-spell-dict, a program this
> build has just made -- for the target, so a cross build cannot run it
> ("Exec format error"). SPELL_DICT_COMPILER names a program of the build
> machine that takes the same command line (--comp-dict <input> <output>);
> without it nothing changes. comp-spell-dict itself is still built and
> installed for the target.

Touches: `src/modules/spell/CMakeLists.txt` · Upstream status: Pending

**[`0005-cmake-packages-relocatable.patch`](patches/0005-cmake-packages-relocatable.patch)** — Installed CMake packages: paths relative to the package files

> The installed CMake packages name absolute install paths:
> - Fcitx5UtilsConfig.cmake sets FCITX_INSTALL_CMAKECONFIG_DIR to
>   /usr/local/lib/cmake, and add-ons include
>   "${FCITX_INSTALL_CMAKECONFIG_DIR}/Fcitx5Utils/Fcitx5CompilerSettings.cmake";
> - the exported targets Fcitx5::Utils, Fcitx5::Config and Fcitx5::Core carry
>   /usr/local/include/Fcitx5/... as their include directory
>   (CMAKE_INSTALL_FULL_INCLUDEDIR);
> - each Fcitx5Module<Name>Config.cmake does the same for the module's
>   public header.
> In a cross build the packages are found in the staging tree, and those
> paths name the build machine's own /usr/local: configuring an add-on stops
> with 'Imported target "Fcitx5::Core" includes non-existent path'. The
> directory of the config files is now taken from where the file itself is,
> the exported targets use the relative include directory (CMake then makes
> it relative to the package), and the module packages find their header
> directory relative to themselves. A normal installation gets the same
> paths as before.

Touches: `src/lib/fcitx-config/CMakeLists.txt`, `src/lib/fcitx-utils/CMakeLists.txt`, `src/lib/fcitx-utils/Fcitx5Macros.cmake`, `src/lib/fcitx-utils/Fcitx5ModuleTemplate.cmake.in`, `src/lib/fcitx-utils/Fcitx5UtilsConfig.cmake.in`, `src/lib/fcitx/CMakeLists.txt` · Upstream status: Pending

**[`0006-classicui-x11-without-cairo-xcb.patch`](patches/0006-classicui-x11-without-cairo-xcb.patch)** — X11 windows of classicui without cairo's XCB surface

> The candidate window, the menus and the tray icon on X11 are painted into
> an image surface and then copied to the window through a cairo XCB surface
> (cairo-xcb, required as soon as ENABLE_X11 is on). The cairo built for QNX
> has no XCB surface: that backend, like the MIT-SHM part of the Xlib one,
> is written for System V shared memory (shmget/shmat), which QNX does not
> have.
>
> cairo-xcb is optional now. Without it the window has no surface of its
> own: the content image is created as a plain ARGB32 image surface and
> render() sends it with xcb_put_image() (Z format, 24 or 32 bit deep
> windows with 32 bits per pixel, in strips that fit the connection's
> maximum request size, byte-swapped if the server's image byte order is not
> the host's). The tray icon on a tray without an alpha visual is composed
> over the window's background, read back with xcb_get_image() after the
> clear. With cairo-xcb present the code is as before.

Touches: `CMakeLists.txt`, `src/ui/classic/CMakeLists.txt`, `src/ui/classic/xcbtraywindow.cpp`, `src/ui/classic/xcbwindow.cpp`, `src/ui/classic/xcbwindow.h` · Upstream status: Pending

**[`0007-yoga-no-werror.patch`](patches/0007-yoga-no-werror.patch)** — yoga: do not turn warnings into errors

> The bundled yoga (the layout engine of the classic user interface's
> candidate window) is compiled with -Werror. GCC 12 with libc++ reports
> -Warray-bounds inside std::vector for yoga/node/Node.cpp, a false positive
> of that compiler's inlining, and the build stops there. The warnings stay.

Touches: `third_party/yoga/cmake/project-defaults.cmake` · Upstream status: QNX-specific

**[`0008-ibusfrontend-coroutine-gcc12.patch`](patches/0008-ibusfrontend-coroutine-gcc12.patch)** — ibusfrontend: no initializer list temporary inside a co_await expression

> GnomeAppMonitor::initShell() is a coroutine that passes a
> std::vector<std::string>{...} temporary to a D-Bus call it awaits. GCC 12
> (the QNX SDP 8.0 compiler) cannot keep the initializer list's backing array
> in the coroutine frame and stops with "array used as initializer". The
> vector is built in a statement of its own before the call.

Touches: `src/frontend/ibusfrontend/gnomeappmonitor.cpp` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/fcitx5 -B build/$QNX_ARCH/fcitx5 -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -DUSE_SYSTEMD=OFF \
      -DEVENT_LOOP_BACKEND=libuv \
      -DENABLE_DBUS=ON \
      -DENABLE_WAYLAND=ON \
      -DENABLE_X11=ON \
      -DUSE_SYSTEM_PLASMA_WAYLAND_PROTOCOLS=OFF \
      -DENABLE_ENCHANT=ON \
      -DENABLE_EMOJI=ON \
      -DENABLE_LIBUUID=ON \
      -DENABLE_KEYBOARD=ON \
      -DENABLE_TESTING_ADDONS=ON \
      -DENABLE_TEST=OFF \
      -DISOCODES_ISO639_JSON=$PREFIX/share/iso-codes/json/iso_639-3.json \
      -DXKEYBOARDCONFIG_XKBBASE=$PREFIX/share/X11/xkb \
      -DXKEYBOARDCONFIG_DATADIR=$PREFIX/share \
      -DBUILD_SPELL_DICT=ON \
      "-DSPELL_DICT_COMPILER=python3;$_S/qnx-comp-spell-dict.py"
cmake --build build/$QNX_ARCH/fcitx5 -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/fcitx5
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- fcitx5: an input method framework -- the daemon (fcitx5) that turns key presses into text for languages a keyboard cannot type directly, its libraries (Fcitx5Utils, Fcitx5Config, Fcitx5Core) and its built-in add-ons: the keyboard engine (XKB layouts, compose), the Wayland input-method front end (zwp_input_method_v2, what labwc offers; text-input-v3 clients such as GTK and Qt need no module of their own), the XIM front end for X11 programs, the D-Bus front end the GTK and Qt modules talk to (ports/fcitx5-gtk, ports/fcitx5-qt), the candidate window (classicui), clipboard, emoji, quick phrase, unicode and spell add-ons. Language engines are components of their own (ports/fcitx5-hangul).
- extra-cmake-modules, wayland-protocols and nlohmann_json are needed at build time only. gettext: libintl. linux-headers-input-codes is not needed (the two button codes it uses are defined in the source where the header is not Linux's).
- Read at run time, not linked: the XKB rules and the language names of the keyboard engine; the session bus the daemon, the tray icon and the toolkit modules use.
- The word list of the spell dictionary is a download of its own, which the build would fetch while compiling: fetched and checked here, where the build looks for it first. The stand-in for comp-spell-dict writes the same file: "FSCD0000", the number of words (32 bit, little endian), then per word its frequency (16 bit, little endian, at most 65535) and the word, NUL-terminated.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH fcitx5`.

### 5. What it installs

447 files under `/usr/local`: 9 shared-library entries, 4 programs, 104 headers.

```
/usr/local/lib/libFcitx5Config.so
/usr/local/lib/libFcitx5Config.so.5.1.25
/usr/local/lib/libFcitx5Config.so.6
/usr/local/lib/libFcitx5Core.so
/usr/local/lib/libFcitx5Core.so.5.1.25
/usr/local/lib/libFcitx5Core.so.7
/usr/local/lib/libFcitx5Utils.so
/usr/local/lib/libFcitx5Utils.so.2
/usr/local/lib/libFcitx5Utils.so.5.1.25
/usr/local/bin/fcitx5
/usr/local/bin/fcitx5-configtool
/usr/local/bin/fcitx5-diagnose
/usr/local/bin/fcitx5-remote
```

The complete list is `stage/<arch>/.manifest/fcitx5` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa fcitx5
ls dists/8.0/*/ | grep '^fcitx5-'
```

This writes `fcitx5-<ver>-r0.tar.gz` (run time) and `fcitx5-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add fcitx5
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/fcitx5-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/fcitx5-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_fcitx5`](../../tests/src/) links fcitx5 the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-fcitx5`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-fcitx5
/usr/local/bin/qnx-port-tests/test_fcitx5
```

```
== fcitx5 ==
  ok   ...
PASS fcitx5
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_fcitx5` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_fcitx5`](../../tests/src/) -- a program linked against fcitx5 the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - utf8::length counts characters, not bytes (6 in 10 bytes)
   - utf8::validate accepts 한글 and refuses a cut sequence
   - UCS4ToUTF8: U+D55C and U+1F346
   - getChar reads U+D55C and reports an invalid byte
   - the character range iterates 6 code points
   - split skips empty fields by default
   - split with KeepEmpty keeps them
   - join
   - startsWith / endsWith
   - trim
   - replaceAll
   - concat of strings and a number
   - Key(\"Control+Shift+space\") parses the symbol and both modifiers
   - and prints back the same
   - the Hangul and Hangul_Hanja key names are known
   - letter keys keep their case
   - isModifier / isDigit
   - key symbol <-> Unicode for a Hangul jamo
   - a key list is parsed, matched and printed
   - normalize maps ISO_Left_Tab to Shift+Tab
   - Color parses and prints #rrggbbaa
   - SemanticVersion: 5.1.9 < 5.1.25
   - the event loop backend is libuv
   - pipe
   - a one-shot timer fires once, no later than 30 s
   - ... and 26 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcitx5 5.1.25-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/fcitx5-5.1.25-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcitx5 5.1.25-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/fcitx5-5.1.25-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcitx5 5.1.25-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/fcitx5-5.1.25-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | fcitx5 5.1.25-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/fcitx5-5.1.25-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.1.25**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add fcitx5=<version>`), sources in `ported/fcitx5/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates fcitx5`; port one with `scripts/port-update fcitx5`.

<details><summary>recipe.sh</summary>

```bash
# fcitx5: an input method framework -- the daemon (fcitx5) that turns key
# presses into text for languages a keyboard cannot type directly, its
# libraries (Fcitx5Utils, Fcitx5Config, Fcitx5Core) and its built-in add-ons:
# the keyboard engine (XKB layouts, compose), the Wayland input-method front
# end (zwp_input_method_v2, what labwc offers; text-input-v3 clients such as
# GTK and Qt need no module of their own), the XIM front end for X11 programs,
# the D-Bus front end the GTK and Qt modules talk to (ports/fcitx5-gtk,
# ports/fcitx5-qt), the candidate window (classicui), clipboard, emoji,
# quick phrase, unicode and spell add-ons. Language engines are components
# of their own (ports/fcitx5-hangul).
VERSION=5.1.25; GIT=https://github.com/fcitx/fcitx5.git; REF=5.1.25
# extra-cmake-modules, wayland-protocols and nlohmann_json are needed at build
# time only. gettext: libintl. linux-headers-input-codes is not needed (the
# two button codes it uses are defined in the source where the header is not Linux's).
DEPS="extra-cmake-modules libuv dbus expat zlib libuuid gettext libxkbcommon iso-codes xkeyboard-config
      nlohmann_json cairo pango gdk-pixbuf librsvg glib wayland wayland-protocols enchant
      libxcb xcb-util xcb-util-keysyms xcb-util-wm xcb-imdkit libxkbcommon-x11 libxkbfile"
# Read at run time, not linked: the XKB rules and the language names of the
# keyboard engine; the session bus the daemon, the tray icon and the toolkit
# modules use.
RUNTIME_DEPS="xkeyboard-config iso-codes dbus"
BUILDSYS=cmake
_S="${SRC_DIR:-$WS/src}/fcitx5"
CMAKE_ARGS_EXTRA=(
  # The event loop is libuv and D-Bus is libdbus: there is no systemd
  # (sd-event, sd-bus) on QNX.
  -DUSE_SYSTEMD=OFF -DEVENT_LOOP_BACKEND=libuv -DENABLE_DBUS=ON
  # Both display systems: the Wayland front end (input-method-v2) for the
  # compositor, and X11 (the XIM front end, the X11 side of the classic
  # user interface) for programs running in Xwayland.
  -DENABLE_WAYLAND=ON -DENABLE_X11=ON
  # KDE's window-management protocol (the Plasma application monitor of the
  # Wayland front end) from the copy in the source, not a package of its own.
  -DUSE_SYSTEM_PLASMA_WAYLAND_PROTOCOLS=OFF
  -DENABLE_ENCHANT=ON -DENABLE_EMOJI=ON -DENABLE_LIBUUID=ON -DENABLE_KEYBOARD=ON
  # The test front end, input method and user interface add-ons are installed
  # (share/fcitx5/testing): engines find them at build time
  # (find_package(Fcitx5Module COMPONENTS TestFrontend)) and a program can
  # drive an engine with them without a display. The unit tests themselves
  # are build-tree programs.
  -DENABLE_TESTING_ADDONS=ON -DENABLE_TEST=OFF
  # Paths compiled into the keyboard engine. CMake reads them from the
  # pkg-config files with the staging tree in front; these are the target's.
  -DISOCODES_ISO639_JSON=$PREFIX/share/iso-codes/json/iso_639-3.json
  -DXKEYBOARDCONFIG_XKBBASE=$PREFIX/share/X11/xkb -DXKEYBOARDCONFIG_DATADIR=$PREFIX/share
  # The English spell dictionary is compiled by a program the build makes for
  # the target (patches/0004): the build machine's stand-in is do_patch's script.
  -DBUILD_SPELL_DICT=ON "-DSPELL_DICT_COMPILER=python3;$_S/qnx-comp-spell-dict.py" )
# The word list of the spell dictionary is a download of its own, which the
# build would fetch while compiling: fetched and checked here, where the build
# looks for it first. The stand-in for comp-spell-dict writes the same file:
# "FSCD0000", the number of words (32 bit, little endian), then per word its
# frequency (16 bit, little endian, at most 65535) and the word, NUL-terminated.
_DICT=en_dict-20121020.tar.gz
_DICT_SHA256=c44a5d7847925eea9e4d2d04748d442cd28dd9299a0b572ef7d91eac4f5a6ceb
do_patch() {
  mkdir -p "$WS/dist" || return 1
  [ -f "$WS/dist/$_DICT" ] || curl -fsSL --retry 3 -o "$WS/dist/$_DICT" "https://download.fcitx-im.org/data/$_DICT" || return 1
  echo "$_DICT_SHA256  $WS/dist/$_DICT" | sha256sum -c --status || { echo "checksum mismatch: $_DICT"; rm -f "$WS/dist/$_DICT"; return 1; }
  cp "$WS/dist/$_DICT" "$SRCROOT/src/modules/spell/$_DICT" || return 1
  cat > "$SRCROOT/qnx-comp-spell-dict.py" <<'PY'
import struct, sys
if len(sys.argv) != 4 or sys.argv[1] != "--comp-dict":
    sys.exit("Usage: %s --comp-dict <input file> <output file>" % sys.argv[0])
words = []
for line in open(sys.argv[2], "rb").read().split(b"\n"):
    if not line:
        continue
    freq, word = line.split(b" ", 1)
    words.append(struct.pack("<H", min(int(freq), 65535)) + word + b"\0")
with open(sys.argv[3], "wb") as out:
    out.write(b"FSCD0000" + struct.pack("<I", len(words)) + b"".join(words))
PY
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
