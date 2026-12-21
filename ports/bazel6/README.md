# bazel6 6.6.0

> Fast, scalable build and test tool (Bazel 6, the bazel command) with the QNX port from qnx-ports

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/bazelbuild/bazel/releases/download/6.6.0/bazel-6.6.0-dist.zip |
| SHA-256 | `276c395ab589d36317b52d3cddf70c026a975793c53f3e855c4f104e10da7fcd` |
| Build system | custom (see recipe) |
| QNX patches | 6 |
| Build dependencies | [`openjdk25`](../openjdk25/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_bazel6`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `bazel6`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`bazel6`](https://openqnx.github.io/oss/package/x86_64/bazel6.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/bazel6.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add bazel6` (dependencies come along); one version: `apk add bazel6=<version>` | `apk del bazel6` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install bazel6` (dependencies first) | `oss-get remove bazel6` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-bazel6 && /usr/local/bin/qnx-port-tests/test_bazel6    # its on-target test, from tests-8.0.6-<arch>
apk del bazel6 qnx-test-bazel6
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/bazel6.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/bazel6.list
rm var/lib/manual/bazel6.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild bazel6` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (34 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild openjdk25
```

<details><summary>Full build chain (34)</summary>

[`avahi`](../avahi/) [`brotli`](../brotli/) [`bzip2`](../bzip2/) [`ca-certificates`](../ca-certificates/) [`cups`](../cups/) [`dbus`](../dbus/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`glib`](../glib/) [`gobject-introspection`](../gobject-introspection/) [`java-cacerts`](../java-cacerts/) [`java-common`](../java-common/) [`lcms2`](../lcms2/) [`libdaemon`](../libdaemon/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libunistring`](../libunistring/) [`libxcrypt`](../libxcrypt/) [`ncurses`](../ncurses/) [`openjdk25`](../openjdk25/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://github.com/bazelbuild/bazel/releases/download/6.6.0/bazel-6.6.0-dist.zip
mkdir -p dist src/bazel6
curl -fL -o dist/$(basename $URL) $URL
echo "276c395ab589d36317b52d3cddf70c026a975793c53f3e855c4f104e10da7fcd  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/bazel6 --strip-components=1
```

### 3. Apply the QNX patches

6 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/bazel6 < ports/bazel6/patches/0001-qnx-support.patch
patch -p1 -d src/bazel6 < ports/bazel6/patches/0002-qnx-usr-local-java-and-bash.patch
patch -p1 -d src/bazel6 < ports/bazel6/patches/0003-bootstrap-javac-proc-full-space.patch
patch -p1 -d src/bazel6 < ports/bazel6/patches/0004-compile-sh-target-platform.patch
patch -p1 -d src/bazel6 < ports/bazel6/patches/0005-qnx-newlocale-throws.patch
patch -p1 -d src/bazel6 < ports/bazel6/patches/0006-qnx-dirent-type-of-symlinks.patch
```

**[`0001-qnx-support.patch`](patches/0001-qnx-support.patch)** — QNX's own port of Bazel 6.5.0 (qnx-ports/aports, extra/bazel6, its qnx.patch on the upstream 6.5.0 distribution archive; the bazel6 package oss.qnx.com ships): QNX as an operating system Bazel knows -- OS.QNX in the server (shell, platform and CPU detection: @platforms//os:qnx, the CPU values qnx_x64 and qnx_arm64, the JNI library name), the //src/conditions:qnx settings and what they select (the BSD variants of the client's and the JNI library's system code, -lsocket for the client, no Linux sandbox, the JDK's include/qnx/jni_md.h), the system calls QNX does differently (statvfs() for the file system type, no d_type in struct dirent: the type comes from the dirent's stat extension or fstatat(); fchmod() on a directory answers ENOSYS: fchmodat() on "."; st_mtim instead of st_mtimespec; no /proc/thread-self/children; <gulliver.h> for the little-endian conversions; no mapping past the end of a file), the automatic C++ toolchain for a compiler on QNX itself (libc++, -D_QNX_SOURCE, no module maps, no layering check), unzip called with -d before the archive (QNX's busybox unzip), javac's -proc:full for JDK 25 in the bootstrap (6.6.0 has the --add-opens of QNX's file upstream, so that hunk is dropped), and protobuf 3.19.6, gRPC 1.47.0 and Abseil 20230802.0 taken from QNX's forks of them (github.com/qnx-ports, tags qnx-v3.19.6, qnx-v1.47.0, qnx-20230802.0) instead of the copies in the archive's derived/distdir. Otherwise unchanged from QNX's file.

