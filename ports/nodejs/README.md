# nodejs 24.14.1

> Node.js cross-platform JavaScript runtime environment

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/nodejs/node.git (tag `v24.14.1`) |
| Build system | custom (see recipe) |
| QNX patches | 12 |
| Build dependencies | [`libuv`](../libuv/) [`ada`](../ada/) [`brotli`](../brotli/) [`zlib`](../zlib/) [`openssl`](../openssl/) [`c-ares`](../c-ares/) [`nghttp2`](../nghttp2/) [`simdjson`](../simdjson/) [`simdutf`](../simdutf/) [`sqlite`](../sqlite/) [`zstd`](../zstd/) [`icu`](../icu/) |
| Run-time dependencies | [`ada`](../ada/) [`brotli`](../brotli/) [`c-ares`](../c-ares/) [`icu`](../icu/) [`libuv`](../libuv/) [`nghttp2`](../nghttp2/) [`openssl`](../openssl/) [`simdjson`](../simdjson/) [`simdutf`](../simdutf/) [`sqlite`](../sqlite/) [`zlib`](../zlib/) [`zstd`](../zstd/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_nodejs`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `nodejs` (programs, shared libraries, run-time data) and `nodejs-dev` (headers, pkg-config/CMake files, static libraries; needs `nodejs`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`nodejs`](https://openqnx.github.io/oss/package/x86_64/nodejs.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/nodejs.html)) · [`nodejs-dev`](https://openqnx.github.io/oss/package/x86_64/nodejs-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/nodejs-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add nodejs` (dependencies come along); one version: `apk add nodejs=<version>` | `apk del nodejs` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install nodejs` (dependencies first) | `oss-get remove nodejs` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`nodejs-dev` the same way, by its own name (`apk add nodejs-dev`, `oss-get install nodejs-dev`, by hand with its own file and list `nodejs-dev.list`); remove it before `nodejs`, which it needs.

```sh
# on the QNX target, as root
apk add nodejs nodejs-dev
apk add qnx-test-nodejs && /usr/local/bin/qnx-port-tests/test_nodejs    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del nodejs nodejs-dev qnx-test-nodejs
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/nodejs.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/nodejs.list
rm var/lib/manual/nodejs.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild nodejs` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (12 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild libuv ada brotli zlib openssl c-ares nghttp2 simdjson simdutf sqlite zstd icu
```

### 2. Get the upstream source

```bash
git clone --depth 1 -b v24.14.1 --recurse-submodules --shallow-submodules \
    https://github.com/nodejs/node.git src/nodejs
```

### 3. Apply the QNX patches

12 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/nodejs < ports/nodejs/patches/0001-qnx-from-qnx-ports.patch
patch -p1 -d src/nodejs < ports/nodejs/patches/0002-aports-remove-unused-openssl-config.patch
patch -p1 -d src/nodejs < ports/nodejs/patches/0003-aports-v8-no-static-zlib.patch
patch -p1 -d src/nodejs < ports/nodejs/patches/0004-aports-v8-int64-lowering-reducer.patch
patch -p1 -d src/nodejs < ports/nodejs/patches/0005-aports-node_sea.patch
patch -p1 -d src/nodejs < ports/nodejs/patches/0006-aports-node_snapshotable.patch
patch -p1 -d src/nodejs < ports/nodejs/patches/0007-v8config-target-os-fallback-value.patch
patch -p1 -d src/nodejs < ports/nodejs/patches/0008-v8-wasm-objects-include-v8config-first.patch
patch -p1 -d src/nodejs < ports/nodejs/patches/0009-v8-gyp-host-trap-handler-for-qnx.patch
patch -p1 -d src/nodejs < ports/nodejs/patches/0010-gyp-ar-response-file.patch
patch -p1 -d src/nodejs < ports/nodejs/patches/0011-ncrypto-openssl-4.patch
patch -p1 -d src/nodejs < ports/nodejs/patches/0012-v8-regexp-supplementary-case-equivalents.patch
```

**[`0001-qnx-from-qnx-ports.patch`](patches/0001-qnx-from-qnx-ports.patch)** — initial qnx support

> Imported from qnx-ports (nodejs/node v24.14.1...qnx-v24.14.1); original authorship kept.
>
>
>
> ---
>  common.gypi                                 | 17 ++++++++++++++++-
>  configure.py                                |  2 +-
>  deps/v8/src/base/platform/memory.h          |  5 ++++-
>  deps/v8/src/base/platform/platform-posix.cc |  8 ++++++--
>  deps/v8/src/base/platform/platform-qnx.cc   |  2 +-
>  src/debug_utils.cc                          |  2 +-
>  src/node_credentials.cc                     |  8 ++++----
>  tools/v8_gypfiles/v8.gyp                    | 10 +++++-----
>  8 files changed, 38 insertions(+), 16 deletions(-)

Touches: `common.gypi`, `configure.py`, `deps/v8/src/base/platform/memory.h`, `deps/v8/src/base/platform/platform-posix.cc`, `deps/v8/src/base/platform/platform-qnx.cc`, `src/debug_utils.cc` … · Upstream status: QNX-specific (from qnx-ports)

**[`0002-aports-remove-unused-openssl-config.patch`](patches/0002-aports-remove-unused-openssl-config.patch)** — QNX build fix from QNX's aports (extra/nodejs/remove-unused-openssl-config.patch).

> Taken from qnx-ports/aports extra/nodejs, the APKBUILD the QNX Everywhere image's
> package is built from.
>
>
> Patch-Source: https://src.fedoraproject.org/rpms/nodejs24/blob/rawhide/f/0001-Remove-unused-OpenSSL-config.patch
> --
> Remove unused OpenSSL config
>
> The build process will try to create these config files, even when
> using the system OpenSSL and will thus fail since we strip this path
> from the tarball.
>
> Signed-off-by: Stephen Gallagher <sgallagh@redhat.com>
> Signed-off-by: rpm-build <rpm-build>
> ---
>  node.gyp | 17 -----------------
>  1 file changed, 17 deletions(-)

Touches: `node.gyp` · Upstream status: QNX-specific

**[`0003-aports-v8-no-static-zlib.patch`](patches/0003-aports-v8-no-static-zlib.patch)** — QNX build fix from QNX's aports (extra/nodejs/v8-no-static-zlib.patch).

> Taken from qnx-ports/aports extra/nodejs, the APKBUILD the QNX Everywhere image's
> package is built from.
>
>
> Patch-Source: https://sources.debian.org/src/nodejs/20.18.0%2Bdfsg-2/debian/patches/deps/v8-no-static-zlib.patch
> --
> Description: compile v8 without zlib static lib
>  it should have a minor performance impact
> Author: Jérémy Lal <kapouer@melix.org>
> Last-Update: 2023-12-16
> Forwarded: https://github.com/nodejs/node/issues/33848

Touches: `tools/v8_gypfiles/features.gypi`, `tools/v8_gypfiles/v8.gyp` · Upstream status: QNX-specific

**[`0004-aports-v8-int64-lowering-reducer.patch`](patches/0004-aports-v8-int64-lowering-reducer.patch)** — QNX build fix from QNX's aports (extra/nodejs/v8-int64-lowering-reducer.patch).

> Taken from qnx-ports/aports extra/nodejs, the APKBUILD the QNX Everywhere image's
> package is built from.
>
>
> Fix build on 32-bit arches
>
>     ../../deps/v8/src/compiler/turboshaft/int64-lowering-reducer.h:640:15: error: invalid use of 'struct v8::internal::compiler::turboshaft::Tuple<v8::internal::compiler::turboshaft::WordWithBits<32>, v8::internal::compiler::turboshaft::WordWithBits<32> >' [-Wtemplate-body]
>       640 |     return __ Tuple<Word32, Word32>(result, __ Word32Constant(0));
>           |               ^~~~~~~~~~~~~~~~~~~~~
>
> See https://gitlab.alpinelinux.org/alpine/aports/-/merge_requests/88748#note_560642

Touches: `deps/v8/src/compiler/turboshaft/int64-lowering-reducer.h` · Upstream status: QNX-specific

**[`0005-aports-node_sea.patch`](patches/0005-aports-node_sea.patch)** — QNX build fix from QNX's aports (extra/nodejs/node_sea.patch).

> Taken from qnx-ports/aports extra/nodejs, the APKBUILD the QNX Everywhere image's
> package is built from.
>
>
> Bind string as string_view via temporary variable
>
> Cast string to string_view using a temporary variable to allow pass-by-reference to prevent error: cannot bind non-const lvalue reference of type 'std::basic_string_view&' to an rvalue of type 'std::__cxx11::basic_string::__sv_type' {aka 'std::basic_string_view'}

Touches: `src/node_sea.cc` · Upstream status: QNX-specific

**[`0006-aports-node_snapshotable.patch`](patches/0006-aports-node_snapshotable.patch)** — QNX build fix from QNX's aports (extra/nodejs/node_snapshotable.patch).

> Taken from qnx-ports/aports extra/nodejs, the APKBUILD the QNX Everywhere image's
> package is built from.
>
>
> Initialize as string_view
>
> Initialize as string_view to allow pass-by-reference to prevent error: cannot bind non-const lvalue reference of type 'std::basic_string_view<char>&' to an rvalue of type 'std::__cxx11::basic_string<char>::__sv_type' {aka 'std::basic_string_view<char>'}

Touches: `src/node_snapshotable.cc` · Upstream status: QNX-specific

**[`0007-v8config-target-os-fallback-value.patch`](patches/0007-v8config-target-os-fallback-value.patch)** — V8: give the derived V8_TARGET_OS_* macros the value 1.

> When the build does not set V8_HAVE_TARGET_OS, v8config.h derives the
> target OS from the host OS (V8_OS_LINUX -> V8_TARGET_OS_LINUX) and defines
> the macro empty. V8 tests it both ways -- #if defined(...) and #if
> V8_TARGET_OS_LINUX (wasm-objects.cc, std-object-sizes.h, d8.cc) -- and the
> second form needs a value: "#if with no expression". The build system's own
> -DV8_TARGET_OS_LINUX means 1; do the same. This is the path the host half
> of a cross build to QNX takes, as no V8_TARGET_OS_* exists for QNX.

Touches: `deps/v8/include/v8config.h` · Upstream status: Pending

**[`0008-v8-wasm-objects-include-v8config-first.patch`](patches/0008-v8-wasm-objects-include-v8config-first.patch)** — V8: include v8config.h before testing V8_TARGET_OS_LINUX in wasm-objects.cc.

> wasm-objects.cc includes <sys/mman.h> and <sys/stat.h> under
> #if V8_TARGET_OS_LINUX at the top of the file, before any V8 header. When
> the build passes no target OS -- the host half of a cross build to QNX --
> v8config.h defines the macro, later: the test at the top sees it undefined,
> the headers are skipped, and the Linux code further down then fails
> ("memfd_create was not declared").

Touches: `deps/v8/src/wasm/wasm-objects.cc` · Upstream status: Pending

**[`0009-v8-gyp-host-trap-handler-for-qnx.patch`](patches/0009-v8-gyp-host-trap-handler-for-qnx.patch)** — V8 gyp: trap-handler sources for the host half of a QNX build.

> V8's trap-handler.h decides by the OS it is compiled on whether the wasm trap
> handler exists (Linux on x64; the arm64 simulator on x64 Linux). The gyp
> files add the matching sources by gyp's OS, which is the target's -- qnx --
> for the host toolset too. The host build of V8 for a QNX target on a Linux
> machine therefore compiled code that calls the trap handler without its
> sources, and mksnapshot failed to link (undefined trap_handler::TryHandleSignal,
> v8_internal_simulator_ProbeMemory). Add them for that host toolset.

Touches: `tools/v8_gypfiles/v8.gyp` · Upstream status: QNX-specific

**[`0010-gyp-ar-response-file.patch`](patches/0010-gyp-ar-response-file.patch)** — gyp: archive through a response file (argument list too long)

> gyp's Makefile gives ar every object of a static library on one command
> line, which make passes to the shell as a single argument. For
> libv8_base_without_compiler.a (about 1600 objects, absolute paths) that is
> close to Linux's limit of 128 KiB for one argument: with the source tree at
> .../src-x86_64/nodejs it was 127586 bytes, at .../src-aarch64le/nodejs it
> was over ("make: /bin/sh: Argument list too long", Error 127). The object
> list now goes through a response file written by make.

Touches: `tools/gyp/pylib/gyp/generator/make.py` · Upstream status: QNX-specific

**[`0011-ncrypto-openssl-4.patch`](patches/0011-ncrypto-openssl-4.patch)** — ncrypto: build against OpenSSL 4

> Node is built with --shared-openssl against the ported OpenSSL, now 4.x.
> OpenSSL 4.0 made ASN1_STRING opaque and returns const pointers from
> X509_get_ext(), X509_NAME_get_entry() and X509_NAME_ENTRY_get_object/_data();
> X509_getm_notBefore/After (behind the X509_get_notBefore/After macros) take
> a non-const X509 now. ncrypto.cc stopped compiling (21 errors: "invalid use
> of incomplete type 'ASN1_IA5STRING'", "invalid conversion from 'const
> X509_NAME_ENTRY*'"). Read ASN1 strings with ASN1_STRING_get0_data() and
> ASN1_STRING_length(), keep the X509_NAME entry pointers const, use
> X509_get0_notBefore/After for printing, and cast the extension pointer for
> the two print helpers, which only read it. All of these exist since OpenSSL
> 1.1.0; the file still builds against OpenSSL 3 (checked with both headers).
> src/crypto/*.cc needed no change.
>
> ---

Touches: `deps/ncrypto/ncrypto.cc` · Upstream status: Pending

**[`0012-v8-regexp-supplementary-case-equivalents.patch`](patches/0012-v8-regexp-supplementary-case-equivalents.patch)** — V8: accept supplementary case equivalents of BMP characters (Unicode 18)

> Node is built with --with-intl=system-icu against the ported ICU. With
> ICU 79 (Unicode 18) the build stopped in V8's code generator:
>
>   gen-regexp-special-case: Check failed: ch <= 0xffff.
>
> Until Unicode 18 the case closure of a BMP character held BMP characters
> only, and V8 13.6 relies on that. Now U+1DF95 LATIN SMALL LIGATURE LONG S
> WITH DESCENDER S folds to U+00DF, so the closure of U+00DF and U+1E9E
> contains a supplementary code point, and RegExpCaseFolding::Canonicalize
> -- defined for UTF-16 code units -- is called with it. The same closure is
> computed at run time, when a case-insensitive regular expression is
> compiled, so the generator is not the only place:
>
> - gen-regexp-special-case.cc: remove supplementary code points from the
>   closure before the ECMAScript canonicalization is compared (without the
>   unicode flag matching compares UTF-16 code units, so they can never
>   match), and emit the set of BMP characters that have such equivalents.
> - regexp-compiler.cc (GetCaseIndependentLetters): never return a
>   supplementary code point as one of the "letters" of a BMP character; the
>   letters are UTF-16 code units and would have been truncated.
> - regexp-compiler-tonode.cc (AddCaseEquivalents, /i without /u): drop
>   supplementary code points from the closure of a character class.
> - regexp-parser.cc: with /iu and /iv, turn a BMP character that has
>   supplementary equivalents into a character class, the way supplementary
>   characters with case equivalents already are, so that it is closed over
>   code points and /ß/iu matches U+1DF95.
>
> This follows what newer V8 does (its gen-regexp-special-case.cc has the
> same RemoveSupplementary and SupplementaryEquivalentsSet); there the whole
> RegExpCaseFolding interface was rewritten, which is not taken over here.
> With ICU up to 78 the new set is empty and nothing changes.
>
> ---

Touches: `deps/v8/src/regexp/gen-regexp-special-case.cc`, `deps/v8/src/regexp/special-case.h`, `deps/v8/src/regexp/regexp-compiler.cc`, `deps/v8/src/regexp/regexp-compiler-tonode.cc`, `deps/v8/src/regexp/regexp-parser.cc` · Upstream status: Backport

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/nodejs; B=build/$QNX_ARCH/nodejs; mkdir -p $B
```

```bash
do_configure() {
  local R; R=$(_node_sysroot) || return 1
  local HL="$BUILD_DIR/host/node-$VERSION-libs"
  _node_hostlibs "$HL" || return 1
  # Node builds in the source tree (out/); the other architecture's objects
  # must not be reused.
  rm -rf "$S/out" && cd "$S" && PKG_CONFIG_SYSROOT_DIR="$R" GYP_DEFINES="host_os=linux" CC="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc" CXX="$QNX_HOST/usr/bin/$QNX_TRIPLE-g++" CC_host=gcc CXX_host=g++ \
  CFLAGS="-D_QNX_SOURCE -D_LARGEFILE_SOURCE -D_FILE_OFFSET_BITS=64 -DOPENSSL_NO_ENGINE -idirafter $STAGE$PREFIX/include" \
  CXXFLAGS="-D_QNX_SOURCE -D_LARGEFILE_SOURCE -D_FILE_OFFSET_BITS=64 -DOPENSSL_NO_ENGINE -idirafter $STAGE$PREFIX/include" \
  LDFLAGS="-L$STAGE$PREFIX/lib" PKG_CONFIG_LIBDIR="$PKG_CONFIG_LIBDIR" \
  python3 configure.py --prefix="$PREFIX" --dest-os=qnx --dest-cpu="$([ "$QNX_CPU" = aarch64 ] && echo arm64 || echo x64)" \
    --cross-compiling --use-prefix-to-find-headers --shared-libuv --shared-ada --shared-brotli --shared-zlib \
    --shared-openssl --shared-cares --shared-nghttp2 --shared-simdjson --shared-simdutf --shared-sqlite --shared-zstd \
    --openssl-use-def-ca-store --with-intl=system-icu --without-corepack --without-npm \
    --shared-libuv-includes="$R$PREFIX/include" --shared-libuv-libpath="$STAGE$PREFIX/lib"
}
```

```bash
do_build() { local HL="$BUILD_DIR/host/node-$VERSION-libs"
  LDFLAGS_host="-L$HL/lib -Wl,-rpath,$HL/lib -Wl,--disable-new-dtags" make -C "$S/out" BUILDTYPE=Release -j"$(nproc)" $NODE_HOST_TOOLS && \
  LDFLAGS_host="-L$HL/lib -Wl,-rpath,$HL/lib -Wl,--disable-new-dtags" make -C "$S/out" BUILDTYPE=Release -j"$(nproc)"; }
```

```bash
do_install() { install -d "$STAGE$PREFIX/bin" && install -m755 "$S/out/Release/node" "$STAGE$PREFIX/bin/" && \
  cd "$S" && python3 tools/install.py install --dest-dir "$STAGE" --prefix "$PREFIX" --headers-only; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Node.js 24 with qnx-ports' QNX support. patches/0001: the qnx-ports/node fork's QNX commit (libuv, V8 and the build files learn QNX); 0002-0006: QNX's aports changes the QNX Everywhere image builds with. The shared libraries of this tree are used instead of the bundled copies, as aports does. Cross build: V8's build runs generator programs (mksnapshot, torque, ...) on the build host, so configure gets the host compiler for those (CC_host) and the QNX compiler for the target.
- V8's gyp files test host_os for the host toolset (mksnapshot, torque run on the build machine). toolchain.gypi gives it a default of OS, but in a cross build that default is not in scope where v8.gyp reads it ("name 'host_os' is not defined"); name the build machine's OS explicitly. Node adds the include directory of every shared library it finds through pkg-config to *all* its targets -- V8's bundled abseil too, which then picked up the abseil component's headers (same lts_ namespace) instead of its own: "redefinition of absl::...::TrailingZeros"; googletest's the same. pkg-config therefore gets a sysroot whose include directory is the staging one without the headers of what Node and V8 bundle and do not take shared.
- Node's host tools (node_js2c and friends) are linked with the same shared libraries as node itself -- for the build host, where most of them are not installed ("cannot find -lada", -lcares, -lnghttp2, -lsimdjson, -lsimdutf, -lsqlite3, -luv) -- or not in the version the staged headers are (ICU 76: "undefined reference to icu_76::UnicodeSet..."). Build those for the host from the same sources and versions as their own components (their recipes say which), into one prefix, and give it to the host link (LDFLAGS_host; rpath, so they run).
- The prefix is reused only while every library in it is the version its component is at now (.done lists them): the host tools are compiled against the staged headers, so after a component moves to a new version -- ICU's symbols carry its major version -- libraries left from the old one no longer link ("undefined reference to icu_NN::...").
- The target compilers are the SDP's GCC driver (<triple>-gcc/g++) rather than qcc/q++: gyp's Make generator writes dependency files with -MMD -MF, which qcc misreads ("Can't specify ... -o and have multiple files"). It links the same runtime (libc++) as q++ -V..._cxx. Staged headers come in with -idirafter, after the include paths of the sources Node bundles: with -I, the abseil component's headers and the copy in deps/v8/third_party (the same lts_ namespace) were both included -- "redefinition of ... absl::lts_20240722::container_internal::TrailingZeros". gyp's Make generator, not --ninja: in a cross build the inspector headers target exists for the host and the target toolset, both writing the same stamp, which ninja rejects ("multiple rules generate .../js_protocol.stamp"). LDFLAGS_host is read when make runs (out/Makefile: LDFLAGS.host ?= ...). DT_RPATH (--disable-new-dtags), not DT_RUNPATH: only the former also covers the libraries those libraries load (libicuuc -> libicudata.so.76). V8's code generators are built first: their "run_" actions exist for the host and the target toolset with the same outputs, Make keeps the target copy, and under -j it ran before the host binary was linked (Error 127, "gen-regexp-special-case: No such file").

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH nodejs`.

### 5. What it installs

109 files under `/usr/local`, 1 programs, 108 headers.

```
/usr/local/bin/node
```

The complete list is `stage/<arch>/.manifest/nodejs` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa nodejs
ls dists/8.0/*/ | grep '^nodejs-'
```

This writes `nodejs-<ver>-r0.tar.gz` (run time) and `nodejs-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add nodejs
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/nodejs-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/nodejs-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_nodejs`](../../tests/src/) links nodejs the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-nodejs`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-nodejs
/usr/local/bin/qnx-port-tests/test_nodejs
```

```
== nodejs ==
  ok   ...
PASS nodejs
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_nodejs` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_nodejs`](../../tests/src/) -- a program linked against nodejs the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - node --version: …

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | nodejs 24.14.1-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/nodejs-24.14.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | nodejs 24.14.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/nodejs-24.14.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | nodejs 24.14.1-r1 | ✅ PASS | 2026-11-03 | [log](../../tests/logs/aarch64le/nodejs-24.14.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nodejs 24.14.1-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/nodejs-24.14.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nodejs 24.14.1-r1 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/nodejs-24.14.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nodejs 24.14.1-r2 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/nodejs-24.14.1-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nodejs 24.14.1-r3 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/aarch64le/nodejs-24.14.1-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nodejs 24.14.1-r4 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/nodejs-24.14.1-r4.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nodejs 24.14.1-r5 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/nodejs-24.14.1-r5.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nodejs 24.14.1-r6 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/nodejs-24.14.1-r6.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | nodejs 24.14.1-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/nodejs-24.14.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | nodejs 24.14.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/nodejs-24.14.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | nodejs 24.14.1-r1 | ✅ PASS | 2026-11-03 | [log](../../tests/logs/x86_64/nodejs-24.14.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nodejs 24.14.1-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/nodejs-24.14.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nodejs 24.14.1-r1 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/nodejs-24.14.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nodejs 24.14.1-r2 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/nodejs-24.14.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nodejs 24.14.1-r3 | ✅ PASS | 2026-12-08 | [log](../../tests/logs/8.0.6/x86_64/nodejs-24.14.1-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nodejs 24.14.1-r4 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/nodejs-24.14.1-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nodejs 24.14.1-r5 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/nodejs-24.14.1-r5.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | nodejs 24.14.1-r6 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/nodejs-24.14.1-r6.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **24.14.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add nodejs=<version>`), sources in `ported/nodejs/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates nodejs`; port one with `scripts/port-update nodejs`.

<details><summary>recipe.sh</summary>

```bash
VERSION=24.14.1; GIT=https://github.com/nodejs/node.git; REF=v24.14.1
# Node.js 24 with qnx-ports' QNX support. patches/0001: the qnx-ports/node
# fork's QNX commit (libuv, V8 and the build files learn QNX); 0002-0006:
# QNX's aports changes the QNX Everywhere image builds with. The shared
# libraries of this tree are used instead of the bundled copies, as aports does.
#
# Cross build: V8's build runs generator programs (mksnapshot, torque, ...) on
# the build host, so configure gets the host compiler for those (CC_host) and
# the QNX compiler for the target.
DEPS="libuv ada brotli zlib openssl c-ares nghttp2 simdjson simdutf sqlite zstd icu"
BUILDSYS=custom
# V8's gyp files test host_os for the host toolset (mksnapshot, torque run on
# the build machine). toolchain.gypi gives it a default of OS, but in a cross
# build that default is not in scope where v8.gyp reads it ("name 'host_os' is
# not defined"); name the build machine's OS explicitly.
# Node adds the include directory of every shared library it finds through
# pkg-config to *all* its targets -- V8's bundled abseil too, which then
# picked up the abseil component's headers (same lts_ namespace) instead of
# its own: "redefinition of absl::...::TrailingZeros"; googletest's the same.
# pkg-config therefore gets a sysroot whose include directory is the staging
# one without the headers of what Node and V8 bundle and do not take shared.
NODE_BUNDLED_HEADERS="absl gtest gmock fp16 fp16.h hwy json re2 fast_float cpu_features"
_node_sysroot() {
  local r="$B/node-sysroot" e
  rm -rf "$r" && mkdir -p "$r$PREFIX/include" && ln -s "$STAGE$PREFIX/lib" "$r$PREFIX/lib" || return 1
  for e in "$STAGE$PREFIX/include"/*; do
    case " $NODE_BUNDLED_HEADERS " in *" $(basename "$e") "*) continue ;; esac
    ln -s "$e" "$r$PREFIX/include/"
  done
  echo "$r"
}
# Node's host tools (node_js2c and friends) are linked with the same shared
# libraries as node itself -- for the build host, where most of them are not
# installed ("cannot find -lada", -lcares, -lnghttp2, -lsimdjson, -lsimdutf,
# -lsqlite3, -luv) -- or not in the version the staged headers are (ICU 76:
# "undefined reference to icu_76::UnicodeSet..."). Build those for the host from the same sources and
# versions as their own components (their recipes say which), into one
# prefix, and give it to the host link (LDFLAGS_host; rpath, so they run).
NODE_HOST_LIBS="ada c-ares nghttp2 simdjson simdutf sqlite libuv icu"
_host() { env -u CC -u CXX -u CFLAGS -u CXXFLAGS -u CPPFLAGS -u LDFLAGS -u LIBS -u PKG_CONFIG_LIBDIR -u PKG_CONFIG_SYSROOT_DIR -u PKG_CONFIG_PATH "$@"; }
# The prefix is reused only while every library in it is the version its
# component is at now (.done lists them): the host tools are compiled against
# the staged headers, so after a component moves to a new version -- ICU's
# symbols carry its major version -- libraries left from the old one no longer
# link ("undefined reference to icu_NN::...").
_node_hostlibs() {
  local H="$1" n want=""
  for n in $NODE_HOST_LIBS; do
    want="$want $n=$( (VERSION=; source "$WS/ports/$n/recipe.sh" >/dev/null 2>&1; echo "$VERSION") )"
  done
  [ -f "$H/.done" ] && [ "$(cat "$H/.done")" = "$want" ] && return 0
  rm -rf "${H:?}" && mkdir -p "$H/src" || return 1
  for n in $NODE_HOST_LIBS; do
    echo "-- host library for node's build tools: $n"
    ( GIT= REF= COMMIT= TARBALL= SHA256= SUBDIR= CFLAGS_APPEND=; CONF_ARGS_EXTRA=(); source "$WS/ports/$n/recipe.sh"
      d="$H/src/$n"; rm -rf "$d"
      if [ -n "$GIT" ]; then git clone -q --depth 1 --branch "$REF" "$GIT" "$d"
      else t="$WS/dist/$(basename "$TARBALL")"
           { [ -f "$t" ] || curl -fsSL -o "$t" "$TARBALL"; } && echo "$SHA256  $t" | sha256sum -c --status && \
           mkdir -p "$d" && tar xf "$t" -C "$d" --strip-components=1
      fi || exit 1
      if [ -f "$d/CMakeLists.txt" ]; then
        _host cmake -S "$d" -B "$d/_b" -G Ninja --no-warn-unused-cli -DCMAKE_BUILD_TYPE=Release \
          -DCMAKE_INSTALL_PREFIX="$H" -DCMAKE_INSTALL_LIBDIR=lib -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF \
          -DENABLE_LIB_ONLY=ON -DADA_TESTING=OFF -DADA_TOOLS=OFF -DADA_BENCHMARKS=OFF -DSIMDJSON_DEVELOPER_MODE=OFF \
          -DSIMDUTF_TESTS=OFF -DSIMDUTF_TOOLS=OFF -DLIBUV_BUILD_TESTS=OFF -DCARES_BUILD_TOOLS=OFF && \
        _host ninja -C "$d/_b" install
      else
        # ICU keeps configure in a subdirectory: icu4c/source from git, source from the release tarball.
        local c="$d" sub; for sub in icu4c/source "${SUBDIR:-.}"; do [ -x "$d/$sub/configure" ] && c="$d/$sub" && break; done
        # The component's own configure options and flags (sqlite: the session
        # extension node:sqlite needs), then the host prefix.
        ( cd "$c" && _host env CFLAGS="-O2 $CFLAGS_APPEND" ./configure "${CONF_ARGS_EXTRA[@]}" \
            --prefix="$H" --libdir="$H/lib" --disable-static && _host make -j"$(nproc)" install )
      fi ) || return 1
  done
  echo "$want" > "$H/.done"
}
do_configure() {
  local R; R=$(_node_sysroot) || return 1
  local HL="$BUILD_DIR/host/node-$VERSION-libs"
  _node_hostlibs "$HL" || return 1
  # Node builds in the source tree (out/); the other architecture's objects
  # must not be reused.
  rm -rf "$S/out" && cd "$S" && PKG_CONFIG_SYSROOT_DIR="$R" GYP_DEFINES="host_os=linux" CC="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc" CXX="$QNX_HOST/usr/bin/$QNX_TRIPLE-g++" CC_host=gcc CXX_host=g++ \
  CFLAGS="-D_QNX_SOURCE -D_LARGEFILE_SOURCE -D_FILE_OFFSET_BITS=64 -DOPENSSL_NO_ENGINE -idirafter $STAGE$PREFIX/include" \
  CXXFLAGS="-D_QNX_SOURCE -D_LARGEFILE_SOURCE -D_FILE_OFFSET_BITS=64 -DOPENSSL_NO_ENGINE -idirafter $STAGE$PREFIX/include" \
  LDFLAGS="-L$STAGE$PREFIX/lib" PKG_CONFIG_LIBDIR="$PKG_CONFIG_LIBDIR" \
  python3 configure.py --prefix="$PREFIX" --dest-os=qnx --dest-cpu="$([ "$QNX_CPU" = aarch64 ] && echo arm64 || echo x64)" \
    --cross-compiling --use-prefix-to-find-headers --shared-libuv --shared-ada --shared-brotli --shared-zlib \
    --shared-openssl --shared-cares --shared-nghttp2 --shared-simdjson --shared-simdutf --shared-sqlite --shared-zstd \
    --openssl-use-def-ca-store --with-intl=system-icu --without-corepack --without-npm \
    --shared-libuv-includes="$R$PREFIX/include" --shared-libuv-libpath="$STAGE$PREFIX/lib"
}
# The target compilers are the SDP's GCC driver (<triple>-gcc/g++) rather than
# qcc/q++: gyp's Make generator writes dependency files with -MMD -MF, which qcc
# misreads ("Can't specify ... -o and have multiple files"). It links the same
# runtime (libc++) as q++ -V..._cxx.
# Staged headers come in with -idirafter, after the include paths of the
# sources Node bundles: with -I, the abseil component's headers and the copy in
# deps/v8/third_party (the same lts_ namespace) were both included --
# "redefinition of ... absl::lts_20240722::container_internal::TrailingZeros".
# gyp's Make generator, not --ninja: in a cross build the inspector headers
# target exists for the host and the target toolset, both writing the same
# stamp, which ninja rejects ("multiple rules generate .../js_protocol.stamp").
# LDFLAGS_host is read when make runs (out/Makefile: LDFLAGS.host ?= ...).
# DT_RPATH (--disable-new-dtags), not DT_RUNPATH: only the former also covers
# the libraries those libraries load (libicuuc -> libicudata.so.76).
# V8's code generators are built first: their "run_" actions exist for the
# host and the target toolset with the same outputs, Make keeps the target
# copy, and under -j it ran before the host binary was linked (Error 127,
# "gen-regexp-special-case: No such file").
NODE_HOST_TOOLS="gen-regexp-special-case torque bytecode_builtins_list_generator"
do_build() { local HL="$BUILD_DIR/host/node-$VERSION-libs"
  LDFLAGS_host="-L$HL/lib -Wl,-rpath,$HL/lib -Wl,--disable-new-dtags" make -C "$S/out" BUILDTYPE=Release -j"$(nproc)" $NODE_HOST_TOOLS && \
  LDFLAGS_host="-L$HL/lib -Wl,-rpath,$HL/lib -Wl,--disable-new-dtags" make -C "$S/out" BUILDTYPE=Release -j"$(nproc)"; }
do_install() { install -d "$STAGE$PREFIX/bin" && install -m755 "$S/out/Release/node" "$STAGE$PREFIX/bin/" && \
  cd "$S" && python3 tools/install.py install --dest-dir "$STAGE" --prefix "$PREFIX" --headers-only; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
