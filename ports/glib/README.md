# glib 2.90.3

> Low-level core C library of GTK and GNOME: data types, main loop, GIO

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://gitlab.gnome.org/GNOME/glib.git (tag `2.90.3`) |
| Build system | Meson |
| QNX patches | 6 |
| Build dependencies | [`libffi`](../libffi/) [`pcre2`](../pcre2/) [`gettext`](../gettext/) [`zlib`](../zlib/) |
| Run-time dependencies | [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`pcre2`](../pcre2/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_glib`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `glib` (programs, shared libraries, run-time data) and `glib-dev` (headers, pkg-config/CMake files, static libraries; needs `glib`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`glib`](https://openqnx.github.io/oss/package/x86_64/glib.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/glib.html)) · [`glib-dev`](https://openqnx.github.io/oss/package/x86_64/glib-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/glib-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add glib` (dependencies come along); one version: `apk add glib=<version>` | `apk del glib` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install glib` (dependencies first) | `oss-get remove glib` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`glib-dev` the same way, by its own name (`apk add glib-dev`, `oss-get install glib-dev`, by hand with its own file and list `glib-dev.list`); remove it before `glib`, which it needs.

```sh
# on the QNX target, as root
apk add glib glib-dev
apk add qnx-test-glib && /usr/local/bin/qnx-port-tests/test_glib    # its on-target test, from tests-8.0.6-<arch>-g
apk del glib glib-dev qnx-test-glib
```

By hand (B-2), from the release `packages-8.0.6-<arch>-g`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-g/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/glib.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/glib.list
rm var/lib/manual/glib.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild glib` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (8 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild libffi pcre2 gettext zlib
```

<details><summary>Full build chain (8)</summary>

[`bzip2`](../bzip2/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`pcre2`](../pcre2/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 2.90.3 --recurse-submodules --shallow-submodules \
    https://gitlab.gnome.org/GNOME/glib.git src/glib
```

### 3. Apply the QNX patches

6 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/glib < ports/glib/patches/0001-qnx-fstab-mount-points.patch
patch -p1 -d src/glib < ports/glib/patches/0002-qnx-credentials-cmsgcred.patch
patch -p1 -d src/glib < ports/glib/patches/0003-qnx-inotify-spurious-wakeup-unmount.patch
patch -p1 -d src/glib < ports/glib/patches/0004-qnx-fd-query-path.patch
patch -p1 -d src/glib < ports/glib/patches/0005-qnx-query-exists-no-faccessat-flags.patch
patch -p1 -d src/glib < ports/glib/patches/0006-qnx-no-eventfd-wakeup.patch
```

**[`0001-qnx-fstab-mount-points.patch`](patches/0001-qnx-fstab-mount-points.patch)** — GIO: the fstab mount-point code on QNX without the sysctl user-mount check.

> In 2.90.1 upstream takes the fstab branch of gunixmounts.c whenever
> getfsent() exists (HAVE_GETFSENT), which QNX provides in <fstab.h>, so QNX
> gets _g_get_unix_mount_points() without help (this patch used to add
> HAVE_QNX to those #if lines). What remains: that branch asks sysctl
> whether users may mount filesystems. Meson's has_function() finds
> sysctlbyname on QNX, but libc exports no userspace sysctlbyname (only the
> kernel-internal kernel_sysctlbyname), so linking fails; QNX also has no
> user-mountable-filesystem setting to ask. Skip that check on QNX.

Touches: `gio/gunixmounts.c` · Upstream status: QNX-specific

**[`0002-qnx-credentials-cmsgcred.patch`](patches/0002-qnx-credentials-cmsgcred.patch)** — QNX: GCredentials via SCM_CREDS/struct cmsgcred, as on FreeBSD (GDBus EXTERNAL)

Touches: `gio/gcredentialsprivate.h` · Upstream status: QNX-specific

**[`0003-qnx-inotify-spurious-wakeup-unmount.patch`](patches/0003-qnx-inotify-spurious-wakeup-unmount.patch)** — QNX: inotify backend: tolerate spurious POLLIN on fork/dup close; drop IN_UNMOUNT from the watch mask

> Two defects of the inotify file-monitor backend on QNX's inotify emulation
> (libfsnotify over /dev/fsnotify, served by fsevmgr):
>
> 1. poll() on an inotify fd reports POLLIN with nothing to read (read() gives
>    EAGAIN) when another descriptor for the same open -- a dup(), or the copy
>    a fork()ed child inherits and closes at exec or exit -- is closed while the
>    poll is armed. GLib's worker thread polls the fd; any g_spawn (fork+exec)
>    in the program wakes it, ik_source_dispatch() reads 0 bytes while not in
>    its "bored" state and aborted on g_assert (iks->is_bored): xfce4-panel,
>    epiphany and at-spi-bus-launcher died. Treat it as a spurious wakeup: keep
>    polling the fd (the existing code path for an empty read does that).
>
> 2. inotify_add_watch() rejects IN_UNMOUNT in the mask with EINVAL. GLib puts
>    it in every directory watch (file monitors watch the parent directory), so
>    no watch was ever added and no GFileMonitor event ever arrived; the
>    "missing" list retried every 4 s. IN_UNMOUNT is output-only (Linux reports
>    it unasked); leave it out on QNX.
>
> The backend is kept (rather than building GIO without inotify and falling
> back to the poll monitor) because with these two fixes it works: events
> arrive at once, moves are paired by cookie (docs/porting-hazards.md #160).

Touches: `gio/inotify/inotify-kernel.c`, `gio/inotify/inotify-path.c` · Upstream status: QNX-specific

**[`0004-qnx-fd-query-path.patch`](patches/0004-qnx-fd-query-path.patch)** — glib: implement g_unix_fd_query_path() on QNX with iofdinfo().

> g_unix_fd_query_path() (new in 2.88) has a branch per platform -- readlink
> of /proc/self/fd/N on Linux, fcntl(F_KINFO) on FreeBSD, fcntl(F_GETPATH) on
> macOS/NetBSD/OpenBSD -- and ends in
> '#error "g_unix_fd_query_path() not supported on this platform"', which
> stops the QNX build in glib/glib-unix.c. QNX has neither /proc/self/fd
> links nor F_GETPATH, but libc's iofdinfo() (<sys/iomgr.h>) asks the
> resource manager behind the FD for the path it was opened by. Use it,
> growing the buffer when the path is longer; an FD whose resource manager
> keeps no path (pipe, socket) gets G_FILE_ERROR_NOSYS like the Hurd branch.

Touches: `glib/glib-unix.c` · Upstream status: Pending

**[`0005-qnx-query-exists-no-faccessat-flags.patch`](patches/0005-qnx-query-exists-no-faccessat-flags.patch)** — glib: use the generic g_file_query_exists() path on QNX.

> g_local_file_query_exists() calls faccessat(AT_FDCWD, path, F_OK,
> AT_EACCESS | AT_SYMLINK_NOFOLLOW). QNX's faccessat() rejects that flag
> combination with EINVAL, so every query answered "does not exist" and
> logged "g_local_file_query_exists: faccessat doesn't support supplied
> flags". appstreamcli (validate, convert) then reported its existing input
> file as missing. glib already takes the generic path (query_info on
> standard::type, no faccessat) on FreeBSD, Android, OpenBSD and Solaris for
> the same reason; add QNX to that list.

Touches: `gio/glocalfile.c` · Upstream status: Pending

**[`0006-qnx-no-eventfd-wakeup.patch`](patches/0006-qnx-no-eventfd-wakeup.patch)** — glib: do not use eventfd() for GWakeup on QNX.

> QNX has no eventfd system call: the SDP's libeventfd emulates it with a
> resource manager inside each process and a thread ("eventfd-mgr") that
> serves it. On a multi-core target a GLib program that exits while its
> worker threads are still tearing down sometimes never goes away: the
> main thread is gone, the work is done and printed, and only the
> eventfd-mgr thread is left, blocked in MsgReceive. Measured with
> "gdbus call ... ListNames" on a 4-CPU x86_64 target: 2 to 6 of 100 runs,
> depending on how the CPUs are emulated; 0 of 100 with one CPU; the same rate with GLib 2.82.4.
> Programs without GLib that leave threads behind, or that only create and
> use an eventfd, exit every time (0 of 500 each).
>
> Skip the eventfd check on QNX, so GWakeup falls back to its pipe: nothing
> in the process then loads the eventfd emulation on GLib's behalf.

Touches: `meson.build` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

```bash
meson setup build/$QNX_ARCH/glib src/glib \
      --cross-file $QNX_MESON_DIR/meson-$QNX_ARCH.ini \
      --native-file $QNX_MESON_DIR/meson-native.ini \
      --prefix=/usr/local --buildtype=release --default-library=both \
      -Dtests=false \
      -Dglib_debug=disabled \
      -Dman-pages=disabled \
      -Ddocumentation=false \
      -Dintrospection=disabled \
      -Dlibmount=disabled \
      -Dselinux=disabled \
      -Dxattr=false \
      -Dnls=enabled \
      -Dtests=false \
      -Dsysprof=disabled \
      -Ddtrace=false \
      -Dsystemtap=false
ninja -C build/$QNX_ARCH/glib
DESTDIR=$STAGE ninja -C build/$QNX_ARCH/glib install
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- apk: compile the GSettings schemas whenever a package changes this directory (ports/glib/apk.trigger; manual installs: docs/packages.md)
- glib 2.90 needs Meson >= 1.4, newer than the build image's default

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH glib`.

### 5. What it installs

490 files under `/usr/local`: 18 shared-library entries, 18 programs, 307 headers.

```
/usr/local/lib/libgio-2.0.so
/usr/local/lib/libgio-2.0.so.0
/usr/local/lib/libgio-2.0.so.0.9000.3
/usr/local/lib/libgirepository-2.0.so
/usr/local/lib/libgirepository-2.0.so.0
/usr/local/lib/libgirepository-2.0.so.0.9000.3
/usr/local/lib/libglib-2.0.so
/usr/local/lib/libglib-2.0.so.0
/usr/local/lib/libglib-2.0.so.0.9000.3
/usr/local/lib/libgmodule-2.0.so
/usr/local/lib/libgmodule-2.0.so.0
/usr/local/lib/libgmodule-2.0.so.0.9000.3
/usr/local/lib/libgobject-2.0.so
/usr/local/lib/libgobject-2.0.so.0
/usr/local/lib/libgobject-2.0.so.0.9000.3
/usr/local/lib/libgthread-2.0.so
...
```

The complete list is `stage/<arch>/.manifest/glib` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa glib
ls dists/8.0/*/ | grep '^glib-'
```

This writes `glib-<ver>-r0.tar.gz` (run time) and `glib-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add glib
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/glib-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/glib-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_glib`](../../tests/src/) links glib the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-glib`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-g`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-glib
/usr/local/bin/qnx-port-tests/test_glib
```

```
== glib ==
  ok   ...
PASS glib
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_glib` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_glib`](../../tests/src/) -- a program linked against glib the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - GLib 2.x
   - default main context
   - idle source ran
   - timeout source ran and quit the loop
   - g_thread_new
   - thread returned its value
   - thread ran
   - g_object_new
   - G_IS_OBJECT
   - g_type_from_name
   - g_utf8_strup
   - GString formatting
   - GHashTable insert
   - GHashTable lookup
   - g_file_new_for_path
   - /tmp is reported as a directory
   - g_file_test
   - g_dir_make_tmp
   - g_file_monitor_directory
   - monitor: file created
   - monitor: rename paired as RENAMED
   - monitor: file deleted

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64 virt (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | glib 2.82.4-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/glib-2.82.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | glib 2.82.4-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/glib-2.82.4-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | glib 2.82.4-r3 | ✅ PASS | 2026-11-03 | [log](../../tests/logs/aarch64le/glib-2.82.4-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | glib 2.82.4-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/aarch64le/glib-2.82.4-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | glib 2.90.1-r0 | ✅ PASS | 2026-11-23 | [log](../../tests/logs/8.0.6/aarch64le/glib-2.90.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | glib 2.90.1-r1 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/glib-2.90.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | glib 2.90.1-r2 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/aarch64le/glib-2.90.1-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | glib 2.90.1-r3 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/glib-2.90.1-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | glib 2.90.2-r0 | ✅ PASS | 2026-12-18 | [log](../../tests/logs/8.0.6/aarch64le/glib-2.90.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | glib 2.90.2-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/glib-2.90.2-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | glib 2.90.3-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/glib-2.90.3-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | glib 2.90.3-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/glib-2.90.3-r1.log) |
| x86_64 | QEMU x86_64 (mkqnximage image + SDP runtime libraries) | bundle | – | ✅ PASS | 2026-10-30 | – |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | glib 2.82.4-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/glib-2.82.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | glib 2.82.4-r1 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/glib-2.82.4-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | glib 2.82.4-r3 | ✅ PASS | 2026-11-03 | [log](../../tests/logs/x86_64/glib-2.82.4-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | glib 2.82.4-r0 | ✅ PASS | 2026-11-21 | [log](../../tests/logs/8.0.6/x86_64/glib-2.82.4-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | glib 2.90.1-r0 | ✅ PASS | 2026-11-23 | [log](../../tests/logs/8.0.6/x86_64/glib-2.90.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | glib 2.90.1-r1 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/glib-2.90.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | glib 2.90.1-r2 | ✅ PASS | 2026-11-25 | [log](../../tests/logs/8.0.6/x86_64/glib-2.90.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | glib 2.90.1-r3 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/glib-2.90.1-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | glib 2.90.2-r0 | ✅ PASS | 2026-12-18 | [log](../../tests/logs/8.0.6/x86_64/glib-2.90.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | glib 2.90.2-r1 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/x86_64/glib-2.90.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | glib 2.90.3-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/glib-2.90.3-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | glib 2.90.3-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/glib-2.90.3-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.90.3**. Kept from earlier: `2.82.4` ([recipe and patches](versions/2.82.4/)), `2.90.1` ([recipe and patches](versions/2.90.1/)), `2.90.2` ([recipe and patches](versions/2.90.2/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add glib=<version>`), sources in `ported/glib/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates glib`; port one with `scripts/port-update glib`.

<details><summary>recipe.sh</summary>

```bash
VERSION=2.90.3; GIT=https://gitlab.gnome.org/GNOME/glib.git; REF=2.90.3
DEPS="libffi pcre2 gettext zlib"
# apk: compile the GSettings schemas whenever a package changes this directory
# (ports/glib/apk.trigger; manual installs: docs/packages.md)
APK_TRIGGERS="/usr/local/share/glib-2.0/schemas"
BUILDSYS=meson
# glib 2.90 needs Meson >= 1.4, newer than the build image's default
HOSTTOOLS_NEW=1
MESON_ARGS_EXTRA=(
  -Dtests=false
  -Dglib_debug=disabled
  -Dman-pages=disabled
  -Ddocumentation=false
  -Dintrospection=disabled          # needs a working gobject-introspection scanner on target
  -Dlibmount=disabled               # Linux util-linux only
  -Dselinux=disabled                # Linux only
  -Dxattr=false                     # QNX has no <sys/xattr.h>
  -Dnls=enabled
  -Dtests=false
  -Dsysprof=disabled
  -Ddtrace=false
  -Dsystemtap=false
)
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