Touches: `distdir_deps.bzl`, `scripts/bootstrap/compile.sh`, `scripts/packages/template_bin.sh`, `src/conditions/BUILD`, `src/conditions/BUILD.tools`, `src/main/cpp/BUILD` … · Upstream status: QNX-specific (from qnx-ports)

**[`0002-qnx-usr-local-java-and-bash.patch`](patches/0002-qnx-usr-local-java-and-bash.patch)** — The JDK and bash where this tree installs them: /usr/local.

> QNX's patch names /usr/lib/jvm/java-25-openjdk as the Java the client starts
> the server with when JAVA_HOME is not set, and leaves the shell for genrules
> and tests at Bazel's fallback, /bin/bash: where QNX's own packages put them.
> The openjdk25 and bash packages built here install under /usr/local, and a
> QNX system has no /bin/bash of its own, so Bazel started without JAVA_HOME
> found no Java, and every genrule failed to start its shell. Both defaults
> name the /usr/local paths on QNX, as Bazel does for FreeBSD and OpenBSD
> (--server_javabase, JAVA_HOME and --shell_executable / BAZEL_SH still
> override them).

Touches: `src/main/cpp/blaze_util_bsd.cc`, `src/main/java/com/google/devtools/build/lib/bazel/rules/BazelRuleClassProvider.java` · Upstream status: QNX-specific

**[`0003-bootstrap-javac-proc-full-space.patch`](patches/0003-bootstrap-javac-proc-full-space.patch)** — A space before -proc:full in the bootstrap Java rules.

> QNX's patch adds javac's -proc:full (annotation processing, which JDK 23 and
> later no longer run by default) to the command bootstrap_java_library
> writes, but appends it to the joined --javacopt options without a space:
> with the bootstrap's --javacopt="-g -source 11 -target 11" the command reads
> "-target 11-proc:full", which javac takes as the target release. The option
> is separated like the others.

Touches: `tools/build_rules/java_rules_skylark.bzl` · Upstream status: QNX-specific

**[`0004-compile-sh-target-platform.patch`](patches/0004-compile-sh-target-platform.patch)** — compile.sh: build Bazel for another platform (BAZEL_TARGET_PLATFORM).

> compile.sh always builds the final Bazel for the machine it runs on: it
> passes --platforms=@local_config_platform//:host after EXTRA_BAZEL_ARGS, so
> a --platforms given there is overridden. QNX builds its package on QNX and
> never needed more. Built from Linux for QNX, the bootstrap Bazel (Java, run
> by the build machine's JDK) has to build //src:bazel_nojdk for the QNX
> platform, with the tools the build runs (protoc, the gRPC plugins, singlejar,
> ijar) still built for the build machine: BAZEL_TARGET_PLATFORM names the
> target platform, and the host platform stays the local one. Unset, nothing
> changes.

Touches: `compile.sh` · Upstream status: QNX-specific

**[`0005-qnx-newlocale-throws.patch`](patches/0005-qnx-newlocale-throws.patch)** — The client does not abort when the ISO-8859-1 locale is not there.

> Before it starts the server the client asks newlocale() whether the locale
> en_US.ISO-8859-1 exists, and only then puts it in the server's environment.
> On QNX newlocale() comes from the C++ library, and for a locale the system
> does not have it throws std::runtime_error instead of returning 0: every
> command that needs the server ended with "terminate called after throwing an
> instance of 'std::runtime_error' what(): can not set locale" (bazel --version,
> answered by the client alone, still worked). The exception is taken as the
> answer "not available", so the server keeps the user's locale, as on any
> system without that locale.

Touches: `src/main/cpp/blaze.cc` · Upstream status: QNX-specific

**[`0006-qnx-dirent-type-of-symlinks.patch`](patches/0006-qnx-dirent-type-of-symlinks.patch)** — A symbolic link in a directory listing is reported as a link.

> QNX's struct dirent has no d_type; QNX's patch takes the type from the
> entry's stat extension, and where the file system gives none, from fstatat()
> -- called without AT_SYMLINK_NOFOLLOW also when the caller asked for the
> entries themselves. A link to a directory was then listed as a directory.
> The server trusts that type: it did not see that bazel-<workspace>, the
> convenience link a build leaves in the workspace, is a link into its own
> output tree, so after the first build "bazel query //..." (any recursive
> pattern) walked into the execution root and failed on the packages of
> external/bazel_tools ("error loading package under directory ''"). The
> fallback now stats the entry itself unless links are to be followed.

