# python3-diffusers 0.44.0

> Hugging Face Diffusers: diffusion models, noise schedulers and pipelines for PyTorch

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/e5/b2/ed1d7fd27ce6d7538a106d30ba84528173db97a608f1a7bc04de7a63e3a4/diffusers-0.44.0-py3-none-any.whl |
| SHA-256 | `7e3237c05c099b384ea444dcebe9a0b338c4c1a56c4b14c55221a36190543b1d` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-filelock`](../python3-filelock/) [`python3-huggingface-hub`](../python3-huggingface-hub/) [`numpy`](../numpy/) [`python3-regex`](../python3-regex/) [`python3-requests`](../python3-requests/) [`python3-safetensors`](../python3-safetensors/) [`python3-pillow`](../python3-pillow/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_diffusers`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-diffusers`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-diffusers`](https://openqnx.github.io/oss/package/x86_64/python3-diffusers.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-diffusers.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-diffusers` (dependencies come along); one version: `apk add python3-diffusers=<version>` | `apk del python3-diffusers` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-diffusers` (dependencies first) | `oss-get remove python3-diffusers` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-diffusers && /usr/local/bin/qnx-port-tests/test_python3_diffusers    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-diffusers qnx-test-python3-diffusers
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-diffusers.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-diffusers.list
rm var/lib/manual/python3-diffusers.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-diffusers` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (53 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 python3-filelock python3-huggingface-hub numpy python3-regex python3-requests python3-safetensors python3-pillow
```

<details><summary>Full build chain (53)</summary>

[`brotli`](../brotli/) [`bzip2`](../bzip2/) [`expat`](../expat/) [`freetype`](../freetype/) [`fribidi`](../fribidi/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`giflib`](../giflib/) [`glib`](../glib/) [`graphite2`](../graphite2/) [`harfbuzz`](../harfbuzz/) [`icu`](../icu/) [`lcms2`](../lcms2/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libjpeg-turbo`](../libjpeg-turbo/) [`libpng`](../libpng/) [`libraqm`](../libraqm/) [`libtiff`](../libtiff/) [`libunistring`](../libunistring/) [`libwebp`](../libwebp/) [`ncurses`](../ncurses/) [`numpy`](../numpy/) [`openblas`](../openblas/) [`openjpeg`](../openjpeg/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`python3`](../python3/) [`python3-anyio`](../python3-anyio/) [`python3-click`](../python3-click/) [`python3-filelock`](../python3-filelock/) [`python3-fsspec`](../python3-fsspec/) [`python3-h11`](../python3-h11/) [`python3-httpcore2`](../python3-httpcore2/) [`python3-httpx2`](../python3-httpx2/) [`python3-huggingface-hub`](../python3-huggingface-hub/) [`python3-idna`](../python3-idna/) [`python3-maturin`](../python3-maturin/) [`python3-packaging`](../python3-packaging/) [`python3-pillow`](../python3-pillow/) [`python3-pyyaml`](../python3-pyyaml/) [`python3-regex`](../python3-regex/) [`python3-requests`](../python3-requests/) [`python3-safetensors`](../python3-safetensors/) [`python3-tqdm`](../python3-tqdm/) [`python3-truststore`](../python3-truststore/) [`python3-typing-extensions`](../python3-typing-extensions/) [`readline`](../readline/) [`rust`](../rust/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/e5/b2/ed1d7fd27ce6d7538a106d30ba84528173db97a608f1a7bc04de7a63e3a4/diffusers-0.44.0-py3-none-any.whl
mkdir -p dist src/python3-diffusers
curl -fL -o dist/$(basename $URL) $URL
echo "7e3237c05c099b384ea444dcebe9a0b338c4c1a56c4b14c55221a36190543b1d  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-diffusers --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-diffusers; B=build/$QNX_ARCH/python3-diffusers; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Diffusers: Hugging Face's library of diffusion models for images, video and audio -- model building blocks (UNet2DModel, UNet2DConditionModel, autoencoders, transformers), noise schedulers (DDPM, DDIM, Euler, DPMSolver, ...), and pipelines that put them together (DiffusionPipeline, Stable Diffusion with python3-transformers for its text encoder). On this system the models run on PyTorch (python3-torch, CPU only). torch is not in its Requires-Dist (it is the "torch" extra): without it diffusers imports, but its models, schedulers and pipelines are dummy objects that ask for torch; the models need python3-torch installed. importlib_metadata, which its metadata lists as a requirement, is not installed: diffusers imports it only on Python before 3.8 and uses the standard library's importlib.metadata on this one (3.14). Its console scripts, "diffusers" (env, fp16_safetensors, custom_blocks) and "diffusers-cli" (the old name, deprecated in 0.44), are written as launchers in bin/ (qnx_py_scripts). "diffusers serve" also needs python3-fastapi and python3-uvicorn, which are optional and not dependencies here. Pure Python: the published wheel is platform independent, so it is installed as released (see scripts/lib/pywheel.sh).
- Requires-Dist: filelock, huggingface-hub, numpy, regex, requests, safetensors, Pillow (and importlib_metadata, see above).
- Python modules are imported, not linked: what they need is named here.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-diffusers`.

### 5. What it installs

1198 files under `/usr/local`, 2 programs.

```
/usr/local/bin/diffusers
/usr/local/bin/diffusers-cli
```

The complete list is `stage/<arch>/.manifest/python3-diffusers` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-diffusers
ls dists/8.0/*/ | grep '^python3-diffusers-'
```

This writes `python3-diffusers-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-diffusers
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-diffusers-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-diffusers-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_diffusers`](../../tests/src/) links python3-diffusers the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-diffusers`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-diffusers
/usr/local/bin/qnx-port-tests/test_python3_diffusers
```

```
== python3-diffusers ==
  ok   ...
PASS python3-diffusers
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_diffusers` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_diffusers`](../../tests/src/) -- a program linked against python3-diffusers the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - diffusers-cli env
   - diffusers.__version__ is 0.44.0 (…)
   - the installed distribution \"diffusers\" is 0.44.0
   - diffusers finds torch
   - DDPM linear betas from 1e-4 to 0.02
   - alphas_cumprod is the running product of 1 - beta
   - set_timesteps(10): 90, 80, ..., 0 (…)
   - add_noise = sqrt(a)x0 + sqrt(1-a)noise
   - step(): prev_sample and pred_original_sample
   - pred_original_sample by the epsilon formula, clipped
   - scheduler save_pretrained/from_pretrained
   - DDIM set_timesteps(5): 80, 60, 40, 20, 0 (…)
   - DDIM step (eta 0) by its formula
   - UNet2DModel: output (1,1,8,8)
   - save_pretrained writes diffusion_pytorch_model.safetensors and config.json
   - from_pretrained: identical output
   - DDPMPipeline, 2 steps: a numpy image (1,8,8,1) in [0,1]
   - output_type pil: an 8x8 grey PIL image

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-diffusers 0.43.0-r0 | ✅ PASS | 2026-12-19 | [log](../../tests/logs/8.0.6/aarch64le/python3-diffusers-0.43.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-diffusers 0.43.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-diffusers-0.43.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-diffusers 0.44.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/python3-diffusers-0.44.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-diffusers 0.43.0-r0 | ✅ PASS | 2026-12-19 | [log](../../tests/logs/8.0.6/x86_64/python3-diffusers-0.43.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-diffusers 0.43.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-diffusers-0.43.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-diffusers 0.44.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/python3-diffusers-0.44.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.44.0**. Kept from earlier: `0.43.0` ([recipe and patches](versions/0.43.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-diffusers=<version>`), sources in `ported/python3-diffusers/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-diffusers`; port one with `scripts/port-update python3-diffusers`.

<details><summary>recipe.sh</summary>

```bash
# Diffusers: Hugging Face's library of diffusion models for images, video
# and audio -- model building blocks (UNet2DModel, UNet2DConditionModel,
# autoencoders, transformers), noise schedulers (DDPM, DDIM, Euler,
# DPMSolver, ...), and pipelines that put them together (DiffusionPipeline,
# Stable Diffusion with python3-transformers for its text encoder).
# On this system the models run on PyTorch (python3-torch, CPU only).
# torch is not in its Requires-Dist (it is the "torch" extra): without it
# diffusers imports, but its models, schedulers and pipelines are dummy
# objects that ask for torch; the models need python3-torch installed.
# importlib_metadata, which its metadata lists as a requirement, is not
# installed: diffusers imports it only on Python before 3.8 and uses the
# standard library's importlib.metadata on this one (3.14).
# Its console scripts, "diffusers" (env, fp16_safetensors, custom_blocks) and
# "diffusers-cli" (the old name, deprecated in 0.44), are written as launchers
# in bin/ (qnx_py_scripts). "diffusers serve" also needs python3-fastapi and
# python3-uvicorn, which are optional and not dependencies here.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.44.0
TARBALL=https://files.pythonhosted.org/packages/e5/b2/ed1d7fd27ce6d7538a106d30ba84528173db97a608f1a7bc04de7a63e3a4/diffusers-0.44.0-py3-none-any.whl
SHA256=7e3237c05c099b384ea444dcebe9a0b338c4c1a56c4b14c55221a36190543b1d
# Requires-Dist: filelock, huggingface-hub, numpy, regex, requests,
# safetensors, Pillow (and importlib_metadata, see above).
DEPS="python3 python3-filelock python3-huggingface-hub numpy python3-regex python3-requests python3-safetensors python3-pillow"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-filelock python3-huggingface-hub numpy python3-regex python3-requests python3-safetensors python3-pillow"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
