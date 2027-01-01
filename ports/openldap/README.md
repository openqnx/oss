# openldap 2.7.2

> OpenLDAP: LDAP client libraries and tools, and the slapd directory server

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://www.openldap.org/software/download/OpenLDAP/openldap-release/openldap-2.7.2.tgz |
| SHA-256 | `aad731aa22118ff327b9b4ddfc4b6f18ef9476586205da88a532e90940b523d2` |
| Build system | GNU Autotools |
| QNX patches | 3 |
| Build dependencies | [`openssl`](../openssl/) [`cyrus-sasl`](../cyrus-sasl/) [`libxcrypt`](../libxcrypt/) |
| Run-time dependencies | [`cyrus-sasl`](../cyrus-sasl/) [`libuuid`](../libuuid/) [`libxcrypt`](../libxcrypt/) [`openssl`](../openssl/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_openldap`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `openldap` (programs, shared libraries, run-time data) and `openldap-dev` (headers, pkg-config/CMake files, static libraries; needs `openldap`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`openldap`](https://openqnx.github.io/oss/package/x86_64/openldap.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/openldap.html)) · [`openldap-dev`](https://openqnx.github.io/oss/package/x86_64/openldap-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/openldap-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add openldap` (dependencies come along); one version: `apk add openldap=<version>` | `apk del openldap` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install openldap` (dependencies first) | `oss-get remove openldap` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`openldap-dev` the same way, by its own name (`apk add openldap-dev`, `oss-get install openldap-dev`, by hand with its own file and list `openldap-dev.list`); remove it before `openldap`, which it needs.

```sh
# on the QNX target, as root
apk add openldap openldap-dev
apk add qnx-test-openldap && /usr/local/bin/qnx-port-tests/test_openldap    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del openldap openldap-dev qnx-test-openldap
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/openldap.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/openldap.list
rm var/lib/manual/openldap.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild openldap` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (4 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild openssl cyrus-sasl libxcrypt
```

<details><summary>Full build chain (4)</summary>

[`cyrus-sasl`](../cyrus-sasl/) [`gdbm`](../gdbm/) [`libxcrypt`](../libxcrypt/) [`openssl`](../openssl/)
</details>

### 2. Get the upstream source

```bash
URL=https://www.openldap.org/software/download/OpenLDAP/openldap-release/openldap-2.7.2.tgz
mkdir -p dist src/openldap
curl -fL -o dist/$(basename $URL) $URL
echo "aad731aa22118ff327b9b4ddfc4b6f18ef9476586205da88a532e90940b523d2  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/openldap --strip-components=1
```

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/openldap < ports/openldap/patches/0001-qnx-file-size-is-map-size.patch
patch -p1 -d src/openldap < ports/openldap/patches/0002-qnx-write-through-a-writable-mapping.patch
patch -p1 -d src/openldap < ports/openldap/patches/0003-qnx-destroy-stale-lock-mutexes.patch
```

**[`0001-qnx-file-size-is-map-size.patch`](patches/0001-qnx-file-size-is-map-size.patch)** — Set the data file to the map size on QNX: mmap() does not map past the end of a file.

> QNX's mmap() does not map more than the file size: mapping the data file
> with the environment's map size fails with ENXIO ("No such device or
> address") as long as the file is smaller, so mdb_env_open() failed for every
> new environment. LMDB's Windows code has the same restriction and sets the
> file size to the map size when the environment is opened; do the same on
> QNX. Consequence: data.mdb occupies the configured map size
> (mdb_env_set_mapsize, default 1 MiB) on disk from the start.
>
> A read-only environment cannot change the file. It maps no more than the
> file has, which is what a copy made by mdb_env_copy() or mdb_copy needs: a
> copy is only as large as its data. (A file shorter than one page holds no
> environment; it is mapped with the map size as before and fails.)
>
>
> LMDB 1.0: the same holds with MDB_REMAP_CHUNKS (encryption turns it on), where
> chunks of the file are mapped on demand, so the size is set there too and
> again when mdb_env_set_mapsize() is called on an open environment. A raw
> partition (MDB_RAWPART) is left alone.
>
> The same change as ports/lmdb/patches/0001-qnx-file-size-is-map-size.patch,
> made to the copy of LMDB (1.0.3) that OpenLDAP builds into slapd's
> mdb backend (back-mdb).

Touches: `libraries/liblmdb/mdb.c` · Upstream status: QNX-specific

**[`0002-qnx-write-through-a-writable-mapping.patch`](patches/0002-qnx-write-through-a-writable-mapping.patch)** — Write the data file through a writable mapping on QNX: write() does not show in an existing mapping.

> LMDB reads through a read-only MAP_SHARED mapping of the data file and, by
> default, writes with pwrite()/writev(), relying on one page cache behind
> both. On QNX a write() to a file does not appear in a mapping of it that
> already exists: after the first commit a read transaction found none of the
> keys, and later operations crashed on the stale pages. Mappings of one file
> do share their pages, within a process and between processes.
>
> So, without MDB_WRITEMAP, keep a second, writable mapping of the data file
> and store pages and meta pages through it (mdb_qnx_pwrite), msync() it where
> upstream syncs the descriptor. The read-only mapping, and with it the
> protection against stray writes and nested transactions, stay as upstream
> has them. Unless MDB_FIXEDMAP is set, the meta pages of a new environment
> are written before anything is mapped, with pwrite() as before.
>
>
> LMDB 1.0: the view is also kept with MDB_REMAP_CHUNKS (the chunks mapped on
> demand are mappings of the file like me_map), mdb_env_incr_loadfd() stores
> its pages through it instead of write(), and in MDB_WRITEMAP mode
> mdb_qnx_pwrite() stores into me_map itself.
>
> The same change as ports/lmdb/patches/0002-qnx-write-through-a-writable-mapping.patch,
> made to the copy of LMDB (1.0.3) that OpenLDAP builds into slapd's
> mdb backend (back-mdb).

Touches: `libraries/liblmdb/mdb.c` · Upstream status: QNX-specific

**[`0003-qnx-destroy-stale-lock-mutexes.patch`](patches/0003-qnx-destroy-stale-lock-mutexes.patch)** — Destroy the lock file's mutexes before initialising them on QNX.

> A process-shared mutex on QNX is also a kernel object, found by the place of
> the mutex in the lock file. Upstream never destroys the two mutexes in
> lock.mdb, so the kernel objects outlive the processes that used them, and
> the next process that initialises the lock file got EEXIST ("File exists")
> from pthread_mutex_init(): an environment could not be opened again after a
> process had left without mdb_env_close(), and neither for writing after a
> read-only open. The initialisation runs under the exclusive lock on the lock
> file, so nobody else is using the mutexes: destroy them first.
>
>
> The same change as ports/lmdb/patches/0003-qnx-destroy-stale-lock-mutexes.patch,
> made to the copy of LMDB (1.0.3) that OpenLDAP builds into slapd's
> mdb backend (back-mdb).

Touches: `libraries/liblmdb/mdb.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/openldap; B=build/$QNX_ARCH/openldap; mkdir -p $B
```

```bash
do_build() {
  cat > "$B/soelim.sh" <<'SH'
#!/bin/sh
exec awk '/^\.so[ \t]/ { f = $2; n = 0; while ((getline l < f) > 0) { print l; n++ } close(f); if (n) next } { print }' "$@"
SH
  chmod +x "$B/soelim.sh"
  make -C "$B" -j"$(nproc)" SOELIM="$B/soelim.sh"
}
```

```bash
do_install() {
  make -C "$B" DESTDIR="$STAGE" STRIP_OPTS= SOELIM="$B/soelim.sh" install || return 1
  local t
  for t in slapadd slapcat slapdn slapindex slapmodify slappasswd slaptest slapauth slapacl slapschema; do
    ln -sfn ../libexec/slapd "$STAGE$PREFIX/sbin/$t" || return 1
  done
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- openldap: OpenLDAP, the LDAP client libraries (libldap, liblber), the ldap* command line tools (ldapsearch, ldapadd, ldapmodify, ldapwhoami, ...) and the slapd directory server with its LMDB backend and slap* tools.
- TLS (ldaps://, StartTLS) with this workspace's OpenSSL; SASL binds (and slapd's {SASL} password check, --enable-spasswd) with cyrus-sasl. slapd: the mdb backend (LMDB, built into slapd from OpenLDAP's own copy of liblmdb), the relay backend and the syncprov overlay (upstream's defaults), {CRYPT} passwords through crypt() from libxcrypt (QNX's libc has none: docs/porting-hazards.md 143). No loadable modules: the backends and overlays are linked into slapd. Not built: lloadd (the load balancer, needs libevent and is a separate daemon), the WiredTiger backend, systemd notification, TCP wrappers. (2.7 retired the SQL and Perl backends.) Patches 0001-0003: the QNX changes of ports/lmdb, on OpenLDAP's copy of LMDB (QNX's mmap() does not map past the end of a file, write() does not show in an existing mapping, stale process-shared mutexes in lock.mdb). With 0001 an mdb database occupies its "maxsize" on disk from the start (slapd's default: 10 MiB). OpenLDAP 2.7 carries LMDB 1.0, whose file format differs from the 0.9 of OpenLDAP 2.6: a database directory written by a 2.6 slapd is not opened. Move the data as LDIF: slapcat with the old version, slapadd with this one. Cross build answers: select() in one thread lets the others run (QNX threads are preemptive; configure cannot run its test program here); memcmp works.
- CC carries OpenLDAP's own include directories (the generated headers of the build tree, then the source's) ahead of everything else: the staging -I in CFLAGS comes before the ones the Makefiles add, so on an update the installed <ldap.h>, <lber.h> and <ldap_features.h> of the version before were used (2.7's libldap did not compile with 2.6's ldap.h: "LDAP_X_SERVER_UNKNOWN undeclared"). slapd's LMDB backend is built from OpenLDAP's own copy of LMDB (libraries/liblmdb, 1.0.3 in 2.7.2) and checks at start that the library it runs matches the lmdb.h it was compiled with. back-mdb.h includes "lmdb.h", and the staging -I in CFLAGS came before the bundled directory, so with ports/lmdb (another version) in staging slapd was compiled against the other header and every start ended with "MDB library version mismatch". -iquote is searched for "..." includes before any -I.
- The manual pages are put together with soelim (groff), which the build machine need not have: the same thing -- a ".so <file>" line replaced by that file, relative to the page's directory -- done with awk.
- !/bin/sh
- STRIP_OPTS: upstream installs programs with "install -s", which runs the build machine's strip on QNX binaries. The slap* tools are links to slapd that upstream makes with the staging path in them: made relative again.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH openldap`.

### 5. What it installs

330 files under `/usr/local`: 4 shared-library entries, 21 programs, 9 headers.

```
/usr/local/lib/liblber.so
/usr/local/lib/liblber.so.2
/usr/local/lib/libldap.so
/usr/local/lib/libldap.so.2
/usr/local/bin/ldapadd
/usr/local/bin/ldapcompare
/usr/local/bin/ldapdelete
/usr/local/bin/ldapexop
/usr/local/bin/ldapmodify
/usr/local/bin/ldapmodrdn
/usr/local/bin/ldappasswd
/usr/local/bin/ldapsearch
/usr/local/bin/ldapurl
/usr/local/bin/ldapvc
/usr/local/bin/ldapwhoami
/usr/local/sbin/slapacl
...
```

The complete list is `stage/<arch>/.manifest/openldap` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa openldap
ls dists/8.0/*/ | grep '^openldap-'
```

This writes `openldap-<ver>-r0.tar.gz` (run time) and `openldap-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add openldap
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/openldap-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/openldap-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_openldap`](../../tests/src/) links openldap the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-openldap`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-openldap
/usr/local/bin/qnx-port-tests/test_openldap
```

```
== openldap ==
  ok   ...
PASS openldap
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_openldap` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_openldap`](../../tests/src/) -- a program linked against openldap the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - OpenLDAP 2.6.16 or later
   - TLS through OpenSSL
   - SASL through cyrus-sasl: EXTERNAL and SCRAM-SHA-256 available
   - ldap_url_parse: host, port, DN, attributes, scope, filter
   - ldaps:// with an IPv6 host: port 636
   - http:// is not an LDAP URL
   - ldapi/ldaps URL kinds
   - ber_printf {isb} = DER 30 0b 02 01 2a 04 03 'qnx' 01 01 ff
   - ber_scanf decodes 42, \"qnx\", TRUE
   - ldap_str2dn: 4 RDNs, a multi-valued one, an escaped comma
   - ldap_dn2str gives it back
   - ldap_dn2ufn
   - slapd installed
   - slapd started; simple bind as the root DN over TCP
   - add dc=example,dc=org
   - add a person
   - search finds it, with its telephoneNumber
   - compare: true and false
   - modify (replace) and read back
   - delete; search finds nothing
   - the deleted DN can be added again
   - a second add of one DN: alreadyExists
   - SASL EXTERNAL bind over ldapi
   - whoami: this process's uid/gid, from the socket
   - slapd stops on SIGTERM, exit status 0

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openldap 2.6.16-r0 | ❌ FAIL | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/openldap-2.6.16-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openldap 2.6.16-r1 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/aarch64le/openldap-2.6.16-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openldap 2.6.16-r2 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/openldap-2.6.16-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openldap 2.7.2-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/openldap-2.7.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openldap 2.7.2-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/aarch64le/openldap-2.7.2-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openldap 2.7.2-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/openldap-2.7.2-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openldap 2.6.16-r0 | ❌ FAIL | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/openldap-2.6.16-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openldap 2.6.16-r1 | ✅ PASS | 2026-12-22 | [log](../../tests/logs/8.0.6/x86_64/openldap-2.6.16-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openldap 2.6.16-r2 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/openldap-2.6.16-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openldap 2.7.2-r0 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/openldap-2.7.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openldap 2.7.2-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/openldap-2.7.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openldap 2.7.2-r2 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/x86_64/openldap-2.7.2-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.7.2**. Kept from earlier: `2.6.16` ([recipe and patches](versions/2.6.16/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add openldap=<version>`), sources in `ported/openldap/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates openldap`; port one with `scripts/port-update openldap`.

<details><summary>recipe.sh</summary>

```bash
# openldap: OpenLDAP, the LDAP client libraries (libldap, liblber), the ldap*
# command line tools (ldapsearch, ldapadd, ldapmodify, ldapwhoami, ...) and
# the slapd directory server with its LMDB backend and slap* tools.
VERSION=2.7.2
TARBALL=https://www.openldap.org/software/download/OpenLDAP/openldap-release/openldap-2.7.2.tgz
SHA256=aad731aa22118ff327b9b4ddfc4b6f18ef9476586205da88a532e90940b523d2
DEPS="openssl cyrus-sasl libxcrypt"
BUILDSYS=autotools
# TLS (ldaps://, StartTLS) with this workspace's OpenSSL; SASL binds (and
# slapd's {SASL} password check, --enable-spasswd) with cyrus-sasl.
# slapd: the mdb backend (LMDB, built into slapd from OpenLDAP's own copy of
# liblmdb), the relay backend and the syncprov overlay (upstream's defaults),
# {CRYPT} passwords through crypt() from libxcrypt (QNX's libc has none:
# docs/porting-hazards.md 143). No loadable modules: the
# backends and overlays are linked into slapd. Not built: lloadd (the load
# balancer, needs libevent and is a separate daemon), the WiredTiger backend,
# systemd notification, TCP wrappers. (2.7 retired the SQL and Perl backends.)
# Patches 0001-0003: the QNX changes of ports/lmdb, on OpenLDAP's copy of
# LMDB (QNX's mmap() does not map past the end of a file, write() does not
# show in an existing mapping, stale process-shared mutexes in lock.mdb).
# With 0001 an mdb database occupies its "maxsize" on disk from the start
# (slapd's default: 10 MiB).
# OpenLDAP 2.7 carries LMDB 1.0, whose file format differs from the 0.9 of
# OpenLDAP 2.6: a database directory written by a 2.6 slapd is not opened.
# Move the data as LDIF: slapcat with the old version, slapadd with this one.
# Cross build answers: select() in one thread lets the others run (QNX
# threads are preemptive; configure cannot run its test program here);
# memcmp works.
CONF_ENV=( ac_cv_func_memcmp_working=yes ol_cv_c_posix_regex=yes
           CC="qcc -V$QCC_TARGET -D_QNX_SOURCE -I$BUILD_DIR/$QNX_ARCH/$NAME/include -I$SRC_DIR/$NAME/include" )
# CC carries OpenLDAP's own include directories (the generated headers of the
# build tree, then the source's) ahead of everything else: the staging -I in
# CFLAGS comes before the ones the Makefiles add, so on an update the
# installed <ldap.h>, <lber.h> and <ldap_features.h> of the version before
# were used (2.7's libldap did not compile with 2.6's ldap.h:
# "LDAP_X_SERVER_UNKNOWN undeclared").
# slapd's LMDB backend is built from OpenLDAP's own copy of LMDB
# (libraries/liblmdb, 1.0.3 in 2.7.2) and checks at start that the library
# it runs matches the lmdb.h it was compiled with. back-mdb.h includes
# "lmdb.h", and the staging -I in CFLAGS came before the bundled directory, so
# with ports/lmdb (another version) in staging slapd was compiled against the other
# header and every start ended with "MDB library version mismatch".
# -iquote is searched for "..." includes before any -I.
CFLAGS_APPEND="-iquote $SRC_DIR/openldap/libraries/liblmdb"
CONF_ARGS_EXTRA=( --enable-shared --disable-static
                  --with-tls=openssl --with-cyrus-sasl --enable-spasswd
                  --with-yielding-select=yes --with-threads=posix
                  --without-systemd --without-fetch --disable-wrappers
                  --enable-slapd --enable-mdb=yes --enable-relay=yes --enable-syncprov=yes
                  --enable-crypt --disable-modules --disable-balancer
                  --disable-wt --disable-argon2 )
# The manual pages are put together with soelim (groff), which the build
# machine need not have: the same thing -- a ".so <file>" line replaced by
# that file, relative to the page's directory -- done with awk.
do_build() {
  cat > "$B/soelim.sh" <<'SH'
#!/bin/sh
exec awk '/^\.so[ \t]/ { f = $2; n = 0; while ((getline l < f) > 0) { print l; n++ } close(f); if (n) next } { print }' "$@"
SH
  chmod +x "$B/soelim.sh"
  make -C "$B" -j"$(nproc)" SOELIM="$B/soelim.sh"
}
# STRIP_OPTS: upstream installs programs with "install -s", which runs the
# build machine's strip on QNX binaries. The slap* tools are links to slapd
# that upstream makes with the staging path in them: made relative again.
do_install() {
  make -C "$B" DESTDIR="$STAGE" STRIP_OPTS= SOELIM="$B/soelim.sh" install || return 1
  local t
  for t in slapadd slapcat slapdn slapindex slapmodify slappasswd slaptest slapauth slapacl slapschema; do
    ln -sfn ../libexec/slapd "$STAGE$PREFIX/sbin/$t" || return 1
  done
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
