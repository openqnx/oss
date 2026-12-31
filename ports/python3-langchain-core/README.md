# python3-langchain-core 1.9.8

> Core abstractions of LangChain: messages, prompts, Runnables (LCEL), output parsers, tools

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/be/69/8db7e923dbb296cff5d16ff27c52fc524aff977a7b4a7ec0ee427be2253c/langchain_core-1.9.8-py3-none-any.whl |
| SHA-256 | `3185da87973748b3218a18e6c15333112f21c9d862bb0597c5d9ff6bc8e6997f` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-certifi`](../python3-certifi/) [`python3-httpx`](../python3-httpx/) [`python3-jsonpatch`](../python3-jsonpatch/) [`python3-jsonpointer`](../python3-jsonpointer/) [`python3-langchain-protocol`](../python3-langchain-protocol/) [`python3-langsmith`](../python3-langsmith/) [`python3-packaging`](../python3-packaging/) [`python3-pydantic`](../python3-pydantic/) [`python3-pyyaml`](../python3-pyyaml/) [`python3-tenacity`](../python3-tenacity/) [`python3-typing-extensions`](../python3-typing-extensions/) [`python3-uuid-utils`](../python3-uuid-utils/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_langchain_core`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-langchain-core`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-langchain-core`](https://openqnx.github.io/oss/package/x86_64/python3-langchain-core.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-langchain-core.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-langchain-core` (dependencies come along); one version: `apk add python3-langchain-core=<version>` | `apk del python3-langchain-core` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-langchain-core` (dependencies first) | `oss-get remove python3-langchain-core` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-langchain-core && /usr/local/bin/qnx-port-tests/test_python3_langchain_core    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-langchain-core qnx-test-python3-langchain-core
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-langchain-core.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-langchain-core.list
rm var/lib/manual/python3-langchain-core.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-langchain-core` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (48 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 python3-certifi python3-httpx python3-jsonpatch python3-jsonpointer python3-langchain-protocol python3-langsmith python3-packaging python3-pydantic python3-pyyaml python3-tenacity python3-typing-extensions python3-uuid-utils
```

<details><summary>Full build chain (48)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-annotated-types`](../python3-annotated-types/) [`python3-anyio`](../python3-anyio/) [`python3-certifi`](../python3-certifi/) [`python3-distro`](../python3-distro/) [`python3-h11`](../python3-h11/) [`python3-httpcore`](../python3-httpcore/) [`python3-httpcore2`](../python3-httpcore2/) [`python3-httpx`](../python3-httpx/) [`python3-httpx2`](../python3-httpx2/) [`python3-idna`](../python3-idna/) [`python3-jsonpatch`](../python3-jsonpatch/) [`python3-jsonpointer`](../python3-jsonpointer/) [`python3-langchain-protocol`](../python3-langchain-protocol/) [`python3-langsmith`](../python3-langsmith/) [`python3-maturin`](../python3-maturin/) [`python3-meteorjson`](../python3-meteorjson/) [`python3-packaging`](../python3-packaging/) [`python3-pydantic`](../python3-pydantic/) [`python3-pydantic-core`](../python3-pydantic-core/) [`python3-pyyaml`](../python3-pyyaml/) [`python3-requests`](../python3-requests/) [`python3-requests-toolbelt`](../python3-requests-toolbelt/) [`python3-sniffio`](../python3-sniffio/) [`python3-tenacity`](../python3-tenacity/) [`python3-truststore`](../python3-truststore/) [`python3-typing-extensions`](../python3-typing-extensions/) [`python3-typing-inspection`](../python3-typing-inspection/) [`python3-uuid-utils`](../python3-uuid-utils/) [`python3-websockets`](../python3-websockets/) [`python3-xxhash`](../python3-xxhash/) [`python3-zstandard`](../python3-zstandard/) [`readline`](../readline/) [`rust`](../rust/) [`sqlite`](../sqlite/) [`xxhash`](../xxhash/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/be/69/8db7e923dbb296cff5d16ff27c52fc524aff977a7b4a7ec0ee427be2253c/langchain_core-1.9.8-py3-none-any.whl
mkdir -p dist src/python3-langchain-core
curl -fL -o dist/$(basename $URL) $URL
echo "3185da87973748b3218a18e6c15333112f21c9d862bb0597c5d9ff6bc8e6997f  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-langchain-core --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-langchain-core; B=build/$QNX_ARCH/python3-langchain-core; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() { qnx_py_install_pure; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- langchain-core: the base of LangChain -- messages, prompt templates, the Runnable interface and the expression language (prompt | model | parser, parallel, branch, retry, fallbacks), chat model and LLM base classes with fake models for tests, output parsers (string, JSON with streaming partials, pydantic), tools (@tool, JSON schema), documents, callbacks and tracing hooks. Pure Python: the published wheel is platform independent, so it is installed as released (see scripts/lib/pywheel.sh).
- Python modules are imported, not linked: what they need is named here.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-langchain-core`.

### 5. What it installs

192 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-langchain-core` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-langchain-core
ls dists/8.0/*/ | grep '^python3-langchain-core-'
```

This writes `python3-langchain-core-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-langchain-core
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-langchain-core-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-langchain-core-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_langchain_core`](../../tests/src/) links python3-langchain-core the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-langchain-core`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-langchain-core
/usr/local/bin/qnx-port-tests/test_python3_langchain_core
```

