# python3-fastmcp 4.2.12

> FastMCP: build MCP servers and clients in Python (complete installation)

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/1e/e5/6da6848647633470f66591181f09f3f630adffbd084f06363af35b4e4c74/fastmcp-4.2.12-py3-none-any.whl |
| SHA-256 | `677b729a200c7fa68a3f5de3acd807dbbeec01c209706a291a72ef6747507de1` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-fastmcp-slim`](../python3-fastmcp-slim/) [`python3-aiofile`](../python3-aiofile/) [`python3-anyio`](../python3-anyio/) [`python3-cachetools`](../python3-cachetools/) [`python3-certifi`](../python3-certifi/) [`python3-cyclopts`](../python3-cyclopts/) [`python3-email-validator`](../python3-email-validator/) [`python3-exceptiongroup`](../python3-exceptiongroup/) [`python3-griffelib`](../python3-griffelib/) [`python3-httpx2`](../python3-httpx2/) [`python3-joserfc`](../python3-joserfc/) [`python3-jsonref`](../python3-jsonref/) [`python3-jsonschema`](../python3-jsonschema/) [`python3-jsonschema-path`](../python3-jsonschema-path/) [`python3-mcp`](../python3-mcp/) [`python3-mcp-types`](../python3-mcp-types/) [`python3-openapi-pydantic`](../python3-openapi-pydantic/) [`python3-opentelemetry-api`](../python3-opentelemetry-api/) [`python3-packaging`](../python3-packaging/) [`python3-platformdirs`](../python3-platformdirs/) [`python3-py-key-value-aio`](../python3-py-key-value-aio/) [`python3-pydantic`](../python3-pydantic/) [`python3-pydantic-settings`](../python3-pydantic-settings/) [`python3-pyperclip`](../python3-pyperclip/) [`python3-python-dotenv`](../python3-python-dotenv/) [`python3-python-multipart`](../python3-python-multipart/) [`python3-pyyaml`](../python3-pyyaml/) [`python3-rich`](../python3-rich/) [`python3-starlette`](../python3-starlette/) [`python3-truststore`](../python3-truststore/) [`python3-typing-extensions`](../python3-typing-extensions/) [`python3-uncalled-for`](../python3-uncalled-for/) [`python3-uvicorn`](../python3-uvicorn/) [`python3-watchfiles`](../python3-watchfiles/) [`python3-websockets`](../python3-websockets/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_fastmcp`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-fastmcp`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-fastmcp`](https://openqnx.github.io/oss/package/x86_64/python3-fastmcp.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-fastmcp.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-fastmcp` (dependencies come along); one version: `apk add python3-fastmcp=<version>` | `apk del python3-fastmcp` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-fastmcp` (dependencies first) | `oss-get remove python3-fastmcp` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-fastmcp && /usr/local/bin/qnx-port-tests/test_python3_fastmcp    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-fastmcp qnx-test-python3-fastmcp
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-fastmcp.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-fastmcp.list
rm var/lib/manual/python3-fastmcp.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-fastmcp` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (77 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 python3-fastmcp-slim python3-aiofile python3-anyio python3-cachetools python3-certifi python3-cyclopts python3-email-validator python3-exceptiongroup python3-griffelib python3-httpx2 python3-joserfc python3-jsonref python3-jsonschema python3-jsonschema-path python3-mcp python3-mcp-types python3-openapi-pydantic python3-opentelemetry-api python3-packaging python3-platformdirs python3-py-key-value-aio python3-pydantic python3-pydantic-settings python3-pyperclip python3-python-dotenv python3-python-multipart python3-pyyaml python3-rich python3-starlette python3-truststore python3-typing-extensions python3-uncalled-for python3-uvicorn python3-watchfiles python3-websockets
```

<details><summary>Full build chain (77)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-aiofile`](../python3-aiofile/) [`python3-annotated-types`](../python3-annotated-types/) [`python3-anyio`](../python3-anyio/) [`python3-attrs`](../python3-attrs/) [`python3-beartype`](../python3-beartype/) [`python3-cachetools`](../python3-cachetools/) [`python3-caio`](../python3-caio/) [`python3-certifi`](../python3-certifi/) [`python3-cffi`](../python3-cffi/) [`python3-click`](../python3-click/) [`python3-cparser`](../python3-cparser/) [`python3-cryptography`](../python3-cryptography/) [`python3-cyclopts`](../python3-cyclopts/) [`python3-dnspython`](../python3-dnspython/) [`python3-docstring-parser`](../python3-docstring-parser/) [`python3-email-validator`](../python3-email-validator/) [`python3-exceptiongroup`](../python3-exceptiongroup/) [`python3-fastmcp-slim`](../python3-fastmcp-slim/) [`python3-griffelib`](../python3-griffelib/) [`python3-h11`](../python3-h11/) [`python3-httpcore2`](../python3-httpcore2/) [`python3-httpx2`](../python3-httpx2/) [`python3-idna`](../python3-idna/) [`python3-joserfc`](../python3-joserfc/) [`python3-jsonref`](../python3-jsonref/) [`python3-jsonschema`](../python3-jsonschema/) [`python3-jsonschema-path`](../python3-jsonschema-path/) [`python3-jsonschema-specifications`](../python3-jsonschema-specifications/) [`python3-markdown-it-py`](../python3-markdown-it-py/) [`python3-maturin`](../python3-maturin/) [`python3-mcp`](../python3-mcp/) [`python3-mcp-types`](../python3-mcp-types/) [`python3-mdurl`](../python3-mdurl/) [`python3-openapi-pydantic`](../python3-openapi-pydantic/) [`python3-opentelemetry-api`](../python3-opentelemetry-api/) [`python3-packaging`](../python3-packaging/) [`python3-pathable`](../python3-pathable/) [`python3-platformdirs`](../python3-platformdirs/) [`python3-py-key-value-aio`](../python3-py-key-value-aio/) [`python3-pydantic`](../python3-pydantic/) [`python3-pydantic-core`](../python3-pydantic-core/) [`python3-pydantic-settings`](../python3-pydantic-settings/) [`python3-pygments`](../python3-pygments/) [`python3-pyjwt`](../python3-pyjwt/) [`python3-pyperclip`](../python3-pyperclip/) [`python3-python-dotenv`](../python3-python-dotenv/) [`python3-python-multipart`](../python3-python-multipart/) [`python3-pyyaml`](../python3-pyyaml/) [`python3-referencing`](../python3-referencing/) [`python3-rich`](../python3-rich/) [`python3-rich-rst`](../python3-rich-rst/) [`python3-rpds-py`](../python3-rpds-py/) [`python3-sse-starlette`](../python3-sse-starlette/) [`python3-starlette`](../python3-starlette/) [`python3-truststore`](../python3-truststore/) [`python3-typing-extensions`](../python3-typing-extensions/) [`python3-typing-inspection`](../python3-typing-inspection/) [`python3-uncalled-for`](../python3-uncalled-for/) [`python3-uvicorn`](../python3-uvicorn/) [`python3-watchfiles`](../python3-watchfiles/) [`python3-websockets`](../python3-websockets/) [`readline`](../readline/) [`rust`](../rust/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/1e/e5/6da6848647633470f66591181f09f3f630adffbd084f06363af35b4e4c74/fastmcp-4.2.12-py3-none-any.whl
mkdir -p dist src/python3-fastmcp
curl -fL -o dist/$(basename $URL) $URL
echo "677b729a200c7fa68a3f5de3acd807dbbeec01c209706a291a72ef6747507de1  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-fastmcp --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-fastmcp; B=build/$QNX_ARCH/python3-fastmcp; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() { qnx_py_install_pure; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- FastMCP: the "fastmcp" distribution carries no code; it installs fastmcp-slim with its client and server extras (all of fastmcp's dependencies), which is what "pip install fastmcp" gives. The fastmcp command comes with fastmcp-slim. Pure Python: the published wheel is platform independent, so it is installed as released (see scripts/lib/pywheel.sh).
- Python modules are imported, not linked: what they need is named here.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-fastmcp`.

### 5. What it installs

4 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-fastmcp` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-fastmcp
ls dists/8.0/*/ | grep '^python3-fastmcp-'
```

This writes `python3-fastmcp-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-fastmcp
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-fastmcp-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-fastmcp-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_fastmcp`](../../tests/src/) links python3-fastmcp the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-fastmcp`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-fastmcp
/usr/local/bin/qnx-port-tests/test_python3_fastmcp
```

