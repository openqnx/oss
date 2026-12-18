# python3-sympy 1.14.0

> Computer algebra system written in pure Python

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/a2/09/77d55d46fd61b4a135c444fc97158ef34a095e5681d0a6c10b75bf356191/sympy-1.14.0-py3-none-any.whl |
| SHA-256 | `e091cc3e99d2141a0ba2847328f5479b05d94a6635cb96148ccb3f34671bd8f5` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) [`python3-mpmath`](../python3-mpmath/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_sympy`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `python3-sympy` (programs, shared libraries, run-time data) and `python3-sympy-dev` (headers, pkg-config/CMake files, static libraries; needs `python3-sympy`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-sympy`](https://openqnx.github.io/oss/package/x86_64/python3-sympy.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-sympy.html)) · [`python3-sympy-dev`](https://openqnx.github.io/oss/package/x86_64/python3-sympy-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-sympy-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-sympy` (dependencies come along); one version: `apk add python3-sympy=<version>` | `apk del python3-sympy` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-sympy` (dependencies first) | `oss-get remove python3-sympy` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`python3-sympy-dev` the same way, by its own name (`apk add python3-sympy-dev`, `oss-get install python3-sympy-dev`, by hand with its own file and list `python3-sympy-dev.list`); remove it before `python3-sympy`, which it needs.

```sh
# on the QNX target, as root
apk add python3-sympy python3-sympy-dev
apk add qnx-test-python3-sympy && /usr/local/bin/qnx-port-tests/test_python3_sympy    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-sympy python3-sympy-dev qnx-test-python3-sympy
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-sympy.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-sympy.list
rm var/lib/manual/python3-sympy.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-sympy` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild python3 python3-mpmath
```

<details><summary>Full build chain (16)</summary>

[`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`openssl`](../openssl/) [`python3`](../python3/) [`python3-mpmath`](../python3-mpmath/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://files.pythonhosted.org/packages/a2/09/77d55d46fd61b4a135c444fc97158ef34a095e5681d0a6c10b75bf356191/sympy-1.14.0-py3-none-any.whl
mkdir -p dist src/python3-sympy
curl -fL -o dist/$(basename $URL) $URL
echo "e091cc3e99d2141a0ba2847328f5479b05d94a6635cb96148ccb3f34671bd8f5  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-sympy --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-sympy; B=build/$QNX_ARCH/python3-sympy; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() { qnx_py_install_pure && qnx_py_install_data && qnx_py_scripts "$SRCROOT"/*.whl; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- sympy: symbolic mathematics (algebra, calculus, equation solving, matrices), with the "isympy" console. Pure Python: the published wheel is platform independent, so it is installed as released (see scripts/lib/pywheel.sh).
- Python modules are imported, not linked: what they need is named here.
- The wheel's .data/ (the isympy manual page) goes where pip puts it.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-sympy`.

### 5. What it installs

1571 files under `/usr/local`, 1 programs.

```
/usr/local/bin/isympy
```

The complete list is `stage/<arch>/.manifest/python3-sympy` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-sympy
ls dists/8.0/*/ | grep '^python3-sympy-'
```

This writes `python3-sympy-<ver>-r0.tar.gz` (run time) and `python3-sympy-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-sympy
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-sympy-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-sympy-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_sympy`](../../tests/src/) links python3-sympy the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-sympy`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-sympy
/usr/local/bin/qnx-port-tests/test_python3_sympy
```

```
== python3-sympy ==
  ok   ...
PASS python3-sympy
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_sympy` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_sympy`](../../tests/src/) -- a program linked against python3-sympy the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - integral of x^2 over [0, 1] = 1/3
   - integral of exp(-x^2) over the real line = sqrt(pi)
   - antiderivatives: atan(x), (x - 1) exp(x)
   - integral of sin^2 over [0, pi] = pi/2
   - derivatives (product rule, third derivative)
   - limits: sin(x)/x -> 1, (1 + 1/x)^x -> e
   - series of cos(x) to x^4
   - sums: Basel problem pi^2/6, 1 + ... + 100 = 5050
   - ODE f' = f: f(x) = C1 exp(x)
   - factor(x^4 - 1) = (x - 1)(x + 1)(x^2 + 1)
   - factor and expand in two variables
   - x^2 - 5x + 6 = 0: x = 2, 3
   - complex and irrational roots
   - a linear system: x = 2, y = 1
   - simplify: sin^2 + cos^2 = 1, (x^2 - 1)/(x - 1) = x + 1
   - partial fractions, polynomial gcd
   - roots of a cubic polynomial: 1, 2, 3
   - 2x2 matrix: determinant 5, exact inverse
   - eigenvalues, rank
   - transpose and product
   - 30 digits of pi
   - 25 digits of sqrt(2)
   - factorint(2^32 + 1) = 641 * 6700417; 2^61 - 1 is prime
   - exact rationals and big integers
   - exp(i pi) = -1, complex arithmetic
   - ... and 3 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-sympy 1.14.0-r0 | ✅ PASS | 2026-12-11 | [log](../../tests/logs/8.0.6/aarch64le/python3-sympy-1.14.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-sympy 1.14.0-r0 | ✅ PASS | 2026-12-10 | [log](../../tests/logs/8.0.6/x86_64/python3-sympy-1.14.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.14.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-sympy=<version>`), sources in `ported/python3-sympy/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-sympy`; port one with `scripts/port-update python3-sympy`.

<details><summary>recipe.sh</summary>

```bash
# sympy: symbolic mathematics (algebra, calculus, equation solving,
# matrices), with the "isympy" console.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.14.0
TARBALL=https://files.pythonhosted.org/packages/a2/09/77d55d46fd61b4a135c444fc97158ef34a095e5681d0a6c10b75bf356191/sympy-1.14.0-py3-none-any.whl
SHA256=e091cc3e99d2141a0ba2847328f5479b05d94a6635cb96148ccb3f34671bd8f5
DEPS="python3 python3-mpmath"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-mpmath"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
# The wheel's .data/ (the isympy manual page) goes where pip puts it.
source "$WS/scripts/lib/pywheel-data.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_install_data && qnx_py_scripts "$SRCROOT"/*.whl; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
