# python3-turbohtml 1.19.0

> Fast HTML5 toolkit with a C core: parser, DOM, CSS selectors, sanitizer

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/e8/19/9295c8f67f0d205c0b67a9853e78c8f4d9e09790405e3759151c00517226/turbohtml-1.19.0.tar.gz |
| SHA-256 | `66eeb554479abd0c824ee2b7fea134c10f421ea4534927cd07c366198df021c6` |
| Build system | custom (see recipe) |
| QNX patches | 1 |
| Build dependencies | [`python3`](../python3/) |
| Run-time dependencies | [`python3`](../python3/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_turbohtml`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-turbohtml`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-turbohtml`](https://openqnx.github.io/oss/package/x86_64/python3-turbohtml.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-turbohtml.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-turbohtml` (dependencies come along); one version: `apk add python3-turbohtml=<version>` | `apk del python3-turbohtml` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-turbohtml` (dependencies first) | `oss-get remove python3-turbohtml` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-turbohtml && /usr/local/bin/qnx-port-tests/test_python3_turbohtml    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-turbohtml qnx-test-python3-turbohtml
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-turbohtml.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-turbohtml.list
rm var/lib/manual/python3-turbohtml.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-turbohtml` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (15 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3
```

<details><summary>Full build chain (15)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/e8/19/9295c8f67f0d205c0b67a9853e78c8f4d9e09790405e3759151c00517226/turbohtml-1.19.0.tar.gz
mkdir -p dist src/python3-turbohtml
curl -fL -o dist/$(basename $URL) $URL
echo "66eeb554479abd0c824ee2b7fea134c10f421ea4534927cd07c366198df021c6  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-turbohtml --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-turbohtml < ports/python3-turbohtml/patches/0001-qnx-thread-stack-bounds.patch
```

**[`0001-qnx-thread-stack-bounds.patch`](patches/0001-qnx-thread-stack-bounds.patch)** — The calling thread's stack bounds on QNX

> th_stack_floor() exists for Linux, macOS, Windows, the BSDs and illumos only;
> elsewhere the callers fall back to a level count, which does not know how much
> stack the thread has (a QNX thread has 256 KiB by default). QNX keeps the low
> address and the size of each thread's stack in its thread-local storage
> (<sys/storage.h>), so the function is provided for QNX as well, and every
> recursive walk uses the real bound.

Touches: `src/turbohtml/_c/core/stack.h` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-turbohtml; B=build/$QNX_ARCH/python3-turbohtml; mkdir -p $B
```

```bash
do_configure() {
  qnx_py_venv "meson>=1.12.1" "meson-python>=0.22.1" "ninja>=1.13.2" "patchelf>=0.11" "python-sbom>=0.6" "python-sbom-backend>=0.1" || return 1
  qnx_py_crossfile
}
```

```bash
do_build() {
  qnx_py_wheel -Cbuild-dir="$B/build" -Csetup-args="--cross-file=$B/qnx-cross.ini" \
    -Csetup-args="--native-file=$B/qnx-native.ini" -Csetup-args="-Dstrip=true"
}
```

```bash
do_install() {
  qnx_py_install || return 1
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/turbohtml/"_html*.so >/dev/null
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- turbohtml: an HTML5 toolkit with a C core -- the WHATWG parser and tokenizer, a DOM with CSS selectors and XPath, serialisation, escaping, the allow-list sanitizer (turbohtml.clean, with a bleach-compatible migration layer), minifying, Markdown and text extraction, encoding and language detection. nbconvert 7.18 sanitises and strips HTML with it. Its extension module turbohtml/_html is compiled for the QNX target by meson-python (behind the python-sbom-backend build back end) with the cross file of scripts/lib/pywheel.sh, as numpy is; the SSE2 scan loops on x86_64, NEON on aarch64le.
- The build requirements of pyproject.toml (patchelf only because the build machine is Linux: "python -m build --no-isolation" checks them).
- strip=true: the module is linked with --strip-all, as upstream's release wheels are (meson-python packs the build directory and never strips).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-turbohtml`.

### 5. What it installs

67 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-turbohtml` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-turbohtml
ls dists/8.0/*/ | grep '^python3-turbohtml-'
```

This writes `python3-turbohtml-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-turbohtml
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-turbohtml-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-turbohtml-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_turbohtml`](../../tests/src/) links python3-turbohtml the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-turbohtml`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-turbohtml
/usr/local/bin/qnx-port-tests/test_python3_turbohtml
```

```
== python3-turbohtml ==
  ok   ...
PASS python3-turbohtml
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_turbohtml` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_turbohtml`](../../tests/src/) -- a program linked against python3-turbohtml the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - the C module is loaded: …
   - CSS child selector and text (entity decoded)
   - serialize an element
   - attributes and classes
   - class list and the head
   - a fragment closes open elements
   - script text is raw text
   - escape
   - unescape named and numeric references
   - disallowed tags are escaped as text, no live script or handler: …
   - https link kept, javascript: link dropped
   - a custom policy: …
   - Markdown with bold, link and table
   - plain text with list bullets
   - minify collapses spaces, drops comments
   - a 20000-row table parsed 8 times on 4 threads: …

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-turbohtml 1.16.5-r0 | ✅ PASS | 2026-12-12 | [log](../../tests/logs/8.0.6/aarch64le/python3-turbohtml-1.16.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-turbohtml 1.17.4-r0 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/python3-turbohtml-1.17.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-turbohtml 1.17.5-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/python3-turbohtml-1.17.5-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-turbohtml 1.18.2-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-turbohtml-1.18.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-turbohtml 1.18.2-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-turbohtml-1.18.2-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-turbohtml 1.19.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/python3-turbohtml-1.19.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-turbohtml 1.16.5-r0 | ✅ PASS | 2026-12-13 | [log](../../tests/logs/8.0.6/x86_64/python3-turbohtml-1.16.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-turbohtml 1.17.4-r0 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/python3-turbohtml-1.17.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-turbohtml 1.17.5-r0 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/python3-turbohtml-1.17.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-turbohtml 1.18.2-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-turbohtml-1.18.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-turbohtml 1.18.2-r1 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-turbohtml-1.18.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-turbohtml 1.19.0-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/python3-turbohtml-1.19.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.19.0**. Kept from earlier: `1.16.5` ([recipe and patches](versions/1.16.5/)), `1.17.4` ([recipe and patches](versions/1.17.4/)), `1.17.5` ([recipe and patches](versions/1.17.5/)), `1.18.2` ([recipe and patches](versions/1.18.2/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-turbohtml=<version>`), sources in `ported/python3-turbohtml/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-turbohtml`; port one with `scripts/port-update python3-turbohtml`.

<details><summary>recipe.sh</summary>

```bash
# turbohtml: an HTML5 toolkit with a C core -- the WHATWG parser and
# tokenizer, a DOM with CSS selectors and XPath, serialisation, escaping,
# the allow-list sanitizer (turbohtml.clean, with a bleach-compatible
# migration layer), minifying, Markdown and text extraction, encoding and
# language detection. nbconvert 7.18 sanitises and strips HTML with it.
# Its extension module turbohtml/_html is compiled for the QNX target by
# meson-python (behind the python-sbom-backend build back end) with the cross file
# of scripts/lib/pywheel.sh, as numpy is; the SSE2 scan loops on x86_64,
# NEON on aarch64le.
VERSION=1.19.0
TARBALL=https://files.pythonhosted.org/packages/e8/19/9295c8f67f0d205c0b67a9853e78c8f4d9e09790405e3759151c00517226/turbohtml-1.19.0.tar.gz
SHA256=66eeb554479abd0c824ee2b7fea134c10f421ea4534927cd07c366198df021c6
DEPS="python3"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# The build requirements of pyproject.toml (patchelf only because the build
# machine is Linux: "python -m build --no-isolation" checks them).
do_configure() {
  qnx_py_venv "meson>=1.12.1" "meson-python>=0.22.1" "ninja>=1.13.2" "patchelf>=0.11" "python-sbom>=0.6" "python-sbom-backend>=0.1" || return 1
  qnx_py_crossfile
}
# strip=true: the module is linked with --strip-all, as upstream's release
# wheels are (meson-python packs the build directory and never strips).
do_build() {
  qnx_py_wheel -Cbuild-dir="$B/build" -Csetup-args="--cross-file=$B/qnx-cross.ini" \
    -Csetup-args="--native-file=$B/qnx-native.ini" -Csetup-args="-Dstrip=true"
}
do_install() {
  qnx_py_install || return 1
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/turbohtml/"_html*.so >/dev/null
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