```
== python3-fastmcp ==
  ok   ...
PASS python3-fastmcp
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_fastmcp` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_fastmcp`](../../tests/src/) -- a program linked against python3-fastmcp the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - fastmcp requires fastmcp-slim[client,server] of the same version: …
   - the fastmcp distribution holds only its metadata
   - import fastmcp gives fastmcp-slim's code, version …
   - fastmcp version: FastMCP and MCP versions
   - fastmcp inspect --format mcp: server name, tools, instructions
   - fastmcp list --json (the server started by \"fastmcp run\" over stdio)
   - fastmcp call server.py mul a=6 b=7: 42
   - square
   - a bad argument makes the command fail
   - a Client on server.py over stdio

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-fastmcp 4.2.8-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/aarch64le/python3-fastmcp-4.2.8-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-fastmcp 4.2.10-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/python3-fastmcp-4.2.10-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-fastmcp 4.2.11-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-fastmcp-4.2.11-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-fastmcp 4.2.12-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/python3-fastmcp-4.2.12-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-fastmcp 4.2.8-r0 | ✅ PASS | 2026-12-15 | [log](../../tests/logs/8.0.6/x86_64/python3-fastmcp-4.2.8-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-fastmcp 4.2.10-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/python3-fastmcp-4.2.10-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-fastmcp 4.2.11-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-fastmcp-4.2.11-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-fastmcp 4.2.12-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/python3-fastmcp-4.2.12-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **4.2.12**. Kept from earlier: `4.2.10` ([recipe and patches](versions/4.2.10/)), `4.2.11` ([recipe and patches](versions/4.2.11/)), `4.2.8` ([recipe and patches](versions/4.2.8/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-fastmcp=<version>`), sources in `ported/python3-fastmcp/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-fastmcp`; port one with `scripts/port-update python3-fastmcp`.

