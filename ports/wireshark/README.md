# wireshark 5.0.1

> Wireshark command line tools: tshark, dumpcap, editcap, mergecap, capinfos, text2pcap and the dissector libraries

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://www.wireshark.org/download/src/all-versions/wireshark-5.0.1.tar.xz |
| SHA-256 | `5be0b0432a0d9db9a178d71ac3f58b7fc6b53471bfcbdd18be93d4caf79aa251` |
| Build system | CMake |
| QNX patches | 4 |
| Build dependencies | [`glib`](../glib/) [`libgcrypt`](../libgcrypt/) [`c-ares`](../c-ares/) [`pcre2`](../pcre2/) [`libxml2`](../libxml2/) [`speexdsp`](../speexdsp/) [`libpcap`](../libpcap/) [`zlib`](../zlib/) [`zstd`](../zstd/) [`lz4`](../lz4/) [`snappy`](../snappy/) [`brotli`](../brotli/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`xxhash`](../xxhash/) [`lua`](../lua/) [`gnutls`](../gnutls/) [`libssh`](../libssh/) |
| Run-time dependencies | [`brotli`](../brotli/) [`c-ares`](../c-ares/) [`glib`](../glib/) [`gnutls`](../gnutls/) [`libgcrypt`](../libgcrypt/) [`libpcap`](../libpcap/) [`libssh`](../libssh/) [`libxml2`](../libxml2/) [`lua`](../lua/) [`lz4`](../lz4/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`pcre2`](../pcre2/) [`snappy`](../snappy/) [`speexdsp`](../speexdsp/) [`xxhash`](../xxhash/) [`zlib`](../zlib/) [`zstd`](../zstd/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_wireshark`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `wireshark` (programs, shared libraries, run-time data) and `wireshark-dev` (headers, pkg-config/CMake files, static libraries; needs `wireshark`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`wireshark`](https://openqnx.github.io/oss/package/x86_64/wireshark.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/wireshark.html)) · [`wireshark-dev`](https://openqnx.github.io/oss/package/x86_64/wireshark-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/wireshark-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add wireshark` (dependencies come along); one version: `apk add wireshark=<version>` | `apk del wireshark` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install wireshark` (dependencies first) | `oss-get remove wireshark` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`wireshark-dev` the same way, by its own name (`apk add wireshark-dev`, `oss-get install wireshark-dev`, by hand with its own file and list `wireshark-dev.list`); remove it before `wireshark`, which it needs.

```sh
# on the QNX target, as root
apk add wireshark wireshark-dev
apk add qnx-test-wireshark && /usr/local/bin/qnx-port-tests/test_wireshark    # its on-target test, from tests-8.0.6-<arch>-s-z
apk del wireshark wireshark-dev qnx-test-wireshark
```

By hand (B-2), from the release `packages-8.0.6-<arch>-s-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-s-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/wireshark.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/wireshark.list
rm var/lib/manual/wireshark.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild wireshark` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (36 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild glib libgcrypt c-ares pcre2 libxml2 speexdsp libpcap zlib zstd lz4 snappy brotli nghttp2 nghttp3 xxhash lua gnutls libssh
```

<details><summary>Full build chain (36)</summary>

[`brotli`](../brotli/) [`bzip2`](../bzip2/) [`c-ares`](../c-ares/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`glib`](../glib/) [`gmp`](../gmp/) [`gnutls`](../gnutls/) [`libffi`](../libffi/) [`libgcrypt`](../libgcrypt/) [`libgpg-error`](../libgpg-error/) [`libiconv`](../libiconv/) [`libidn2`](../libidn2/) [`libpcap`](../libpcap/) [`libssh`](../libssh/) [`libtasn1`](../libtasn1/) [`libunistring`](../libunistring/) [`libxml2`](../libxml2/) [`lua`](../lua/) [`lz4`](../lz4/) [`ncurses`](../ncurses/) [`nettle`](../nettle/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`openssl`](../openssl/) [`pcre2`](../pcre2/) [`python3`](../python3/) [`readline`](../readline/) [`snappy`](../snappy/) [`speexdsp`](../speexdsp/) [`sqlite`](../sqlite/) [`xxhash`](../xxhash/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
URL=https://www.wireshark.org/download/src/all-versions/wireshark-5.0.1.tar.xz
mkdir -p dist src/wireshark
curl -fL -o dist/$(basename $URL) $URL
echo "5be0b0432a0d9db9a178d71ac3f58b7fc6b53471bfcbdd18be93d4caf79aa251  dist/$(basename $URL)" | sha256sum -c -
tar xf dist/$(basename $URL) -C src/wireshark --strip-components=1
```

### 3. Apply the QNX patches

4 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/wireshark < ports/wireshark/patches/0001-lemon-template-for-cross-builds.patch
patch -p1 -d src/wireshark < ports/wireshark/patches/0002-config-header-have-sys-select-h.patch
patch -p1 -d src/wireshark < ports/wireshark/patches/0003-busmaster-msg-t-on-qnx.patch
patch -p1 -d src/wireshark < ports/wireshark/patches/0004-sa-restart-on-qnx.patch
```

**[`0001-lemon-template-for-cross-builds.patch`](patches/0001-lemon-template-for-cross-builds.patch)** — Let a cross build name its own lemon and parser template.

> The parsers are generated by lemon, which has to run on the build machine.
> In a cross build the bundled tools/lemon is compiled for the target (QNX)
> and cannot be run; the only alternative was a system lemon with its
> template at the fixed path /usr/share/lemon/lempar.c. Add LEMON_TEMPLATE,
> so that a build can compile the bundled lemon.c for the build machine first
> and pass it as LEMON_EXECUTABLE together with the bundled lempar.c. The
> default stays /usr/share/lemon/lempar.c.

Touches: `cmake/modules/UseLemon.cmake` · Upstream status: Pending

**[`0002-config-header-have-sys-select-h.patch`](patches/0002-config-header-have-sys-select-h.patch)** — Put HAVE_SYS_SELECT_H in the configuration header

> ConfigureChecks.cmake looks for <sys/select.h>, and wsutil/ws_pipe.c
> includes it under HAVE_SYS_SELECT_H, but cmakeconfig.h.in has no line for
> the macro: it is never defined. Where no other header happens to bring
> fd_set, struct timeval and select() along -- QNX -- ws_pipe.c does not
> compile ("unknown type name 'fd_set'").

Touches: `cmakeconfig.h.in` · Upstream status: Pending

**[`0003-busmaster-msg-t-on-qnx.patch`](patches/0003-busmaster-msg-t-on-qnx.patch)** — busmaster: the name msg_t is taken on QNX

> QNX's <sys/types.h> defines msg_t (an integer type of its message
> passing), so the msg_t structure of the BUSMASTER log reader is a
> conflicting declaration and the reader, its parser and its scanner do not
> compile. On QNX the structure is named busmaster_msg_t through a macro in
> the reader's private header.

Touches: `wiretap/busmaster_priv.h` · Upstream status: QNX-specific

**[`0004-sa-restart-on-qnx.patch`](patches/0004-sa-restart-on-qnx.patch)** — tshark, dumpcap: SA_RESTART on QNX

> QNX 8.0 does not implement SA_RESTART; its <signal.h> leaves the name
> undefined, and the signal handler setup of tshark and dumpcap does not
> compile. Define it as 0 there: no restart is requested, which is what QNX
> does anyway.

Touches: `tshark.c`, `dumpcap.c` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/wireshark; B=build/$QNX_ARCH/wireshark; mkdir -p $B
```

```bash
do_configure() {
  mkdir -p "$B/host-tools" || return 1
  env -u CC -u CFLAGS -u CPPFLAGS -u LDFLAGS -u LIBS gcc -O1 -w -o "$B/host-tools/lemon" "$S/tools/lemon/lemon.c" || return 1
  cmake -S "$S" -B "$B" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -DBUILD_TESTING=OFF \
    -DLEMON_EXECUTABLE="$B/host-tools/lemon" -DLEMON_TEMPLATE="$S/tools/lemon/lempar.c" \
    "${CMAKE_ARGS_EXTRA[@]}"
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- wireshark: the command line programs of the Wireshark network protocol analyzer -- tshark (capture and dissect, with display filters and Lua), dumpcap (capture to pcap/pcapng), editcap, mergecap, reordercap, capinfos, captype, text2pcap, randpkt, rawshark and sharkd -- with libwireshark (the dissectors), libwiretap (capture file formats) and libwsutil. The Qt programs (wireshark, stratoshark) are not built.
- Required: glib, libgcrypt, c-ares (name resolution), pcre2, libxml2; speexdsp (sharkd's audio resampler). libpcap: capturing (BPF on QNX; needs root). Decompression of capture files and protocol payloads: zlib, zstd, lz4, snappy, brotli; nghttp2/nghttp3: HTTP/2 and HTTP/3 header decompression; xxhash; lua: Lua dissectors and taps; gnutls: TLS decryption with an RSA private key; libssh: the sshdump, ciscodump and wifidump remote-capture programs (extcap).
- Every optional library is switched on or off by name: left alone, the build takes whatever it finds in the staging tree. Off because the library is not ported or is Linux-only: libsmi, minizip, MaxMind DB (mmdbresolve), the RTP player codecs (SBC, SpanDSP, bcg729, AMR, iLBC, Opus -- used by the Qt program), libcap, libnl, libsinsp, systemd journal; cpuinfo has no QNX backend; zlib is used, not zlib-ng. Kerberos (decrypting Kerberos traffic with a keytab) is off. Not built: androiddump (needs adb), dpauxmon (Linux netlink), the idl2wrs developer tools, dftest.
- lemon, the parser generator of the display filter and protocol grammars, runs during the build: the bundled tools/lemon is compiled for the build machine first and handed to CMake with its template (patches/0001), since the build itself would compile it for QNX. The rest is the standard CMake configuration of this workspace.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH wireshark`.

### 5. What it installs

384 files under `/usr/local`: 9 shared-library entries, 11 programs.

```
/usr/local/lib/libwireshark.so
/usr/local/lib/libwireshark.so.20
/usr/local/lib/libwireshark.so.20.0.1
/usr/local/lib/libwiretap.so
/usr/local/lib/libwiretap.so.17
/usr/local/lib/libwiretap.so.17.0.1
/usr/local/lib/libwsutil.so
/usr/local/lib/libwsutil.so.18
/usr/local/lib/libwsutil.so.18.0.1
/usr/local/bin/capinfos
/usr/local/bin/captype
/usr/local/bin/dumpcap
/usr/local/bin/editcap
/usr/local/bin/mergecap
/usr/local/bin/randpkt
/usr/local/bin/rawshark
...
```

The complete list is `stage/<arch>/.manifest/wireshark` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa wireshark
ls dists/8.0/*/ | grep '^wireshark-'
```

This writes `wireshark-<ver>-r0.tar.gz` (run time) and `wireshark-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add wireshark
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/wireshark-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/wireshark-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_wireshark`](../../tests/src/) links wireshark the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-wireshark`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-s-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-wireshark
/usr/local/bin/qnx-port-tests/test_wireshark
```

```
== wireshark ==
  ok   ...
PASS wireshark
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_wireshark` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_wireshark`](../../tests/src/) -- a program linked against wireshark the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - capture file written: 360 bytes, 4 records
   - tshark --version: $(grep
   - tshark -h: the usage text (… lines)
   - tshark -r: 4 frames
   - summary line of frame 1: 192.0.2.1 -> 192.0.2.53 DNS Standard query 0x1234 A www.example.test
   - summary line of frame 4: Echo (ping) request
   - per frame: protocol stack, source, destination, length
   - time stamps: 1700000000.000000 ... 1700000002.500000, relative 0.001 and 2.5 s
   - frame 1: eth 02:00:00:00:00:01 -> 02:00:00:00:00:02, TTL 64, IP id 0x0001
   - DNS: id 0x1234, www.example.test, answer 192.0.2.80 TTL 3600, response to frame 1
   - TCP: 50000 -> 80, sequence 1000, flags 0x0002 (SYN), window 8192
   - ICMP: type 8 code 0, id 1, sequence 7, data \
   - UDP: 40000 -> 53, length 42
   - filter \
   - a display filter with a syntax error is refused (exit …): …
   - a file that is not there: error, exit …
   - checksum validation: 4 good IP header checksums, no bad IP, UDP or TCP checksum
   - one changed byte: frame 1 (www.example.tesu) has a bad UDP checksum
   - -T json: \
   - -T pdml: <proto name=\
   - -x: hex dump of frame 4 with \
   - -V: \
   - -z io,phs: eth frames:4 bytes:272, dns frames:2 bytes:168, tcp frames:1 bytes:54
   - -z conv,ip: the two IPv4 conversations
   - -c 2: stops after 2 frames
   - ... and 17 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wireshark 5.0.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/wireshark-5.0.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wireshark 5.0.1-r1 | ✅ PASS | 2027-01-02 | [log](../../tests/logs/8.0.6/aarch64le/wireshark-5.0.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wireshark 5.0.1-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/wireshark-5.0.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | wireshark 5.0.1-r1 | ✅ PASS | 2027-01-01 | [log](../../tests/logs/8.0.6/x86_64/wireshark-5.0.1-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **5.0.1**. Every version stays available: packages in `dists/8.0/<arch>/` (`apk add wireshark=<version>`), sources in `ported/wireshark/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates wireshark`; port one with `scripts/port-update wireshark`.

<details><summary>recipe.sh</summary>

```bash
# wireshark: the command line programs of the Wireshark network protocol
# analyzer -- tshark (capture and dissect, with display filters and Lua),
# dumpcap (capture to pcap/pcapng), editcap, mergecap, reordercap, capinfos,
# captype, text2pcap, randpkt, rawshark and sharkd -- with libwireshark (the
# dissectors), libwiretap (capture file formats) and libwsutil.
# The Qt programs (wireshark, stratoshark) are not built.
VERSION=5.0.1
TARBALL=https://www.wireshark.org/download/src/all-versions/wireshark-5.0.1.tar.xz
SHA256=5be0b0432a0d9db9a178d71ac3f58b7fc6b53471bfcbdd18be93d4caf79aa251
# Required: glib, libgcrypt, c-ares (name resolution), pcre2, libxml2;
# speexdsp (sharkd's audio resampler). libpcap: capturing (BPF on QNX; needs
# root). Decompression of capture files and protocol payloads: zlib, zstd,
# lz4, snappy, brotli; nghttp2/nghttp3: HTTP/2 and HTTP/3 header
# decompression; xxhash; lua: Lua dissectors and taps; gnutls: TLS
# decryption with an RSA private key; libssh: the sshdump, ciscodump and
# wifidump remote-capture programs (extcap).
DEPS="glib libgcrypt c-ares pcre2 libxml2 speexdsp libpcap zlib zstd lz4 snappy brotli nghttp2 nghttp3 xxhash lua gnutls libssh"
# Every optional library is switched on or off by name: left alone, the
# build takes whatever it finds in the staging tree.
# Off because the library is not ported or is Linux-only: libsmi, minizip,
# MaxMind DB (mmdbresolve), the RTP player codecs (SBC, SpanDSP, bcg729,
# AMR, iLBC, Opus -- used by the Qt program), libcap, libnl, libsinsp,
# systemd journal; cpuinfo has no QNX backend; zlib is used, not zlib-ng.
# Kerberos (decrypting Kerberos traffic with a keytab) is off.
# Not built: androiddump (needs adb), dpauxmon (Linux netlink), the
# idl2wrs developer tools, dftest.
CMAKE_ARGS_EXTRA=(
  -DBUILD_wireshark=OFF -DBUILD_stratoshark=OFF -DBUILD_strato=OFF
  -DBUILD_tshark=ON -DBUILD_dumpcap=ON -DBUILD_editcap=ON -DBUILD_capinfos=ON
  -DBUILD_mergecap=ON -DBUILD_reordercap=ON -DBUILD_captype=ON -DBUILD_text2pcap=ON
  -DBUILD_randpkt=ON -DBUILD_rawshark=ON -DBUILD_sharkd=ON
  -DBUILD_dftest=OFF -DBUILD_dcerpcidl2wrs=OFF -DBUILD_corbaidl2wrs=OFF -DBUILD_fuzzshark=OFF
  -DBUILD_androiddump=OFF -DBUILD_dpauxmon=OFF -DBUILD_sdjournal=OFF -DBUILD_etwdump=OFF
  -DBUILD_sshdump=ON -DBUILD_ciscodump=ON -DBUILD_wifidump=ON -DBUILD_udpdump=ON -DBUILD_randpktdump=ON
  -DBUILD_mmdbresolve=OFF
  -DENABLE_PCAP=ON -DENABLE_PLUGINS=ON
  -DENABLE_ZLIB=ON -DENABLE_ZLIBNG=OFF -DENABLE_ZSTD=ON -DENABLE_LZ4=ON
  -DENABLE_SNAPPY=ON -DENABLE_BROTLI=ON -DENABLE_NGHTTP2=ON -DENABLE_NGHTTP3=ON
  -DENABLE_XXHASH=ON -DENABLE_LUA=ON -DENABLE_GNUTLS=ON
  -DENABLE_PKCS11=OFF -DENABLE_KERBEROS=OFF
  -DENABLE_SMI=OFF -DENABLE_MINIZIP=OFF -DENABLE_MINIZIPNG=OFF
  -DENABLE_SBC=OFF -DENABLE_SPANDSP=OFF -DENABLE_BCG729=OFF -DENABLE_AMRNB=OFF
  -DENABLE_AMRWB=OFF -DENABLE_ILBC=OFF -DENABLE_OPUS=OFF
  -DENABLE_CAP=OFF -DENABLE_NETLINK=OFF -DENABLE_SINSP=OFF -DENABLE_CPUINFO=OFF
  -DENABLE_SOFTWARE_UPDATE=OFF -DENABLE_CCACHE=OFF -DENABLE_WERROR=OFF )
# lemon, the parser generator of the display filter and protocol grammars,
# runs during the build: the bundled tools/lemon is compiled for the build
# machine first and handed to CMake with its template (patches/0001), since
# the build itself would compile it for QNX. The rest is the standard CMake
# configuration of this workspace.
do_configure() {
  mkdir -p "$B/host-tools" || return 1
  env -u CC -u CFLAGS -u CPPFLAGS -u LDFLAGS -u LIBS gcc -O1 -w -o "$B/host-tools/lemon" "$S/tools/lemon/lemon.c" || return 1
  cmake -S "$S" -B "$B" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -DBUILD_TESTING=OFF \
    -DLEMON_EXECUTABLE="$B/host-tools/lemon" -DLEMON_TEMPLATE="$S/tools/lemon/lempar.c" \
    "${CMAKE_ARGS_EXTRA[@]}"
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
