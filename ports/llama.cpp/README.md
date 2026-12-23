# llama.cpp 1.2.0

> LLM inference in C/C++

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/ggml-org/llama.cpp.git (tag `v1.2.0`) |
| Build system | CMake |
| QNX patches | 3 |
| Build dependencies | none |
| Run-time dependencies | [`openssl`](../openssl/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_llama_cpp`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `llama.cpp`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`llama.cpp`](https://openqnx.github.io/oss/package/x86_64/llama.cpp.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/llama.cpp.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add llama.cpp` (dependencies come along); one version: `apk add llama.cpp=<version>` | `apk del llama.cpp` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install llama.cpp` (dependencies first) | `oss-get remove llama.cpp` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-llama-cpp && /usr/local/bin/qnx-port-tests/test_llama_cpp    # its on-target test, from tests-8.0.6-<arch>-l
apk del llama.cpp qnx-test-llama-cpp
```

By hand (B-2), from the release `packages-8.0.6-<arch>-l`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-l/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/llama.cpp.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/llama.cpp.list
rm var/lib/manual/llama.cpp.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild llama.cpp` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

No other component has to be built first.

### 2. Get the upstream source

```bash
git clone --depth 1 -b v1.2.0 --recurse-submodules --shallow-submodules \
    https://github.com/ggml-org/llama.cpp.git src/llama.cpp
```

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/llama.cpp < ports/llama.cpp/patches/0001-qnx-path-max-limits.patch
patch -p1 -d src/llama.cpp < ports/llama.cpp/patches/0002-qnx-spawn-cwd.patch
patch -p1 -d src/llama.cpp < ports/llama.cpp/patches/0003-qnx-quantize-no-sa-restart.patch
```

**[`0001-qnx-path-max-limits.patch`](patches/0001-qnx-path-max-limits.patch)** — QNX: PATH_MAX from <limits.h>.

> QNX has no <sys/syslimits.h>, the header download.cpp takes PATH_MAX from
> on systems other than Linux, Windows and AIX; QNX's PATH_MAX is in
> <limits.h>. (arg.cpp no longer needs PATH_MAX, and fs_get_cache_directory()
> now takes the XDG/HOME rule on every system other than Windows and macOS,
> so the cache-directory half of the earlier patch is upstream's own code.)

Touches: `common/download.cpp` · Upstream status: QNX-specific

**[`0002-qnx-spawn-cwd.patch`](patches/0002-qnx-spawn-cwd.patch)** — QNX: start child processes with a working directory.

> llama-server's tools and MCP servers run commands in a given directory
> (server-tools.cpp run_job, subprocess.h subprocess_create_ex). Both use
> posix_spawn_file_actions_addchdir(_np), which QNX does not have: it fails
> to compile. QNX's spawn takes the directory as a descriptor on the spawn
> attributes instead (posix_spawnattr_setcwd_np with POSIX_SPAWN_SETCWD in
> the extended flags), and run_job, which builds its own attributes, uses
> that. subprocess.h passes no attributes: it takes its fork()+exec() path
> on QNX, the one it has for AIX and OpenBSD (the child chdir()s, then
> execvpe(), which QNX's libc has without declaring it; subprocess.h
> declares it itself).

Touches: `vendor/sheredom/subprocess.h`, `tools/server/server-tools.cpp` · Upstream status: QNX-specific

**[`0003-qnx-quantize-no-sa-restart.patch`](patches/0003-qnx-quantize-no-sa-restart.patch)** — llama-quantize: QNX has no SA_RESTART.

> QNX SDP 8.0.6 <signal.h> leaves SA_RESTART undefined ("not supported yet").
> The SIGINT/SIGTERM handler of llama-quantize only sets a flag, so it is
> installed without it there.

Touches: `tools/quantize/quantize.cpp` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/llama.cpp; B=build/$QNX_ARCH/llama.cpp; mkdir -p $B
```

```bash
do_patch() {
  local t="$WS/dist/llama.cpp-ui-b13368-dist.tar.gz" d="$SRCROOT/ui/apps/chat/dist"
  mkdir -p "$WS/dist"
  [ -f "$t" ] || curl -fsSL --retry 3 -o "$t" "$LLAMA_UI_URL" || { rm -f "$t"; return 1; }
  echo "$LLAMA_UI_SHA256  $t" | sha256sum -c --status || { echo "checksum mismatch: $t"; rm -f "$t"; return 1; }
  mkdir -p "$d" && tar xzf "$t" -C "$d" && [ -f "$d/index.html" ]
}
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  local p; mkdir -p "$STAGE$PREFIX/bin"
  for p in "$STAGE$OPT"/bin/llama "$STAGE$OPT"/bin/llama-*; do [ -e "$p" ] && ln -sf "../opt/llama.cpp/bin/${p##*/}" "$STAGE$PREFIX/bin/${p##*/}"; done; return 0
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- llama.cpp: LLM inference in C/C++ on ggml -- the llama library, llama-cli, llama-server, llama-quantize and the other tools, CPU inference. Upstream now tags releases v<major>.<minor>.<patch> next to the build tags bNNNN: v1.2.0 is b13368 (the same commit). The version is the v-tag; the build number is still given (LLAMA_BUILD_NUMBER), as the tools report it and the web UI below is named by it. b9006 (the base of QNX's own port, github.com/qnx-ports/llama.cpp) is kept in versions/0_b9006; its Vulkan patch is gone with the code it changed (not built here anyway).
- It carries its own ggml (libggml*.so, ggml.h), as stable-diffusion.cpp and whisper.cpp each do, in versions that are not interchangeable: each gets a prefix of its own, /usr/local/opt/llama.cpp, its commands linked into bin/. The run path is that prefix's lib/, absolute: QNX's loader does not expand $ORIGIN (docs/porting-hazards.md). No libcurl (models are given as files, not downloaded), no OpenMP (QNX's GCC has no OpenMP runtime: ggml's own thread pool), no Vulkan (not in the SDP).
- llama-server's web UI is no longer in the source tree: upstream builds it with npm or downloads it from a Hugging Face bucket while building, by build number, falling back to "latest". Neither is wanted in a build here (no network while building, the same files every time): the bucket's archive for b13368 is fetched with the source, checked against its SHA-256 and unpacked where the build takes prebuilt assets first (ui/apps/chat/dist, scripts/ui-assets.cmake), and both other ways are switched off above.
- The commands go to the prefix's bin/ and are linked into bin/: the llama-* tools and "llama", one program with the main tools as subcommands (app/).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH llama.cpp`.

### 5. What it installs

88 files under `/usr/local`, 17 programs.

```
/usr/local/bin/llama
/usr/local/bin/llama-batched-bench
/usr/local/bin/llama-bench
/usr/local/bin/llama-cli
/usr/local/bin/llama-completion
/usr/local/bin/llama-cvector-generator
/usr/local/bin/llama-export-lora
/usr/local/bin/llama-fit-params
/usr/local/bin/llama-gguf-split
/usr/local/bin/llama-imatrix
/usr/local/bin/llama-mtmd-cli
/usr/local/bin/llama-perplexity
/usr/local/bin/llama-quantize
/usr/local/bin/llama-results
/usr/local/bin/llama-server
/usr/local/bin/llama-tokenize
...
```

The complete list is `stage/<arch>/.manifest/llama.cpp` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa llama.cpp
ls dists/8.0/*/ | grep '^llama.cpp-'
```

This writes `llama.cpp-<ver>-r0.tar.gz` (run time) and `llama.cpp-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add llama.cpp
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/llama.cpp-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/llama.cpp-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_llama_cpp`](../../tests/src/) links llama.cpp the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-llama-cpp`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-l`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-llama-cpp
/usr/local/bin/qnx-port-tests/test_llama_cpp
```

```
== llama.cpp ==
  ok   ...
PASS llama.cpp
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_llama_cpp` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_llama_cpp`](../../tests/src/) -- a program linked against llama.cpp the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - tiny GGUF model written with the gguf API
   - model loaded (llama architecture, 2 blocks)
   - hyperparameters read back (32 tokens, 32 wide, 2 layers)
   - \"abc\" tokenized as \"▁\" a b c (ids 3 4 5 6)
   - detokenized back to \"abc\"
   - with special tokens: <s> first
   - context created (KV cache for 64 tokens)
   - prompt decoded
   - next-token logits: d = sqrt(32) = 5.657, every other token 0
   - greedy decoding: \"defghijklmnopqrstuvwxyz.\"
   - generation stops at end of text (</s>)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | llama.cpp 0_git-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/llama.cpp-0_git-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | llama.cpp 0_git-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/llama.cpp-0_git-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | llama.cpp 0_git-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/llama.cpp-0_git-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | llama.cpp 1.1.1-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/llama.cpp-1.1.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | llama.cpp 1.2.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/llama.cpp-1.2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | llama.cpp 1.2.0-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/llama.cpp-1.2.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | llama.cpp 0_git-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/llama.cpp-0_git-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | llama.cpp 0_git-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/llama.cpp-0_git-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | llama.cpp 0_git-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/llama.cpp-0_git-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | llama.cpp 1.1.1-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/llama.cpp-1.1.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | llama.cpp 1.2.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/llama.cpp-1.2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | llama.cpp 1.2.0-r1 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/llama.cpp-1.2.0-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.2.0**. Kept from earlier: `0_b9006` ([recipe and patches](versions/0_b9006/)), `1.1.1` ([recipe and patches](versions/1.1.1/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add llama.cpp=<version>`), sources in `ported/llama.cpp/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates llama.cpp`; port one with `scripts/port-update llama.cpp`.

<details><summary>recipe.sh</summary>

```bash
# llama.cpp: LLM inference in C/C++ on ggml -- the llama library, llama-cli,
# llama-server, llama-quantize and the other tools, CPU inference.
# Upstream now tags releases v<major>.<minor>.<patch> next to the
# build tags bNNNN: v1.2.0 is b13368 (the same commit). The version is the
# v-tag; the build number is still given (LLAMA_BUILD_NUMBER), as the tools
# report it and the web UI below is named by it. b9006 (the base of QNX's own
# port, github.com/qnx-ports/llama.cpp) is kept in versions/0_b9006; its
# Vulkan patch is gone with the code it changed (not built here anyway).
VERSION=1.2.0; GIT=https://github.com/ggml-org/llama.cpp.git; REF=v1.2.0
DEPS=""
BUILDSYS=cmake
# It carries its own ggml (libggml*.so, ggml.h), as stable-diffusion.cpp and
# whisper.cpp each do, in versions that are not interchangeable: each gets a
# prefix of its own, /usr/local/opt/llama.cpp, its commands linked into bin/.
# The run path is that prefix's lib/, absolute: QNX's loader does not expand
# $ORIGIN (docs/porting-hazards.md).
# No libcurl (models are given as files, not downloaded), no OpenMP (QNX's GCC
# has no OpenMP runtime: ggml's own thread pool), no Vulkan (not in the SDP).
OPT="$PREFIX/opt/llama.cpp"
CMAKE_ARGS_EXTRA=( -DCMAKE_INSTALL_PREFIX="$OPT" -DCMAKE_INSTALL_RPATH="$OPT/lib" -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON -DBUILD_SHARED_LIBS=ON
                   -DLLAMA_BUILD_TESTS=OFF -DLLAMA_BUILD_EXAMPLES=OFF -DLLAMA_BUILD_TOOLS=ON -DLLAMA_BUILD_SERVER=ON
                   -DGGML_NATIVE=OFF -DGGML_OPENMP=OFF -DGGML_VULKAN=OFF -DGGML_BACKEND_DL=OFF -DLLAMA_BUILD_NUMBER=13368
                   -DLLAMA_BUILD_UI=OFF -DLLAMA_USE_PREBUILT_UI=OFF )
# llama-server's web UI is no longer in the source tree: upstream builds it
# with npm or downloads it from a Hugging Face bucket while building, by build
# number, falling back to "latest". Neither is wanted in a build here (no
# network while building, the same files every time): the bucket's archive for
# b13368 is fetched with the source, checked against its SHA-256 and unpacked
# where the build takes prebuilt assets first (ui/apps/chat/dist,
# scripts/ui-assets.cmake), and both other ways are switched off above.
LLAMA_UI_URL="https://huggingface.co/buckets/ggml-org/llama-ui/resolve/b13368/dist.tar.gz?download=true"
LLAMA_UI_SHA256=6362dd4391467b2fa53f2bfa4a4784cf248aab5c0f3c4a5240d76bcf4c25873e
do_patch() {
  local t="$WS/dist/llama.cpp-ui-b13368-dist.tar.gz" d="$SRCROOT/ui/apps/chat/dist"
  mkdir -p "$WS/dist"
  [ -f "$t" ] || curl -fsSL --retry 3 -o "$t" "$LLAMA_UI_URL" || { rm -f "$t"; return 1; }
  echo "$LLAMA_UI_SHA256  $t" | sha256sum -c --status || { echo "checksum mismatch: $t"; rm -f "$t"; return 1; }
  mkdir -p "$d" && tar xzf "$t" -C "$d" && [ -f "$d/index.html" ]
}
# The commands go to the prefix's bin/ and are linked into bin/: the llama-*
# tools and "llama", one program with the main tools as subcommands (app/).
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  local p; mkdir -p "$STAGE$PREFIX/bin"
  for p in "$STAGE$OPT"/bin/llama "$STAGE$OPT"/bin/llama-*; do [ -e "$p" ] && ln -sf "../opt/llama.cpp/bin/${p##*/}" "$STAGE$PREFIX/bin/${p##*/}"; done; return 0
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
