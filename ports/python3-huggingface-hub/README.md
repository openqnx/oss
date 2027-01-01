# python3-huggingface-hub 2.9.0

> Client for the Hugging Face Hub: download, cache and upload models and datasets

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/71/52/67a74cc89ddb5019e76c161f50a813f3d5fc77dbe173c933bc87902d8e83/huggingface_hub-2.9.0-py3-none-any.whl |
| SHA-256 | `ef7a99c29ce9320f07957d608362496454dfaf1700d3e924d6a663ca762b3a35` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-click`](../python3-click/) [`python3-filelock`](../python3-filelock/) [`python3-fsspec`](../python3-fsspec/) [`python3-httpx2`](../python3-httpx2/) [`python3-packaging`](../python3-packaging/) [`python3-pyyaml`](../python3-pyyaml/) [`python3-tqdm`](../python3-tqdm/) [`python3-typing-extensions`](../python3-typing-extensions/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_huggingface_hub`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-huggingface-hub`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-huggingface-hub`](https://openqnx.github.io/oss/package/x86_64/python3-huggingface-hub.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-huggingface-hub.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-huggingface-hub` (dependencies come along); one version: `apk add python3-huggingface-hub=<version>` | `apk del python3-huggingface-hub` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-huggingface-hub` (dependencies first) | `oss-get remove python3-huggingface-hub` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-huggingface-hub && /usr/local/bin/qnx-port-tests/test_python3_huggingface_hub    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-huggingface-hub qnx-test-python3-huggingface-hub
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-huggingface-hub.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-huggingface-hub.list
rm var/lib/manual/python3-huggingface-hub.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-huggingface-hub` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (28 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 python3-click python3-filelock python3-fsspec python3-httpx2 python3-packaging python3-pyyaml python3-tqdm python3-typing-extensions
```

<details><summary>Full build chain (28)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-anyio`](../python3-anyio/) [`python3-click`](../python3-click/) [`python3-filelock`](../python3-filelock/) [`python3-fsspec`](../python3-fsspec/) [`python3-h11`](../python3-h11/) [`python3-httpcore2`](../python3-httpcore2/) [`python3-httpx2`](../python3-httpx2/) [`python3-idna`](../python3-idna/) [`python3-packaging`](../python3-packaging/) [`python3-pyyaml`](../python3-pyyaml/) [`python3-tqdm`](../python3-tqdm/) [`python3-truststore`](../python3-truststore/) [`python3-typing-extensions`](../python3-typing-extensions/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/71/52/67a74cc89ddb5019e76c161f50a813f3d5fc77dbe173c933bc87902d8e83/huggingface_hub-2.9.0-py3-none-any.whl
mkdir -p dist src/python3-huggingface-hub
curl -fL -o dist/$(basename $URL) $URL
echo "ef7a99c29ce9320f07957d608362496454dfaf1700d3e924d6a663ca762b3a35  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-huggingface-hub --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-huggingface-hub; B=build/$QNX_ARCH/python3-huggingface-hub; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl && rm -f "$STAGE$PREFIX/bin/tiny-agents"; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- huggingface_hub: client for the Hugging Face Hub -- download and cache models and datasets (hf_hub_download, snapshot_download), the HfApi client, HfFileSystem (fsspec) and the "hf" command. hf-xet, which its metadata lists as a requirement on x86_64 and aarch64, is a Rust extension and is not installed: huggingface_hub imports it only where is_xet_available() says it is there, and without it files are downloaded and uploaded over plain HTTP (LFS), as with HF_HUB_DISABLE_XET=1. "pip check" reports it as missing. The "hf" command asks PyPI once a day whether a newer release exists; HF_HUB_DISABLE_UPDATE_CHECK=1 turns that off, HF_HUB_OFFLINE=1 every request. Its console script "hf" is written as a launcher in bin/ (qnx_py_scripts); "tiny-agents" needs the optional mcp extra (mcp -> pydantic) and is left out. Pure Python: the published wheel is platform independent, so it is installed as released (see scripts/lib/pywheel.sh).
- Python modules are imported, not linked: what they need is named here.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-huggingface-hub`.

### 5. What it installs

182 files under `/usr/local`, 1 programs.

```
/usr/local/bin/hf
```

The complete list is `stage/<arch>/.manifest/python3-huggingface-hub` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-huggingface-hub
ls dists/8.0/*/ | grep '^python3-huggingface-hub-'
```

This writes `python3-huggingface-hub-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-huggingface-hub
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-huggingface-hub-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-huggingface-hub-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_huggingface_hub`](../../tests/src/) links python3-huggingface-hub the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-huggingface-hub`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-huggingface-hub
/usr/local/bin/qnx-port-tests/test_python3_huggingface_hub
```

```
== python3-huggingface-hub ==
  ok   ...
PASS python3-huggingface-hub
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_huggingface_hub` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_huggingface_hub`](../../tests/src/) -- a program linked against python3-huggingface-hub the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - HF_ENDPOINT and HF_HOME are taken from the environment
   - config.json
   - hf_xet is not installed and the library knows it (plain HTTP transfer)
   - hf_hub_download returns <cache>/models--qnx--tiny/snapshots/<commit>/config.json
   - hidden_size
   - the cache holds refs/main with the commit and the blob named by its ETag
   - a second call returns the cached file: no further GET
   - a 307200-byte file arrives complete (by commit id)
   - local_files_only=True: served from the cache without any request
   - local_files_only for a file not in the cache raises LocalEntryNotFoundError
   - a file the repository lacks raises EntryNotFoundError
   - a repository that does not exist raises RepositoryNotFoundError
   - an invalid repository id is refused before any request (…)
   - test
   - /api/models/qnx/tiny
   - model_info of a missing repository raises RepositoryNotFoundError
   - docs/README.md
   - scan_cache_dir: one repository, 3 files, … bytes
   - scan_cache_dir: one revision, referred to by main
   - fsspec.filesystem('hf') is HfFileSystem
   - hf://qnx/tiny/config.json read through fsspec
   - tags
   - RepoCard: changed metadata is written back as YAML
   - with telemetry disabled the library never asked for the agent harness registry
   - hf version: …
   - ... and 4 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-huggingface-hub 2.7.0-r0 | ✅ PASS | 2026-12-16 | [log](../../tests/logs/8.0.6/aarch64le/python3-huggingface-hub-2.7.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-huggingface-hub 2.8.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/python3-huggingface-hub-2.8.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-huggingface-hub 2.9.0-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/python3-huggingface-hub-2.9.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-huggingface-hub 2.7.0-r0 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/x86_64/python3-huggingface-hub-2.7.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-huggingface-hub 2.8.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/python3-huggingface-hub-2.8.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-huggingface-hub 2.9.0-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/python3-huggingface-hub-2.9.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.9.0**. Kept from earlier: `2.7.0` ([recipe and patches](versions/2.7.0/)), `2.8.0` ([recipe and patches](versions/2.8.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-huggingface-hub=<version>`), sources in `ported/python3-huggingface-hub/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-huggingface-hub`; port one with `scripts/port-update python3-huggingface-hub`.

<details><summary>recipe.sh</summary>

```bash
# huggingface_hub: client for the Hugging Face Hub -- download and cache
# models and datasets (hf_hub_download, snapshot_download), the HfApi
# client, HfFileSystem (fsspec) and the "hf" command.
# hf-xet, which its metadata lists as a requirement on x86_64 and aarch64, is
# a Rust extension and is not installed: huggingface_hub imports it only
# where is_xet_available() says it is there, and without it files are
# downloaded and uploaded over plain HTTP (LFS), as with HF_HUB_DISABLE_XET=1.
# "pip check" reports it as missing.
# The "hf" command asks PyPI once a day whether a newer release exists;
# HF_HUB_DISABLE_UPDATE_CHECK=1 turns that off, HF_HUB_OFFLINE=1 every request.
# Its console script "hf" is written as a launcher in bin/ (qnx_py_scripts);
# "tiny-agents" needs the optional mcp extra (mcp -> pydantic) and is left out.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=2.9.0
TARBALL=https://files.pythonhosted.org/packages/71/52/67a74cc89ddb5019e76c161f50a813f3d5fc77dbe173c933bc87902d8e83/huggingface_hub-2.9.0-py3-none-any.whl
SHA256=ef7a99c29ce9320f07957d608362496454dfaf1700d3e924d6a663ca762b3a35
DEPS="python3 python3-click python3-filelock python3-fsspec python3-httpx2 python3-packaging python3-pyyaml python3-tqdm python3-typing-extensions"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-click python3-filelock python3-fsspec python3-httpx2 python3-packaging python3-pyyaml python3-tqdm python3-typing-extensions"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl && rm -f "$STAGE$PREFIX/bin/tiny-agents"; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
