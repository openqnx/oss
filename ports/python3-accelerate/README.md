# python3-accelerate 1.16.0

> Hugging Face Accelerate: one PyTorch training loop on CPU, GPUs or several machines

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/29/8e/d77aa769cf76472ede10e73e5c27ed22587ff12091fdd7408bc390f41af7/accelerate-1.16.0-py3-none-any.whl |
| SHA-256 | `180885b6d7b05a19dc2dd6f722c5ce930f615e81e9e5f79d3ca910ddb9e6859e` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`numpy`](../numpy/) [`python3-packaging`](../python3-packaging/) [`psutil`](../psutil/) [`python3-pyyaml`](../python3-pyyaml/) [`python3-torch`](../python3-torch/) [`python3-huggingface-hub`](../python3-huggingface-hub/) [`python3-safetensors`](../python3-safetensors/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_accelerate`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-accelerate`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-accelerate`](https://openqnx.github.io/oss/package/x86_64/python3-accelerate.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-accelerate.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-accelerate` (dependencies come along); one version: `apk add python3-accelerate=<version>` | `apk del python3-accelerate` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-accelerate` (dependencies first) | `oss-get remove python3-accelerate` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-accelerate && /usr/local/bin/qnx-port-tests/test_python3_accelerate    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-accelerate qnx-test-python3-accelerate
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-accelerate.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-accelerate.list
rm var/lib/manual/python3-accelerate.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-accelerate` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (45 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 numpy python3-packaging psutil python3-pyyaml python3-torch python3-huggingface-hub python3-safetensors
```

<details><summary>Full build chain (45)</summary>

[`abseil`](../abseil/) [`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`numpy`](../numpy/) [`openblas`](../openblas/) [`openssl`](../openssl/) [`protobuf`](../protobuf/) [`psutil`](../psutil/) [`python3`](../python3/) [`python3-anyio`](../python3-anyio/) [`python3-click`](../python3-click/) [`python3-filelock`](../python3-filelock/) [`python3-fsspec`](../python3-fsspec/) [`python3-h11`](../python3-h11/) [`python3-httpcore2`](../python3-httpcore2/) [`python3-httpx2`](../python3-httpx2/) [`python3-huggingface-hub`](../python3-huggingface-hub/) [`python3-idna`](../python3-idna/) [`python3-jinja2`](../python3-jinja2/) [`python3-markupsafe`](../python3-markupsafe/) [`python3-maturin`](../python3-maturin/) [`python3-mpmath`](../python3-mpmath/) [`python3-networkx`](../python3-networkx/) [`python3-packaging`](../python3-packaging/) [`python3-pyyaml`](../python3-pyyaml/) [`python3-safetensors`](../python3-safetensors/) [`python3-setuptools`](../python3-setuptools/) [`python3-sympy`](../python3-sympy/) [`python3-torch`](../python3-torch/) [`python3-tqdm`](../python3-tqdm/) [`python3-truststore`](../python3-truststore/) [`python3-typing-extensions`](../python3-typing-extensions/) [`pytorch`](../pytorch/) [`readline`](../readline/) [`rust`](../rust/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/29/8e/d77aa769cf76472ede10e73e5c27ed22587ff12091fdd7408bc390f41af7/accelerate-1.16.0-py3-none-any.whl
mkdir -p dist src/python3-accelerate
curl -fL -o dist/$(basename $URL) $URL
echo "180885b6d7b05a19dc2dd6f722c5ce930f615e81e9e5f79d3ca910ddb9e6859e  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-accelerate --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-accelerate; B=build/$QNX_ARCH/python3-accelerate; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Accelerate: run one PyTorch training loop on a CPU, one or more GPUs or several machines without changing it -- Accelerator (prepare, backward, gather, mixed precision, gradient accumulation, checkpoints), big-model loading (init_empty_weights, load_checkpoint_and_dispatch, device maps) and the "accelerate" command (config, launch, env, estimate-memory). On this system it runs on the CPU (python3-torch is CPU only); psutil (the psutil component, with its QNX platform module) gives it the memory sizes for device maps. Its console scripts (accelerate, accelerate-config, accelerate-launch, accelerate-estimate-memory, accelerate-merge-weights) are written as launchers in bin/ (qnx_py_scripts). Pure Python: the published wheel is platform independent, so it is installed as released (see scripts/lib/pywheel.sh).
- Requires-Dist: numpy, packaging, psutil, pyyaml, torch, huggingface_hub, safetensors.
- Python modules are imported, not linked: what they need is named here.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-accelerate`.

### 5. What it installs

93 files under `/usr/local`, 5 programs.

```
/usr/local/bin/accelerate
/usr/local/bin/accelerate-config
/usr/local/bin/accelerate-estimate-memory
/usr/local/bin/accelerate-launch
/usr/local/bin/accelerate-merge-weights
```

The complete list is `stage/<arch>/.manifest/python3-accelerate` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-accelerate
ls dists/8.0/*/ | grep '^python3-accelerate-'
```

This writes `python3-accelerate-<ver>-r0.tar.gz` (run time) and `python3-accelerate-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-accelerate
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-accelerate-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-accelerate-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_accelerate`](../../tests/src/) links python3-accelerate the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-accelerate`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-accelerate
/usr/local/bin/qnx-port-tests/test_python3_accelerate
```

```
== python3-accelerate ==
  ok   ...
PASS python3-accelerate
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_accelerate` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_accelerate`](../../tests/src/) -- a program linked against python3-accelerate the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - accelerate env
   - accelerate.__version__ is 1.16.0 (…)
   - the installed distribution \"accelerate\" is 1.16.0
   - Accelerator(cpu=True): one process, main, device cpu
   - no mixed precision, not distributed (…)
   - prepare(): the DataLoader has one batch, the model is on the CPU
   - one prepared SGD step equals the step by hand (…)
   - the seeded weights after the step (…)
   - sum
   - gather_for_metrics()
   - save_state writes the model to a directory
   - load_state restores the weights
   - accumulate over 2 batches: gradients synchronised on the second (…)
   - accumulated step equals the full-batch step (…)
   - set_seed makes torch.rand repeat
   - init_empty_weights: parameters on the meta device
   - compute_module_sizes: … bytes in float32
   - get_max_memory: CPU memory from psutil (… MiB)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-accelerate 1.16.0-r0 | ✅ PASS | 2026-12-19 | [log](../../tests/logs/8.0.6/aarch64le/python3-accelerate-1.16.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-accelerate 1.16.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/python3-accelerate-1.16.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-accelerate 1.16.0-r0 | ✅ PASS | 2026-12-19 | [log](../../tests/logs/8.0.6/x86_64/python3-accelerate-1.16.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-accelerate 1.16.0-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/python3-accelerate-1.16.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.16.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-accelerate=<version>`), sources in `ported/python3-accelerate/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-accelerate`; port one with `scripts/port-update python3-accelerate`.

