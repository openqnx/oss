# python3-setuptools_scm 10.3.4

> Package versions from git/hg metadata

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/da/f5/54538a1f17ea753c42b0928dc2e62986d463f8c393340b9a1e602f2d4dd9/setuptools_scm-10.3.4-py3-none-any.whl |
| SHA-256 | `82f34c3e3084fc2b57d397200637cc13f2338004052d2fee47baa5f0e902464e` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-packaging`](../python3-packaging/) [`python3-setuptools`](../python3-setuptools/) [`python3-vcs-versioning`](../python3-vcs-versioning/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_pybuild`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-setuptools_scm`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-setuptools_scm`](https://openqnx.github.io/oss/package/x86_64/python3-setuptools_scm.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-setuptools_scm.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-setuptools_scm` (dependencies come along); one version: `apk add python3-setuptools_scm=<version>` | `apk del python3-setuptools_scm` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-setuptools_scm` (dependencies first) | `oss-get remove python3-setuptools_scm` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-pybuild && /usr/local/bin/qnx-port-tests/test_python3_pybuild    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-setuptools_scm qnx-test-python3-pybuild
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-setuptools_scm.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-setuptools_scm.list
rm var/lib/manual/python3-setuptools_scm.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-setuptools_scm` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (18 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 python3-packaging python3-setuptools python3-vcs-versioning
```

<details><summary>Full build chain (18)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-packaging`](../python3-packaging/) [`python3-setuptools`](../python3-setuptools/) [`python3-vcs-versioning`](../python3-vcs-versioning/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/da/f5/54538a1f17ea753c42b0928dc2e62986d463f8c393340b9a1e602f2d4dd9/setuptools_scm-10.3.4-py3-none-any.whl
mkdir -p dist src/python3-setuptools_scm
curl -fL -o dist/$(basename $URL) $URL
echo "82f34c3e3084fc2b57d397200637cc13f2338004052d2fee47baa5f0e902464e  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-setuptools_scm --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-setuptools_scm; B=build/$QNX_ARCH/python3-setuptools_scm; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- setuptools-scm: package versions from git/hg metadata. Version 10 (9.2.2 kept in versions/): the core (version schemes, the git, hg and jj backends, file finders, the command line) moved to vcs-versioning; setuptools-scm keeps the setuptools integration and re-exports the API (get_version, Version). Its setuptools-scm console script runs vcs_versioning._cli. Pure Python: the published wheel is platform independent, so it is installed as released (see scripts/lib/pywheel.sh). Its console scripts are written as launchers (qnx_py_scripts).
- Python modules are imported, not linked: what they need is named here.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-setuptools_scm`.

### 5. What it installs

32 files under `/usr/local`, 1 programs.

```
/usr/local/bin/setuptools-scm
```

The complete list is `stage/<arch>/.manifest/python3-setuptools_scm` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-setuptools_scm
ls dists/8.0/*/ | grep '^python3-setuptools_scm-'
```

This writes `python3-setuptools_scm-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-setuptools_scm
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-setuptools_scm-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-setuptools_scm-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_pybuild`](../../tests/src/) links python3-setuptools_scm the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-pybuild`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-pybuild
/usr/local/bin/qnx-port-tests/test_python3_pybuild
```

```
== python3-setuptools_scm ==
  ok   ...
PASS python3-setuptools_scm
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_pybuild` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_pybuild`](../../tests/src/) -- a program linked against python3-setuptools_scm the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - …: build makes $(basename
   - flit-core: version and summary from the module
   - installer: package and RECORD under the destination's site-packages
   - installer: installed package imports, its metadata reads 1.2.0
   - gpep517 + hatchling: version 2.5.1 from the git tag (hatch-vcs, setuptools-scm)
   - hatch-fancy-pypi-readme: README from a text and a file fragment, with substitution
   - hatchling: package from src/ in the wheel
   - setuptools-scm: one commit after v2.5.1 is …
   - meson-python: source installed by meson is in the wheel
   - scikit-build-core: file installed by CMake and the Python package in the wheel
   - pyproject-metadata: canonical name and version
   - pyproject-metadata: Requires-Dist, extras, Requires-Python in core metadata
   - pyproject-metadata: License-Expression and Keywords
   - pyproject-metadata: missing version is an error
   - _editable_impl_qnxed.py
   - editables: the package imports from its source tree

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-build 1.6.1-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-build-1.6.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-calver 2025.10.20-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-calver-2025.10.20-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-editables 0.6-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-editables-0.6-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-flit-core 4.2.0-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-flit-core-4.2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-gpep517 23-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-gpep517-23-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-hatch-fancy-pypi-readme 25.1.0-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-hatch-fancy-pypi-readme-25.1.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-hatch-vcs 0.5.0-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-hatch-vcs-0.5.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-hatchling 1.31.0-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-hatchling-1.31.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-installer 1.1.0-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-installer-1.1.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-meson-python 0.22.1-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-meson-python-0.22.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-pyproject-hooks 1.3.3-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-pyproject-hooks-1.3.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-pyproject-metadata 0.12.1-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-pyproject-metadata-0.12.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-scikit-build-core 1.1.2-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-scikit-build-core-1.1.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-setuptools_scm 9.2.2-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/aarch64le/python3-setuptools_scm-9.2.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-hatchling 1.31.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/python3-hatchling-1.31.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-build 1.6.1-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-build-1.6.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-calver 2025.10.20-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-calver-2025.10.20-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-editables 0.6-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-editables-0.6-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-flit-core 4.2.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-flit-core-4.2.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-gpep517 23-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-gpep517-23-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-hatch-fancy-pypi-readme 25.1.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-hatch-fancy-pypi-readme-25.1.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-hatch-vcs 0.5.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-hatch-vcs-0.5.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-hatchling 1.33.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-hatchling-1.33.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-installer 1.1.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-installer-1.1.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-meson-python 0.22.1-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-meson-python-0.22.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyproject-hooks 1.3.3-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-pyproject-hooks-1.3.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyproject-metadata 0.12.1-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-pyproject-metadata-0.12.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-scikit-build-core 1.1.2-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-scikit-build-core-1.1.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-setuptools_scm 9.2.2-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-setuptools_scm-9.2.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-build 1.6.1-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-build-1.6.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-calver 2025.10.20-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-calver-2025.10.20-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-editables 0.6-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-editables-0.6-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-flit-core 4.2.0-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-flit-core-4.2.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-gpep517 23-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-gpep517-23-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-hatch-fancy-pypi-readme 25.1.0-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-hatch-fancy-pypi-readme-25.1.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-hatchling 1.33.0-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-hatchling-1.33.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-installer 1.1.0-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-installer-1.1.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-meson-python 0.22.1-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-meson-python-0.22.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyproject-hooks 1.3.3-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-pyproject-hooks-1.3.3-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyproject-metadata 0.12.1-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-pyproject-metadata-0.12.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-scikit-build-core 1.1.2-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-scikit-build-core-1.1.2-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-setuptools_scm 9.2.2-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-setuptools_scm-9.2.2-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-hatch-vcs 0.5.0-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/python3-hatch-vcs-0.5.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-setuptools_scm 10.3.4-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/python3-setuptools_scm-10.3.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-scikit-build-core 1.2.1-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/python3-scikit-build-core-1.2.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-gpep517 23-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/python3-gpep517-23-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-build 1.6.1-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-build-1.6.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-calver 2025.10.20-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-calver-2025.10.20-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-editables 0.6-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-editables-0.6-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-flit-core 4.2.0-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-flit-core-4.2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-gpep517 23-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-gpep517-23-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-hatch-fancy-pypi-readme 25.1.0-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-hatch-fancy-pypi-readme-25.1.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-hatch-vcs 0.5.0-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-hatch-vcs-0.5.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-hatchling 1.31.0-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-hatchling-1.31.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-installer 1.1.0-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-installer-1.1.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-meson-python 0.22.1-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-meson-python-0.22.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-pyproject-hooks 1.3.3-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-pyproject-hooks-1.3.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-pyproject-metadata 0.12.1-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-pyproject-metadata-0.12.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-scikit-build-core 1.1.2-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-scikit-build-core-1.1.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-setuptools_scm 9.2.2-r0 | ✅ PASS | 2026-11-05 | [log](../../tests/logs/x86_64/python3-setuptools_scm-9.2.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-hatchling 1.31.0-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/python3-hatchling-1.31.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-build 1.6.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-build-1.6.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-calver 2025.10.20-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-calver-2025.10.20-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-editables 0.6-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-editables-0.6-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-flit-core 4.2.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-flit-core-4.2.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-gpep517 23-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-gpep517-23-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-hatch-fancy-pypi-readme 25.1.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-hatch-fancy-pypi-readme-25.1.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-hatch-vcs 0.5.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-hatch-vcs-0.5.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-hatchling 1.33.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-hatchling-1.33.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-installer 1.1.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-installer-1.1.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-meson-python 0.22.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-meson-python-0.22.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyproject-hooks 1.3.3-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-pyproject-hooks-1.3.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyproject-metadata 0.12.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-pyproject-metadata-0.12.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-scikit-build-core 1.1.2-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-scikit-build-core-1.1.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-setuptools_scm 9.2.2-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-setuptools_scm-9.2.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-build 1.6.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-build-1.6.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-calver 2025.10.20-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-calver-2025.10.20-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-editables 0.6-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-editables-0.6-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-flit-core 4.2.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-flit-core-4.2.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-gpep517 23-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-gpep517-23-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-hatch-fancy-pypi-readme 25.1.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-hatch-fancy-pypi-readme-25.1.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-hatchling 1.33.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-hatchling-1.33.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-installer 1.1.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-installer-1.1.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-meson-python 0.22.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-meson-python-0.22.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyproject-hooks 1.3.3-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-pyproject-hooks-1.3.3-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyproject-metadata 0.12.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-pyproject-metadata-0.12.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-scikit-build-core 1.1.2-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-scikit-build-core-1.1.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-setuptools_scm 9.2.2-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-setuptools_scm-9.2.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-hatch-vcs 0.5.0-r1 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/python3-hatch-vcs-0.5.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-setuptools_scm 10.3.4-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/python3-setuptools_scm-10.3.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-scikit-build-core 1.2.1-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/python3-scikit-build-core-1.2.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-gpep517 23-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/python3-gpep517-23-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **10.3.4**. Kept from earlier: `9.2.2` ([recipe and patches](versions/9.2.2/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-setuptools_scm=<version>`), sources in `ported/python3-setuptools_scm/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-setuptools_scm`; port one with `scripts/port-update python3-setuptools_scm`.

<details><summary>recipe.sh</summary>

```bash
# setuptools-scm: package versions from git/hg metadata.
# Version 10 (9.2.2 kept in versions/): the core (version schemes, the git,
# hg and jj backends, file finders, the command line) moved to
# vcs-versioning; setuptools-scm keeps the setuptools integration and
# re-exports the API (get_version, Version). Its setuptools-scm console
# script runs vcs_versioning._cli.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
# Its console scripts are written as launchers (qnx_py_scripts).
VERSION=10.3.4
TARBALL=https://files.pythonhosted.org/packages/da/f5/54538a1f17ea753c42b0928dc2e62986d463f8c393340b9a1e602f2d4dd9/setuptools_scm-10.3.4-py3-none-any.whl
SHA256=82f34c3e3084fc2b57d397200637cc13f2338004052d2fee47baa5f0e902464e
DEPS="python3 python3-packaging python3-setuptools python3-vcs-versioning"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-packaging python3-setuptools python3-vcs-versioning"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
