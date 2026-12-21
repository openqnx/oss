# python3-transformers 5.27.1

> Hugging Face Transformers: pretrained text, vision and audio models for PyTorch

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/ff/fd/cdf354c9faffe2f2f1b5b3bc083dd489131472918d5c3a9cca695429ef45/transformers-5.27.1.tar.gz |
| SHA-256 | `856be8089a0902c0f5e4fdeadd1b45ce214d91b1a4ade4fb7ad99d262e4e0c4f` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`python3`](../python3/) [`python3-huggingface-hub`](../python3-huggingface-hub/) [`numpy`](../numpy/) [`python3-packaging`](../python3-packaging/) [`python3-pyyaml`](../python3-pyyaml/) [`python3-regex`](../python3-regex/) [`python3-tokenizers`](../python3-tokenizers/) [`python3-typer`](../python3-typer/) [`python3-safetensors`](../python3-safetensors/) [`python3-tqdm`](../python3-tqdm/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_transformers`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-transformers`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-transformers`](https://openqnx.github.io/oss/package/x86_64/python3-transformers.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-transformers.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-transformers` (dependencies come along); one version: `apk add python3-transformers=<version>` | `apk del python3-transformers` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-transformers` (dependencies first) | `oss-get remove python3-transformers` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-transformers && /usr/local/bin/qnx-port-tests/test_python3_transformers    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-transformers qnx-test-python3-transformers
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-transformers.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-transformers.list
rm var/lib/manual/python3-transformers.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-transformers` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (47 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 python3-huggingface-hub numpy python3-packaging python3-pyyaml python3-regex python3-tokenizers python3-typer python3-safetensors python3-tqdm
```

<details><summary>Full build chain (47)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`numpy`](../numpy/) [`openblas`](../openblas/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-annotated-doc`](../python3-annotated-doc/) [`python3-annotated-types`](../python3-annotated-types/) [`python3-anyio`](../python3-anyio/) [`python3-click`](../python3-click/) [`python3-filelock`](../python3-filelock/) [`python3-fsspec`](../python3-fsspec/) [`python3-h11`](../python3-h11/) [`python3-httpcore2`](../python3-httpcore2/) [`python3-httpx2`](../python3-httpx2/) [`python3-huggingface-hub`](../python3-huggingface-hub/) [`python3-idna`](../python3-idna/) [`python3-markdown-it-py`](../python3-markdown-it-py/) [`python3-maturin`](../python3-maturin/) [`python3-mdurl`](../python3-mdurl/) [`python3-packaging`](../python3-packaging/) [`python3-pydantic`](../python3-pydantic/) [`python3-pydantic-core`](../python3-pydantic-core/) [`python3-pygments`](../python3-pygments/) [`python3-pyyaml`](../python3-pyyaml/) [`python3-regex`](../python3-regex/) [`python3-rich`](../python3-rich/) [`python3-safetensors`](../python3-safetensors/) [`python3-shellingham`](../python3-shellingham/) [`python3-tokenizers`](../python3-tokenizers/) [`python3-tqdm`](../python3-tqdm/) [`python3-truststore`](../python3-truststore/) [`python3-typer`](../python3-typer/) [`python3-typing-extensions`](../python3-typing-extensions/) [`python3-typing-inspection`](../python3-typing-inspection/) [`readline`](../readline/) [`rust`](../rust/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/ff/fd/cdf354c9faffe2f2f1b5b3bc083dd489131472918d5c3a9cca695429ef45/transformers-5.27.1.tar.gz
mkdir -p dist src/python3-transformers
curl -fL -o dist/$(basename $URL) $URL
echo "856be8089a0902c0f5e4fdeadd1b45ce214d91b1a4ade4fb7ad99d262e4e0c4f  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-transformers --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-transformers < ports/python3-transformers/patches/0001-default-kernels-when-available.patch
```

**[`0001-default-kernels-when-available.patch`](patches/0001-default-kernels-when-available.patch)** — from_pretrained: use kernels by default only where the package is installed

> from_pretrained() defaults to use_kernels=True whenever USE_HUB_KERNELS is
> not set to a false value, and set_use_kernels(True) raises "Kernels are not
> available" when the kernels package is not installed: without kernels, no
> model could be loaded at all (AutoModel.from_pretrained of a local directory
> included). kernels is a Rust extension that fetches compute kernels from the
> Hub and has no QNX build, so it is not installed here. With this change the
> default (use_kernels not given) is is_kernels_available(); an explicit
> use_kernels=True still raises without the package, and USE_HUB_KERNELS=NO
> still turns kernels off. Where kernels is installed nothing changes.

Touches: `src/transformers/modeling_utils.py` · Upstream status: Pending (affects any system without the kernels package)

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-transformers; B=build/$QNX_ARCH/python3-transformers; mkdir -p $B
```

```bash
do_build() { qnx_py_wheel_pure; }
```

```bash
do_install() { qnx_py_install && qnx_py_scripts "$B"/wheel/*.whl; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Transformers: Hugging Face's library of pretrained models (text, vision, audio, multimodal) -- model classes with their configurations, tokenizers and processors, AutoModel/AutoTokenizer/AutoConfig, pipeline(), generate(), Trainer, and save_pretrained/from_pretrained for local directories and the Hub. On this system the models run on PyTorch (python3-torch, CPU only). torch is not in its Requires-Dist (it is the "torch" extra, with accelerate and kernels): without it transformers still imports and offers configurations and tokenizers; the models need python3-torch installed (python3-accelerate and python3-sentence-transformers require it). kernels, which its metadata lists as a requirement, is not installed: it is a Rust extension (maturin) that downloads compute kernels (GPU) from the Hub, built for Linux, macOS and Windows; transformers imports it only where is_kernels_available() says it is there. "pip check" reports it as missing. from_pretrained() asks for kernels by default (use_kernels=None means True) and then raises "Kernels are not available" when the package is not installed -- every model load failed. patches/0001: the default follows is_kernels_available(); use_kernels=True still raises without it. The "vision" extra (torchvision, Pillow) is optional: image and video processors that use torchvision work only with it installed. Its console script "transformers" (chat, serve, env, download, ...) is written as a launcher in bin/ (qnx_py_scripts); it is built with typer. Pure Python, built from the source distribution (the patch has to go in) by the build machine's Python of the target's version (setuptools setup.py; see scripts/lib/pywheel.sh).
- Requires-Dist: huggingface-hub, numpy, packaging, pyyaml, regex, tokenizers, typer, safetensors, tqdm (and kernels, see above).
- Python modules are imported, not linked: what they need is named here.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-transformers`.

### 5. What it installs

2991 files under `/usr/local`, 1 programs.

```
/usr/local/bin/transformers
```

The complete list is `stage/<arch>/.manifest/python3-transformers` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-transformers
ls dists/8.0/*/ | grep '^python3-transformers-'
```

This writes `python3-transformers-<ver>-r0.tar.gz` (run time) and `python3-transformers-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-transformers
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-transformers-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-transformers-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_transformers`](../../tests/src/) links python3-transformers the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-transformers`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-transformers
/usr/local/bin/qnx-port-tests/test_python3_transformers
```

```
== python3-transformers ==
  ok   ...
PASS python3-transformers
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_transformers` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_transformers`](../../tests/src/) -- a program linked against python3-transformers the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - transformers env
   - transformers.__version__ is 5.27.1 (…)
   - the installed distribution \"transformers\" is 5.27.1
   - transformers finds torch and tokenizers
   - WordLevel ids with [CLS] ... [SEP] (…)
   - batch with padding, unknown word as [UNK], attention mask
   - decode without special tokens
   - save_pretrained writes tokenizer.json and tokenizer_config.json
   - AutoTokenizer.from_pretrained of the directory: same ids, same [PAD]
   - BertModel: last_hidden_state (1,8,16), pooler_output (1,16)
   - BertModel parameter count 5552 (…)
   - save_pretrained writes model.safetensors and config.json
   - AutoConfig.from_pretrained: bert, hidden 16, 2 layers
   - AutoModel.from_pretrained: a BertModel with identical outputs
   - BertForSequenceClassification: logits (2,3), scalar loss
   - backward gives the classifier a gradient
   - GPT2LMHeadModel logits (1,3,…)
   - generate(greedy) equals step-by-step argmax (…)
   - the key/value cache: the cached step matches the full forward
   - feature-extraction pipeline: 5 tokens x 16 values
   - the pipeline's features equal the model's own output

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-transformers 5.27.1-r0 | ✅ PASS | 2026-12-19 | [log](../../tests/logs/8.0.6/aarch64le/python3-transformers-5.27.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-transformers 5.27.1-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/python3-transformers-5.27.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-transformers 5.27.1-r0 | ✅ PASS | 2026-12-19 | [log](../../tests/logs/8.0.6/x86_64/python3-transformers-5.27.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-transformers 5.27.1-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/python3-transformers-5.27.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.27.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-transformers=<version>`), sources in `ported/python3-transformers/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-transformers`; port one with `scripts/port-update python3-transformers`.

<details><summary>recipe.sh</summary>

```bash
# Transformers: Hugging Face's library of pretrained models (text, vision,
# audio, multimodal) -- model classes with their configurations,
# tokenizers and processors, AutoModel/AutoTokenizer/AutoConfig, pipeline(),
# generate(), Trainer, and save_pretrained/from_pretrained for local
# directories and the Hub. On this system the models run on PyTorch
# (python3-torch, CPU only).
# torch is not in its Requires-Dist (it is the "torch" extra, with
# accelerate and kernels): without it
# transformers still imports and offers configurations and tokenizers; the
# models need python3-torch installed (python3-accelerate and
# python3-sentence-transformers require it).
# kernels, which its metadata lists as a requirement, is not installed: it is
# a Rust extension (maturin) that downloads compute kernels (GPU) from the
# Hub, built for Linux, macOS and Windows; transformers imports it only where
# is_kernels_available() says it is there. "pip check" reports it as missing.
# from_pretrained() asks for kernels by default (use_kernels=None means
# True) and then raises "Kernels are not available" when the package is not
# installed -- every model load failed. patches/0001: the default follows
# is_kernels_available(); use_kernels=True still raises without it.
# The "vision" extra (torchvision, Pillow) is optional: image and video
# processors that use torchvision work only with it installed.
# Its console script "transformers" (chat, serve, env, download, ...) is
# written as a launcher in bin/ (qnx_py_scripts); it is built with typer.
# Pure Python, built from the source distribution (the patch has to go in)
# by the build machine's Python of the target's version (setuptools
# setup.py; see scripts/lib/pywheel.sh).
VERSION=5.27.1
TARBALL=https://files.pythonhosted.org/packages/ff/fd/cdf354c9faffe2f2f1b5b3bc083dd489131472918d5c3a9cca695429ef45/transformers-5.27.1.tar.gz
SHA256=856be8089a0902c0f5e4fdeadd1b45ce214d91b1a4ade4fb7ad99d262e4e0c4f
# Requires-Dist: huggingface-hub, numpy, packaging, pyyaml, regex, tokenizers,
# typer, safetensors, tqdm (and kernels, see above).
DEPS="python3 python3-huggingface-hub numpy python3-packaging python3-pyyaml python3-regex python3-tokenizers python3-typer python3-safetensors python3-tqdm"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-huggingface-hub numpy python3-packaging python3-pyyaml python3-regex python3-tokenizers python3-typer python3-safetensors python3-tqdm"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install && qnx_py_scripts "$B"/wheel/*.whl; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
