# python3-matplotlib-inline 0.2.2

> Inline Matplotlib backend for IPython and Jupyter

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/41/09/5b161152e2d90f7b87f781c2e1267494aef9c32498df793f73ad0a0a494a/matplotlib_inline-0.2.2-py3-none-any.whl |
| SHA-256 | `3c821cf1c209f59fb2d2d64abbf5b23b67bcb2210d663f9918dd851c6da1fcf6` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-traitlets`](../python3-traitlets/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_matplotlib_inline`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-matplotlib-inline`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-matplotlib-inline`](https://openqnx.github.io/oss/package/x86_64/python3-matplotlib-inline.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-matplotlib-inline.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-matplotlib-inline` (dependencies come along); one version: `apk add python3-matplotlib-inline=<version>` | `apk del python3-matplotlib-inline` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-matplotlib-inline` (dependencies first) | `oss-get remove python3-matplotlib-inline` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-matplotlib-inline && /usr/local/bin/qnx-port-tests/test_python3_matplotlib_inline    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-matplotlib-inline qnx-test-python3-matplotlib-inline
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-matplotlib-inline.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-matplotlib-inline.list
rm var/lib/manual/python3-matplotlib-inline.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-matplotlib-inline` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (16 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 python3-traitlets
```

<details><summary>Full build chain (16)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-traitlets`](../python3-traitlets/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/41/09/5b161152e2d90f7b87f781c2e1267494aef9c32498df793f73ad0a0a494a/matplotlib_inline-0.2.2-py3-none-any.whl
mkdir -p dist src/python3-matplotlib-inline
curl -fL -o dist/$(basename $URL) $URL
echo "3c821cf1c209f59fb2d2d64abbf5b23b67bcb2210d663f9918dd851c6da1fcf6  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-matplotlib-inline --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-matplotlib-inline; B=build/$QNX_ARCH/python3-matplotlib-inline; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() { qnx_py_install_pure; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- matplotlib-inline: the "inline" Matplotlib backend of IPython and Jupyter (figures shown as images after each cell) and its configuration (InlineBackend, a traitlets Configurable). Matplotlib itself is only imported when the backend is used. Pure Python: the published wheel is platform independent, so it is installed as released (see scripts/lib/pywheel.sh).
- Python modules are imported, not linked: what they need is named here.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-matplotlib-inline`.

### 5. What it installs

9 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-matplotlib-inline` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-matplotlib-inline
ls dists/8.0/*/ | grep '^python3-matplotlib-inline-'
```

This writes `python3-matplotlib-inline-<ver>-r0.tar.gz` (run time) and `python3-matplotlib-inline-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-matplotlib-inline
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-matplotlib-inline-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-matplotlib-inline-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_matplotlib_inline`](../../tests/src/) links python3-matplotlib-inline the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-matplotlib-inline`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-matplotlib-inline
/usr/local/bin/qnx-port-tests/test_python3_matplotlib_inline
```

```
== python3-matplotlib-inline ==
  ok   ...
PASS python3-matplotlib-inline
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_matplotlib_inline` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_matplotlib_inline`](../../tests/src/) -- a program linked against python3-matplotlib-inline the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - the backend is now …
   - inline needs no GUI event loop (enable_gui got …)
   - the plotting cell ran
   - one PNG published after the cell (…)
   - a PNG of 300 x 200 pixels (3 x 2 inch at 100 dpi): …
   - figures are closed after the cell
   - a second cell publishes its own figure
   - set_matplotlib_formats('svg') publishes SVG
   - InlineBackend configuration: close_figures, print_figure_kwargs as set
   - image/svg+xml

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-matplotlib-inline 0.2.2-r0 | ✅ PASS | 2026-12-13 | [log](../../tests/logs/8.0.6/aarch64le/python3-matplotlib-inline-0.2.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-matplotlib-inline 0.2.2-r0 | ✅ PASS | 2026-12-13 | [log](../../tests/logs/8.0.6/x86_64/python3-matplotlib-inline-0.2.2-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **0.2.2**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-matplotlib-inline=<version>`), sources in `ported/python3-matplotlib-inline/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-matplotlib-inline`; port one with `scripts/port-update python3-matplotlib-inline`.

<details><summary>recipe.sh</summary>

```bash
# matplotlib-inline: the "inline" Matplotlib backend of IPython and Jupyter
# (figures shown as images after each cell) and its configuration
# (InlineBackend, a traitlets Configurable). Matplotlib itself is only
# imported when the backend is used.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.2.2
TARBALL=https://files.pythonhosted.org/packages/41/09/5b161152e2d90f7b87f781c2e1267494aef9c32498df793f73ad0a0a494a/matplotlib_inline-0.2.2-py3-none-any.whl
SHA256=3c821cf1c209f59fb2d2d64abbf5b23b67bcb2210d663f9918dd851c6da1fcf6
DEPS="python3 python3-traitlets"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-traitlets"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
