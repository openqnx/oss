# cronie 1.8.0

> cron daemon with crontab, cronnext and anacron

**🟢 Standalone** — Builds with only the QNX SDP and runs on a stock QNX 8.0 target. Nothing else from this repository is needed, at build time or at run time.

| | |
|---|---|
| Upstream | https://github.com/cronie-crond/cronie/releases/download/cronie-1.8.0/cronie-1.8.0.tar.gz |
| SHA-256 | `5092c8604390df268965495198a809e7c76577156d747355cfe3ee2c6535d70b` |
| Build system | GNU Autotools |
| QNX patches | 1 |
| Build dependencies | none |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_cronie`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `cronie` (programs, shared libraries, run-time data) and `cronie-dev` (headers, pkg-config/CMake files, static libraries; needs `cronie`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`cronie`](https://openqnx.github.io/oss/package/x86_64/cronie.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/cronie.html)) · [`cronie-dev`](https://openqnx.github.io/oss/package/x86_64/cronie-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/cronie-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add cronie` (dependencies come along); one version: `apk add cronie=<version>` | `apk del cronie` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install cronie` (dependencies first) | `oss-get remove cronie` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`cronie-dev` the same way, by its own name (`apk add cronie-dev`, `oss-get install cronie-dev`, by hand with its own file and list `cronie-dev.list`); remove it before `cronie`, which it needs.

```sh
# on the QNX target, as root
apk add cronie cronie-dev
apk add qnx-test-cronie && /usr/local/bin/qnx-port-tests/test_cronie    # its on-target test, from tests-8.0.6-<arch>
apk del cronie cronie-dev qnx-test-cronie
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/cronie.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/cronie.list
rm var/lib/manual/cronie.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild cronie` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

No other component has to be built first.

### 2. Get the upstream source

```bash
URL=https://github.com/cronie-crond/cronie/releases/download/cronie-1.8.0/cronie-1.8.0.tar.gz
mkdir -p dist src/cronie
curl -fL -o dist/$(basename $URL) $URL
echo "5092c8604390df268965495198a809e7c76577156d747355cfe3ee2c6535d70b  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/cronie --strip-components=1
```

### 3. Apply the QNX patches

1 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/cronie < ports/cronie/patches/0001-anacron-open-cwd-o-directory.patch
```

**[`0001-anacron-open-cwd-o-directory.patch`](patches/0001-anacron-open-cwd-o-directory.patch)** — anacron: open the current directory with O_DIRECTORY.

> anacron keeps a descriptor of the directory it was started in and returns to
> it with fchdir(). On QNX a directory opened with O_RDONLY alone is not usable
> for that: fchdir() fails with ENOTDIR and anacron stops before it reads its
> table. With O_DIRECTORY it works, and other systems accept the flag as well.

Touches: `anacron/main.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/cronie; B=build/$QNX_ARCH/cronie; mkdir -p $B
```

