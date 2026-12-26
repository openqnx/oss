# Prebuilt packages and `oss-get`

Every component built here is also published as a package a QNX target can
download and install directly — the same idea as
[oss.qnx.com](https://oss.qnx.com/), served from this repository's GitHub
releases (or from any web server of your own).

## Quick start: apk on a target, from the GitHub releases

From a Linux host that can reach the target over SSH (root):

```bash
git clone https://github.com/openqnx/oss && cd oss
./scripts/target-bootstrap <target-ip>        # once per target
```

Then on the target:

```sh
. /data/oss/etc/oss-env.sh      # PATH and LD_LIBRARY_PATH (put it in your profile)
apk update
apk search json
apk add mosquitto               # + its run-time dependencies, signature-checked
mosquitto_pub --help
apk upgrade                     # everything, apk-tools included
apk del mosquitto
```

`target-bootstrap` is needed once because a stock QNX 8.0 image has no CA
certificates — its OpenSSL looks for `/usr/ssl/cert.pem`, which neither the
SDP nor the image ships — so nothing on the board can verify
`https://github.com` yet (curl error 60, apk "server certificate not
trusted"). It copies `target/oss-get`, `target/apk-setup`, the signing public
key (`keys/*.rsa.pub`) and a CA bundle to `/data/oss-setup` and runs
`apk-setup` there, which:

1. bootstraps apk-tools with `oss-get` into a scratch directory;
2. writes `/data/oss/etc/apk/repositories` and installs the key in
   `/data/oss/etc/apk/keys/`;
3. lets that apk install `apk-tools` and `ca-certificates` into `/data/oss`, so
   apk owns (and upgrades) itself and verifies HTTPS with the installed CA
   bundle from then on;
4. writes `/data/oss/bin/apk` (apk on the root `/data/oss` with its libraries
   and CA bundle), `/data/oss/etc/oss-env.sh`, and links `/usr/local` to
   `/data/oss/usr/local` (`ln -sP`, until reboot — add
   `ln -sP /data/oss/usr/local /usr/local` to a startup script to keep it).

Without a host, copy the same files to the board any way you like (USB,
`scp` from the board) and run `sh apk-setup -c <ca-bundle.pem> -k <key.pub>`.
`apk-setup -h` lists the options: `-R` another root, `-r` another repository
(your own mirror), `-u` an unsigned repository.

The repositories the target uses (`/data/oss/etc/apk/repositories`, one per
line):

```
https://github.com/openqnx/oss/releases/download/apk-8.0.6-<arch>/APKINDEX.tar.gz       packages 0-9, a-k but g
https://github.com/openqnx/oss/releases/download/apk-8.0.6-<arch>-g/APKINDEX.tar.gz     packages g
https://github.com/openqnx/oss/releases/download/apk-8.0.6-<arch>-l/APKINDEX.tar.gz     packages l
https://github.com/openqnx/oss/releases/download/apk-8.0.6-<arch>-m-z/APKINDEX.tar.gz   packages m-r but p
https://github.com/openqnx/oss/releases/download/apk-8.0.6-<arch>-p/APKINDEX.tar.gz     packages p
https://github.com/openqnx/oss/releases/download/apk-8.0.6-<arch>-s-z/APKINDEX.tar.gz   packages s-z
```

with `<arch>` `x86_64` or `aarch64`. The packages are
split over six releases by name because GitHub allows 1000 files per release
(see [Publishing](#publishing-to-github-releases)). A target set up before the
`-g`, `-l`, `-p` and `-s-z` releases existed (they were added in December 2026)
needs the six lines written again, or `apk-setup` run again. apk
reads all of them as one repository, dependencies across them included. `apk-setup -r` with a
`dists/8.0` tree (`scripts/serve-dists`) writes that one repository instead:
the local layout is not split.

**Targets set up before December 2026** read releases named `apk-8.0-<arch>`
and `tests-8.0-<arch>`, which no longer exist: run `apk-setup` again (it
rewrites `/data/oss/etc/apk/repositories`). oss-get's default reads the
8.0.6 releases; an `oss-get.conf` that sets `OSS_REPO` to the old ones needs
that line removed. Use one package manager per root: `apk-setup` refuses a
root that `oss-get` already installed packages into.

Tested on x86_64 and aarch64le mkqnximage VMs against a local stand-in for
GitHub (HTTPS, a 302 redirect to another host, flat release assets, signed
index), and apk's and curl's HTTPS + redirect against a real
github.com release asset. Not yet tested against the real openqnx/oss
releases, which do not exist until they are published.

## oss-get

`target/oss-get` is a single POSIX shell script. It uses only what a stock
QNX 8.0 image already has: `sh`, `curl`, `tar`, `gzip` and `openssl` — but
for `https://` its curl needs a CA bundle the stock image lacks: set
`SSL_CERT_FILE=<bundle>` until `oss-get install ca-certificates` has put one
in `/data/oss/usr/local/ssl/cert.pem`, which oss-get then uses by itself.

The packages themselves expect the QNX 8.0 run-time libraries a full image
carries, including the Linux-compatibility ones every port links
(`libeventfd.so.1`, `libepoll.so.1`, `libsignalfd.so.1`, `libtimerfd.so.1`,
`libfsnotify.so.1`, plus `libsocket`, `libregex`, `libm`), and the audio
ones link `libasound.so.5`. They are part of QNX, not of these packages. A trimmed image without them (mkqnximage's
default list, for one) fails every program at load with `Could not load
library libeventfd.so.1`; add them to the image from your SDP
(`target/qnx/<arch>/usr/lib`) — for mkqnximage, with
[`tests/vm/system_files.custom`](../tests/vm/system_files.custom). The
graphics stack (labwc / wlroots on QNX Screen) also needs the SDP's
`usr/lib/dri_gbm.so`, which `libgbm.so.1` opens at run time ("Can't open 'dri'
library!" without it); mkqnximage images lack it, `scripts/target-bootstrap`
copies it.

```sh
# copy it to the board once (from the host: scp target/oss-get root@<target>:/data/)
chmod +x /data/oss-get
export SSL_CERT_FILE=/data/cacert.pem # first time only, see above

/data/oss-get update                 # fetch the indexes for this architecture (both releases)
/data/oss-get install ca-certificates
/data/oss-get search json            # what is there
/data/oss-get info mosquitto         # version, dependencies, size
/data/oss-get install mosquitto      # + its run-time dependencies, checksummed
/data/oss-get link                   # as root: /usr/local -> /data/oss/usr/local
/data/oss-get installed
/data/oss-get remove mosquitto
```

| Setting | Default | |
|---|---|---|
| `OSS_REPO` | `https://github.com/openqnx/oss/releases/download/packages-8.0.6-@ARCH@ https://github.com/openqnx/oss/releases/download/packages-8.0.6-@ARCH@-m-z https://github.com/openqnx/oss/releases/download/packages-8.0.6-@ARCH@-l https://github.com/openqnx/oss/releases/download/packages-8.0.6-@ARCH@-p https://github.com/openqnx/oss/releases/download/packages-8.0.6-@ARCH@-g https://github.com/openqnx/oss/releases/download/packages-8.0.6-@ARCH@-s-z` | one or more repositories, space-separated; `@ARCH@` becomes `aarch64` or `x86_64`; without it `/<arch>` is appended. `update` merges their `INDEX` files (the first repository that lists a name wins), `install` downloads each package from the repository that listed it |
| `OSS_ROOT` | `/data/oss` | where packages are unpacked |
| `OSS_ARCH` | from `uname -m` | override the detected architecture |

Settings can also go in `/data/oss/etc/oss-get.conf` (shell syntax).

### Why `/usr/local` and `oss-get link`

Everything is built for the prefix `/usr/local`: data directories, plugin
paths and the terminfo database are compiled into the binaries. On images
where `/` is the read-only IFS, `oss-get` unpacks into `$OSS_ROOT/usr/local`
and `oss-get link` maps `/usr/local` onto it with a QNX path-manager link
(`ln -sP`). The link lasts until reboot; add it to a startup script to keep
it. Without the link, `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`
for the unpacked tree, which is enough for most libraries.

### Packages

Each component becomes two packages:

| Package | Contains |
|---|---|
| `<name>` | shared libraries, programs, run-time data |
| `<name>-dev` | headers, pkg-config files, CMake package files, static libraries, man pages |

A package's dependencies are **computed from its binaries**: each `DT_NEEDED`
entry is mapped to the component that installed that soname. Libraries of
the QNX SDP target are never dependencies. So `oss-get install` pulls in
exactly what the program loads — see the run-time column in
[DEPENDENCIES.md](../DEPENDENCIES.md).

### Which dependency versions a package goes with

Every version stays published, so an older package and a newer dependency
can meet. When a library's soname changes — ada 3.4.4 (`libada.so.3`) → ada
4.0.0 (`libada.so.4`), abseil 20240722 (`libabsl_*.so.2407`) → 20260817
(`.2608`) — everything linking it is rebuilt as a new revision of the same
version, and the old revision stays:

| Package | Goes with |
|---|---|
| `nodejs-24.14.1-r0` | `ada-3.4.4-r0` |
| `nodejs-24.14.1-r1` | `ada-4.0.0-r0` |
| `protobuf-29.3-r0`, `grpc-1.69.0-r0`, `pytorch-2.3.1-r1`, ... | `abseil-20240722.0-r0` |
| `protobuf-29.3-r1`, `grpc-1.69.0-r1`, `pytorch-2.3.1-r2`, ... | `abseil-20260817.0-r0` |

- **apk:** packages made since 2026-11 also depend on the libraries they
  were built against (`depend = so:libada.so.4`), which only a matching
  version provides. `apk add -u nodejs ada` upgrades both together; asking
  for `ada=3.4.4-r0` takes nodejs back to `24.14.1-r0`. A version pinned with
  `<pkg>=<version>` stays until you pin or upgrade it again.
- **oss-get and by hand:** the `INDEX` names only the component. Take each
  dependency's version from the package's page on the
  [package site](https://openqnx.github.io/oss/): "Dependency versions it
  works with" lists them (for a package before 2026-11: the versions its
  on-target test was installed with), and the "Other versions" table does
  the same for every older revision. The newest of everything always goes
  together.

## Installing and removing, by method

Every package's page on the [package site](https://openqnx.github.io/oss/)
(`package/<arch>/<pkg>.html`) shows these for that package, with its exact
file, release, SHA-256 and dependencies; `ports/<name>/README.md` has them in
general form. Use one method per root: apk and oss-get do not know about
files installed another way.

| Method | Install | Remove |
|---|---|---|
| A. apk | `apk add <pkg>` (dependencies come along); `apk add <pkg>=<version>` for one version | `apk del <pkg>`: also removes the dependencies nothing else needs |
| B-1. oss-get | `oss-get install <pkg>` (dependencies first; `<pkg>=<version>` for one version) | `oss-get remove <pkg>`: deletes the files listed in `/data/oss/var/lib/oss-get/<pkg>.list` at install; the dependencies stay, and it refuses a package another installed one needs (`-f` to force) |
| B-2. by hand | download from the package's release, check the SHA-256, save the file list, unpack (below) | delete exactly the files in that list (below) |

By hand, with `<release>` `packages-8.0.6-<arch>` (names 0-9, a-k but g) or
the same with `-g` (g), `-l` (l), `-m-z` (m-r but p), `-p` (p) or `-s-z` (s-z), and `<file>`, `<sha256>` and the
dependencies (install them first, the same way) from the release's `INDEX`
(`name|version|depends|file|sha256|...`):

```sh
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO https://github.com/openqnx/oss/releases/download/<release>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/<pkg>.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>

# remove
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/<pkg>.list
rm var/lib/manual/<pkg>.list
```

This is what oss-get does, with its own list directory. With B-1 and B-2 the
dependencies stay after a remove: remove one only if no other installed
package needs it. A `-dev` package holds headers, pkg-config/CMake files and
static libraries only (a header-only component has nothing else: just
`<name>-dev`); remove it before the package it belongs to. Empty directories
stay. [INSTALL.md](../INSTALL.md) walks through all of it with zstd and curl.

### After installing: GSettings schemas and the MIME database

Programs that use GSettings (mate-calc, epiphany, Thunar, the GTK file
chooser) fail with "No GSettings schemas are installed" until the schemas in
`/usr/local/share/glib-2.0/schemas` are compiled. **apk** does it by itself:
glib's package carries an apk trigger on that directory, so every `apk add`,
`apk upgrade` or `apk del` that changes it runs `glib-compile-schemas`
("Executing glib-<ver>.trigger"). The trigger runs with apk's
`--force-no-chroot`, which the `/data/oss/bin/apk` wrapper of a current
`apk-setup` passes; on a target set up earlier, run `apk-setup` again or add
`--force-no-chroot` after `--root /data/oss` in that wrapper (without it the
trigger fails: the root has no `/bin/sh` to chroot into, and `apk` reports
"1 error"; `apk fix glib` reruns it). With **oss-get** or **by hand**, run
this once after installing or removing a package that ships a
`*.gschema.xml`:

```sh
glib-compile-schemas /usr/local/share/glib-2.0/schemas
```

The MIME database works the same way: shared-mime-info's apk trigger on
`/usr/local/share/mime/packages` runs `update-mime-database` (gthumb, Thunar
and GIO's content types need it). With oss-get or by hand, after installing
or removing a package that ships `share/mime/packages/*.xml`:

```sh
update-mime-database /usr/local/share/mime
```

(`/data/oss/usr/local/...` without the `/usr/local` link; `eval $(oss-get env)`
first so the loader finds libglib.) See also docs/porting-hazards.md #161.

graphviz finds its renderers and layout engines (plugins in
`/usr/local/lib/graphviz`) through a configuration file that `dot -c` writes;
graphviz's apk trigger on that directory runs it. With oss-get or by hand,
after installing graphviz (or anything that adds a graphviz plugin):

```sh
dot -c
```

Without it, dot reports `Format: "png" not recognized`.

## Building packages

```bash
source ./env.sh aarch64le
./scripts/qnxbuild mosquitto         # installs into pkgroot/<arch>/mosquitto too
./scripts/qnxpkg mosquitto           # -> dists/8.0/{aarch64,x86_64}/
./scripts/qnxpkg --all               # everything that has been built
```

`dists/8.0/<arch>/` then holds, per package:

```
<name>-<ver>-r0.tar.gz        what oss-get downloads
<name>-<ver>-r0.apk           the same files as an APK v2 package
INDEX                         name|version|depends|file|sha256|size|description
APKINDEX.tar.gz               the index apk-tools reads
```

Serve it with `scripts/serve-dists` (or any web server pointed at
`dists/8.0`) — see [Serving your own build](#serving-your-own-build-from-dists).

### APK packages

The `.apk` files and `APKINDEX.tar.gz` follow the APK v2 format that
repo.oss.qnx.com uses, so a target that already runs `apk` can use this
repository too. A target that does not can get it from here:
`oss-get install apk-tools` (the [apk-tools](../ports/apk-tools/README.md)
port, 3.0.0_rc5 as in the QNX Everywhere image).

```sh
oss-get install apk-tools && eval $(oss-get env)   # apk needs libapk from /usr/local/lib
R=/data/apkroot; mkdir -p $R
apk --root $R --initdb --allow-untrusted -X http://<host>:8000 add mosquitto
apk --root $R --allow-untrusted -X http://<host>:8000 info
apk --root $R --allow-untrusted -X http://<host>:8000 del mosquitto
```

How `apk` finds the index:

| Repository given as | `apk` fetches |
|---|---|
| `http://<host>:8000` | `http://<host>:8000/<arch>/APKINDEX.tar.gz` — it appends the architecture itself, so give the `dists/8.0` level, not `.../x86_64` |
| `http://<host>:8000/x86_64/APKINDEX.tar.gz` | that index; packages are fetched next to it. Use this form for a flat layout such as the GitHub releases below |

Either form also goes in `<root>/etc/apk/repositories`, one per line, after
which `apk update` / `apk add` need no `-X`.

Tested on both architectures (x86_64 and aarch64le mkqnximage VMs): `add`
with dependencies resolved from the index, `info`, `info -L`, `search`,
`del` (dependencies purged with it), `upgrade`, `fix`, and a 23-package
`add emacs`. The program installed into the root runs.

Sign the repository with an RSA key (`--key`, abuild-keygen style) and
install the public key on the target in `<root>/etc/apk/keys/`; the key's
file name must match the one used to sign (`.SIGN.RSA.<name>.pub`). Unsigned,
`apk` needs `--allow-untrusted`. With a signed repository and no matching key,
`apk` ignores the index ("no such package") instead of installing anything.

```bash
openssl genrsa -out oss.rsa 2048 && openssl rsa -in oss.rsa -pubout -out oss.rsa.pub
./scripts/qnxpkg --key oss.rsa --all          # -o DIR to write somewhere else than repo/
# on the target: cp oss.rsa.pub <root>/etc/apk/keys/
```

## Serving your own build from `dists/`

Everything `scripts/qnxpkg` writes lands in `dists/` (not tracked by git):

```
dists/8.0/aarch64/          dists/8.0/x86_64/          one repository per architecture
  <pkg>-<ver>-r0.apk          apk packages + APKINDEX.tar.gz (signed with --key)
  <pkg>-<ver>-r0.tar.gz       oss-get packages + INDEX
dists/8.0/tests/<arch>/     the port tests: qnx-test-<name>, qnx-port-tests (qnxpkg --tests)
```

It can be served at any time, as it is, to targets on the network:

```bash
./scripts/qnxpkg --key keys/private/<key>.rsa --all --tests   # (re)package what is built
./scripts/serve-dists                                         # http://<host>:8000, Ctrl-C to stop
./scripts/target-bootstrap <target> -r http://<host>:8000     # once per target
```

and then on the target:

```sh
. /data/oss/etc/oss-env.sh
apk update
apk add mosquitto                       # + its run-time dependencies, signature-checked
apk add qnx-test-mosquitto qnx-port-tests
/usr/local/bin/qnx-port-tests/test_mosquitto      # one test
/usr/local/bin/qnx-port-tests/run-on-target.sh    # every installed test
```

`target-bootstrap -r http://<host>:8000` makes `apk-setup` register both
`http://<host>:8000` (apk appends `/<arch>/APKINDEX.tar.gz`) and
`http://<host>:8000/tests` in `/data/oss/etc/apk/repositories`; `-T none`
leaves the tests out. `oss-get` reads the same tree:
`OSS_REPO=http://<host>:8000 oss-get install mosquitto`.

Each test package's dependencies are computed like any package's (from its
binary's `DT_NEEDED`), plus what the test loads at run time (GStreamer
plugins, Python's standard library, the TensorFlow Lite, PyTorch and ROS 2
prefixes), so `apk add qnx-test-<name>` brings everything the test needs.

Tested on both architectures (x86_64 and aarch64le VMs).

## Publishing to GitHub releases

GitHub allows at most 1000 assets per release, each under 2 GiB, and assets
are flat (no directories). `dists/8.0/<arch>` holds over 2000 package files
(every version is kept), so each format gets its own release, and the
packages are split again by the first character of their name -- 0-9 and a-k but g
in `<kind>-8.0.6-<arch>`, g in `-g`, l in `-l`, p in `-p`, s to z in `-s-z`, the
other letters from m to r in `-m-z`. Each architecture gets twelve releases:

| Release | Assets | Read by |
|---|---|---|
| `packages-8.0.6-<arch>` | `<pkg>-<ver>.tar.gz` named 0-9, a-k but g, `INDEX` | `oss-get` (its default `OSS_REPO`) |
| `packages-8.0.6-<arch>-g` | `<pkg>-<ver>.tar.gz` named g, `INDEX` | `oss-get` (its default `OSS_REPO`) |
| `packages-8.0.6-<arch>-l` | `<pkg>-<ver>.tar.gz` named l, `INDEX` | `oss-get` (its default `OSS_REPO`) |
| `packages-8.0.6-<arch>-m-z` | `<pkg>-<ver>.tar.gz` named m-r but p, `INDEX` | `oss-get` (its default `OSS_REPO`) |
| `packages-8.0.6-<arch>-p` | `<pkg>-<ver>.tar.gz` named p, `INDEX` | `oss-get` (its default `OSS_REPO`) |
| `packages-8.0.6-<arch>-s-z` | `<pkg>-<ver>.tar.gz` named s-z, `INDEX` | `oss-get` (its default `OSS_REPO`) |
| `apk-8.0.6-<arch>` | `<pkg>-<ver>.apk` named 0-9, a-k but g, `APKINDEX.tar.gz`, the public key | `apk` (`.../apk-8.0.6-<arch>/APKINDEX.tar.gz`) |
| `apk-8.0.6-<arch>-g` | `<pkg>-<ver>.apk` named g, `APKINDEX.tar.gz`, the public key | `apk` (`.../apk-8.0.6-<arch>-g/APKINDEX.tar.gz`) |
| `apk-8.0.6-<arch>-l` | `<pkg>-<ver>.apk` named l, `APKINDEX.tar.gz`, the public key | `apk` (`.../apk-8.0.6-<arch>-l/APKINDEX.tar.gz`) |
| `apk-8.0.6-<arch>-m-z` | `<pkg>-<ver>.apk` named m-r but p, `APKINDEX.tar.gz`, the public key | `apk` (`.../apk-8.0.6-<arch>-m-z/APKINDEX.tar.gz`) |
| `apk-8.0.6-<arch>-p` | `<pkg>-<ver>.apk` named p, `APKINDEX.tar.gz`, the public key | `apk` (`.../apk-8.0.6-<arch>-p/APKINDEX.tar.gz`) |
| `apk-8.0.6-<arch>-s-z` | `<pkg>-<ver>.apk` named s-z, `APKINDEX.tar.gz`, the public key | `apk` (`.../apk-8.0.6-<arch>-s-z/APKINDEX.tar.gz`) |

Each release is a complete repository with its own signed index, listing
exactly its own files. The split rule lives in one place,
`scripts/lib/shards.py` (`SHARDS`), which `publish-github-release`,
`check-release-sync`, `download-stats`, `gen-pkg-site` and `gen-port-docs` all
read: another shard is one more line there, plus its repository lines in the
defaults of `target/apk-setup` (`APK_REPO`), `target/oss-get` and `target/install-all`.
After a change of the rule, `publish-github-release --move` takes the packages
already published to their new releases.

```bash
source ./env.sh x86_64
./scripts/qnxpkg --key keys/private/<key>.rsa --all --tests   # signed; see APK packages above
./scripts/publish-github-release                     # stage in dist/release/ and check limits
./scripts/publish-github-release --upload --prune    # gh release create/upload; drop old versions
```

Without `--upload` nothing leaves the machine. With it, `gh` (logged in, with
write access to the repository) creates any missing release and uploads the
packages first and the index last, so a target never sees an index naming a
package that is not there yet; `--prune` then deletes assets no longer in
`dists/` (superseded versions) and, per release, the packages that belong to
another shard once that shard's release has them (what the release held
before the split). Every check -- the 1000 assets, `--changed`, `--prune` --
is per release. `--repo owner/name` publishes to a fork.

The signing key: the public half is `keys/<name>.rsa.pub` (tracked, and what
`target-bootstrap` installs and `apk-setup` downloads by default); the
private half stays in `keys/private/` (ignored by git — keep a copy somewhere
safe; a lost key means re-signing everything with a new one and every target
installing the new public key).