<details><summary>recipe.sh</summary>

```bash
# FastMCP: the "fastmcp" distribution carries no code; it installs
# fastmcp-slim with its client and server extras (all of fastmcp's
# dependencies), which is what "pip install fastmcp" gives. The fastmcp
# command comes with fastmcp-slim.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=4.2.12
TARBALL=https://files.pythonhosted.org/packages/1e/e5/6da6848647633470f66591181f09f3f630adffbd084f06363af35b4e4c74/fastmcp-4.2.12-py3-none-any.whl
SHA256=677b729a200c7fa68a3f5de3acd807dbbeec01c209706a291a72ef6747507de1
DEPS="python3 python3-fastmcp-slim python3-aiofile python3-anyio python3-cachetools python3-certifi python3-cyclopts python3-email-validator python3-exceptiongroup python3-griffelib python3-httpx2 python3-joserfc python3-jsonref python3-jsonschema python3-jsonschema-path python3-mcp python3-mcp-types python3-openapi-pydantic python3-opentelemetry-api python3-packaging python3-platformdirs python3-py-key-value-aio python3-pydantic python3-pydantic-settings python3-pyperclip python3-python-dotenv python3-python-multipart python3-pyyaml python3-rich python3-starlette python3-truststore python3-typing-extensions python3-uncalled-for python3-uvicorn python3-watchfiles python3-websockets"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-fastmcp-slim python3-aiofile python3-anyio python3-cachetools python3-certifi python3-cyclopts python3-email-validator python3-exceptiongroup python3-griffelib python3-httpx2 python3-joserfc python3-jsonref python3-jsonschema python3-jsonschema-path python3-mcp python3-mcp-types python3-openapi-pydantic python3-opentelemetry-api python3-packaging python3-platformdirs python3-py-key-value-aio python3-pydantic python3-pydantic-settings python3-pyperclip python3-python-dotenv python3-python-multipart python3-pyyaml python3-rich python3-starlette python3-truststore python3-typing-extensions python3-uncalled-for python3-uvicorn python3-watchfiles python3-websockets"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