```bash
do_install() {
  make -C "$B" DESTDIR="$STAGE" install || return 1
  install -d "$STAGE$PREFIX/etc/cron.d" "$STAGE$PREFIX/var/spool/cron" "$STAGE$PREFIX/var/spool/anacron" "$STAGE$PREFIX/var/run" || return 1
  cat > "$STAGE$PREFIX/etc/crontab" <<'TAB' || return 1
# System crontab, read by crond (cronie). Unlike a user's table (crontab -e)
# every line names the user the command runs as:
#
#  minute(0-59) hour(0-23) day-of-month(1-31) month(1-12) day-of-week(0-7) user command
#
# Example: remove week-old files from /tmp every night at 03:15
#  15 3 * * * root find /tmp -xdev -type f -mtime +7 -delete
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
TAB
  # anacron's sample table, with the job directories under the prefix.
  install -d "$STAGE$PREFIX/etc/cron.daily" "$STAGE$PREFIX/etc/cron.weekly" "$STAGE$PREFIX/etc/cron.monthly" || return 1
  sed -e "s|run-parts /etc/cron\.|run-parts $PREFIX/etc/cron.|" \
      -e "s|^PATH=.*|PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin|" \
      -e "s|^# /etc/anacrontab|# $PREFIX/etc/anacrontab|" \
      "$S/contrib/anacrontab" > "$STAGE$PREFIX/etc/anacrontab" || return 1
  # Packages leave out empty directories: a .keep in each (cron and run-parts
  # skip names that start with a dot).
  local d
  for d in etc/cron.d etc/cron.daily etc/cron.weekly etc/cron.monthly var/spool/cron var/spool/anacron var/run; do
    : > "$STAGE$PREFIX/$d/.keep" || return 1; done
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- cronie: the cron daemon (crond) with crontab(1) for per-user tables, the system tables (etc/crontab, etc/cron.d), cronnext (when does each job run next) and anacron (daily/weekly/monthly jobs on machines that are not always on).
- Tables and spool live under the prefix like every other daemon here (etc/crontab, etc/cron.d, etc/anacrontab, var/spool/cron, var/spool/anacron); the PID file is in var/run there, a directory crond does not make itself. --enable-syscrontab: read etc/crontab as well as etc/cron.d. --with-editor: QNX's vi, what "crontab -e" starts when neither VISUAL nor EDITOR is set (configure would otherwise record the build machine's). PAM, SELinux, audit and inotify are Linux facilities and stay off: crond then finds changed tables by their modification time, once a minute. anacron matches its table lines with regcomp()/regexec(), which QNX keeps in libregex, not in libc.
- Reading a table nests functions with 128 KiB buffers (MAX_TEMPSTR), together more than the 512 KiB main stack a QNX program gets by default: crontab, cronnext and crond crashed on the first entry. 8 MiB as on Linux.
- The directories crond and anacron expect, and a system table with the format explained and no job in it.
- System crontab, read by crond (cronie). Unlike a user's table (crontab -e) every line names the user the command runs as: minute(0-59) hour(0-23) day-of-month(1-31) month(1-12) day-of-week(0-7) user command Example: remove week-old files from /tmp every night at 03:15 15 3 * * * root find /tmp -xdev -type f -mtime +7 -delete

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH cronie`.

### 5. What it installs

20 files under `/usr/local`, 4 programs.

```
/usr/local/bin/cronnext
/usr/local/bin/crontab
/usr/local/sbin/anacron
/usr/local/sbin/crond
```

