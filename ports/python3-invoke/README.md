# python3-invoke 3.0.4

> Task runner and shell command execution library for Python (invoke, inv)

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://files.pythonhosted.org/packages/78/5a/7a30f72a1d9a85fc90c9881edb149463f0b19dcf7904e256e7feb2e532d5/invoke-3.0.4-py3-none-any.whl |
| SHA-256 | `cc0ccc3e4a49f14532a0ae27a37ce0fbfdf0589e6e4124c525b154e7fbd4b6ce` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`python3`](../python3/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_invoke`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-invoke`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-invoke`](https://openqnx.github.io/oss/package/x86_64/python3-invoke.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-invoke.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-invoke` (dependencies come along); one version: `apk add python3-invoke=<version>` | `apk del python3-invoke` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-invoke` (dependencies first) | `oss-get remove python3-invoke` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-invoke && /usr/local/bin/qnx-port-tests/test_python3_invoke    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-invoke qnx-test-python3-invoke
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-invoke.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-invoke.list
rm var/lib/manual/python3-invoke.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-invoke` performs exactly the same steps (2–5) in one command.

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
URL=https://files.pythonhosted.org/packages/78/5a/7a30f72a1d9a85fc90c9881edb149463f0b19dcf7904e256e7feb2e532d5/invoke-3.0.4-py3-none-any.whl
mkdir -p dist src/python3-invoke
curl -fL -o dist/$(basename $URL) $URL
echo "cc0ccc3e4a49f14532a0ae27a37ce0fbfdf0589e6e4124c525b154e7fbd4b6ce  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/python3-invoke --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-invoke; B=build/$QNX_ARCH/python3-invoke; mkdir -p $B
```

```bash
do_build() { :; }
```

```bash
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- invoke: task execution -- @task functions collected in a tasks.py and run with the "invoke"/"inv" command (arguments parsed from the function signature, pre/post tasks, namespaces, configuration files), and Context.run() for running shell commands with captured or echoed output, pseudo-terminals, responders (watchers) and timeouts. paramiko (ssh config "Match exec") and Fabric use its runner. Pure Python: the published wheel is platform independent, so it is installed as released (see scripts/lib/pywheel.sh).
- Context.run() starts its commands with "bash" (run.shell's default, looked up on PATH), so the bash port is a run-time dependency; /bin/sh is used only when a caller or an invoke.yaml sets run.shell.
- The wheel's console scripts (invoke, inv) as launchers in $PREFIX/bin.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-invoke`.

### 5. What it installs

59 files under `/usr/local`, 2 programs.

```
/usr/local/bin/inv
/usr/local/bin/invoke
```

The complete list is `stage/<arch>/.manifest/python3-invoke` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-invoke
ls dists/8.0/*/ | grep '^python3-invoke-'
```

This writes `python3-invoke-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-invoke
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-invoke-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-invoke-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_invoke`](../../tests/src/) links python3-invoke the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-invoke`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-invoke
/usr/local/bin/qnx-port-tests/test_python3_invoke
```

```
== python3-invoke ==
  ok   ...
PASS python3-invoke
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_invoke` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_invoke`](../../tests/src/) -- a program linked against python3-invoke the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - invoke
   - invoke --version: …
   - build   Build after greeting.
   - a task with its defaults
   - an option and a flag parsed from the function's signature
   - inv: two tasks on one command line, short options
   - a pre-task runs first; an int option; the task runs a shell command
   - per-task help: docstring, option with its type and help text
   - a failing command's exit code (3) becomes invoke's
   - an unknown task: exit 1 and a message
   - invoke.yaml in the project directory is read (the vendored YAML parser)
   - python -m invoke
   - the default shell is bash
   - run() with the default shell: it is bash (an array works)
   - run(): stdout and stderr captured separately, exit 0, the Result's fields
   - a non-zero exit raises UnexpectedExit carrying the Result
   - warn=True returns the failed Result instead
   - env= adds variables; the shell is the configured one
   - replace_env=True starts from an empty environment
   - sub
   - and are undone afterwards
   - input from a stream reaches the command
   - a Responder answers a prompt
   - timeout=0.5 stops a sleeping command with CommandTimedOut (… s)
   - hide=False copies the output to out_stream and err_stream
   - ... and 10 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-invoke 3.0.3-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-invoke-3.0.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-invoke 3.0.4-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/python3-invoke-3.0.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-invoke 3.0.3-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-invoke-3.0.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-invoke 3.0.4-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/python3-invoke-3.0.4-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **3.0.4**. Kept from earlier: `3.0.3` ([recipe and patches](versions/3.0.3/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-invoke=<version>`), sources in `ported/python3-invoke/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-invoke`; port one with `scripts/port-update python3-invoke`.

<details><summary>recipe.sh</summary>

```bash
# invoke: task execution -- @task functions collected in a tasks.py and
# run with the "invoke"/"inv" command (arguments parsed from the function
# signature, pre/post tasks, namespaces, configuration files), and
# Context.run() for running shell commands with captured or echoed output,
# pseudo-terminals, responders (watchers) and timeouts. paramiko (ssh
# config "Match exec") and Fabric use its runner.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=3.0.4
TARBALL=https://files.pythonhosted.org/packages/78/5a/7a30f72a1d9a85fc90c9881edb149463f0b19dcf7904e256e7feb2e532d5/invoke-3.0.4-py3-none-any.whl
SHA256=cc0ccc3e4a49f14532a0ae27a37ce0fbfdf0589e6e4124c525b154e7fbd4b6ce
DEPS="python3"
# Context.run() starts its commands with "bash" (run.shell's default, looked
# up on PATH), so the bash port is a run-time dependency; /bin/sh is used
# only when a caller or an invoke.yaml sets run.shell.
RUNTIME_DEPS="python3 bash"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
# The wheel's console scripts (invoke, inv) as launchers in $PREFIX/bin.
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
