# python3-colcon-core 0.21.4

> Command line tool to build sets of software packages

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/3a/9c/e99b127fb5bdef74623033e078cea2f42fef7d4436a4e16d7c3a58acdaab/colcon_core-0.21.4-py3-none-any.whl |
| SHA-256 | `12444ca003205cf6cf325a242cb7776489f85304dfaf0ffbf41b8ab839f46d42` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-distlib`](../python3-distlib/) [`python3-empy`](../python3-empy/) [`python3-packaging`](../python3-packaging/) [`python3-pytest`](../python3-pytest/) [`python3-pytest-cov`](../python3-pytest-cov/) [`python3-pytest-repeat`](../python3-pytest-repeat/) [`python3-pytest-rerunfailures`](../python3-pytest-rerunfailures/) [`python3-setuptools`](../python3-setuptools/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_colcon_common_extensions`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-colcon-core`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-colcon-core`](https://openqnx.github.io/oss/package/x86_64/python3-colcon-core.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-colcon-core.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-colcon-core` (dependencies come along); one version: `apk add python3-colcon-core=<version>` | `apk del python3-colcon-core` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-colcon-core` (dependencies first) | `oss-get remove python3-colcon-core` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-colcon-common-extensions && /usr/local/bin/qnx-port-tests/test_python3_colcon_common_extensions    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-colcon-core qnx-test-python3-colcon-common-extensions
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-colcon-core.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-colcon-core.list
rm var/lib/manual/python3-colcon-core.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-colcon-core` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (27 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 python3-distlib python3-empy python3-packaging python3-pytest python3-pytest-cov python3-pytest-repeat python3-pytest-rerunfailures python3-setuptools
```

<details><summary>Full build chain (27)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-coverage`](../python3-coverage/) [`python3-distlib`](../python3-distlib/) [`python3-empy`](../python3-empy/) [`python3-iniconfig`](../python3-iniconfig/) [`python3-packaging`](../python3-packaging/) [`python3-pluggy`](../python3-pluggy/) [`python3-pygments`](../python3-pygments/) [`python3-pytest`](../python3-pytest/) [`python3-pytest-cov`](../python3-pytest-cov/) [`python3-pytest-repeat`](../python3-pytest-repeat/) [`python3-pytest-rerunfailures`](../python3-pytest-rerunfailures/) [`python3-setuptools`](../python3-setuptools/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/3a/9c/e99b127fb5bdef74623033e078cea2f42fef7d4436a4e16d7c3a58acdaab/colcon_core-0.21.4-py3-none-any.whl
mkdir -p dist src/python3-colcon-core
curl -fL -o dist/$(basename $URL) $URL
echo "12444ca003205cf6cf325a242cb7776489f85304dfaf0ffbf41b8ab839f46d42  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-colcon-core --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-colcon-core; B=build/$QNX_ARCH/python3-colcon-core; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() {
  qnx_py_install_pure || return 1
  mkdir -p "$STAGE$PREFIX/bin" && printf '%s\n' "#!$PREFIX/bin/python3" "import sys" \
    "from colcon_core.command import main" "sys.exit(main())" > "$STAGE$PREFIX/bin/colcon" && \
  chmod 755 "$STAGE$PREFIX/bin/colcon"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- colcon-core: command line tool to build sets of software packages. colcon-core's metadata asks for setuptools <80; this tree's python3-setuptools is 80.8.0. colcon reads it only through setup.py-based package identification (colcon-python-setup-py), which works with 80 as well; the pin is not checked at run time (colcon loads its extensions through importlib.metadata entry points). Pure Python: the published wheel is platform independent, so it is installed as released (see scripts/lib/pywheel.sh).
- Python modules are imported, not linked: what they need is named here.
- The wheel's console script (colcon = colcon_core.command:main) is written by pip at install time; unpacking the wheel does not, so it is made here.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-colcon-core`.

### 5. What it installs

112 files under `/usr/local`, 1 programs.

```
/usr/local/bin/colcon
```

The complete list is `stage/<arch>/.manifest/python3-colcon-core` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-colcon-core
ls dists/8.0/*/ | grep '^python3-colcon-core-'
```

This writes `python3-colcon-core-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-colcon-core
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-colcon-core-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-colcon-core-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_colcon_common_extensions`](../../tests/src/) links python3-colcon-core the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-colcon-common-extensions`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-colcon-common-extensions
/usr/local/bin/qnx-port-tests/test_python3_colcon_common_extensions
```

```
== python3-colcon-core ==
  ok   ...
PASS python3-colcon-core
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_colcon_common_extensions` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_colcon_common_extensions`](../../tests/src/) -- a program linked against python3-colcon-core the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --fo
   - --format
   - docutils: reStructuredText to HTML
   - empy: expression and conditional
   - distlib: version order, markers
   - catkin_pkg: name and version from package.xml
   - catkin_pkg: conditional dependency, license
   - pytest plugins import: repeat, rerunfailures, cov

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-argcomplete 3.7.2-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-argcomplete-3.7.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-catkin-pkg 1.1.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-catkin-pkg-1.1.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-colcon-argcomplete 0.3.3-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-colcon-argcomplete-0.3.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-colcon-bash 0.5.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-colcon-bash-0.5.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-colcon-cd 0.1.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-colcon-cd-0.1.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-colcon-cmake 0.2.30-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-colcon-cmake-0.2.30-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-colcon-common-extensions 0.3.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-colcon-common-extensions-0.3.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-colcon-core 0.21.3-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-colcon-core-0.21.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-colcon-defaults 0.2.9-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-colcon-defaults-0.2.9-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-colcon-devtools 0.3.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-colcon-devtools-0.3.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-colcon-library-path 0.2.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-colcon-library-path-0.2.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-colcon-metadata 0.3.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-colcon-metadata-0.3.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-colcon-notification 0.3.3-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-colcon-notification-0.3.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-colcon-output 0.2.15-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-colcon-output-0.2.15-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-colcon-package-information 0.4.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-colcon-package-information-0.4.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-colcon-package-selection 0.2.10-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-colcon-package-selection-0.2.10-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-colcon-parallel-executor 0.4.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-colcon-parallel-executor-0.4.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-colcon-pkg-config 0.1.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-colcon-pkg-config-0.1.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-colcon-powershell 0.5.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-colcon-powershell-0.5.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-colcon-python-setup-py 0.2.9-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-colcon-python-setup-py-0.2.9-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-colcon-recursive-crawl 0.2.3-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-colcon-recursive-crawl-0.2.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-colcon-ros 0.5.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-colcon-ros-0.5.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-colcon-test-result 0.3.8-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-colcon-test-result-0.3.8-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-colcon-zsh 0.5.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-colcon-zsh-0.5.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-distlib 0.4.4-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-distlib-0.4.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-docutils 0.23-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-docutils-0.23-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-empy 4.2.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-empy-4.2.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-pyparsing 3.3.3-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-pyparsing-3.3.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-pytest-repeat 0.9.4-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-pytest-repeat-0.9.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-pytest-rerunfailures 16.7-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-pytest-rerunfailures-16.7-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | python3-pyyaml 6.0.3-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/python3-pyyaml-6.0.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyyaml 6.0.3-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/python3-pyyaml-6.0.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-argcomplete 3.7.2-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-argcomplete-3.7.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-catkin-pkg 1.1.1-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-catkin-pkg-1.1.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-argcomplete 0.3.3-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-argcomplete-0.3.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-bash 0.5.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-bash-0.5.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-cd 0.1.1-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-cd-0.1.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-cmake 0.2.30-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-cmake-0.2.30-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-common-extensions 0.3.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-common-extensions-0.3.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-core 0.21.3-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-core-0.21.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-defaults 0.2.9-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-defaults-0.2.9-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-devtools 0.3.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-devtools-0.3.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-library-path 0.2.1-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-library-path-0.2.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-metadata 0.3.1-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-metadata-0.3.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-notification 0.3.3-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-notification-0.3.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-output 0.2.15-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-output-0.2.15-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-package-information 0.4.1-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-package-information-0.4.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-package-selection 0.2.10-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-package-selection-0.2.10-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-parallel-executor 0.4.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-parallel-executor-0.4.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-pkg-config 0.1.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-pkg-config-0.1.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-powershell 0.5.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-powershell-0.5.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-python-setup-py 0.2.9-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-python-setup-py-0.2.9-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-recursive-crawl 0.2.3-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-recursive-crawl-0.2.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-ros 0.5.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-ros-0.5.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-test-result 0.3.8-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-test-result-0.3.8-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-zsh 0.5.0-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-zsh-0.5.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-distlib 0.4.4-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-distlib-0.4.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-docutils 0.23-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-docutils-0.23-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-empy 4.2.1-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-empy-4.2.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyparsing 3.3.3-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-pyparsing-3.3.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pytest-repeat 0.9.4-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-pytest-repeat-0.9.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pytest-rerunfailures 16.7-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-pytest-rerunfailures-16.7-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyyaml 6.0.4-r0 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/python3-pyyaml-6.0.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-argcomplete 3.7.2-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-argcomplete-3.7.2-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-catkin-pkg 1.1.1-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-catkin-pkg-1.1.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-argcomplete 0.3.3-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-argcomplete-0.3.3-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-bash 0.5.0-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-bash-0.5.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-cd 0.1.1-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-cd-0.1.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-cmake 0.2.30-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-cmake-0.2.30-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-common-extensions 0.3.0-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-common-extensions-0.3.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-core 0.21.3-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-core-0.21.3-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-defaults 0.2.9-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-defaults-0.2.9-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-devtools 0.3.0-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-devtools-0.3.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-library-path 0.2.1-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-library-path-0.2.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-metadata 0.3.1-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-metadata-0.3.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-notification 0.3.3-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-notification-0.3.3-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-output 0.2.15-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-output-0.2.15-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-package-information 0.4.1-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-package-information-0.4.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-package-selection 0.2.10-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-package-selection-0.2.10-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-parallel-executor 0.4.0-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-parallel-executor-0.4.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-pkg-config 0.1.0-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-pkg-config-0.1.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-powershell 0.5.0-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-powershell-0.5.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-python-setup-py 0.2.9-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-python-setup-py-0.2.9-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-recursive-crawl 0.2.3-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-recursive-crawl-0.2.3-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-ros 0.5.0-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-ros-0.5.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-test-result 0.3.8-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-test-result-0.3.8-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-zsh 0.5.0-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-zsh-0.5.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-distlib 0.4.4-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-distlib-0.4.4-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-docutils 0.23-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-docutils-0.23-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-empy 4.2.1-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-empy-4.2.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyparsing 3.3.3-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-pyparsing-3.3.3-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pytest-repeat 0.9.4-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-pytest-repeat-0.9.4-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pytest-rerunfailures 16.7-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-pytest-rerunfailures-16.7-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyyaml 6.0.4-r1 | ✅ PASS | 2026-11-28 | [log](../../tests/logs/8.0.6/aarch64le/python3-pyyaml-6.0.4-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-argcomplete 3.8.0-r0 | ✅ PASS | 2026-11-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-argcomplete-3.8.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-core 0.21.4-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/python3-colcon-core-0.21.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-distlib 0.4.5-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/python3-distlib-0.4.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-docutils 0.23.1-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/python3-docutils-0.23.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyparsing 3.3.4-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/python3-pyparsing-3.3.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyyaml 6.0.5-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/python3-pyyaml-6.0.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-argcomplete 3.9.1-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/python3-argcomplete-3.9.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-docutils 0.23.2-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/python3-docutils-0.23.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-argcomplete 3.9.3-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/python3-argcomplete-3.9.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pytest-repeat 0.9.4-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/python3-pytest-repeat-0.9.4-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pytest-rerunfailures 16.7-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/python3-pytest-rerunfailures-16.7-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-argcomplete 3.7.2-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-argcomplete-3.7.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-catkin-pkg 1.1.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-catkin-pkg-1.1.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-colcon-argcomplete 0.3.3-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-colcon-argcomplete-0.3.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-colcon-bash 0.5.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-colcon-bash-0.5.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-colcon-cd 0.1.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-colcon-cd-0.1.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-colcon-cmake 0.2.30-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-colcon-cmake-0.2.30-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-colcon-common-extensions 0.3.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-colcon-common-extensions-0.3.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-colcon-core 0.21.3-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-colcon-core-0.21.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-colcon-defaults 0.2.9-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-colcon-defaults-0.2.9-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-colcon-devtools 0.3.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-colcon-devtools-0.3.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-colcon-library-path 0.2.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-colcon-library-path-0.2.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-colcon-metadata 0.3.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-colcon-metadata-0.3.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-colcon-notification 0.3.3-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-colcon-notification-0.3.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-colcon-output 0.2.15-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-colcon-output-0.2.15-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-colcon-package-information 0.4.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-colcon-package-information-0.4.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-colcon-package-selection 0.2.10-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-colcon-package-selection-0.2.10-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-colcon-parallel-executor 0.4.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-colcon-parallel-executor-0.4.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-colcon-pkg-config 0.1.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-colcon-pkg-config-0.1.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-colcon-powershell 0.5.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-colcon-powershell-0.5.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-colcon-python-setup-py 0.2.9-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-colcon-python-setup-py-0.2.9-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-colcon-recursive-crawl 0.2.3-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-colcon-recursive-crawl-0.2.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-colcon-ros 0.5.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-colcon-ros-0.5.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-colcon-test-result 0.3.8-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-colcon-test-result-0.3.8-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-colcon-zsh 0.5.0-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-colcon-zsh-0.5.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-distlib 0.4.4-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-distlib-0.4.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-docutils 0.23-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-docutils-0.23-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-empy 4.2.1-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-empy-4.2.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-pyparsing 3.3.3-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-pyparsing-3.3.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-pytest-repeat 0.9.4-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-pytest-repeat-0.9.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-pytest-rerunfailures 16.7-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-pytest-rerunfailures-16.7-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | python3-pyyaml 6.0.3-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/python3-pyyaml-6.0.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyyaml 6.0.3-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/python3-pyyaml-6.0.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-argcomplete 3.7.2-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-argcomplete-3.7.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-catkin-pkg 1.1.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-catkin-pkg-1.1.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-argcomplete 0.3.3-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-argcomplete-0.3.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-bash 0.5.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-bash-0.5.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-cd 0.1.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-cd-0.1.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-cmake 0.2.30-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-cmake-0.2.30-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-common-extensions 0.3.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-common-extensions-0.3.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-core 0.21.3-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-core-0.21.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-defaults 0.2.9-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-defaults-0.2.9-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-devtools 0.3.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-devtools-0.3.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-library-path 0.2.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-library-path-0.2.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-metadata 0.3.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-metadata-0.3.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-notification 0.3.3-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-notification-0.3.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-output 0.2.15-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-output-0.2.15-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-package-information 0.4.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-package-information-0.4.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-package-selection 0.2.10-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-package-selection-0.2.10-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-parallel-executor 0.4.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-parallel-executor-0.4.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-pkg-config 0.1.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-pkg-config-0.1.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-powershell 0.5.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-powershell-0.5.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-python-setup-py 0.2.9-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-python-setup-py-0.2.9-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-recursive-crawl 0.2.3-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-recursive-crawl-0.2.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-ros 0.5.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-ros-0.5.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-test-result 0.3.8-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-test-result-0.3.8-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-zsh 0.5.0-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-zsh-0.5.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-distlib 0.4.4-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-distlib-0.4.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-docutils 0.23-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-docutils-0.23-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-empy 4.2.1-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-empy-4.2.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyparsing 3.3.3-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-pyparsing-3.3.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pytest-repeat 0.9.4-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-pytest-repeat-0.9.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pytest-rerunfailures 16.7-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-pytest-rerunfailures-16.7-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyyaml 6.0.4-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/python3-pyyaml-6.0.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-argcomplete 3.7.2-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-argcomplete-3.7.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-catkin-pkg 1.1.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-catkin-pkg-1.1.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-argcomplete 0.3.3-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-argcomplete-0.3.3-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-bash 0.5.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-bash-0.5.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-cd 0.1.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-cd-0.1.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-cmake 0.2.30-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-cmake-0.2.30-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-common-extensions 0.3.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-common-extensions-0.3.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-core 0.21.3-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-core-0.21.3-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-defaults 0.2.9-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-defaults-0.2.9-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-devtools 0.3.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-devtools-0.3.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-library-path 0.2.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-library-path-0.2.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-metadata 0.3.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-metadata-0.3.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-notification 0.3.3-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-notification-0.3.3-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-output 0.2.15-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-output-0.2.15-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-package-information 0.4.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-package-information-0.4.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-package-selection 0.2.10-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-package-selection-0.2.10-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-parallel-executor 0.4.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-parallel-executor-0.4.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-pkg-config 0.1.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-pkg-config-0.1.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-powershell 0.5.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-powershell-0.5.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-python-setup-py 0.2.9-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-python-setup-py-0.2.9-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-recursive-crawl 0.2.3-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-recursive-crawl-0.2.3-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-ros 0.5.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-ros-0.5.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-test-result 0.3.8-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-test-result-0.3.8-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-zsh 0.5.0-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-zsh-0.5.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-distlib 0.4.4-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-distlib-0.4.4-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-docutils 0.23-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-docutils-0.23-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-empy 4.2.1-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-empy-4.2.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyparsing 3.3.3-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-pyparsing-3.3.3-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pytest-repeat 0.9.4-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-pytest-repeat-0.9.4-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pytest-rerunfailures 16.7-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-pytest-rerunfailures-16.7-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyyaml 6.0.4-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/python3-pyyaml-6.0.4-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-argcomplete 3.8.0-r0 | ✅ PASS | 2026-11-29 | [log](../../tests/logs/8.0.6/x86_64/python3-argcomplete-3.8.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-colcon-core 0.21.4-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/python3-colcon-core-0.21.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-distlib 0.4.5-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/python3-distlib-0.4.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-docutils 0.23.1-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/x86_64/python3-docutils-0.23.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-argcomplete 3.9.1-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/python3-argcomplete-3.9.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-docutils 0.23.2-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/python3-docutils-0.23.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyparsing 3.3.4-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/python3-pyparsing-3.3.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pyyaml 6.0.5-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/python3-pyyaml-6.0.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-argcomplete 3.9.3-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/python3-argcomplete-3.9.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pytest-repeat 0.9.4-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/python3-pytest-repeat-0.9.4-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-pytest-rerunfailures 16.7-r2 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/python3-pytest-rerunfailures-16.7-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.21.4**. Kept from earlier: `0.21.3` ([recipe and patches](versions/0.21.3/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-colcon-core=<version>`), sources in `ported/python3-colcon-core/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-colcon-core`; port one with `scripts/port-update python3-colcon-core`.

<details><summary>recipe.sh</summary>

```bash
# colcon-core: command line tool to build sets of software packages.
# colcon-core's metadata asks for setuptools <80; this tree's python3-setuptools
# is 80.8.0. colcon reads it only through setup.py-based package
# identification (colcon-python-setup-py), which works with 80 as well; the
# pin is not checked at run time (colcon loads its extensions through
# importlib.metadata entry points).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.21.4
TARBALL=https://files.pythonhosted.org/packages/3a/9c/e99b127fb5bdef74623033e078cea2f42fef7d4436a4e16d7c3a58acdaab/colcon_core-0.21.4-py3-none-any.whl
SHA256=12444ca003205cf6cf325a242cb7776489f85304dfaf0ffbf41b8ab839f46d42
DEPS="python3 python3-distlib python3-empy python3-packaging python3-pytest python3-pytest-cov python3-pytest-repeat python3-pytest-rerunfailures python3-setuptools"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-distlib python3-empy python3-packaging python3-pytest python3-pytest-cov python3-pytest-repeat python3-pytest-rerunfailures python3-setuptools"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
# The wheel's console script (colcon = colcon_core.command:main) is written
# by pip at install time; unpacking the wheel does not, so it is made here.
do_install() {
  qnx_py_install_pure || return 1
  mkdir -p "$STAGE$PREFIX/bin" && printf '%s\n' "#!$PREFIX/bin/python3" "import sys" \
    "from colcon_core.command import main" "sys.exit(main())" > "$STAGE$PREFIX/bin/colcon" && \
  chmod 755 "$STAGE$PREFIX/bin/colcon"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
