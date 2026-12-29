# python3-notebook 7.7.0

> Jupyter Notebook: a web-based notebook environment

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/59/c0/636a0f46f50277e10042f0e20a73c6e05123ffd0782ac256b5d1a5fa7739/notebook-7.7.0-py3-none-any.whl |
| SHA-256 | `57101923d0a2e5ab437b8debfecc4c9b5226e3b1b876c0fe7a35fc140e0043ef` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-jupyter-builder`](../python3-jupyter-builder/) [`python3-jupyter-server`](../python3-jupyter-server/) [`python3-jupyterlab`](../python3-jupyterlab/) [`python3-jupyterlab-server`](../python3-jupyterlab-server/) [`python3-notebook-shim`](../python3-notebook-shim/) [`python3-tornado`](../python3-tornado/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_notebook`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-notebook`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-notebook`](https://openqnx.github.io/oss/package/x86_64/python3-notebook.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-notebook.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-notebook` (dependencies come along); one version: `apk add python3-notebook=<version>` | `apk del python3-notebook` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-notebook` (dependencies first) | `oss-get remove python3-notebook` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-notebook && /usr/local/bin/qnx-port-tests/test_python3_notebook    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-notebook qnx-test-python3-notebook
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-notebook.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-notebook.list
rm var/lib/manual/python3-notebook.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-notebook` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (109 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 python3-jupyter-builder python3-jupyter-server python3-jupyterlab python3-jupyterlab-server python3-notebook-shim python3-tornado
```

<details><summary>Full build chain (109)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libsodium`](../libsodium/) [`libunistring`](../libunistring/) [`libzmq`](../libzmq/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-anyio`](../python3-anyio/) [`python3-argon2-cffi`](../python3-argon2-cffi/) [`python3-argon2-cffi-bindings`](../python3-argon2-cffi-bindings/) [`python3-arrow`](../python3-arrow/) [`python3-asttokens`](../python3-asttokens/) [`python3-async-lru`](../python3-async-lru/) [`python3-attrs`](../python3-attrs/) [`python3-babel`](../python3-babel/) [`python3-beautifulsoup4`](../python3-beautifulsoup4/) [`python3-cffi`](../python3-cffi/) [`python3-click`](../python3-click/) [`python3-comm`](../python3-comm/) [`python3-cparser`](../python3-cparser/) [`python3-dateutil`](../python3-dateutil/) [`python3-debugpy`](../python3-debugpy/) [`python3-decorator`](../python3-decorator/) [`python3-defusedxml`](../python3-defusedxml/) [`python3-executing`](../python3-executing/) [`python3-fastjsonschema`](../python3-fastjsonschema/) [`python3-fqdn`](../python3-fqdn/) [`python3-h11`](../python3-h11/) [`python3-httpcore2`](../python3-httpcore2/) [`python3-httpx2`](../python3-httpx2/) [`python3-idna`](../python3-idna/) [`python3-ipykernel`](../python3-ipykernel/) [`python3-ipython`](../python3-ipython/) [`python3-ipython-pygments-lexers`](../python3-ipython-pygments-lexers/) [`python3-isoduration`](../python3-isoduration/) [`python3-jedi`](../python3-jedi/) [`python3-jinja2`](../python3-jinja2/) [`python3-json5`](../python3-json5/) [`python3-jsonpointer`](../python3-jsonpointer/) [`python3-jsonschema`](../python3-jsonschema/) [`python3-jsonschema-specifications`](../python3-jsonschema-specifications/) [`python3-jupyter-builder`](../python3-jupyter-builder/) [`python3-jupyter-client`](../python3-jupyter-client/) [`python3-jupyter-core`](../python3-jupyter-core/) [`python3-jupyter-events`](../python3-jupyter-events/) [`python3-jupyter-lsp`](../python3-jupyter-lsp/) [`python3-jupyter-server`](../python3-jupyter-server/) [`python3-jupyter-server-terminals`](../python3-jupyter-server-terminals/) [`python3-jupyterlab`](../python3-jupyterlab/) [`python3-jupyterlab-pygments`](../python3-jupyterlab-pygments/) [`python3-jupyterlab-server`](../python3-jupyterlab-server/) [`python3-lark`](../python3-lark/) [`python3-markdown-it-py`](../python3-markdown-it-py/) [`python3-markupsafe`](../python3-markupsafe/) [`python3-matplotlib-inline`](../python3-matplotlib-inline/) [`python3-maturin`](../python3-maturin/) [`python3-mdurl`](../python3-mdurl/) [`python3-mistune`](../python3-mistune/) [`python3-nbclient`](../python3-nbclient/) [`python3-nbconvert`](../python3-nbconvert/) [`python3-nbformat`](../python3-nbformat/) [`python3-nest-asyncio2`](../python3-nest-asyncio2/) [`python3-notebook-shim`](../python3-notebook-shim/) [`python3-packaging`](../python3-packaging/) [`python3-pandocfilters`](../python3-pandocfilters/) [`python3-parso`](../python3-parso/) [`python3-pexpect`](../python3-pexpect/) [`python3-platformdirs`](../python3-platformdirs/) [`python3-prometheus-client`](../python3-prometheus-client/) [`python3-prompt-toolkit`](../python3-prompt-toolkit/) [`python3-ptyprocess`](../python3-ptyprocess/) [`python3-pure-eval`](../python3-pure-eval/) [`python3-pygments`](../python3-pygments/) [`python3-python-json-logger`](../python3-python-json-logger/) [`python3-pyyaml`](../python3-pyyaml/) [`python3-pyzmq`](../python3-pyzmq/) [`python3-referencing`](../python3-referencing/) [`python3-requests`](../python3-requests/) [`python3-rfc3339-validator`](../python3-rfc3339-validator/) [`python3-rfc3986-validator`](../python3-rfc3986-validator/) [`python3-rfc3987-syntax`](../python3-rfc3987-syntax/) [`python3-rich`](../python3-rich/) [`python3-rpds-py`](../python3-rpds-py/) [`python3-send2trash`](../python3-send2trash/) [`python3-six`](../python3-six/) [`python3-soupsieve`](../python3-soupsieve/) [`python3-stack-data`](../python3-stack-data/) [`python3-terminado`](../python3-terminado/) [`python3-tornado`](../python3-tornado/) [`python3-traitlets`](../python3-traitlets/) [`python3-truststore`](../python3-truststore/) [`python3-turbohtml`](../python3-turbohtml/) [`python3-typing-extensions`](../python3-typing-extensions/) [`python3-tzdata`](../python3-tzdata/) [`python3-uri-template`](../python3-uri-template/) [`python3-wcwidth`](../python3-wcwidth/) [`python3-webcolors`](../python3-webcolors/) [`python3-websocket-client`](../python3-websocket-client/) [`readline`](../readline/) [`rust`](../rust/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/59/c0/636a0f46f50277e10042f0e20a73c6e05123ffd0782ac256b5d1a5fa7739/notebook-7.7.0-py3-none-any.whl
mkdir -p dist src/python3-notebook
curl -fL -o dist/$(basename $URL) $URL
echo "57101923d0a2e5ab437b8debfecc4c9b5226e3b1b876c0fe7a35fc140e0043ef  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-notebook --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-notebook; B=build/$QNX_ARCH/python3-notebook; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() { qnx_py_install_pure && qnx_py_install_data && qnx_py_scripts "$SRCROOT"/*.whl; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- notebook: Jupyter Notebook 7, the document-centric web interface built on JupyterLab components and Jupyter Server. Its front end, server extension switch, .desktop file and icon are in the wheel's .data (installed where pip puts them). Its console script is written as a launcher in bin/ (qnx_py_scripts). Pure Python: the published wheel is platform independent, so it is installed as released (see scripts/lib/pywheel.sh).
- Python modules are imported, not linked: what they need is named here.
- The wheel's .data/ (share/ and etc/ files, scripts) goes where pip puts it.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-notebook`.

### 5. What it installs

356 files under `/usr/local`, 1 programs.

```
/usr/local/bin/jupyter-notebook
```

The complete list is `stage/<arch>/.manifest/python3-notebook` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-notebook
ls dists/8.0/*/ | grep '^python3-notebook-'
```

This writes `python3-notebook-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-notebook
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-notebook-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-notebook-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_notebook`](../../tests/src/) links python3-notebook the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-notebook`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-notebook
/usr/local/bin/qnx-port-tests/test_python3_notebook
```

```
== python3-notebook ==
  ok   ...
PASS python3-notebook
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_notebook` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_notebook`](../../tests/src/) -- a program linked against python3-notebook the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - / leads to …
   - … page (notebookPage …)
   - the main script is served: …
   - /api/contents/n.ipynb
   - it opens at /notebooks/n.ipynb (notebookPage notebooks)
   - its kernel runs code
   - jupyter notebook --version
   - shut down, no traceback

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-notebook 7.6.6-r0 | ✅ PASS | 2026-12-16 | [log](../../tests/logs/8.0.6/aarch64le/python3-notebook-7.6.6-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-notebook 7.7.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-notebook-7.7.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-notebook 7.6.6-r0 | ✅ PASS | 2026-12-16 | [log](../../tests/logs/8.0.6/x86_64/python3-notebook-7.6.6-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-notebook 7.7.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-notebook-7.7.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **7.7.0**. Kept from earlier: `7.6.6` ([recipe and patches](versions/7.6.6/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-notebook=<version>`), sources in `ported/python3-notebook/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-notebook`; port one with `scripts/port-update python3-notebook`.

<details><summary>recipe.sh</summary>

```bash
# notebook: Jupyter Notebook 7, the document-centric web interface built
# on JupyterLab components and Jupyter Server. Its front end, server extension
# switch, .desktop file and icon are in the wheel's .data (installed where pip
# puts them).
# Its console script is written as a launcher in bin/ (qnx_py_scripts).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=7.7.0
TARBALL=https://files.pythonhosted.org/packages/59/c0/636a0f46f50277e10042f0e20a73c6e05123ffd0782ac256b5d1a5fa7739/notebook-7.7.0-py3-none-any.whl
SHA256=57101923d0a2e5ab437b8debfecc4c9b5226e3b1b876c0fe7a35fc140e0043ef
DEPS="python3 python3-jupyter-builder python3-jupyter-server python3-jupyterlab python3-jupyterlab-server python3-notebook-shim python3-tornado"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-jupyter-builder python3-jupyter-server python3-jupyterlab python3-jupyterlab-server python3-notebook-shim python3-tornado"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
# The wheel's .data/ (share/ and etc/ files, scripts) goes where pip puts it.
source "$WS/scripts/lib/pywheel-data.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_install_data && qnx_py_scripts "$SRCROOT"/*.whl; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
