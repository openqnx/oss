# tk 8.6.17

> Tk graphical toolkit for Tcl: wish and libtk (X11)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://downloads.sourceforge.net/sourceforge/tcl/tk8.6.17-src.tar.gz |
| SHA-256 | `e4982df6f969c08bf9dd858a6891059b4a3f50dc6c87c10abadbbe2fc4838946` |
| Build system | GNU Autotools |
| QNX patches | 0 |
| Build dependencies | [`tcl`](../tcl/) [`libx11`](../libx11/) [`libxft`](../libxft/) [`fontconfig`](../fontconfig/) [`xorgproto`](../xorgproto/) [`zlib`](../zlib/) |
| Run-time dependencies | [`fontconfig`](../fontconfig/) [`libx11`](../libx11/) [`libxft`](../libxft/) [`tcl`](../tcl/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_tk`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `tk` (programs, shared libraries, run-time data) and `tk-dev` (headers, pkg-config/CMake files, static libraries; needs `tk`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`tk`](https://openqnx.github.io/oss/package/x86_64/tk.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/tk.html)) · [`tk-dev`](https://openqnx.github.io/oss/package/x86_64/tk-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/tk-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add tk` (dependencies come along); one version: `apk add tk=<version>` | `apk del tk` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install tk` (dependencies first) | `oss-get remove tk` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`tk-dev` the same way, by its own name (`apk add tk-dev`, `oss-get install tk-dev`, by hand with its own file and list `tk-dev.list`); remove it before `tk`, which it needs.

```sh
# on the QNX target, as root
apk add tk tk-dev
apk add qnx-test-tk && /usr/local/bin/qnx-port-tests/test_tk    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del tk tk-dev qnx-test-tk
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/tk.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/tk.list
rm var/lib/manual/tk.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild tk` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild tcl libx11 libxft fontconfig xorgproto zlib
```

<details><summary>Full build chain (18)</summary>

[`brotli`](../brotli/) [`bzip2`](../bzip2/) [`expat`](../expat/) [`fontconfig`](../fontconfig/) [`freetype`](../freetype/) [`libpng`](../libpng/) [`libx11`](../libx11/) [`libxau`](../libxau/) [`libxcb`](../libxcb/) [`libxdmcp`](../libxdmcp/) [`libxft`](../libxft/) [`libxrender`](../libxrender/) [`pthread-stubs`](../pthread-stubs/) [`tcl`](../tcl/) [`xcb-proto`](../xcb-proto/) [`xorgproto`](../xorgproto/) [`xtrans`](../xtrans/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
URL=https://downloads.sourceforge.net/sourceforge/tcl/tk8.6.17-src.tar.gz
mkdir -p dist src/tk
curl -fL -o dist/$(basename $URL) $URL
echo "e4982df6f969c08bf9dd858a6891059b4a3f50dc6c87c10abadbbe2fc4838946  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/tk --strip-components=1
```

The project lives in the `unix/` subdirectory of the repository.

### 3. Apply the QNX patches

None — the upstream source builds for QNX unmodified; everything QNX-specific is in the configuration below and in the shared toolchain files.

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/tk/unix; B=build/$QNX_ARCH/tk; mkdir -p $B
```

```bash
do_build() { tk_make -j"$(nproc)" binaries libraries; }
```

```bash
do_install() {
  tk_make INSTALL_ROOT="$STAGE" install-binaries install-libraries install-headers install-private-headers install-doc install-demos || return 1
  ln -sf wish8.6 "$STAGE$PREFIX/bin/wish"
  tk_fix_config "$STAGE$PREFIX/lib/tkConfig.sh" || return 1
  # tk.pc's Libs.private has the same staging -L (the Xlib link switches).
  sed -i "s|$STAGE_SYSROOT$PREFIX|$PREFIX|g" "$STAGE$PREFIX/lib/pkgconfig/tk.pc"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- Tk: the graphical toolkit of Tcl -- wish8.6 (and wish), libtk8.6.so for programs that embed it (Python's tkinter), libtkstub8.6.a for extensions and the script library (lib/tk8.6: the widgets' bindings, ttk themes, dialogs, message catalogues, demos). Same version as the tcl component. Tk on Unix draws through Xlib: its windows appear on an X server, which on a Wayland desktop is Xwayland.
- libxft, fontconfig: antialiased client-side fonts (--enable-xft).
- --with-tcl: the staged tclConfig.sh. --x-includes/--x-libraries: the staged Xlib (configure's own search looks in the build machine's directories). --disable-xss: there is no libXss here; "tk inactive" then reports -1. --disable-rpath: no run path naming the staging directory.
- The installed tclConfig.sh describes the installed Tcl (-L$PREFIX/lib, no source directory), which is right on the target and wrong while cross building: the link line and the private Tcl headers (tclInt.h, installed by the tcl component) come from the staging tree instead.
- tkConfig.sh also describes the build tree (TK_BUILD_*, TK_SRC_DIR) and carries the staging paths given to configure. In the package each of them becomes its installed counterpart, the source directory empty.
- wish: the unversioned name scripts' #! lines use.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH tk`.

### 5. What it installs

576 files under `/usr/local`: 1 shared-library entries, 2 programs, 13 headers.

```
/usr/local/lib/libtk8.6.so
/usr/local/bin/wish
/usr/local/bin/wish8.6
```

The complete list is `stage/<arch>/.manifest/tk` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa tk
ls dists/8.0/*/ | grep '^tk-'
```

This writes `tk-<ver>-r0.tar.gz` (run time) and `tk-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add tk
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/tk-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/tk-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_tk`](../../tests/src/) links tk the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-tk`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-tk
/usr/local/bin/qnx-port-tests/test_tk
```

```
== tk ==
  ok   ...
PASS tk
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_tk` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_tk`](../../tests/src/) -- a program linked against tk the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - Tcl_Init
   - Tk_Init without a display fails: no display name
   - headless X server (labwc + Xwayland) up
   - Tcl_Init (second interpreter)
   - Tk_Init on the X server
   - Tk_MainWindow
   - Tk_GetColor(#ff8000)

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tk 8.6.17-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/tk-8.6.17-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | tk 8.6.17-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/tk-8.6.17-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **8.6.17**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add tk=<version>`), sources in `ported/tk/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates tk`; port one with `scripts/port-update tk`.

<details><summary>recipe.sh</summary>

```bash
# Tk: the graphical toolkit of Tcl -- wish8.6 (and wish), libtk8.6.so for
# programs that embed it (Python's tkinter), libtkstub8.6.a for extensions
# and the script library (lib/tk8.6: the widgets' bindings, ttk themes,
# dialogs, message catalogues, demos). Same version as the tcl component.
# Tk on Unix draws through Xlib: its windows appear on an X server, which
# on a Wayland desktop is Xwayland.
VERSION=8.6.17
TARBALL=https://downloads.sourceforge.net/sourceforge/tcl/tk8.6.17-src.tar.gz
SHA256=e4982df6f969c08bf9dd858a6891059b4a3f50dc6c87c10abadbbe2fc4838946
BUILDSYS=autotools
SUBDIR=unix
# libxft, fontconfig: antialiased client-side fonts (--enable-xft).
DEPS="tcl libx11 libxft fontconfig xorgproto zlib"
# --with-tcl: the staged tclConfig.sh. --x-includes/--x-libraries: the staged
# Xlib (configure's own search looks in the build machine's directories).
# --disable-xss: there is no libXss here; "tk inactive" then reports -1.
# --disable-rpath: no run path naming the staging directory.
CONF_ARGS_EXTRA=(
  --enable-threads --enable-64bit --enable-shared --enable-xft --disable-xss --disable-rpath
  --with-tcl="$STAGE_SYSROOT$PREFIX/lib"
  --with-x --x-includes="$STAGE_SYSROOT$PREFIX/include" --x-libraries="$STAGE_SYSROOT$PREFIX/lib"
)
# The installed tclConfig.sh describes the installed Tcl (-L$PREFIX/lib, no
# source directory), which is right on the target and wrong while cross
# building: the link line and the private Tcl headers (tclInt.h, installed
# by the tcl component) come from the staging tree instead.
tk_make() {
  make -C "$B" \
    TCL_LIB_SPEC="-L$STAGE_SYSROOT$PREFIX/lib -ltcl8.6" \
    TCL_STUB_LIB_SPEC="-L$STAGE_SYSROOT$PREFIX/lib -ltclstub8.6" \
    TCL_GENERIC_DIR="$STAGE_SYSROOT$PREFIX/include" TCL_PLATFORM_DIR="$STAGE_SYSROOT$PREFIX/include" "$@"
}
do_build() { tk_make -j"$(nproc)" binaries libraries; }
# tkConfig.sh also describes the build tree (TK_BUILD_*, TK_SRC_DIR) and
# carries the staging paths given to configure. In the package each of them
# becomes its installed counterpart, the source directory empty.
tk_fix_config() {
  sed -i "s|$STAGE_SYSROOT$PREFIX|$PREFIX|g" "$1" || return 1
  awk -v ws="$WS" '
    { line[NR] = $0; if (match($0, /^[A-Za-z_]+=/)) { n = substr($0, 1, RLENGTH - 1); val[n] = substr($0, RLENGTH + 1) } }
    END {
      for (i = 1; i <= NR; i++) {
        l = line[i]
        if (index(l, ws) && match(l, /^[A-Za-z_]+=/)) {
          n = substr(l, 1, RLENGTH - 1); q = substr(l, RLENGTH + 1, 1); if (q != "\"" && q != "\047") q = ""
          c = n; sub(/_BUILD_/, "_", c)
          if (c != n && (c in val) && !index(val[c], ws)) l = n "=" val[c]
          else if (n ~ /_SRC_DIR$/) l = n "=" q q
        }
        print l
      }
    }' "$1" > "$1.tmp" && mv "$1.tmp" "$1"
}
# wish: the unversioned name scripts' #! lines use.
do_install() {
  tk_make INSTALL_ROOT="$STAGE" install-binaries install-libraries install-headers install-private-headers install-doc install-demos || return 1
  ln -sf wish8.6 "$STAGE$PREFIX/bin/wish"
  tk_fix_config "$STAGE$PREFIX/lib/tkConfig.sh" || return 1
  # tk.pc's Libs.private has the same staging -L (the Xlib link switches).
  sed -i "s|$STAGE_SYSROOT$PREFIX|$PREFIX|g" "$STAGE$PREFIX/lib/pkgconfig/tk.pc"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
