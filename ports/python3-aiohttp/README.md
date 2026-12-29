# python3-aiohttp 3.14.5

> Asynchronous HTTP client and server for Python's asyncio, with WebSockets

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/6c/4c/bdccd81e9ee225b69c60e7766c9a5b05364f118f4d383713b89a682d772d/aiohttp-3.14.5.tar.gz |
| SHA-256 | `5558a7f5a05af9ecf744af91e5baefc436f93c9333e656c27ec253f9a6bbe178` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-aiohappyeyeballs`](../python3-aiohappyeyeballs/) [`python3-aiosignal`](../python3-aiosignal/) [`python3-attrs`](../python3-attrs/) [`python3-frozenlist`](../python3-frozenlist/) [`python3-multidict`](../python3-multidict/) [`python3-propcache`](../python3-propcache/) [`python3-yarl`](../python3-yarl/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_aiohttp`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-aiohttp`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-aiohttp`](https://openqnx.github.io/oss/package/x86_64/python3-aiohttp.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-aiohttp.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-aiohttp` (dependencies come along); one version: `apk add python3-aiohttp=<version>` | `apk del python3-aiohttp` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-aiohttp` (dependencies first) | `oss-get remove python3-aiohttp` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-aiohttp && /usr/local/bin/qnx-port-tests/test_python3_aiohttp    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-aiohttp qnx-test-python3-aiohttp
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-aiohttp.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-aiohttp.list
rm var/lib/manual/python3-aiohttp.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-aiohttp` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (23 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild python3 python3-aiohappyeyeballs python3-aiosignal python3-attrs python3-frozenlist python3-multidict python3-propcache python3-yarl
```

<details><summary>Full build chain (23)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-aiohappyeyeballs`](../python3-aiohappyeyeballs/) [`python3-aiosignal`](../python3-aiosignal/) [`python3-attrs`](../python3-attrs/) [`python3-frozenlist`](../python3-frozenlist/) [`python3-idna`](../python3-idna/) [`python3-multidict`](../python3-multidict/) [`python3-propcache`](../python3-propcache/) [`python3-yarl`](../python3-yarl/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/6c/4c/bdccd81e9ee225b69c60e7766c9a5b05364f118f4d383713b89a682d772d/aiohttp-3.14.5.tar.gz
mkdir -p dist src/python3-aiohttp
curl -fL -o dist/$(basename $URL) $URL
echo "5558a7f5a05af9ecf744af91e5baefc436f93c9333e656c27ec253f9a6bbe178  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-aiohttp --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-aiohttp; B=build/$QNX_ARCH/python3-aiohttp; mkdir -p $B
```

```bash
do_configure() { qnx_py_venv "setuptools>=77" "pkgconfig"; }
```

```bash
do_build() {
  rm -rf "$S/build"   # setuptools' build tree is in the source: no stale objects
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS" qnx_py_wheel
}
```

```bash
do_install() { qnx_py_install; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- aiohttp: asynchronous HTTP client and server for asyncio -- ClientSession (connection pooling, cookies, redirects, timeouts, streaming bodies, multipart, TLS), the web server (aiohttp.web: applications, routes, middlewares, static files, streaming responses) and WebSockets on both sides. Built with its C extensions: the HTTP parser (aiohttp._http_parser on llhttp, whose generated C is in the source distribution under vendor/llhttp and is compiled into the module), the HTTP writer and the WebSocket frame reader and mask. The source distribution carries the C files Cython generated, so no Cython is needed. A setuptools C extension, cross compiled like cffi (scripts/lib/pywheel.sh); the pure-Python parsers stay in the package (AIOHTTP_NO_EXTENSIONS=1 selects them at run time).
- Python modules are imported, not linked: what they need is named here (Requires-Dist: aiohappyeyeballs >= 2.5.0, aiosignal >= 1.4.0, attrs >= 17.3.0, frozenlist >= 1.1.1, multidict >= 4.5, < 8.0, propcache >= 0.2.0, yarl >= 1.25.1, < 2.0). The optional "speedups" extra (aiodns, Brotli) is not ported: names are resolved with the threaded resolver (getaddrinfo), responses are decoded with zlib and, as Python is 3.14, compression.zstd.
- pkgconfig: named in pyproject.toml's build requirements (setup.py imports it only for a system llhttp, which is not used).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-aiohttp`.

### 5. What it installs

73 files under `/usr/local`.

The complete list is `stage/<arch>/.manifest/python3-aiohttp` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-aiohttp
ls dists/8.0/*/ | grep '^python3-aiohttp-'
```

This writes `python3-aiohttp-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-aiohttp
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-aiohttp-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-aiohttp-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_aiohttp`](../../tests/src/) links python3-aiohttp the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-aiohttp`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-aiohttp
/usr/local/bin/qnx-port-tests/test_python3_aiohttp
```

```
== python3-aiohttp ==
  ok   ...
PASS python3-aiohttp
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_aiohttp` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_aiohttp`](../../tests/src/) -- a program linked against python3-aiohttp the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - _http_parser, _http_writer, _websocket.reader_c and _websocket.mask are compiled extensions
   - the HTTP parsers in use are the extension's (llhttp)
   - the header writer, the WebSocket reader and the mask in use are the extension's
   - the installed distribution has the module's version
   - WebSocket mask: extension == pure Python == XOR with the 4-byte key, 9 lengths
   - GET: status 200, text body, content type, the middleware's header
   - response headers are case-insensitive; HTTP/1.1
   - the request URL is encoded by yarl
   - text
   - POST of 10240 bytes: echoed unchanged
   - POST from an async generator: sent chunked, reassembled by the server
   - value
   - upload
   - a streamed answer: chunked, read in … pieces
   - a 1 MiB body read in 64 kB chunks: length and SHA-256
   - a … answer is decoded by the client
   - with auto_decompress=False the body is the gzip stream (… bytes)
   - a 302 is followed; history has it
   - allow_redirects=False gives the 302 itself
   - status 404
   - raise_for_status() raises ClientResponseError with the status
   - an unknown path: 404 from the router
   - a method the route does not have: 405 with Allow
   - an exception in a handler: 500
   - a cookie set by the server is kept and sent back
   - ... and 33 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-aiohttp 3.14.5-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-aiohttp-3.14.5-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-aiohttp 3.14.5-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-aiohttp-3.14.5-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.14.5**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-aiohttp=<version>`), sources in `ported/python3-aiohttp/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-aiohttp`; port one with `scripts/port-update python3-aiohttp`.

<details><summary>recipe.sh</summary>

```bash
# aiohttp: asynchronous HTTP client and server for asyncio -- ClientSession
# (connection pooling, cookies, redirects, timeouts, streaming bodies,
# multipart, TLS), the web server (aiohttp.web: applications, routes,
# middlewares, static files, streaming responses) and WebSockets on both
# sides. Built with its C extensions: the HTTP parser (aiohttp._http_parser
# on llhttp, whose generated C is in the source distribution under
# vendor/llhttp and is compiled into the module), the HTTP writer and the
# WebSocket frame reader and mask. The source distribution carries the C
# files Cython generated, so no Cython is needed. A setuptools C extension,
# cross compiled like cffi (scripts/lib/pywheel.sh); the pure-Python
# parsers stay in the package (AIOHTTP_NO_EXTENSIONS=1 selects them at run
# time).
VERSION=3.14.5
TARBALL=https://files.pythonhosted.org/packages/6c/4c/bdccd81e9ee225b69c60e7766c9a5b05364f118f4d383713b89a682d772d/aiohttp-3.14.5.tar.gz
SHA256=5558a7f5a05af9ecf744af91e5baefc436f93c9333e656c27ec253f9a6bbe178
DEPS="python3 python3-aiohappyeyeballs python3-aiosignal python3-attrs python3-frozenlist python3-multidict python3-propcache python3-yarl"
# Python modules are imported, not linked: what they need is named here
# (Requires-Dist: aiohappyeyeballs >= 2.5.0, aiosignal >= 1.4.0,
# attrs >= 17.3.0, frozenlist >= 1.1.1, multidict >= 4.5, < 8.0,
# propcache >= 0.2.0, yarl >= 1.25.1, < 2.0). The optional "speedups"
# extra (aiodns, Brotli) is not ported: names are resolved with the
# threaded resolver (getaddrinfo), responses are decoded with zlib and, as
# Python is 3.14, compression.zstd.
RUNTIME_DEPS="python3 python3-aiohappyeyeballs python3-aiosignal python3-attrs python3-frozenlist python3-multidict python3-propcache python3-yarl"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# pkgconfig: named in pyproject.toml's build requirements (setup.py imports
# it only for a system llhttp, which is not used).
do_configure() { qnx_py_venv "setuptools>=77" "pkgconfig"; }
do_build() {
  rm -rf "$S/build"   # setuptools' build tree is in the source: no stale objects
  CFLAGS="-O2 -D_QNX_SOURCE -I$STAGE$PREFIX/include/python$QNX_PYV $QNX_PREFIX_MAP_FLAGS" qnx_py_wheel
}
do_install() { qnx_py_install; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
