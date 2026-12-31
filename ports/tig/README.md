# tig 2.6.1

> Text-mode browser for Git repositories

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/jonas/tig/releases/download/tig-2.6.1/tig-2.6.1.tar.gz |
| SHA-256 | `5adeabdcd93aa0423d618da8b878b53482bef6e0e9e1fe224acc0f18031fe91e` |
| Build system | custom (see recipe) |
| QNX patches | 0 |
| Build dependencies | [`ncurses`](../ncurses/) [`readline`](../readline/) [`pcre2`](../pcre2/) [`libiconv`](../libiconv/) |
| Run-time dependencies | [`libiconv`](../libiconv/) [`ncurses`](../ncurses/) [`pcre2`](../pcre2/) [`readline`](../readline/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_tig`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `tig` (programs, shared libraries, run-time data) and `tig-dev` (headers, pkg-config/CMake files, static libraries; needs `tig`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`tig`](https://openqnx.github.io/oss/package/x86_64/tig.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/tig.html)) · [`tig-dev`](https://openqnx.github.io/oss/package/x86_64/tig-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/tig-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add tig` (dependencies come along); one version: `apk add tig=<version>` | `apk del tig` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install tig` (dependencies first) | `oss-get remove tig` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`tig-dev` the same way, by its own name (`apk add tig-dev`, `oss-get install tig-dev`, by hand with its own file and list `tig-dev.list`); remove it before `tig`, which it needs.

```sh
# on the QNX target, as root
apk add tig tig-dev
apk add qnx-test-tig && /usr/local/bin/qnx-port-tests/test_tig    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del tig tig-dev qnx-test-tig
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/tig.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/tig.list
rm var/lib/manual/tig.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild tig` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (6 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild ncurses readline pcre2 libiconv
```

<details><summary>Full build chain (6)</summary>

[`bzip2`](../bzip2/) [`libiconv`](../libiconv/) [`ncurses`](../ncurses/) [`pcre2`](../pcre2/) [`readline`](../readline/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
URL=https://github.com/jonas/tig/releases/download/tig-2.6.1/tig-2.6.1.tar.gz
mkdir -p dist src/tig
curl -fL -o dist/$(basename $URL) $URL
echo "5adeabdcd93aa0423d618da8b878b53482bef6e0e9e1fe224acc0f18031fe91e  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/tig --strip-components=1
```

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/tig; B=build/$QNX_ARCH/tig; mkdir -p $B
```

```bash
do_configure() {
  local h="$STAGE$PREFIX/include/readline/readline.h" rl
  rl="$(awk '/define RL_VERSION_MAJOR/{print $3}' "$h").$(awk '/define RL_VERSION_MINOR/{print $3}' "$h")"
  cp -a "$S/." "$B/" && cd "$B" && \
  CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" \
  CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" \
  CFLAGS="-O2 $QNX_PREFIX_MAP_FLAGS" \
  LDFLAGS="-L$STAGE$PREFIX/lib -Wl,-rpath-link,$STAGE$PREFIX/lib" \
  ac_cv_rl_version="$rl" ac_cv_lib_pcre2_posix_regexec=yes \
  ./configure --host="$QNX_TRIPLE" --prefix="$PREFIX" --sysconfdir="$PREFIX/etc" \
    --with-ncursesw --with-readline="$STAGE$PREFIX" --with-libiconv="$STAGE$PREFIX"
}
```

```bash
do_build() { make -C "$B" -j"$(nproc)" DEPS_CFLAGS= src/tig; }
```

```bash
do_install() {
  make -C "$B" DESTDIR="$STAGE" DEPS_CFLAGS= TOOLS= install
  local d="$STAGE$PREFIX/share" f
  cd "$B" && sed -i "s|{sysconfdir}|$PREFIX/etc|" doc/tig.1
  for f in tig.1 tigrc.5 tigmanual.7; do
    sysconfdir="$PREFIX/etc" tools/install.sh data "doc/$f" "$d/man/man${f##*.}"
  done
  install -Dm644 contrib/tig-completion.bash "$d/bash-completion/completions/tig"
  install -Dm644 contrib/tig-completion.zsh "$d/zsh/site-functions/_tig"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- tig: a Git browser for the terminal: log, diffs, blame, tree, staging of single lines. It runs the git program for everything it shows.
- The release archive, not the tag: it has the manual pages ready made.
- The Makefile builds in the source directory only. config.make, which configure writes, overrides the per-system file in contrib/ that is chosen by the build machine's uname. The version of readline is found by running a program, and a cross build is taken for one that is too old: read it from the header. pcre2's regexec() is a macro, which the check for the library function misses; the old pcre would be taken instead.
- DEPS_CFLAGS: qcc does not take the options that write dependency files.
- TOOLS: "install" would build the test tools too. The manual pages with the install script (it fills in the path of tigrc): their make rule would write them again with asciidoc.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH tig`.

### 5. What it installs

7 files under `/usr/local`, 1 programs.

```
/usr/local/bin/tig
```

The complete list is `stage/<arch>/.manifest/tig` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa tig
ls dists/8.0/*/ | grep '^tig-'
```

This writes `tig-<ver>-r0.tar.gz` (run time) and `tig-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add tig
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/tig-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/tig-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_tig`](../../tests/src/) links tig the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-tig`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-tig
/usr/local/bin/qnx-port-tests/test_tig
```

```
== tig ==
  ok   ...
PASS tig
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_tig` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_tig`](../../tests/src/) -- a program linked against tig the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - --version
   - --help
   - log view
   - ends with q
   - diff view
   - blame view

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tig 2.6.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/tig-2.6.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tig 2.6.1-r0 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/tig-2.6.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tig 2.6.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/tig-2.6.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tig 2.6.1-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/tig-2.6.1-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.6.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add tig=<version>`), sources in `ported/tig/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates tig`; port one with `scripts/port-update tig`.

<details><summary>recipe.sh</summary>

```bash
# tig: a Git browser for the terminal: log, diffs, blame, tree, staging of
# single lines. It runs the git program for everything it shows.
VERSION=2.6.1
# The release archive, not the tag: it has the manual pages ready made.
TARBALL=https://github.com/jonas/tig/releases/download/tig-2.6.1/tig-2.6.1.tar.gz
SHA256=5adeabdcd93aa0423d618da8b878b53482bef6e0e9e1fe224acc0f18031fe91e
DEPS="ncurses readline pcre2 libiconv"
RUNTIME_DEPS="git"
BUILDSYS=custom
# The Makefile builds in the source directory only. config.make, which
# configure writes, overrides the per-system file in contrib/ that is chosen
# by the build machine's uname.
# The version of readline is found by running a program, and a cross build is
# taken for one that is too old: read it from the header. pcre2's regexec() is
# a macro, which the check for the library function misses; the old pcre would
# be taken instead.
do_configure() {
  local h="$STAGE$PREFIX/include/readline/readline.h" rl
  rl="$(awk '/define RL_VERSION_MAJOR/{print $3}' "$h").$(awk '/define RL_VERSION_MINOR/{print $3}' "$h")"
  cp -a "$S/." "$B/" && cd "$B" && \
  CC="qcc -V$QCC_TARGET -D_QNX_SOURCE" \
  CPPFLAGS="-D_QNX_SOURCE -I$STAGE$PREFIX/include/ncursesw -I$STAGE$PREFIX/include -I$QNX_TARGET/usr/include" \
  CFLAGS="-O2 $QNX_PREFIX_MAP_FLAGS" \
  LDFLAGS="-L$STAGE$PREFIX/lib -Wl,-rpath-link,$STAGE$PREFIX/lib" \
  ac_cv_rl_version="$rl" ac_cv_lib_pcre2_posix_regexec=yes \
  ./configure --host="$QNX_TRIPLE" --prefix="$PREFIX" --sysconfdir="$PREFIX/etc" \
    --with-ncursesw --with-readline="$STAGE$PREFIX" --with-libiconv="$STAGE$PREFIX"
}
# DEPS_CFLAGS: qcc does not take the options that write dependency files.
do_build() { make -C "$B" -j"$(nproc)" DEPS_CFLAGS= src/tig; }
# TOOLS: "install" would build the test tools too. The manual pages with the
# install script (it fills in the path of tigrc): their make rule would write
# them again with asciidoc.
do_install() {
  make -C "$B" DESTDIR="$STAGE" DEPS_CFLAGS= TOOLS= install
  local d="$STAGE$PREFIX/share" f
  cd "$B" && sed -i "s|{sysconfdir}|$PREFIX/etc|" doc/tig.1
  for f in tig.1 tigrc.5 tigmanual.7; do
    sysconfdir="$PREFIX/etc" tools/install.sh data "doc/$f" "$d/man/man${f##*.}"
  done
  install -Dm644 contrib/tig-completion.bash "$d/bash-completion/completions/tig"
  install -Dm644 contrib/tig-completion.zsh "$d/zsh/site-functions/_tig"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