Touches: `src/main/native/unix_jni.cc` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/bazel6; B=build/$QNX_ARCH/bazel6; mkdir -p $B
```

```bash
do_configure() {
  local boot cpu bcpu tp inc d
  boot=$(_bazel_boot_jdk) || { echo "no JDK (21 or later) for the build machine: set BOOT_JDK or unpack one in hosttools/boot-jdk (see the openjdk25 recipe)"; return 1; }
  inc="$STAGE_SYSROOT$PREFIX/lib/jvm/java-25-openjdk/include/qnx"
  [ -f "$inc/jni_md.h" ] || { echo "no $inc/jni_md.h: build openjdk25 first"; return 1; }
  # compile.sh builds inside its source tree (output/, scripts/bootstrap/BUILD),
  # and the tree is shared by both architectures: a copy per build directory.
  # Bazel leaves directories of an interrupted build without write permission.
  [ ! -d "$B" ] || chmod -R u+w "$B" 2>/dev/null
  rm -rf "$B" && mkdir -p "$B" && cp -a "$S/." "$B/" || return 1
  # The build JDK with the target's jni_md.h (see the header).
  mkdir -p "$B/_jdk/include" || return 1
  for d in "$boot"/*; do [ "$(basename "$d")" = include ] || ln -s "$d" "$B/_jdk/"; done
  ln -s "$boot"/include/* "$B/_jdk/include/" && ln -s "$inc" "$B/_jdk/include/qnx" || return 1
  # The QNX platform and the SDP's gcc as its C++ toolchain. gcc, not g++, is
  # the driver for compiling and linking, as in every Bazel Unix toolchain: the
  # C++ library is named for the link (libc++, QNX's; -lsocket where needed is
  # in the patched BUILD files). The SDP's gcc reads QNX_HOST and QNX_TARGET
  # (--action_env in do_build). Headers it finds by itself are declared by
  # directory: Bazel checks every included file against that list.
  if [ "$QNX_CPU" = aarch64 ]; then cpu=qnx_arm64 bcpu=aarch64; else cpu=qnx_x64 bcpu=x86_64; fi
  tp="$QNX_HOST/usr/bin/nto$QNX_CPU"
  # protobuf's BUILD links -lpthread on everything that is not Android or
  # MSVC, and Bazel's own blaze_util library -lrt on everything it has no
  # condition for. QNX 8 has those functions in libc and the SDP neither
  # library: empty archives of those names, on the toolchain's library path.
  mkdir -p "$B/qnx_cross/lib" || return 1
  for d in pthread rt; do printf '!<arch>\n' > "$B/qnx_cross/lib/lib$d.a" || return 1; done
  mkdir -p "$B/qnx_cross" && cat > "$B/qnx_cross/BUILD" <<EOF
load("@bazel_tools//tools/cpp:unix_cc_toolchain_config.bzl", "cc_toolchain_config")

package(default_visibility = ["//visibility:public"])

platform(
    name = "target",
    constraint_values = ["@platforms//os:qnx", "@platforms//cpu:$bcpu"],
)

filegroup(name = "empty")

cc_toolchain_config(
    name = "config",
    cpu = "$cpu",
    compiler = "gcc",
    toolchain_identifier = "qnx-sdp-gcc-$cpu",
    host_system_name = "local",
    target_system_name = "$QNX_TRIPLE",
    target_libc = "qnx",
    abi_version = "qnx8",
    abi_libc_version = "qnx8",
    cxx_builtin_include_directories = [
        "$QNX_HOST",
        "$QNX_TARGET",
        "$(readlink -f "$QNX_HOST")",
        "$(readlink -f "$QNX_TARGET")",
    ],
    tool_paths = {
        "gcc": "$tp-gcc",
        "cpp": "$tp-cpp",
        "ar": "$tp-ar",
        "ld": "$tp-ld",
        "nm": "$tp-nm",
        "objcopy": "$tp-objcopy",
        "objdump": "$tp-objdump",
        "strip": "$tp-strip",
        "gcov": "$tp-gcov",
        "llvm-cov": "/bin/false",
        "dwp": "/bin/false",
    },
    compile_flags = ["-D_QNX_SOURCE", "-w"$(printf ', "%s"' $QNX_PREFIX_MAP_FLAGS)],
    dbg_compile_flags = ["-g"],
    opt_compile_flags = ["-g0", "-O2", "-DNDEBUG", "-ffunction-sections", "-fdata-sections"],
    cxx_flags = ["-std=c++17"],
    link_flags = ["-L$B/qnx_cross/lib"],
    link_libs = ["-lc++", "-lm"],
    opt_link_flags = ["-Wl,--gc-sections"],
    unfiltered_compile_flags = [
        "-no-canonical-prefixes",
        "-fno-canonical-system-headers",
        "-Wno-builtin-macro-redefined",
        "-D__DATE__=\"redacted\"",
        "-D__TIMESTAMP__=\"redacted\"",
        "-D__TIME__=\"redacted\"",
    ],
    supports_start_end_lib = False,
)

cc_toolchain(
    name = "cc",
    toolchain_identifier = "qnx-sdp-gcc-$cpu",
    toolchain_config = ":config",
    all_files = ":empty",
    ar_files = ":empty",
    as_files = ":empty",
    compiler_files = ":empty",
    dwp_files = ":empty",
    linker_files = ":empty",
    objcopy_files = ":empty",
    strip_files = ":empty",
    supports_param_files = 1,
)

toolchain(
    name = "toolchain",
    target_compatible_with = ["@platforms//os:qnx", "@platforms//cpu:$bcpu"],
    toolchain = ":cc",
    toolchain_type = "@bazel_tools//tools/cpp:toolchain_type",
)

# For --crosstool_top: Bazel 6 still analyzes the suite that option names for
# the target's --cpu, also when the toolchain itself comes from toolchain
# resolution, and the automatic one (@local_config_cc) knows the build
# machine's CPU only.
cc_toolchain_suite(
    name = "suite",
    toolchains = {
        "$cpu": ":cc",
        "$cpu|gcc": ":cc",
    },
)
EOF
}
```

```bash
do_build() {
  local cpu; cpu=$([ "$QNX_CPU" = aarch64 ] && echo qnx_arm64 || echo qnx_x64)
  cd "$B" && env -u CC -u CXX -u CPP -u AR -u LD -u CFLAGS -u CXXFLAGS -u CPPFLAGS -u LDFLAGS \
    -u BAZEL -u JAVA_TOOL_OPTIONS \
    JAVA_HOME="$B/_jdk" BAZEL_WRKDIR="$B/_work" EMBED_LABEL="$VERSION" VERBOSE=yes \
    BAZEL_TARGET_PLATFORM=//qnx_cross:target \
    EXTRA_BAZEL_ARGS="--tool_java_runtime_version=local_jdk --cpu=$cpu --incompatible_enable_cc_toolchain_resolution --extra_toolchains=//qnx_cross:toolchain --crosstool_top=//qnx_cross:suite --host_crosstool_top=@bazel_tools//tools/cpp:toolchain --action_env=QNX_HOST --action_env=QNX_TARGET --jobs=${JOBS:-$(nproc)}" \
    bash ./compile.sh
}
```

```bash
do_install() {
  local f="$B/output/bazel"
  [ -f "$f" ] || { echo "no $f"; return 1; }
  grep -aq 'ldqnx-64\.so' "$f" || { echo "$f is not a QNX program (no ldqnx-64.so interpreter)"; return 1; }
  # (no "unzip -l | grep -q": grep leaving early fails the pipeline under pipefail)
  unzip -tq "$f" >/dev/null && unzip -tq "$f" A-server.jar >/dev/null || { echo "$f: the appended archive is damaged or has no server jar"; return 1; }
  install -d "$STAGE$PREFIX/bin" && install -m755 "$f" "$STAGE$PREFIX/bin/bazel"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Bazel 6.6.0 (the bazel command: the C++ client with the Java server and the embedded tools appended to it as a zip archive), installed as /usr/local/bin/bazel. Carries QNX's own port: qnx-ports/aports extra/bazel6, the bazel6 6.5.0 package oss.qnx.com ships -- its qnx.patch on upstream's distribution archive is patches/0001 (on 6.6.0 without its --add-opens hunk, upstream now). The server runs on the openjdk25 package (patches/0002: its place under /usr/local, and bash's). Built here as a cross build from Linux; QNX builds its package on QNX, with Bazel bootstrapping itself there. Upstream's compile.sh does it in two steps, and both run on the build machine: 1. javac compiles Bazel's Java sources into a bootstrap Bazel (a jar, no native code), run by the build machine's JDK: BOOT_JDK, or hosttools/boot-jdk (the boot JDK of the openjdk25 recipe), or the Linux JDK that recipe builds. A JDK 21 or later (-proc:full); QNX builds with 25. 2. that Bazel builds //src:bazel_nojdk. The server jar is the same for every platform; the client, the JNI library (libunix_jni.so), process-wrapper, build-runfiles and daemonize are C++ and are built for QNX: the target platform is //qnx_cross:target (@platforms//os:qnx + the CPU; patches/0004 lets compile.sh take it), and the C++ toolchain for it is the SDP's gcc, described in qnx_cross/BUILD, which do_configure writes because it holds this machine's SDP paths. The tools the build itself runs (protoc, the gRPC plugins, singlejar, ijar) are built for the build machine by Bazel's own automatic toolchain (gcc/g++ on PATH). --cpu=qnx_x64 / qnx_arm64 is what Bazel on QNX detects for itself: with the build machine's value (k8) Abseil's BUILD files would add x86 options (-maes -msse4.1) to an aarch64 build. libunix_jni.so includes the JDK's jni_md.h for the *target*, which the patched BUILD files take from the JDK Bazel runs on (include/qnx/jni_md.h): a Linux JDK has include/linux only. do_configure makes a directory of links to the build JDK with the staged openjdk25's include/qnx added, and that is JAVA_HOME for the build; hence openjdk25 in DEPS. protobuf, gRPC and Abseil: patches/0001 replaces the copies in the archive's derived/distdir by QNX's forks (they carry the QNX source changes). do_fetch downloads the three with pinned checksums into derived/distdir, so the build takes them from there (--distdir) and needs no network. The installed file is not stripped: stripping cuts off the appended archive. No bash completion: generating it runs the built bazel.
- The server is started with openjdk25's java, genrules and tests with bash (patches/0002): programs Bazel executes, no DT_NEEDED names them.
- QNX's forks, as patches/0001 names them in distdir_deps.bzl: URL, SHA-256.
- A zip archive without a top-level directory: the default fetch (tar, --strip-components=1) cannot unpack it.
- For --crosstool_top: Bazel 6 still analyzes the suite that option names for the target's --cpu, also when the toolchain itself comes from toolchain resolution, and the automatic one (@local_config_cc) knows the build machine's CPU only.
- Without the target's compiler variables: Bazel's automatic toolchain for the build machine reads CC, and compile.sh hands the whole environment on. BAZEL_WRKDIR keeps the bootstrap's output, Bazel's output base and its temporary files inside the build directory. EMBED_LABEL is what "bazel --version" prints. --tool_java_runtime_version=local_jdk as in QNX's build: the Java tools run on the build JDK, nothing is downloaded. --crosstool_top/--host_crosstool_top: see the suite in qnx_cross/BUILD; the tools for the build machine keep the automatic toolchain.
- output/bazel must be a QNX program with its archive intact (unzip -t reads the appended archive; the server jar is in it).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH bazel6`.

### 5. What it installs

1 files under `/usr/local`, 1 programs.

```
/usr/local/bin/bazel
```

The complete list is `stage/<arch>/.manifest/bazel6` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa bazel6
ls dists/8.0/*/ | grep '^bazel6-'
```

This writes `bazel6-<ver>-r0.tar.gz` (run time) and `bazel6-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add bazel6
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/bazel6-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/bazel6-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_bazel6`](../../tests/src/) links bazel6 the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-bazel6`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-bazel6
/usr/local/bin/qnx-port-tests/test_bazel6
```

```
== bazel6 ==
  ok   ...
PASS bazel6
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_bazel6` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_bazel6`](../../tests/src/) -- a program linked against bazel6 the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`.

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bazel6 6.5.0-r1 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/bazel6-6.5.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bazel6 6.6.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/bazel6-6.6.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bazel6 6.5.0-r0 | ❌ FAIL | 2026-12-10 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bazel6 6.5.0-r1 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/x86_64/bazel6-6.5.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | bazel6 6.6.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/bazel6-6.6.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **6.6.0**. Kept from earlier: `6.5.0` ([recipe and patches](versions/6.5.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add bazel6=<version>`), sources in `ported/bazel6/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates bazel6`; port one with `scripts/port-update bazel6`.