<details><summary>recipe.sh</summary>

```bash
# Accelerate: run one PyTorch training loop on a CPU, one or more GPUs or
# several machines without changing it -- Accelerator (prepare, backward,
# gather, mixed precision, gradient accumulation, checkpoints), big-model
# loading (init_empty_weights, load_checkpoint_and_dispatch, device maps)
# and the "accelerate" command (config, launch, env, estimate-memory).
# On this system it runs on the CPU (python3-torch is CPU only); psutil (the
# psutil component, with its QNX platform module) gives it the memory sizes
# for device maps.
# Its console scripts (accelerate, accelerate-config, accelerate-launch,
# accelerate-estimate-memory, accelerate-merge-weights) are written as
# launchers in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.16.0
TARBALL=https://files.pythonhosted.org/packages/29/8e/d77aa769cf76472ede10e73e5c27ed22587ff12091fdd7408bc390f41af7/accelerate-1.16.0-py3-none-any.whl
SHA256=180885b6d7b05a19dc2dd6f722c5ce930f615e81e9e5f79d3ca910ddb9e6859e
# Requires-Dist: numpy, packaging, psutil, pyyaml, torch, huggingface_hub, safetensors.
DEPS="python3 numpy python3-packaging psutil python3-pyyaml python3-torch python3-huggingface-hub python3-safetensors"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 numpy python3-packaging psutil python3-pyyaml python3-torch python3-huggingface-hub python3-safetensors"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