```
== python3-langchain-core ==
  ok   ...
PASS python3-langchain-core
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_langchain_core` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_langchain_core`](../../tests/src/) -- a program linked against python3-langchain-core the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - topic
   - HumanMessage
   - FewShotPromptTemplate: …
   - pipe: (x+1)*2, invoke and batch
   - zero
   - ainvoke
   - with_retry: third attempt succeeds (tenacity)
   - with_fallbacks
   - second
   - chat prompt | FakeListChatModel -> AIMessage
   - GenericFakeChatModel streams word chunks (…)
   - AIMessageChunk addition merges the chunks
   - green
   - PydanticOutputParser and its format instructions
   - tool invoked with a ToolCall returns a ToolMessage
   - uuid7 (uuid-utils) gives a version 7 UUID
   - Document

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-langchain-core 1.9.5-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/python3-langchain-core-1.9.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-langchain-core 1.9.6-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-langchain-core-1.9.6-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-langchain-core 1.9.7-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-langchain-core-1.9.7-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-langchain-core 1.9.8-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/python3-langchain-core-1.9.8-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-langchain-core 1.9.5-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/python3-langchain-core-1.9.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-langchain-core 1.9.6-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/python3-langchain-core-1.9.6-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-langchain-core 1.9.7-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-langchain-core-1.9.7-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-langchain-core 1.9.8-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/python3-langchain-core-1.9.8-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.9.8**. Kept from earlier: `1.9.5` ([recipe and patches](versions/1.9.5/)), `1.9.6` ([recipe and patches](versions/1.9.6/)), `1.9.7` ([recipe and patches](versions/1.9.7/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-langchain-core=<version>`), sources in `ported/python3-langchain-core/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-langchain-core`; port one with `scripts/port-update python3-langchain-core`.

<details><summary>recipe.sh</summary>

```bash
# langchain-core: the base of LangChain -- messages, prompt templates,
# the Runnable interface and the expression language (prompt | model |
# parser, parallel, branch, retry, fallbacks), chat model and LLM base
# classes with fake models for tests, output parsers (string, JSON with
# streaming partials, pydantic), tools (@tool, JSON schema), documents,
# callbacks and tracing hooks.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.9.8
TARBALL=https://files.pythonhosted.org/packages/be/69/8db7e923dbb296cff5d16ff27c52fc524aff977a7b4a7ec0ee427be2253c/langchain_core-1.9.8-py3-none-any.whl
SHA256=3185da87973748b3218a18e6c15333112f21c9d862bb0597c5d9ff6bc8e6997f
DEPS="python3 python3-certifi python3-httpx python3-jsonpatch python3-jsonpointer python3-langchain-protocol python3-langsmith python3-packaging python3-pydantic python3-pyyaml python3-tenacity python3-typing-extensions python3-uuid-utils"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-certifi python3-httpx python3-jsonpatch python3-jsonpointer python3-langchain-protocol python3-langsmith python3-packaging python3-pydantic python3-pyyaml python3-tenacity python3-typing-extensions python3-uuid-utils"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