<details><summary>recipe.sh</summary>

```bash
# Bazel 6.6.0 (the bazel command: the C++ client with the Java server and the
# embedded tools appended to it as a zip archive), installed as
# /usr/local/bin/bazel. Carries QNX's own port: qnx-ports/aports extra/bazel6,
# the bazel6 6.5.0 package oss.qnx.com ships -- its qnx.patch on upstream's
# distribution archive is patches/0001 (on 6.6.0 without its --add-opens hunk, upstream now). The server runs on the
# openjdk25 package (patches/0002: its place under /usr/local, and bash's).
#
# Built here as a cross build from Linux; QNX builds its package on QNX, with
# Bazel bootstrapping itself there. Upstream's compile.sh does it in two steps,
# and both run on the build machine:
#  1. javac compiles Bazel's Java sources into a bootstrap Bazel (a jar, no
#     native code), run by the build machine's JDK: BOOT_JDK, or
#     hosttools/boot-jdk (the boot JDK of the openjdk25 recipe), or the Linux
#     JDK that recipe builds. A JDK 21 or later (-proc:full); QNX builds with 25.
#  2. that Bazel builds //src:bazel_nojdk. The server jar is the same for every
#     platform; the client, the JNI library (libunix_jni.so), process-wrapper,
#     build-runfiles and daemonize are C++ and are built for QNX: the target
#     platform is //qnx_cross:target (@platforms//os:qnx + the CPU;
#     patches/0004 lets compile.sh take it), and the C++ toolchain for it is
#     the SDP's gcc, described in qnx_cross/BUILD, which do_configure writes
#     because it holds this machine's SDP paths. The tools the build itself
#     runs (protoc, the gRPC plugins, singlejar, ijar) are built for the build
#     machine by Bazel's own automatic toolchain (gcc/g++ on PATH).
# --cpu=qnx_x64 / qnx_arm64 is what Bazel on QNX detects for itself: with the
# build machine's value (k8) Abseil's BUILD files would add x86 options
# (-maes -msse4.1) to an aarch64 build.
#
# libunix_jni.so includes the JDK's jni_md.h for the *target*, which the
# patched BUILD files take from the JDK Bazel runs on (include/qnx/jni_md.h):
# a Linux JDK has include/linux only. do_configure makes a directory of links
# to the build JDK with the staged openjdk25's include/qnx added, and that is
# JAVA_HOME for the build; hence openjdk25 in DEPS.
#
# protobuf, gRPC and Abseil: patches/0001 replaces the copies in the archive's
# derived/distdir by QNX's forks (they carry the QNX source changes). do_fetch
# downloads the three with pinned checksums into derived/distdir, so the build
# takes them from there (--distdir) and needs no network.
#
# The installed file is not stripped: stripping cuts off the appended archive.
# No bash completion: generating it runs the built bazel.
VERSION=6.6.0
TARBALL=https://github.com/bazelbuild/bazel/releases/download/6.6.0/bazel-6.6.0-dist.zip
SHA256=276c395ab589d36317b52d3cddf70c026a975793c53f3e855c4f104e10da7fcd
DEPS="openjdk25"
# The server is started with openjdk25's java, genrules and tests with bash
# (patches/0002): programs Bazel executes, no DT_NEEDED names them.
RUNTIME_DEPS="openjdk25 bash"
BUILDSYS=custom
# QNX's forks, as patches/0001 names them in distdir_deps.bzl: URL, SHA-256.
_BAZEL_FORKS="
https://github.com/qnx-ports/protobuf/archive/qnx-v3.19.6.tar.gz 06897227957e7b5b361922729a6aa02f5eb86239598c80c76c646de7347a4eb2
https://github.com/qnx-ports/grpc/archive/qnx-v1.47.0.tar.gz 20b641cef20249350b08da91833332b551a1f78264f626bbf21ce22efbe91b76
https://github.com/qnx-ports/abseil-cpp/archive/qnx-20230802.0.tar.gz cb72959836f2c98b673a7ce66ce6b7c8a2870e191c0faa68793ddc82ebc37892
"
# A zip archive without a top-level directory: the default fetch (tar,
# --strip-components=1) cannot unpack it.
do_fetch() {
  local tb="$WS/dist/$(basename "$TARBALL")" u s f; mkdir -p "$WS/dist" "$SRCROOT"
  [ -f "$tb" ] || curl -fsSL --retry 3 -o "$tb" "$TARBALL" || return 1
  echo "$SHA256  $tb" | sha256sum -c --status || { echo "bazel6: checksum mismatch: $tb"; return 1; }
  unzip -q -d "$SRCROOT" "$tb" || return 1
  # Bazel looks a repository's archive up in --distdir by the URL's file name.
  # dist/ keeps them under the project's name too: the three would collide.
  while read -r u s; do
    [ -n "$u" ] || continue
    f="$WS/dist/bazel6-$(echo "$u" | cut -d/ -f5)-$(basename "$u")"
    [ -f "$f" ] || curl -fsSL --retry 3 -o "$f" "$u" || return 1
    echo "$s  $f" | sha256sum -c --status || { echo "bazel6: checksum mismatch: $f"; return 1; }
    cp "$f" "$SRCROOT/derived/distdir/$(basename "$u")" || return 1
  done <<EOF
$_BAZEL_FORKS
EOF
}
_bazel_boot_jdk() {
  local j
  for j in "${BOOT_JDK:-}" "$WS/hosttools/boot-jdk" "$BUILD_DIR"/host/openjdk25-*/images/jdk; do
    [ -n "$j" ] && [ -x "$j/bin/javac" ] && { echo "$j"; return 0; }
  done
  return 1
}
do_configure() {
  local boot cpu bcpu tp inc d
  boot=$(_bazel_boot_jdk) || { echo "no JDK (21 or later) for the build machine: set BOOT_JDK or unpack one in hosttools/boot-jdk (see the openjdk25 recipe)"; return 1; }
  inc="$STAGE_SYSROOT$PREFIX/lib/jvm/java-25-openjdk/include/qnx"
  [ -f "$inc/jni_md.h" ] || { echo "no $inc/jni_md.h: build openjdk25 first"; return 1; }
  # compile.sh builds inside its source tree (output/, scripts/bootstrap/BUILD),
  # and the tree is shared by both architectures: a copy per build directory.
  # Bazel leaves directories of an interrupted build without write permission.
  [ ! -d "$B" ] || chmod -R u+w "$B" 2>/dev/null
  rm -rf "$B" && mkdir -p "$B" && cp -a "$S/." "$B/" || return 1
  # The build JDK with the target's jni_md.h (see the header).
  mkdir -p "$B/_jdk/include" || return 1
  for d in "$boot"/*; do [ "$(basename "$d")" = include ] || ln -s "$d" "$B/_jdk/"; done
  ln -s "$boot"/include/* "$B/_jdk/include/" && ln -s "$inc" "$B/_jdk/include/qnx" || return 1
  # The QNX platform and the SDP's gcc as its C++ toolchain. gcc, not g++, is
  # the driver for compiling and linking, as in every Bazel Unix toolchain: the
  # C++ library is named for the link (libc++, QNX's; -lsocket where needed is
  # in the patched BUILD files). The SDP's gcc reads QNX_HOST and QNX_TARGET
  # (--action_env in do_build). Headers it finds by itself are declared by
  # directory: Bazel checks every included file against that list.
  if [ "$QNX_CPU" = aarch64 ]; then cpu=qnx_arm64 bcpu=aarch64; else cpu=qnx_x64 bcpu=x86_64; fi
  tp="$QNX_HOST/usr/bin/nto$QNX_CPU"
  # protobuf's BUILD links -lpthread on everything that is not Android or
  # MSVC, and Bazel's own blaze_util library -lrt on everything it has no
  # condition for. QNX 8 has those functions in libc and the SDP neither
  # library: empty archives of those names, on the toolchain's library path.
  mkdir -p "$B/qnx_cross/lib" || return 1
  for d in pthread rt; do printf '!<arch>\n' > "$B/qnx_cross/lib/lib$d.a" || return 1; done
  mkdir -p "$B/qnx_cross" && cat > "$B/qnx_cross/BUILD" <<EOF
load("@bazel_tools//tools/cpp:unix_cc_toolchain_config.bzl", "cc_toolchain_config")

package(default_visibility = ["//visibility:public"])

platform(
    name = "target",
    constraint_values = ["@platforms//os:qnx", "@platforms//cpu:$bcpu"],
)

filegroup(name = "empty")

cc_toolchain_config(
    name = "config",
    cpu = "$cpu",
    compiler = "gcc",
    toolchain_identifier = "qnx-sdp-gcc-$cpu",
    host_system_name = "local",
    target_system_name = "$QNX_TRIPLE",
    target_libc = "qnx",
    abi_version = "qnx8",
    abi_libc_version = "qnx8",
    cxx_builtin_include_directories = [
        "$QNX_HOST",
        "$QNX_TARGET",
        "$(readlink -f "$QNX_HOST")",
        "$(readlink -f "$QNX_TARGET")",
    ],
    tool_paths = {
        "gcc": "$tp-gcc",
        "cpp": "$tp-cpp",
        "ar": "$tp-ar",
        "ld": "$tp-ld",
        "nm": "$tp-nm",
        "objcopy": "$tp-objcopy",
        "objdump": "$tp-objdump",
        "strip": "$tp-strip",
        "gcov": "$tp-gcov",
        "llvm-cov": "/bin/false",
        "dwp": "/bin/false",
    },
    compile_flags = ["-D_QNX_SOURCE", "-w"$(printf ', "%s"' $QNX_PREFIX_MAP_FLAGS)],
    dbg_compile_flags = ["-g"],
    opt_compile_flags = ["-g0", "-O2", "-DNDEBUG", "-ffunction-sections", "-fdata-sections"],
    cxx_flags = ["-std=c++17"],
    link_flags = ["-L$B/qnx_cross/lib"],
    link_libs = ["-lc++", "-lm"],
    opt_link_flags = ["-Wl,--gc-sections"],
    unfiltered_compile_flags = [
        "-no-canonical-prefixes",
        "-fno-canonical-system-headers",
        "-Wno-builtin-macro-redefined",
        "-D__DATE__=\"redacted\"",
        "-D__TIMESTAMP__=\"redacted\"",
        "-D__TIME__=\"redacted\"",
    ],
    supports_start_end_lib = False,
)

cc_toolchain(
    name = "cc",
    toolchain_identifier = "qnx-sdp-gcc-$cpu",
    toolchain_config = ":config",
    all_files = ":empty",
    ar_files = ":empty",
    as_files = ":empty",
    compiler_files = ":empty",
    dwp_files = ":empty",
    linker_files = ":empty",
    objcopy_files = ":empty",
    strip_files = ":empty",
    supports_param_files = 1,
)

toolchain(
    name = "toolchain",
    target_compatible_with = ["@platforms//os:qnx", "@platforms//cpu:$bcpu"],
    toolchain = ":cc",
    toolchain_type = "@bazel_tools//tools/cpp:toolchain_type",
)

# For --crosstool_top: Bazel 6 still analyzes the suite that option names for
# the target's --cpu, also when the toolchain itself comes from toolchain
# resolution, and the automatic one (@local_config_cc) knows the build
# machine's CPU only.
cc_toolchain_suite(
    name = "suite",
    toolchains = {
        "$cpu": ":cc",
        "$cpu|gcc": ":cc",
    },
)
EOF
}
# Without the target's compiler variables: Bazel's automatic toolchain for the
# build machine reads CC, and compile.sh hands the whole environment on.
# BAZEL_WRKDIR keeps the bootstrap's output, Bazel's output base and its
# temporary files inside the build directory. EMBED_LABEL is what
# "bazel --version" prints. --tool_java_runtime_version=local_jdk as in QNX's
# build: the Java tools run on the build JDK, nothing is downloaded.
# --crosstool_top/--host_crosstool_top: see the suite in qnx_cross/BUILD; the
# tools for the build machine keep the automatic toolchain.
do_build() {
  local cpu; cpu=$([ "$QNX_CPU" = aarch64 ] && echo qnx_arm64 || echo qnx_x64)
  cd "$B" && env -u CC -u CXX -u CPP -u AR -u LD -u CFLAGS -u CXXFLAGS -u CPPFLAGS -u LDFLAGS \
    -u BAZEL -u JAVA_TOOL_OPTIONS \
    JAVA_HOME="$B/_jdk" BAZEL_WRKDIR="$B/_work" EMBED_LABEL="$VERSION" VERBOSE=yes \
    BAZEL_TARGET_PLATFORM=//qnx_cross:target \
    EXTRA_BAZEL_ARGS="--tool_java_runtime_version=local_jdk --cpu=$cpu --incompatible_enable_cc_toolchain_resolution --extra_toolchains=//qnx_cross:toolchain --crosstool_top=//qnx_cross:suite --host_crosstool_top=@bazel_tools//tools/cpp:toolchain --action_env=QNX_HOST --action_env=QNX_TARGET --jobs=${JOBS:-$(nproc)}" \
    bash ./compile.sh
}
# output/bazel must be a QNX program with its archive intact (unzip -t reads
# the appended archive; the server jar is in it).
do_install() {
  local f="$B/output/bazel"
  [ -f "$f" ] || { echo "no $f"; return 1; }
  grep -aq 'ldqnx-64\.so' "$f" || { echo "$f is not a QNX program (no ldqnx-64.so interpreter)"; return 1; }
  # (no "unzip -l | grep -q": grep leaving early fails the pipeline under pipefail)
  unzip -tq "$f" >/dev/null && unzip -tq "$f" A-server.jar >/dev/null || { echo "$f: the appended archive is damaged or has no server jar"; return 1; }
  install -d "$STAGE$PREFIX/bin" && install -m755 "$f" "$STAGE$PREFIX/bin/bazel"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
