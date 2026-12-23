# azure-iot-sdk-c LTS_10_2026

> C SDK for connecting devices to Azure IoT Hub and Device Provisioning

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/Azure/azure-iot-sdk-c.git (tag `LTS_10_2026`) |
| Build system | CMake |
| QNX patches | 6 |
| Build dependencies | [`openssl`](../openssl/) [`curl`](../curl/) |
| Run-time dependencies | [`curl`](../curl/) [`openssl`](../openssl/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_azure_iot_sdk_c`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `azure-iot-sdk-c` (programs, shared libraries, run-time data) and `azure-iot-sdk-c-dev` (headers, pkg-config/CMake files, static libraries; needs `azure-iot-sdk-c`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`azure-iot-sdk-c`](https://openqnx.github.io/oss/package/x86_64/azure-iot-sdk-c.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/azure-iot-sdk-c.html)) · [`azure-iot-sdk-c-dev`](https://openqnx.github.io/oss/package/x86_64/azure-iot-sdk-c-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/azure-iot-sdk-c-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add azure-iot-sdk-c` (dependencies come along); one version: `apk add azure-iot-sdk-c=<version>` | `apk del azure-iot-sdk-c` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install azure-iot-sdk-c` (dependencies first) | `oss-get remove azure-iot-sdk-c` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`azure-iot-sdk-c-dev` the same way, by its own name (`apk add azure-iot-sdk-c-dev`, `oss-get install azure-iot-sdk-c-dev`, by hand with its own file and list `azure-iot-sdk-c-dev.list`); remove it before `azure-iot-sdk-c`, which it needs.

```sh
# on the QNX target, as root
apk add azure-iot-sdk-c azure-iot-sdk-c-dev
apk add qnx-test-azure-iot-sdk-c && /usr/local/bin/qnx-port-tests/test_azure_iot_sdk_c    # its on-target test, from tests-8.0.6-<arch>
apk del azure-iot-sdk-c azure-iot-sdk-c-dev qnx-test-azure-iot-sdk-c
```

By hand (B-2), from the release `packages-8.0.6-<arch>`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/azure-iot-sdk-c.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/azure-iot-sdk-c.list
rm var/lib/manual/azure-iot-sdk-c.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild azure-iot-sdk-c` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (9 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild openssl curl
```

<details><summary>Full build chain (9)</summary>

[`brotli`](../brotli/) [`c-ares`](../c-ares/) [`curl`](../curl/) [`nghttp2`](../nghttp2/) [`nghttp3`](../nghttp3/) [`ngtcp2`](../ngtcp2/) [`openssl`](../openssl/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b LTS_10_2026 --recurse-submodules --shallow-submodules \
    https://github.com/Azure/azure-iot-sdk-c.git src/azure-iot-sdk-c
```

### 3. Apply the QNX patches

6 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/azure-iot-sdk-c < ports/azure-iot-sdk-c/patches/0001-qnx-from-qnx-ports.patch
patch -p1 -d src/azure-iot-sdk-c < ports/azure-iot-sdk-c/patches/0002-c-utility-qnx-from-qnx-ports-build-files.patch
patch -p1 -d src/azure-iot-sdk-c < ports/azure-iot-sdk-c/patches/0003-c-logging-qnx-get-thread-stack.patch
patch -p1 -d src/azure-iot-sdk-c < ports/azure-iot-sdk-c/patches/0004-qcc-gcc-warning-flags.patch
patch -p1 -d src/azure-iot-sdk-c < ports/azure-iot-sdk-c/patches/0005-iothub-client-double-free.patch
patch -p1 -d src/azure-iot-sdk-c < ports/azure-iot-sdk-c/patches/0006-csr-gen-openssl-4-const-subject.patch
```

**[`0001-qnx-from-qnx-ports.patch`](patches/0001-qnx-from-qnx-ports.patch)** — Add QNX support

> Imported from qnx-ports/azure-iot-sdk-c (LTS_08_2024...qnx-LTS_08_2024); original authorship kept.
>
>
> ---
>  CMakeLists.txt                                 | 2 ++
>  serializer/tests/serializer_e2e/CMakeLists.txt | 5 ++++-
>  testtools/iothub_test/src/iothub_account.c     | 4 ++--
>  3 files changed, 8 insertions(+), 3 deletions(-)

Touches: `CMakeLists.txt`, `serializer/tests/serializer_e2e/CMakeLists.txt`, `testtools/iothub_test/src/iothub_account.c` · Upstream status: QNX-specific (carried in the qnx-ports fork)

**[`0002-c-utility-qnx-from-qnx-ports-build-files.patch`](patches/0002-c-utility-qnx-from-qnx-ports-build-files.patch)** — QNX support in the c-utility submodule (azure-c-shared-utility).

> paths rebased onto the top-level tree (the submodule lives in c-utility/).

Touches: `c-utility/CMakeLists.txt`, `c-utility/adapters/socketio_berkeley.c`, `c-utility/configs/azure_c_shared_utilityFunctions.cmake`, `c-utility/configs/azure_iot_build_rules.cmake`, `c-utility/testtools/micromock/CMakeLists.txt` · Upstream status: QNX-specific

**[`0003-c-logging-qnx-get-thread-stack.patch`](patches/0003-c-logging-qnx-get-thread-stack.patch)** — QNX: use the Linux/macOS branch of c-logging v2 get_thread_stack.

> LTS_10_2026 builds deps/c-logging v2, whose get_thread_stack.h and
> get_thread_stack.c know only _MSC_VER and __linux__/__APPLE__ and stop with
> "#error no other platform supported" elsewhere. The Linux/macOS branch is
> portable POSIX (pthread_t in the prototype, init/refresh/deinit no-ops, and
> get_thread_stack writes "currently running platform not supported."): upstream
> has no stack walker outside Windows, and logging_stacktrace.c already returns
> an empty stack on every non-Windows platform. QNX takes the same branch, so
> the logger behaves exactly as on Linux.

Touches: `deps/c-logging/v2/inc/c_logging/get_thread_stack.h`, `deps/c-logging/v2/src/get_thread_stack.c` · Upstream status: QNX-specific

**[`0004-qcc-gcc-warning-flags.patch`](patches/0004-qcc-gcc-warning-flags.patch)** — QNX: treat qcc as GCC for the SDK-wide warning suppressions.

> LTS_10_2026 turns off -Wstrict-aliasing, -Warray-bounds and other warnings
> that fire on its type-punned casts (umock_c_internal.h, uamqp amqpvalue.c
> encode_float_value/encode_double_value ...) only when CMAKE_C_COMPILER_ID is
> "GNU". CMake identifies qcc (the QNX GCC driver, GCC 12.2) as "QCC", so with
> the SDK's -Werror the build stopped in uamqp/src/amqpvalue.c with
> "dereferencing type-punned pointer will break strict-aliasing rules". qcc gets
> the same options as GCC on Linux.

Touches: `CMakeLists.txt` · Upstream status: QNX-specific

**[`0005-iothub-client-double-free.patch`](patches/0005-iothub-client-double-free.patch)** — iothub_client_core_ll.c: do not free IoTHubName twice when malloc fails.

> In initialize_iothub_client (the upload-to-blob path), when the malloc for
> IoTHubSuffix fails, IoTHubName is freed and left pointing at the freed block;
> the common cleanup at the end of the function frees it again. GCC 12 (qcc,
> -O3) reports it as "pointer 'IoTHubName' used after 'free'
> [-Werror=use-after-free]" and the SDK builds with -Werror. Setting the pointer
> to NULL after the first free removes the double free (only reachable when
> memory runs out); nothing else changes. A real defect, not QNX-specific.

Touches: `iothub_client/src/iothub_client_core_ll.c` · Upstream status: Pending

**[`0006-csr-gen-openssl-4-const-subject.patch`](patches/0006-csr-gen-openssl-4-const-subject.patch)** — c-utility csr_gen_openssl: set the CSR subject without writing through a const name

> OpenSSL 4.0 returns const X509_NAME * from X509_REQ_get_subject_name().
> csr_gen_ec_p256() added the CN to that name in place, and the build uses
> -Werror=discarded-qualifiers ("initialization discards 'const' qualifier").
> Build the subject in a new X509_NAME and set it with
> X509_REQ_set_subject_name(), which copies it; this is the same request on
> OpenSSL 3 and 4. The other OpenSSL adapters (x509_openssl.c,
> tlsio_openssl.c) compile cleanly against OpenSSL 4.1 headers.
>
> ---

Touches: `c-utility/adapters/csr_gen_openssl.c` · Upstream status: Pending

### 4. Configure, build and install into the staging tree

```bash
cmake -S src/azure-iot-sdk-c -B build/$QNX_ARCH/azure-iot-sdk-c -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$PWD/toolchain/qnx-$QNX_ARCH.cmake \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DBUILD_TESTING=OFF \
      -Duse_openssl=ON \
      -Duse_mqtt=ON \
      -Duse_amqp=ON \
      -Duse_http=ON \
      -Dskip_samples=ON \
      -Drun_unittests=OFF \
      -Drun_e2e_tests=OFF \
      -Duse_prov_client=OFF \
      -Dbuild_service_client=OFF \
      -Dbuild_provisioning_service_client=OFF \
      -Ddont_use_uploadtoblob=ON \
      -Duse_installed_dependencies=OFF \
      -Dbuild_as_dynamic=ON \
      -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
      -DCMAKE_C_STANDARD=99 \
      -Duse_default_uuid=ON
cmake --build build/$QNX_ARCH/azure-iot-sdk-c -j$(nproc)
DESTDIR=$STAGE cmake --install build/$QNX_ARCH/azure-iot-sdk-c
```

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH azure-iot-sdk-c`.

### 5. What it installs

343 files under `/usr/local`: 9 shared-library entries, 291 headers.

```
/usr/local/lib/libaziotsharedutil_dll.so
/usr/local/lib/libaziotsharedutil_dll.so.1
/usr/local/lib/libaziotsharedutil_dll.so.1.1.12
/usr/local/lib/libiothub_client.so
/usr/local/lib/libiothub_client.so.1
/usr/local/lib/libiothub_client.so.1.15.0
/usr/local/lib/libserializer.so
/usr/local/lib/libserializer.so.1
/usr/local/lib/libserializer.so.1.15.0
```

The complete list is `stage/<arch>/.manifest/azure-iot-sdk-c` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa azure-iot-sdk-c
ls dists/8.0/*/ | grep '^azure-iot-sdk-c-'
```

This writes `azure-iot-sdk-c-<ver>-r0.tar.gz` (run time) and `azure-iot-sdk-c-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add azure-iot-sdk-c
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/azure-iot-sdk-c-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/azure-iot-sdk-c-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_azure_iot_sdk_c`](../../tests/src/) links azure-iot-sdk-c the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-azure-iot-sdk-c`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-azure-iot-sdk-c
/usr/local/bin/qnx-port-tests/test_azure_iot_sdk_c
```

```
== azure-iot-sdk-c ==
  ok   ...
PASS azure-iot-sdk-c
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_azure_iot_sdk_c` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_azure_iot_sdk_c`](../../tests/src/) -- a program linked against azure-iot-sdk-c the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - SDK version 1.15.0 (LTS_10_2026), library and header
   - platform_init
   - Base64 encode
   - Base64 decode
   - HMAC-SHA256 (RFC 4231 #2)
   - URL encode
   - URL decode round trip
   - SAS token known answer
   - Map add / update / lookup
   - Map_ToJSON
   - message from string
   - cloned message body
   - clone keeps message id and properties
   - device client from a valid connection string (MQTT transport)
   - connection string without HostName rejected
   - serializer: SINT32 to string
   - serializer: string is quoted and escaped

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | azure-iot-sdk-c 0_git-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/aarch64le/azure-iot-sdk-c-0_git-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image | apk:local-dists | azure-iot-sdk-c 0_git-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/aarch64le/azure-iot-sdk-c-0_git-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | azure-iot-sdk-c 0_git-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/aarch64le/azure-iot-sdk-c-0_git-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | azure-iot-sdk-c 0_git-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/aarch64le/azure-iot-sdk-c-0_git-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | azure-iot-sdk-c 0_git-r2 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/azure-iot-sdk-c-0_git-r2.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | azure-iot-sdk-c 0_git-r3 | ✅ PASS | 2026-12-24 | [log](../../tests/logs/8.0.6/aarch64le/azure-iot-sdk-c-0_git-r3.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | azure-iot-sdk-c 0_git-r0 | ✅ PASS | 2026-10-31 | [log](../../tests/logs/x86_64/azure-iot-sdk-c-0_git-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image | apk:local-dists | azure-iot-sdk-c 0_git-r0 | ✅ PASS | 2026-11-01 | [log](../../tests/logs/x86_64/azure-iot-sdk-c-0_git-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | azure-iot-sdk-c 0_git-r0 | ✅ PASS | 2026-11-24 | [log](../../tests/logs/8.0.6/x86_64/azure-iot-sdk-c-0_git-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | azure-iot-sdk-c 0_git-r1 | ✅ PASS | 2026-11-27 | [log](../../tests/logs/8.0.6/x86_64/azure-iot-sdk-c-0_git-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | azure-iot-sdk-c 0_git-r2 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/azure-iot-sdk-c-0_git-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | azure-iot-sdk-c 0_git-r3 | ✅ PASS | 2026-12-23 | [log](../../tests/logs/8.0.6/x86_64/azure-iot-sdk-c-0_git-r3.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **LTS_10_2026**. Kept from earlier: `LTS_08_2024` ([recipe and patches](versions/LTS_08_2024/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add azure-iot-sdk-c=<version>`), sources in `ported/azure-iot-sdk-c/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates azure-iot-sdk-c`; port one with `scripts/port-update azure-iot-sdk-c`.

<details><summary>recipe.sh</summary>

```bash
VERSION=LTS_10_2026; GIT=https://github.com/Azure/azure-iot-sdk-c.git; REF=LTS_10_2026
DEPS="openssl curl"
CMAKE_ARGS_EXTRA=( -Duse_openssl=ON -Duse_mqtt=ON -Duse_amqp=ON -Duse_http=ON -Dskip_samples=ON -Drun_unittests=OFF
                   -Drun_e2e_tests=OFF -Duse_prov_client=OFF -Dbuild_service_client=OFF -Dbuild_provisioning_service_client=OFF
                   -Ddont_use_uploadtoblob=ON -Duse_installed_dependencies=OFF -Dbuild_as_dynamic=ON -DCMAKE_POSITION_INDEPENDENT_CODE=ON
                   -DCMAKE_C_STANDARD=99 -Duse_default_uuid=ON )
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
