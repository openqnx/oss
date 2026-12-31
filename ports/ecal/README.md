# ecal 6.1.2

> Publish/subscribe and client/server middleware with shared memory, UDP and TCP transport (eCAL core and command line tools)

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/eclipse-ecal/ecal.git (tag `v6.1.2`) |
| Build system | custom (see recipe) |
| QNX patches | 10 |
| Build dependencies | [`protobuf`](../protobuf/) [`abseil`](../abseil/) [`asio`](../asio/) [`spdlog`](../spdlog/) [`fmt`](../fmt/) [`tinyxml2`](../tinyxml2/) [`yaml-cpp`](../yaml-cpp/) [`hdf5`](../hdf5/) [`zlib`](../zlib/) [`libaec`](../libaec/) [`curl`](../curl/) |
| Run-time dependencies | [`abseil`](../abseil/) [`curl`](../curl/) [`fmt`](../fmt/) [`hdf5`](../hdf5/) [`libaec`](../libaec/) [`protobuf`](../protobuf/) [`spdlog`](../spdlog/) [`tinyxml2`](../tinyxml2/) [`yaml-cpp`](../yaml-cpp/) [`zlib`](../zlib/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_ecal`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `ecal` (programs, shared libraries, run-time data) and `ecal-dev` (headers, pkg-config/CMake files, static libraries; needs `ecal`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`ecal`](https://openqnx.github.io/oss/package/x86_64/ecal.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ecal.html)) · [`ecal-dev`](https://openqnx.github.io/oss/package/x86_64/ecal-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/ecal-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add ecal` (dependencies come along); one version: `apk add ecal=<version>` | `apk del ecal` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install ecal` (dependencies first) | `oss-get remove ecal` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`ecal-dev` the same way, by its own name (`apk add ecal-dev`, `oss-get install ecal-dev`, by hand with its own file and list `ecal-dev.list`); remove it before `ecal`, which it needs.

```sh
# on the QNX target, as root
apk add ecal ecal-dev
apk add qnx-test-ecal && /usr/local/bin/qnx-port-tests/test_ecal    # its on-target test, from tests-8.0.6-<arch>
apk del ecal ecal-dev qnx-test-ecal
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/ecal.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/ecal.list
rm var/lib/manual/ecal.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild ecal` performs exactly the same steps (2–5) in one command.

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
./scripts/qnxbuild protobuf abseil asio spdlog fmt tinyxml2 yaml-cpp hdf5 zlib libaec curl
```

<details><summary>Full build chain (18)</summary>

[`abseil`](../abseil/) [`asio`](../asio/) [`brotli`](../brotli/) [`c-ares`](../c-ares/) [`curl`](../curl/) [`fmt`](../fmt/) [`hdf5`](../hdf5/) [`libaec`](../libaec/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`openssl`](../openssl/) [`protobuf`](../protobuf/) [`spdlog`](../spdlog/) [`tinyxml2`](../tinyxml2/) [`yaml-cpp`](../yaml-cpp/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v6.1.2 --recurse-submodules --shallow-submodules \
    https://github.com/eclipse-ecal/ecal.git src/ecal
```

### 3. Apply the QNX patches

10 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/ecal < ports/ecal/patches/0001-qnx-process-name-and-arguments.patch
patch -p1 -d src/ecal < ports/ecal/patches/0002-recycle-make-shared-overload.patch
patch -p1 -d src/ecal < ports/ecal/patches/0003-protobuf-string-view-descriptor-names.patch
patch -p1 -d src/ecal < ports/ecal/patches/0004-ecalhdf5-qnx-no-dirent-d-type.patch
patch -p1 -d src/ecal < ports/ecal/patches/0005-qnx-no-machine-monitoring-agent.patch
patch -p1 -d src/ecal < ports/ecal/patches/0006-qnx-local-mode-multicast-on-loopback.patch
patch -p1 -d src/ecal < ports/ecal/patches/0007-qnx-lock-file-for-shared-memory-init.patch
patch -p1 -d src/ecal < ports/ecal/patches/0008-qnx-load-time-sync-modules.patch
patch -p1 -d src/ecal < ports/ecal/patches/0009-qnx-service-dual-stack-socket.patch
patch -p1 -d src/ecal < ports/ecal/patches/0010-qnx-udp-receive-buffer-limit.patch
```

**[`0001-qnx-process-name-and-arguments.patch`](patches/0001-qnx-process-name-and-arguments.patch)** — ecal core: process name and arguments on QNX

> eCAL::Process::GetProcessName() and GetProcessParameter() are left empty
> for QNX upstream ("TODO"), so every QNX process shows up without a name
> and command line in the monitoring and registration data (ecal_mon_cli,
> ecal_sys). QNX's process file system gives both: /proc/self/exefile holds
> the path of the executable and /proc/self/cmdline the arguments, each
> ended by a null byte.

Touches: `ecal/core/src/ecal_process.cpp` · Upstream status: QNX-specific

**[`0002-recycle-make-shared-overload.patch`](patches/0002-recycle-make-shared-overload.patch)** — recycle: do not take the address of std::make_shared

> shared_pool's default constructor passes std::make_shared<value_type> as
> the allocation function. With libc++ (the C++ library of QNX) that name is
> an overload set (the array forms are templates of the same name), so the
> conversion to std::function fails: "no matching function for call to
> std::function<...>::function(<unresolved overloaded function type>)".
> ecaludp and tcp_pubsub, which are part of the eCAL core library, use this
> constructor. A lambda that calls std::make_shared<value_type>() is passed
> instead.

Touches: `thirdparty/recycle/recycle/src/recycle/shared_pool.hpp` · Upstream status: Pending

**[`0003-protobuf-string-view-descriptor-names.patch`](patches/0003-protobuf-string-view-descriptor-names.patch)** — protobuf serialization: descriptor names are string_view since protobuf 30

> Since protobuf 30 the name accessors of the descriptor classes
> (Descriptor::name(), full_name(), FileDescriptor::name(),
> Message::GetTypeName(), ...) return a string_view instead of a
> const std::string&. eCAL 6.1.1 passes them to functions and structures
> that take std::string, which no longer converts implicitly: the dynamic
> protobuf decoder, the protobuf service server and client helpers and with
> them ecal_mon_cli, ecal_play, ecal_rec and ecal_sys do not compile against
> protobuf 37.
>
> This is the source part of the upstream change that made eCAL build with
> protobuf 36 (commit d0e3807, "Update protobuf to v36.2 and add abseil,
> build with C++17", after 6.1.1): explicit std::string() conversions. It
> builds with older protobuf as well.

Touches: `serialization/protobuf/protobuf/include/ecal/msg/protobuf/client_protobuf_utils.h`, `serialization/protobuf/protobuf/include/ecal/msg/protobuf/ecal_proto_hlp.h`, `serialization/protobuf/protobuf/include/ecal/msg/protobuf/server.h`, `serialization/protobuf/protobuf/src/ecal_proto_decoder.cpp` · Upstream status: Backport

**[`0004-ecalhdf5-qnx-no-dirent-d-type.patch`](patches/0004-ecalhdf5-qnx-no-dirent-d-type.patch)** — ecalhdf5: find directories with stat() on QNX

> The measurement directory reader walks a directory tree with readdir()
> and tells directories from files by dirent's d_type, a BSD/Linux member
> that QNX's struct dirent does not have ("'struct dirent' has no member
> named 'd_type'"). On QNX each entry is examined with stat() instead.

Touches: `contrib/ecalhdf5/src/eh5_meas_dir.cpp` · Upstream status: QNX-specific

**[`0005-qnx-no-machine-monitoring-agent.patch`](patches/0005-qnx-no-machine-monitoring-agent.patch)** — Do not build the machine monitoring agent (ecal_mma) on QNX

> ecal_mma collects CPU, memory, disk and network figures; apart from the
> Windows implementation there is only one for Linux, which includes
> <sys/sysinfo.h> and reads the Linux /proc files (/proc/uptime,
> /proc/meminfo, /proc/net/dev, /proc/diskstats). QNX has neither. The directory is already
> skipped on macOS for the same reason; QNX is skipped with it. The other
> programs do not depend on it.

Touches: `CMakeLists.txt` · Upstream status: QNX-specific

**[`0006-qnx-local-mode-multicast-on-loopback.patch`](patches/0006-qnx-local-mode-multicast-on-loopback.patch)** — Local communication mode on QNX: multicast on the loopback interface

> In its default "local" mode eCAL sends the registration (and the UDP
> payload and log messages) to the loopback broadcast address
> 127.255.255.255. QNX's loopback interface is not a broadcast interface:
> the send fails with EADDRNOTAVAIL ("Can't assign requested address"), so
> publishers and subscribers on one machine never found each other. On QNX
> the local mode uses the multicast group 239.0.0.1 joined on, and sent
> through, the loopback interface: every process of the machine receives
> it, and nothing leaves the machine.
>
> Two more differences of the BSD sockets: several receivers can bind one
> port on the wildcard address only with SO_REUSEPORT, and the send buffer
> (9216 bytes by default) limits the size of a datagram, while eCAL sends up
> to 64 KiB in one.

Touches: `ecal/core/src/io/udp/ecal_udp_sample_receiver_asio.cpp`, `ecal/core/src/io/udp/ecal_udp_sample_sender.cpp`, `ecal/core/src/io/udp/qnx/loopback_multicast.h` · Upstream status: QNX-specific

**[`0007-qnx-lock-file-for-shared-memory-init.patch`](patches/0007-qnx-lock-file-for-shared-memory-init.patch)** — Why: eCAL's named mutexes and events live in shared memory objects and are

> initialised under flock() on the object itself. QNX has no file locks on
> shared memory objects (flock() and fcntl(F_SETLKW) give ENOSYS), so no mutex
> and no event could be created, the shared memory transport failed
> ("CSyncMemoryFile::Create FAILED") and publishing crashed. Take the lock on
> one file in /tmp, where QNX has flock(); it is held for the short
> initialisation only.

Touches: `ecal/core/src/io/shm/linux/posix_shm_region.cpp`

**[`0008-qnx-load-time-sync-modules.patch`](patches/0008-qnx-load-time-sync-modules.patch)** — Why: the time synchronisation modules (libecaltime-localtime.so and the

> others) are found and loaded only in the Linux and macOS branches, so on QNX
> every start said "Could not load eCAL time sync module ecaltime-localtime"
> and eCAL ran without its configured clock. QNX has the same dlopen()/dlsym()
> and file names as Linux.

Touches: `ecal/core/src/time/ecal_timegate.cpp`

**[`0009-qnx-service-dual-stack-socket.patch`](patches/0009-qnx-service-dual-stack-socket.patch)** — service: let the server's IPv6 socket accept IPv4 connections on QNX.

> The service server listens on one IPv6 socket and relies on it to take IPv4
> connections as well. On QNX IPV6_V6ONLY is on by default, so a client that
> resolved the host name to an IPv4 address got "Connection refused" and no
> service call ever worked. Switch the option off before bind().

Touches: `ecal/service/ecal_service/src/server_impl.cpp` · Upstream status: Pending

**[`0010-qnx-udp-receive-buffer-limit.patch`](patches/0010-qnx-udp-receive-buffer-limit.patch)** — udp: take the largest receive buffer QNX allows

> eCAL asks for a 5 MiB receive buffer. Linux reduces such a request to its
> limit; QNX refuses it (ENOBUFS above kern.ipc.maxsockbuf, 2 MiB by default),
> and the socket stayed at its 42 KB default. A sample of 1 MiB arrives as a
> burst of datagrams, so on a slow or busy target part of it was dropped and
> the sample lost. Halve the request until it is accepted (1.25 MiB with the
> defaults).

Touches: `ecal/core/src/io/udp/ecal_udp_sample_receiver_asio.cpp` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/ecal; B=build/$QNX_ARCH/ecal; mkdir -p $B
```

```bash
do_configure() {
  local protoc="$BUILD_DIR/host/protobuf/protoc" off="" n
  [ -x "$protoc" ] || { echo "host protoc missing: build ports/protobuf first"; return 1; }
  mkdir -p "$B" && echo 'string(APPEND CMAKE_EXE_LINKER_FLAGS " -labsl_hash")' > "$B/link-absl-hash.cmake" || return 1
  for n in ASIO PROTOBUF SPDLOG TINYXML2 YAML-CPP HDF5 CURL GTEST BENCHMARK QWT FTXUI NANOBIND UDPCAP TSL-ROBIN-MAP; do
    off="$off -DECAL_THIRDPARTY_BUILD_$n=OFF"
  done
  # shellcheck disable=SC2086
  cmake -S "$S" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DCMAKE_PROJECT_TOP_LEVEL_INCLUDES="$S/cmake/submodule_dependencies.cmake" $off \
    -DProtobuf_PROTOC_EXECUTABLE="$protoc" \
    -DECAL_USE_QT=OFF -DECAL_USE_FTXUI=OFF -DECAL_USE_HDF5=ON -DECAL_USE_CURL=ON \
    -DECAL_BUILD_APPS=ON -DECAL_BUILD_SAMPLES=OFF -DECAL_BUILD_TESTS=OFF -DECAL_BUILD_DOCS=OFF \
    -DECAL_BUILD_PY_BINDING=OFF -DECAL_BUILD_CSHARP_BINDING=OFF -DECAL_BUILD_C_BINDING=ON \
    -DECAL_BUILD_TIMEPLUGINS=ON -DECAL_INSTALL_SAMPLE_SOURCES=OFF -DCMAKE_CXX_STANDARD=17 \
    -DCMAKE_PROJECT_eCAL_INCLUDE="$B/link-absl-hash.cmake"
}
```

```bash
do_build()   { cmake --build "$B" -j"$(nproc)"; }
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  install -d "$STAGE$PREFIX/share/doc/ecal"
  install -m644 "$S/LICENSE.txt" "$S/NOTICE.md" "$S/README.md" "$STAGE$PREFIX/share/doc/ecal/" || return 1
  # the licences of the libraries built in: their text has to go with the binaries
  local m l
  for m in $ECAL_SUBMODULES; do
    for l in "$S/$m"/LICENSE* "$S/$m"/COPYING; do
      [ -f "$l" ] || continue
      install -m644 "$l" "$STAGE$PREFIX/share/doc/ecal/$(basename "$m")-$(basename "$l")" || return 1
    done
  done
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- eCAL (enhanced Communication Abstraction Layer): publish/subscribe and client/server middleware for processes on one machine and across a network -- shared memory between local processes, UDP multicast and TCP between machines, brokerless discovery -- with the recording, replay and monitoring programs. Upstream knows QNX (ECAL_OS_QNX: the POSIX code paths, libsocket). Built: the core library (C++ and C bindings), the serialization headers (protobuf, string), the HDF5 measurement library, the time plugins and the command line programs (ecal_mon_cli, ecal_sys, ecal_sys_client, ecal_play, ecal_rec, ecal_rec_client, ecal_meas_cutter, ecal_config, ecal_stop, and ecal_process_stub, the helper that starts processes). Not built: the Qt programs (monitor, recorder, player, sys GUIs), the FTXUI terminal monitor (ecal_mon_tui), the Python and C# bindings, the samples, and the machine monitoring agent ecal_mma (Linux /proc and Windows only, patches/0005). Third-party code: protobuf, asio, spdlog, tinyxml2, yaml-cpp, HDF5 and curl come from their ports; the small libraries eCAL carries as submodules and that have no port of their own are built with it (tclap, termcolor, recycle and protozero are header-only; tcp_pubsub, ecaludp and fineftp-server are linked statically). On the target the machine's own name has to resolve (a line "127.0.0.1 <hostname>" in /etc/hosts, or DNS): service clients look their server up by host name.
- zlib, libaec: the recording programs link the libraries of HDF5's filters (deflate, SZIP) directly.
- The core library loads its time plugins by the unversioned name, so those two links belong in the package itself and not in ecal-dev.
- Only the submodules that are built here (the others are whole copies of protobuf, HDF5, curl, Qwt, ...).
- CMAKE_CXX_STANDARD=17: protobuf and abseil need C++17 and must be used with the standard they were built with (eCAL 6.1 asks for C++14 only). BUILD_SHARED_LIBS is left at upstream's default: libecal_core and libecal_core_c are shared libraries either way, the helper libraries (ecal_utils, the protobuf message libraries, fineftp-server, ...) are static and linked into them and into the programs. -labsl_hash for the programs: eCAL finds protobuf through CMake's FindProtobuf module, which names libprotobuf alone; protobuf's headers use Abseil's hash functions inline, so a program that hashes a protobuf map key itself (ecal_play, ecal_rec_client) needs libabsl_hash on its own link line ("DSO missing from command line"). It is appended to the toolchain's flags for executables by a file included from project().

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH ecal`.

### 5. What it installs

218 files under `/usr/local`: 21 shared-library entries, 20 programs, 143 headers.

```
/usr/local/lib/libecal_app_pb.so
/usr/local/lib/libecal_app_pb.so.6
/usr/local/lib/libecal_app_pb.so.6.1.2
/usr/local/lib/libecal_core.so
/usr/local/lib/libecal_core.so.6
/usr/local/lib/libecal_core.so.6.1.2
/usr/local/lib/libecal_core_c.so
/usr/local/lib/libecal_core_c.so.6
/usr/local/lib/libecal_core_c.so.6.1.2
/usr/local/lib/libecal_core_pb.so
/usr/local/lib/libecal_core_pb.so.6
/usr/local/lib/libecal_core_pb.so.6.1.2
/usr/local/lib/libecal_ecaltime_pb.so
/usr/local/lib/libecal_ecaltime_pb.so.6
/usr/local/lib/libecal_ecaltime_pb.so.6.1.2
/usr/local/lib/libecaltime-localtime.so
...
```

The complete list is `stage/<arch>/.manifest/ecal` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa ecal
ls dists/8.0/*/ | grep '^ecal-'
```

This writes `ecal-<ver>-r0.tar.gz` (run time) and `ecal-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add ecal
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/ecal-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/ecal-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_ecal`](../../tests/src/) links ecal the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-ecal`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-ecal
/usr/local/bin/qnx-port-tests/test_ecal
```

```
== ecal ==
  ok   ...
PASS ecal
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_ecal` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_ecal`](../../tests/src/) -- a program linked against ecal the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - version 6.1.2
   - not initialised at the start
   - Initialize(): initialised and Ok()
   - the process knows its unit name, process id and host name
   - communication mode: local
   - publisher and subscribers are created on the topic
   - they find each other (registration on the loopback interface)
   - a 16 byte sample arrives
   - four samples sent, four received
   - 16 bytes, an empty payload and a string arrive unchanged and in order
   - 1 MiB arrives unchanged
   - the send clock counts the samples
   - the callback gets the topic name and the data type (blob, raw)
   - registration queries: one publisher and two subscribers of the topic, with its data type
   - a server with two methods and a client of the service
   - client and server connect
   - echo: one response, executed, the request text back
   - reverse: \"fedcba\" and the method's return state 7
   - echo of a 200000 byte request
   - an unknown method is not executed
   - the server's callbacks ran three times
   - Finalize(): no longer initialised
   - it can be initialised and finalised a second time

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ecal 6.1.1-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/ecal-6.1.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ecal 6.1.1-r1 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/ecal-6.1.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ecal 6.1.1-r2 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/ecal-6.1.1-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ecal 6.1.1-r3 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/ecal-6.1.1-r3.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ecal 6.1.2-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/ecal-6.1.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ecal 6.1.2-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/aarch64le/ecal-6.1.2-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ecal 6.1.1-r0 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/ecal-6.1.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ecal 6.1.1-r1 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/ecal-6.1.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ecal 6.1.1-r2 | ❌ FAIL | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/ecal-6.1.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ecal 6.1.1-r3 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/ecal-6.1.1-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ecal 6.1.2-r0 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/ecal-6.1.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | ecal 6.1.2-r1 | ✅ PASS | 2026-12-31 | [log](../../tests/logs/8.0.6/x86_64/ecal-6.1.2-r1.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **6.1.2**. Kept from earlier: `6.1.1` ([recipe and patches](versions/6.1.1/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add ecal=<version>`), sources in `ported/ecal/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates ecal`; port one with `scripts/port-update ecal`.

<details><summary>recipe.sh</summary>

```bash
# eCAL (enhanced Communication Abstraction Layer): publish/subscribe and
# client/server middleware for processes on one machine and across a
# network -- shared memory between local processes, UDP multicast and TCP
# between machines, brokerless discovery -- with the recording, replay and
# monitoring programs.
# Upstream knows QNX (ECAL_OS_QNX: the POSIX code paths, libsocket).
# Built: the core library (C++ and C bindings), the serialization headers
# (protobuf, string), the HDF5 measurement library, the time plugins and
# the command line programs (ecal_mon_cli, ecal_sys, ecal_sys_client,
# ecal_play, ecal_rec, ecal_rec_client, ecal_meas_cutter, ecal_config,
# ecal_stop, and ecal_process_stub, the helper that starts processes).
# Not built: the Qt programs (monitor, recorder, player, sys
# GUIs), the FTXUI terminal monitor (ecal_mon_tui), the Python and C#
# bindings, the samples, and the machine monitoring agent ecal_mma (Linux
# /proc and Windows only, patches/0005).
# Third-party code: protobuf, asio, spdlog, tinyxml2, yaml-cpp, HDF5 and
# curl come from their ports; the small libraries eCAL carries as
# submodules and that have no port of their own are built with it (tclap,
# termcolor, recycle and protozero are header-only; tcp_pubsub, ecaludp
# and fineftp-server are linked statically).
# On the target the machine's own name has to resolve (a line "127.0.0.1 <hostname>"
# in /etc/hosts, or DNS): service clients look their server up by host name.
VERSION=6.1.2; GIT=https://github.com/eclipse-ecal/ecal.git; REF=v6.1.2
# zlib, libaec: the recording programs link the libraries of HDF5's filters
# (deflate, SZIP) directly.
DEPS="protobuf abseil asio spdlog fmt tinyxml2 yaml-cpp hdf5 zlib libaec curl"
# The core library loads its time plugins by the unversioned name, so those two
# links belong in the package itself and not in ecal-dev.
RUNTIME_SOLINKS="libecaltime-localtime.so libecaltime-simtime.so"
BUILDSYS=custom
# Only the submodules that are built here (the others are whole copies of
# protobuf, HDF5, curl, Qwt, ...).
ECAL_SUBMODULES="thirdparty/tclap/tclap thirdparty/termcolor/termcolor
  thirdparty/recycle/recycle thirdparty/protozero/protozero
  thirdparty/tcp_pubsub/tcp_pubsub thirdparty/ecaludp/ecaludp
  thirdparty/fineftp/fineftp-server"
do_fetch() {
  git clone -q --depth 1 --branch "$REF" "$GIT" "$SRCROOT" || return 1
  # shellcheck disable=SC2086
  git -C "$SRCROOT" submodule update -q --init --depth 1 $ECAL_SUBMODULES
}
# CMAKE_CXX_STANDARD=17: protobuf and abseil need C++17 and must be used
# with the standard they were built with (eCAL 6.1 asks for C++14 only).
# BUILD_SHARED_LIBS is left at upstream's default: libecal_core and
# libecal_core_c are shared libraries either way, the helper libraries
# (ecal_utils, the protobuf message libraries, fineftp-server, ...) are
# static and linked into them and into the programs.
# -labsl_hash for the programs: eCAL finds protobuf through CMake's
# FindProtobuf module, which names libprotobuf alone; protobuf's headers
# use Abseil's hash functions inline, so a program that hashes a protobuf
# map key itself (ecal_play, ecal_rec_client) needs libabsl_hash on its own
# link line ("DSO missing from command line"). It is appended to the
# toolchain's flags for executables by a file included from project().
do_configure() {
  local protoc="$BUILD_DIR/host/protobuf/protoc" off="" n
  [ -x "$protoc" ] || { echo "host protoc missing: build ports/protobuf first"; return 1; }
  mkdir -p "$B" && echo 'string(APPEND CMAKE_EXE_LINKER_FLAGS " -labsl_hash")' > "$B/link-absl-hash.cmake" || return 1
  for n in ASIO PROTOBUF SPDLOG TINYXML2 YAML-CPP HDF5 CURL GTEST BENCHMARK QWT FTXUI NANOBIND UDPCAP TSL-ROBIN-MAP; do
    off="$off -DECAL_THIRDPARTY_BUILD_$n=OFF"
  done
  # shellcheck disable=SC2086
  cmake -S "$S" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DCMAKE_PROJECT_TOP_LEVEL_INCLUDES="$S/cmake/submodule_dependencies.cmake" $off \
    -DProtobuf_PROTOC_EXECUTABLE="$protoc" \
    -DECAL_USE_QT=OFF -DECAL_USE_FTXUI=OFF -DECAL_USE_HDF5=ON -DECAL_USE_CURL=ON \
    -DECAL_BUILD_APPS=ON -DECAL_BUILD_SAMPLES=OFF -DECAL_BUILD_TESTS=OFF -DECAL_BUILD_DOCS=OFF \
    -DECAL_BUILD_PY_BINDING=OFF -DECAL_BUILD_CSHARP_BINDING=OFF -DECAL_BUILD_C_BINDING=ON \
    -DECAL_BUILD_TIMEPLUGINS=ON -DECAL_INSTALL_SAMPLE_SOURCES=OFF -DCMAKE_CXX_STANDARD=17 \
    -DCMAKE_PROJECT_eCAL_INCLUDE="$B/link-absl-hash.cmake"
}
do_build()   { cmake --build "$B" -j"$(nproc)"; }
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  install -d "$STAGE$PREFIX/share/doc/ecal"
  install -m644 "$S/LICENSE.txt" "$S/NOTICE.md" "$S/README.md" "$STAGE$PREFIX/share/doc/ecal/" || return 1
  # the licences of the libraries built in: their text has to go with the binaries
  local m l
  for m in $ECAL_SUBMODULES; do
    for l in "$S/$m"/LICENSE* "$S/$m"/COPYING; do
      [ -f "$l" ] || continue
      install -m644 "$l" "$STAGE$PREFIX/share/doc/ecal/$(basename "$m")-$(basename "$l")" || return 1
    done
  done
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