The complete list is `stage/<arch>/.manifest/cronie` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa cronie
ls dists/8.0/*/ | grep '^cronie-'
```

This writes `cronie-<ver>-r0.tar.gz` (run time) and `cronie-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add cronie
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/cronie-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/cronie-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_cronie`](../../tests/src/) links cronie the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-cronie`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-cronie
/usr/local/bin/qnx-port-tests/test_cronie
```

```
== cronie ==
  ok   ...
PASS cronie
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_cronie` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_cronie`](../../tests/src/) -- a program linked against cronie the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - … -V: …
   - anacron -V: …
   - crontab -T accepts a correct table
   - crontab -T rejects minute 61
   - crontab -T rejects a line without a command
   - cronnext \
   - cronnext takes the earliest job of a table
   - cronnext -j selects a job by its command
   - anacron -T accepts a correct table
   - anacron -T rejects a wrong table
   - anacron -d -f -n ran
   - anacron ran the job with the table's environment
   - anacron recorded today's date for the job
   - crontab <file> then crontab -l returns the table
   - crontab -r removed the table
   - crond ran the cron.d job as root with the file's environment (…s)
   - crond stops on SIGTERM

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cronie 1.8.0-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/cronie-1.8.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cronie 1.8.0-r1 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/cronie-1.8.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cronie 1.8.0-r2 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/cronie-1.8.0-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cronie 1.8.0-r3 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/cronie-1.8.0-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cronie 1.8.0-r4 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/cronie-1.8.0-r4.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cronie 1.8.0-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/cronie-1.8.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cronie 1.8.0-r1 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/cronie-1.8.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cronie 1.8.0-r2 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/cronie-1.8.0-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cronie 1.8.0-r3 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/cronie-1.8.0-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | cronie 1.8.0-r4 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/cronie-1.8.0-r4.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **1.8.0**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add cronie=<version>`), sources in `ported/cronie/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates cronie`; port one with `scripts/port-update cronie`.

<details><summary>recipe.sh</summary>

```bash
# cronie: the cron daemon (crond) with crontab(1) for per-user tables, the
# system tables (etc/crontab, etc/cron.d), cronnext (when does each job run
# next) and anacron (daily/weekly/monthly jobs on machines that are not
# always on).
VERSION=1.8.0
TARBALL=https://github.com/cronie-crond/cronie/releases/download/cronie-1.8.0/cronie-1.8.0.tar.gz
SHA256=5092c8604390df268965495198a809e7c76577156d747355cfe3ee2c6535d70b
BUILDSYS=autotools
# Tables and spool live under the prefix like every other daemon here
# (etc/crontab, etc/cron.d, etc/anacrontab, var/spool/cron, var/spool/anacron);
# the PID file is in var/run there, a directory crond does not make itself.
# --enable-syscrontab: read etc/crontab as well as etc/cron.d.
# --with-editor: QNX's vi, what "crontab -e" starts when neither VISUAL nor
# EDITOR is set (configure would otherwise record the build machine's).
# PAM, SELinux, audit and inotify are Linux facilities and stay off: crond
# then finds changed tables by their modification time, once a minute.
# anacron matches its table lines with regcomp()/regexec(), which QNX keeps
# in libregex, not in libc.
CONF_ENV=( LIBS=-lregex )
# Reading a table nests functions with 128 KiB buffers (MAX_TEMPSTR), together
# more than the 512 KiB main stack a QNX program gets by default: crontab,
# cronnext and crond crashed on the first entry. 8 MiB as on Linux.
LDFLAGS_APPEND="-Wl,-z,stack-size=8388608 -Wl,-z,noexecstack"
CONF_ARGS_EXTRA=(
  --sysconfdir="$PREFIX/etc" --localstatedir="$PREFIX/var"
  --enable-syscrontab --with-editor=/usr/bin/vi
  --without-pam --without-selinux --without-audit --without-inotify
)
# The directories crond and anacron expect, and a system table with the
# format explained and no job in it.
do_install() {
  make -C "$B" DESTDIR="$STAGE" install || return 1
  install -d "$STAGE$PREFIX/etc/cron.d" "$STAGE$PREFIX/var/spool/cron" "$STAGE$PREFIX/var/spool/anacron" "$STAGE$PREFIX/var/run" || return 1
  cat > "$STAGE$PREFIX/etc/crontab" <<'TAB' || return 1
# System crontab, read by crond (cronie). Unlike a user's table (crontab -e)
# every line names the user the command runs as:
#
#  minute(0-59) hour(0-23) day-of-month(1-31) month(1-12) day-of-week(0-7) user command
#
# Example: remove week-old files from /tmp every night at 03:15
#  15 3 * * * root find /tmp -xdev -type f -mtime +7 -delete
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
TAB
  # anacron's sample table, with the job directories under the prefix.
  install -d "$STAGE$PREFIX/etc/cron.daily" "$STAGE$PREFIX/etc/cron.weekly" "$STAGE$PREFIX/etc/cron.monthly" || return 1
  sed -e "s|run-parts /etc/cron\.|run-parts $PREFIX/etc/cron.|" \
      -e "s|^PATH=.*|PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin|" \
      -e "s|^# /etc/anacrontab|# $PREFIX/etc/anacrontab|" \
      "$S/contrib/anacrontab" > "$STAGE$PREFIX/etc/anacrontab" || return 1
  # Packages leave out empty directories: a .keep in each (cron and run-parts
  # skip names that start with a dot).
  local d
  for d in etc/cron.d etc/cron.daily etc/cron.weekly etc/cron.monthly var/spool/cron var/spool/anacron var/run; do
    : > "$STAGE$PREFIX/$d/.keep" || return 1; done
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
