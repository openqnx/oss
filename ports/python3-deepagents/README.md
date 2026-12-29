# python3-deepagents 0.7.58

> Deep Agents: LangGraph agents with planning, a virtual file system and subagents

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/83/f1/f90953682381d4f153deaece11b899029945fe98a420957de90ba5f60b5f/deepagents-0.7.58-py3-none-any.whl |
| SHA-256 | `860f1ae7c4e3e10ededdf605bcc833134109f7a20b0c3b8bbcfd07d5e7a7e9b9` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-bracex`](../python3-bracex/) [`python3-langchain`](../python3-langchain/) [`python3-langchain-anthropic`](../python3-langchain-anthropic/) [`python3-langchain-core`](../python3-langchain-core/) [`python3-langgraph`](../python3-langgraph/) [`python3-langsmith`](../python3-langsmith/) [`python3-packaging`](../python3-packaging/) [`python3-wcmatch`](../python3-wcmatch/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_deepagents`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-deepagents`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-deepagents`](https://openqnx.github.io/oss/package/x86_64/python3-deepagents.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-deepagents.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-deepagents` (dependencies come along); one version: `apk add python3-deepagents=<version>` | `apk del python3-deepagents` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-deepagents` (dependencies first) | `oss-get remove python3-deepagents` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-deepagents && /usr/local/bin/qnx-port-tests/test_python3_deepagents    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-deepagents qnx-test-python3-deepagents
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-deepagents.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-deepagents.list
rm var/lib/manual/python3-deepagents.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-deepagents` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (62 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 python3-bracex python3-langchain python3-langchain-anthropic python3-langchain-core python3-langgraph python3-langsmith python3-packaging python3-wcmatch
```

<details><summary>Full build chain (62)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-annotated-types`](../python3-annotated-types/) [`python3-anthropic`](../python3-anthropic/) [`python3-anyio`](../python3-anyio/) [`python3-bracex`](../python3-bracex/) [`python3-certifi`](../python3-certifi/) [`python3-distro`](../python3-distro/) [`python3-docstring-parser`](../python3-docstring-parser/) [`python3-h11`](../python3-h11/) [`python3-httpcore`](../python3-httpcore/) [`python3-httpcore2`](../python3-httpcore2/) [`python3-httpx`](../python3-httpx/) [`python3-httpx2`](../python3-httpx2/) [`python3-idna`](../python3-idna/) [`python3-jiter`](../python3-jiter/) [`python3-jsonpatch`](../python3-jsonpatch/) [`python3-jsonpointer`](../python3-jsonpointer/) [`python3-langchain`](../python3-langchain/) [`python3-langchain-anthropic`](../python3-langchain-anthropic/) [`python3-langchain-core`](../python3-langchain-core/) [`python3-langchain-protocol`](../python3-langchain-protocol/) [`python3-langgraph`](../python3-langgraph/) [`python3-langgraph-checkpoint`](../python3-langgraph-checkpoint/) [`python3-langgraph-prebuilt`](../python3-langgraph-prebuilt/) [`python3-langgraph-sdk`](../python3-langgraph-sdk/) [`python3-langsmith`](../python3-langsmith/) [`python3-maturin`](../python3-maturin/) [`python3-meteorjson`](../python3-meteorjson/) [`python3-opentelemetry-api`](../python3-opentelemetry-api/) [`python3-ormsgpack`](../python3-ormsgpack/) [`python3-packaging`](../python3-packaging/) [`python3-pydantic`](../python3-pydantic/) [`python3-pydantic-core`](../python3-pydantic-core/) [`python3-pyyaml`](../python3-pyyaml/) [`python3-requests`](../python3-requests/) [`python3-requests-toolbelt`](../python3-requests-toolbelt/) [`python3-sniffio`](../python3-sniffio/) [`python3-tenacity`](../python3-tenacity/) [`python3-truststore`](../python3-truststore/) [`python3-typing-extensions`](../python3-typing-extensions/) [`python3-typing-inspection`](../python3-typing-inspection/) [`python3-uuid-utils`](../python3-uuid-utils/) [`python3-wcmatch`](../python3-wcmatch/) [`python3-websockets`](../python3-websockets/) [`python3-xxhash`](../python3-xxhash/) [`python3-zstandard`](../python3-zstandard/) [`readline`](../readline/) [`rust`](../rust/) [`sqlite`](../sqlite/) [`xxhash`](../xxhash/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/83/f1/f90953682381d4f153deaece11b899029945fe98a420957de90ba5f60b5f/deepagents-0.7.58-py3-none-any.whl
mkdir -p dist src/python3-deepagents
curl -fL -o dist/$(basename $URL) $URL
echo "860f1ae7c4e3e10ededdf605bcc833134109f7a20b0c3b8bbcfd07d5e7a7e9b9  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-deepagents --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-deepagents; B=build/$QNX_ARCH/python3-deepagents; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() { qnx_py_install_pure; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- deepagents: create_deep_agent() -- a langchain agent with a file system (ls, read_file, write_file, edit_file, glob, grep; kept in the graph state, on disk or in a store), subagents through a task tool, context summarization and model profiles. The model is any chat model or a "provider:model" string; with none it defaults to ChatAnthropic. Left out: langchain-google-genai, which deepagents declares but only imports when a "google_genai:..." model string is given (through langchain's init_chat_model); it would bring google-genai and google-auth (rsa, pyasn1-modules) and needs tenacity < 9.2. Such a model string gives an ImportError naming the package; other providers work. Pure Python: the published wheel is platform independent, so it is installed as released (see scripts/lib/pywheel.sh).
- Python modules are imported, not linked: what they need is named here.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-deepagents`.

### 5. What it installs

67 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-deepagents` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-deepagents
ls dists/8.0/*/ | grep '^python3-deepagents-'
```

This writes `python3-deepagents-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-deepagents
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-deepagents-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-deepagents-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_deepagents`](../../tests/src/) links python3-deepagents the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-deepagents`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-deepagents
/usr/local/bin/qnx-port-tests/test_python3_deepagents
```

