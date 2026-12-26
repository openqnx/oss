# Getting started: install a package on QNX 8.0 and try it

Three steps, and a fourth to undo them, shown with two representative components:
**zstd** (standalone: needs nothing else) and **curl** (dependent: needs six
other packages). Every other package works the same way; its page on the
[package site](https://openqnx.github.io/oss/) names its dependencies and
its files.

| Step | What | Section |
|---|---|---|
| 1 | A QNX 8.0 target: a stock QEMU image from your SDP | [1](#1-prepare-a-target) |
| 2 | Install: **A** with `apk`, or **B** by downloading the package archive | [2A](#2a-install-with-apk) / [2B](#2b-install-by-downloading-the-archive) |
| 3 | Run the installed programs | [3](#3-try-it) |
| 4 | Remove: **A** `apk del`, **B** `oss-get remove` or the file list saved at install | [4](#4-remove) |

`host$` is your Linux machine, `qnx#` a root shell on the target.

## 1. Prepare a target

You need QNX SDP 8.0 (with a license: <https://www.qnx.com/getqnx>), QEMU and
the libvirt bridge `virbr0`. Every step and option is in
[docs/qemu-test-vms.md](docs/qemu-test-vms.md); in short, for x86_64:

```bash
host$ source ~/qnx800/qnxsdp-env.sh
host$ mkdir -p ~/vm/x86 && cd ~/vm/x86
host$ mkqnximage --type=qemu --arch=x86_64 --ssh-ident=$HOME/.ssh/id_ed25519.pub \
        --data-size=4000 --data-inodes=80000 --ram=2G --cpu=4 --run=-h
host$ T=$(mkqnximage --getip)
```

(aarch64: the same with `--arch=aarch64le`, in its own directory.)

A stock image lacks two things the packages need. Copy them over once:

```bash
# a CA bundle, so the target can download from https://github.com
host$ ssh root@$T 'mkdir -p /data/oss-setup /data/oss/qnx-runtime/lib'
host$ scp /etc/ssl/certs/ca-certificates.crt root@$T:/data/oss-setup/cacert.pem
# QNX's own run-time libraries that the image does not carry (from your SDP)
host$ for l in libeventfd.so.1 libepoll.so.1 libsignalfd.so.1 libtimerfd.so.1 libasound.so.5 \
               libscreen.so.1 libEGL.so.1 libGLESv2.so.1 libbacktrace.so.1 libdrm.so.1 libdrm.so.2 libgbm.so.1 libnetmap.so.1 \
               dri_gbm.so; do
        f=$(ls ~/qnx800/target/qnx/x86_64/usr/lib/$l ~/qnx800/target/qnx/x86_64/lib/$l 2>/dev/null | head -n 1)
        [ -n "$f" ] && scp "$f" root@$T:/data/oss/qnx-runtime/lib/
      done
host$ ssh root@$T
```

On the target, in every shell:

```sh
qnx# A=x86_64                     # aarch64 on an aarch64 target
qnx# GH=https://github.com/openqnx/oss/releases/download
qnx# export SSL_CERT_FILE=/data/oss-setup/cacert.pem
qnx# export PATH=/usr/local/bin:/usr/local/sbin:$PATH
qnx# export LD_LIBRARY_PATH=/usr/local/lib:/data/oss/qnx-runtime/lib
```

Packages install under `/data/oss` and expect `/usr/local` to point there:

```sh
qnx# mkdir -p /data/oss/usr/local && ln -sP /data/oss/usr/local /usr/local   # again after a reboot
```

## 2A. Install with apk

apk is a package too. Unpack it once from its archive, then let it install
itself properly. The packages are in six releases per architecture (GitHub
allows 1000 files per release): `packages-8.0.6-$A` holds the names starting
with 0-9 or a-k but g, `-g` those with g, `-l` those with l, `-p` those with p,
`-m-z` the other letters from m to r and `-s-z` those from s to z. Each has its own `INDEX`;
the loop below merges them and remembers which release each line came from:

```sh
qnx# mkdir -p /data/boot/root && cd /data/boot
qnx# for r in packages-8.0.6-$A packages-8.0.6-$A-g packages-8.0.6-$A-l packages-8.0.6-$A-m-z packages-8.0.6-$A-p packages-8.0.6-$A-s-z; do
       curl -fsSL $GH/$r/INDEX | grep -v '^#' | sed "s/\$/|$r/"
     done > INDEX                                         # each line ends with its release
qnx# for p in zlib zstd openssl ca-certificates apk-tools; do
       l=$(grep "^$p|" INDEX | head -n 1); f=$(echo "$l" | cut -d'|' -f4); r=$(echo "$l" | sed 's/.*|//')
       curl -fsSLO $GH/$r/$f
       [ "$(openssl dgst -sha256 $f | sed 's/.*= *//')" = "$(echo "$l" | cut -d'|' -f5)" ] || echo "BAD $f"
       gzip -dc $f | (cd root && tar -xf -)
     done
qnx# mkdir -p /data/oss/etc/apk/keys
qnx# for s in "" -g -l -m-z -p -s-z; do echo "$GH/apk-8.0.6-$A$s/APKINDEX.tar.gz"; done > /data/oss/etc/apk/repositories
qnx# curl -fsSL -o /data/oss/etc/apk/keys/openqnx-oss-20261029.rsa.pub \
       https://raw.githubusercontent.com/openqnx/oss/main/keys/openqnx-oss-20261029.rsa.pub
qnx# LD_LIBRARY_PATH=root/usr/local/lib:$LD_LIBRARY_PATH \
       root/usr/local/bin/apk --root /data/oss --force-no-chroot --initdb add apk-tools ca-certificates
qnx# cd / && rm -rf /data/boot
qnx# alias apk='apk --root /data/oss --force-no-chroot'; export SSL_CERT_FILE=/usr/local/ssl/cert.pem
```

(`target/apk-setup` in this repository does the same in one command.) apk
reads the four repositories as one: a package in one may depend on packages
in another.

**A target set up before the `-g`, `-l`, `-p` and `-s-z` releases existed**
(they were added in December 2026) has fewer than six lines in
`/data/oss/etc/apk/repositories` and no longer finds the packages whose names
start with g, l, p or s to z. Write the six lines again (or run
`target/apk-setup` again); with oss-get, take the new `target/oss-get`, and an
`OSS_REPO` line in `/data/oss/etc/oss-get.conf` needs all six releases as well:

```sh
qnx# for s in "" -g -l -m-z -p -s-z; do echo "$GH/apk-8.0.6-$A$s/APKINDEX.tar.gz"; done > /data/oss/etc/apk/repositories
qnx# apk update
```

A target set up before 3 December 2026 reads releases named `apk-8.0-$A`
(or `packages-8.0-$A` for oss-get) or the `tests-*` releases, which no
longer exist: run `target/apk-setup` again (it rewrites `/data/oss/etc/apk/repositories`), and
take an `OSS_REPO` line that names the old releases out of
`/data/oss/etc/oss-get.conf`.

Then install the samples. apk fetches the dependencies and checks every
signature:

```sh
qnx# apk add zstd                                         # standalone
qnx# apk add curl                                         # dependent: brotli c-ares nghttp2 openssl zlib zstd come along
qnx# apk info -L curl                                     # what it installed
```

## 2B. Install by downloading the archive

Without apk: each package is a `.tar.gz` of files under `usr/local/`, listed
in its release's `INDEX` with its dependencies and SHA-256. There are six
releases, `packages-8.0.6-$A` (names 0-9, a-k but g) and the same with `-g` (g),
`-l` (l), `-m-z` (m-r but p), `-p` (p) and `-s-z` (s-z), so read all the indexes; a package's
dependencies may be in another one.
Install the dependencies first, yourself, and keep each archive's file list
(in `/data/oss/var/lib/manual/<pkg>.list`) so that it can be removed again:

```sh
qnx# mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
qnx# for r in packages-8.0.6-$A packages-8.0.6-$A-g packages-8.0.6-$A-l packages-8.0.6-$A-m-z packages-8.0.6-$A-p packages-8.0.6-$A-s-z; do
       curl -fsSL $GH/$r/INDEX | grep -v '^#' | sed "s/\$/|$r/"
     done > INDEX                                         # each line ends with its release
qnx# grep '^curl|' INDEX | cut -d'|' -f1-3                # name|version|dependencies
curl|8.11.1-r0|brotli,c-ares,nghttp2,openssl,zlib,zstd
qnx# for p in brotli c-ares nghttp2 openssl zlib zstd curl; do        # dependencies first
       l=$(grep "^$p|" INDEX | head -n 1); f=$(echo "$l" | cut -d'|' -f4); r=$(echo "$l" | sed 's/.*|//')
       curl -fsSLO $GH/$r/$f
       [ "$(openssl dgst -sha256 $f | sed 's/.*= *//')" = "$(echo "$l" | cut -d'|' -f5)" ] \
         && gzip -dc $f | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/$p.list \
         && gzip -dc $f | (cd /data/oss && tar -xf -) && echo "installed $p" || echo "BAD $f"
     done
qnx# curl --version                                       # the ported curl
```

(`target/oss-get` does this for you, file lists included: `oss-get update` merges both
indexes, `oss-get install curl` installs the dependencies first.)
Use one method per
`/data/oss`: apk does not know about files unpacked by hand.

## 3. Try it

Use the installed programs:

```sh
qnx# curl --version                                       # the ported curl: its TLS library and protocols
qnx# SSL_CERT_FILE=/usr/local/ssl/cert.pem \
       curl -fsSL -o /dev/null -w '%{http_code}\n' https://github.com/   # 200
qnx# apk info -L zstd                                     # the files of a package
```

## 4. Remove

Remove with the method you installed with. Every package's page on the
[package site](https://openqnx.github.io/oss/) shows all three for that
package, with its exact file and SHA-256.

**A. apk** removes the package and every dependency nothing else needs (one
you added yourself, like `zstd` above, stays until you `apk del` it):

```sh
qnx# apk del curl                                         # brotli c-ares nghttp2 openssl zlib go with it
qnx# apk del zstd
```

**B-1. oss-get** deletes the files it listed when it installed the package.
The dependencies stay; `oss-get remove` refuses a package another installed
one still needs, so remove the dependents first:

```sh
qnx# oss-get remove curl
qnx# oss-get remove brotli c-ares nghttp2 openssl zlib zstd   # its dependencies, if nothing else needs them
qnx# oss-get installed                                    # what is left
```

**B-2. By hand**: delete exactly the files in the list saved at install
(2B), dependents first. Leave out a dependency another installed package
still needs:

```sh
qnx# cd /data/oss && for p in \
                                 curl brotli c-ares nghttp2 openssl zlib zstd; do
       [ -f var/lib/manual/$p.list ] || continue
       while read -r f; do rm -f "$f"; done < var/lib/manual/$p.list
       rm var/lib/manual/$p.list && echo "removed $p"
     done
```

Packages without a saved list are skipped; for zstd alone:
`for p in zstd`. Empty directories stay. A `-dev`
package (headers, pkg-config/CMake files, static libraries) is removed the
same way, before the package it belongs to.

## Which package

- [Package site](https://openqnx.github.io/oss/): every package with its
  install and remove commands (apk, oss-get, by hand), dependencies and test result.
- [docs/target-guide.md](docs/target-guide.md): all components by kind
  (standalone first, then dependent).
- To build a component yourself from upstream instead: `ports/<name>/README.md`.

| Problem | Fix |
|---|---|
| `curl: (60) SSL certificate problem` | `export SSL_CERT_FILE=...` (step 1) |
| `apk add` says "1 error", `….trigger: exited with error 127` | a target set up before 2026-11-03: its apk lacks `--force-no-chroot` (glib and shared-mime-info now compile schemas and the MIME database with apk triggers). Run `apk-setup` again, or `sed -i 's#--root /data/oss#--root /data/oss --force-no-chroot#' /data/oss/bin/apk; apk fix` |
| `... .so.1 not found` | the QNX run-time libraries (step 1), and `LD_LIBRARY_PATH` |
| a program cannot find its data | `/usr/local` must point to `/data/oss/usr/local` |
| `No space left on device` | `apk del` what you tested, or make `/data` larger (`--data-size`) |