```
== python3-deepagents ==
  ok   ...
PASS python3-deepagents
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_deepagents` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_deepagents`](../../tests/src/) -- a program linked against python3-deepagents the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - read_file
   - our tool called
   - write_file then edit_file in the agent's state file system: …
   - ls on the empty file system answered: …
   - final answer
   - files saved in the checkpoint

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-deepagents 0.7.53-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/python3-deepagents-0.7.53-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-deepagents 0.7.56-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-deepagents-0.7.56-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-deepagents 0.7.58-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-deepagents-0.7.58-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-deepagents 0.7.53-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/python3-deepagents-0.7.53-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-deepagents 0.7.56-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/python3-deepagents-0.7.56-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-deepagents 0.7.58-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-deepagents-0.7.58-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.7.58**. Kept from earlier: `0.7.53` ([recipe and patches](versions/0.7.53/)), `0.7.56` ([recipe and patches](versions/0.7.56/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-deepagents=<version>`), sources in `ported/python3-deepagents/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-deepagents`; port one with `scripts/port-update python3-deepagents`.

<details><summary>recipe.sh</summary>

```bash
# deepagents: create_deep_agent() -- a langchain agent with a file system
# (ls, read_file, write_file, edit_file, glob, grep; kept in the graph
# state, on disk or in a store), subagents through a task tool, context
# summarization and model profiles. The model is any chat model or a
# "provider:model" string; with none it defaults to ChatAnthropic.
# Left out: langchain-google-genai, which deepagents declares but only
# imports when a "google_genai:..." model string is given (through
# langchain's init_chat_model); it would bring google-genai and google-auth
# (rsa, pyasn1-modules) and needs tenacity < 9.2. Such a model string gives
# an ImportError naming the package; other providers work.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.7.58
TARBALL=https://files.pythonhosted.org/packages/83/f1/f90953682381d4f153deaece11b899029945fe98a420957de90ba5f60b5f/deepagents-0.7.58-py3-none-any.whl
SHA256=860f1ae7c4e3e10ededdf605bcc833134109f7a20b0c3b8bbcfd07d5e7a7e9b9
DEPS="python3 python3-bracex python3-langchain python3-langchain-anthropic python3-langchain-core python3-langgraph python3-langsmith python3-packaging python3-wcmatch"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-bracex python3-langchain python3-langchain-anthropic python3-langchain-core python3-langgraph python3-langsmith python3-packaging python3-wcmatch"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
