# openvino 2026.5.1

> Intel OpenVINO runtime with CPU plugin and IR/ONNX/TensorFlow/TFLite/PaddlePaddle model readers

**🔴 Dependent** — Needs other components **to build and at run time**. `oss-get` installs the run-time ones with it.

| | |
|---|---|
| Upstream | https://github.com/openvinotoolkit/openvino.git (tag `2026.5.1`) |
| Build system | custom (see recipe) |
| QNX patches | 13 |
| Build dependencies | [`onetbb`](../onetbb/) [`protobuf`](../protobuf/) [`onnx`](../onnx/) [`flatbuffers`](../flatbuffers/) [`pugixml`](../pugixml/) [`snappy`](../snappy/) [`nlohmann_json`](../nlohmann_json/) [`gflags`](../gflags/) [`zlib`](../zlib/) [`computelibrary`](../computelibrary/) |
| Run-time dependencies | [`abseil`](../abseil/) [`computelibrary`](../computelibrary/) [`gflags`](../gflags/) [`onetbb`](../onetbb/) [`onnx`](../onnx/) [`protobuf`](../protobuf/) [`pugixml`](../pugixml/) [`snappy`](../snappy/) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_openvino`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Packages: `openvino` (programs, shared libraries, run-time data) and `openvino-dev` (headers, pkg-config/CMake files, static libraries; needs `openvino`).

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`openvino`](https://openqnx.github.io/oss/package/x86_64/openvino.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/openvino.html)) · [`openvino-dev`](https://openqnx.github.io/oss/package/x86_64/openvino-dev.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/openvino-dev.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add openvino` (dependencies come along); one version: `apk add openvino=<version>` | `apk del openvino` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install openvino` (dependencies first) | `oss-get remove openvino` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

`openvino-dev` the same way, by its own name (`apk add openvino-dev`, `oss-get install openvino-dev`, by hand with its own file and list `openvino-dev.list`); remove it before `openvino`, which it needs.

```sh
# on the QNX target, as root
apk add openvino openvino-dev
apk add qnx-test-openvino && /usr/local/bin/qnx-port-tests/test_openvino    # its on-target test, from tests-8.0.6-<arch>-m-z
apk del openvino openvino-dev qnx-test-openvino
```

By hand (B-2), from the release `packages-8.0.6-<arch>-m-z`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-m-z/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/openvino.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/openvino.list
rm var/lib/manual/openvino.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild openvino` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (12 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild onetbb protobuf onnx flatbuffers pugixml snappy nlohmann_json gflags zlib computelibrary
```

<details><summary>Full build chain (12)</summary>

[`abseil`](../abseil/) [`computelibrary`](../computelibrary/) [`flatbuffers`](../flatbuffers/) [`gflags`](../gflags/) [`nlohmann_json`](../nlohmann_json/) [`onetbb`](../onetbb/) [`onnx`](../onnx/) [`opencl-headers`](../opencl-headers/) [`protobuf`](../protobuf/) [`pugixml`](../pugixml/) [`snappy`](../snappy/) [`zlib`](../zlib/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b 2026.5.1 --recurse-submodules --shallow-submodules \
    https://github.com/openvinotoolkit/openvino.git src/openvino
```

### 3. Apply the QNX patches

13 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/openvino < ports/openvino/patches/0001-qnx-from-qnx-ports.patch
patch -p1 -d src/openvino < ports/openvino/patches/0002-qcc-is-gcc.patch
patch -p1 -d src/openvino < ports/openvino/patches/0003-qnx-aarch64-cpu-features.patch
patch -p1 -d src/openvino < ports/openvino/patches/0004-acl-prebuilt-shared.patch
patch -p1 -d src/openvino < ports/openvino/patches/0005-onednn-xbyak-aarch64-qnx.patch
patch -p1 -d src/openvino < ports/openvino/patches/0006-qnx-cpu-map.patch
patch -p1 -d src/openvino < ports/openvino/patches/0007-benchmark-app-qnx-peak-memory.patch
patch -p1 -d src/openvino < ports/openvino/patches/0008-qcc-hardening-link-flags.patch
patch -p1 -d src/openvino < ports/openvino/patches/0009-kleidiai-qnx-gcc12-ice.patch
patch -p1 -d src/openvino < ports/openvino/patches/0010-pkgconfig-validate-without-sysroot.patch
patch -p1 -d src/openvino < ports/openvino/patches/0011-cpu-plugin-onednn-includes-first.patch
patch -p1 -d src/openvino < ports/openvino/patches/0012-protobuf-release-version-check.patch
patch -p1 -d src/openvino < ports/openvino/patches/0013-qnx-posix-madvise.patch
```

**[`0001-qnx-from-qnx-ports.patch`](patches/0001-qnx-from-qnx-ports.patch)** — OpenVINO on QNX, from QNX's port (github.com/qnx-ports/openvino, branch

> qnx-2026.1.2, commit 4f30f4c0 "Add QNX Support (#1)", on top of the
> 2026.1.2 tag). The parts kept here, as QNX published them:
>
> - CMake: QNX is not LINUX (target_flags.cmake), so the Linux-only
>   sources (os/lin: /sys and /proc parsing) and Linux link flags are not
>   used; the inference library builds os/qnx/qnx_system_conf.cpp (new) --
>   processors, cores and the CPU mapping table from the system page
>   (_syspage_ptr cpuinfo/cacheattr) and the thread runmask; openvino.pc
>   is generated on QNX too.
> - Thread pinning with ThreadCtl(_NTO_TCTL_RUNMASK_GET_AND_SET) and the
>   current CPU with SchedGetCpuNum() instead of sched_{get,set}affinity
>   and sched_getcpu, which QNX does not have (thread_affinity.*,
>   system_conf.cpp); <asm/hwcap.h>/getauxval are Linux's, so the ARM
>   feature queries take their "unknown OS" branch (a later patch gives
>   them QNX's own API).
> - The library's own path (plugins are found next to it) with dladdr(), as
>   on Linux (file_util.cpp).
> - The aarch64 CPU plugin takes the Linux arm64 thread-count and ISA code
>   on QNX as well (cpu_streams_calculation.cpp); without it the x86-64
>   header cpu/x64/cpu_isa_traits.hpp is included on aarch64.
> - libc++ fixes: ov::Any compares std::type_index by name as well, as it
>   already does for Android/Apple with libc++ (QNX's C++ library is libc++,
>   whose type_info equality is by address, and template instances such as
>   Any::Impl<std::string> exist once per shared library);
>   pass names stay mangled when __cxa_demangle fails instead of assigning a
>   null pointer to a std::string; the Range output-conversion table is a
>   function-local static, so it is not built during static initialization
>   before the op type infos it refers to (constant_fold_utils.cpp);
>   std::isnan/isfinite/isinf for float16/bfloat16, which QNX's <math.h>
>   macros otherwise hide (float16.hpp).
> - ENABLE_SYSTEM_GFLAGS / ENABLE_SYSTEM_ZLIB: the samples link the
>   workspace's gflags and zlib instead of building the bundled copies.
>
> Left out, with the reason:
> - Default (not hidden) symbol visibility on QNX: it would export every
>   symbol of the oneDNN, MLAS and ACL code linked statically into the
>   CPU plugin; the type_index fix above is what Android needs with the same
>   C++ library and hidden visibility.
> - No -D_FORTIFY_SOURCE=2 on QNX ("C++ fortification bug in wchar_chk.h"):
>   QNX's GCC 12 with libc++ compiles fortified C++ (<cwchar>, <string>,
>   <regex>, -O2) on both architectures.
> - find_package(Threads) removed in ten CMake files: the workspace's QNX
>   toolchain file answers FindThreads (threads are in libc).
> - -msse4.2/-mavx2/-mavx512 for compiler id "QCC": a later patch makes the
>   whole build treat QCC as the GCC it is.
> - -fno-tree-vectorize for the CPU plugin's third-party code and
>   -march=armv8.2-a+sve for Xbyak_aarch64: needed only for QNX's own
>   Xbyak_aarch64 CPU-information code, replaced here by the one
>   ports/onednn uses (no SVE code generation in a library that must run on
>   Cortex-A72/A76).
> - benchmark_app's peak memory from /proc/self/status on QNX: QNX has no
>   such file, and benchmark_app then stops with "Can't get system memory
>   values"; a later patch uses getrusage() instead.
> - TBBBind default on QNX x86_64 (the workspace builds without TBBBind:
>   it is a prebuilt Linux download); the QNX branch of the protobuf lookup
>   (upstream's finds protobuf 29.3 by version); the GPU plugin, test,
>   Python packaging (setup.py, wheel) changes.
>
> Moved to 2026.5.1: the inference library lists its OS sources in
> sources.cmake and adds them with target_sources(), so QNX adds
> os/qnx/qnx_system_conf.cpp the same way; the process affinity mask is
> now a baseline snapshotted in CPU::CPU() (query_process_mask(),
> query_thread_mask(), get_process_mask() returning a copy of it), so the
> QNX runmask code serves query_thread_mask()/query_process_mask() and the
> QNX CPU::CPU() takes the snapshot, as Linux and Windows do.

Touches: `cmake/developer_package/target_flags.cmake`, `cmake/features.cmake`, `src/common/util/src/file_util.cpp`, `src/core/include/openvino/core/type/float16.hpp`, `src/core/src/any.cpp`, `src/core/src/constant_fold_utils.cpp` … · Upstream status: Inappropriate [QNX's port, kept as QNX published it]

**[`0002-qcc-is-gcc.patch`](patches/0002-qcc-is-gcc.patch)** — Treat q++ (CMake compiler id "QCC") as the GCC it drives.

> CMake identifies QNX's q++ as "QCC", not "GNU", so CMAKE_COMPILER_IS_GNUCXX
> is unset and OpenVINO's build takes its "unsupported compiler" branches
> everywhere it asks (53 places): no -msse4.2/-mavx2/-mavx512f for the
> x86-64 kernels that need them, no -fsigned-char (OpenVINO assumes a signed
> char; it is unsigned on aarch64), none of the GCC warning switches, the
> hardening flags or the native-compile flags for the host tools. q++ is a
> driver for GCC 12, so set the variable for QCC once, where OpenVINO
> detects its compiler, and every GCC branch applies. (QNX's own port adds
> "QCC" to the three SIMD-flag macros only.) It is set as a cache entry as
> well, so the bundled projects (oneDNN, MLAS, ...) see it after their own
> project() calls.

Touches: `cmake/developer_package/target_flags.cmake` · Upstream status: Pending

**[`0003-qnx-aarch64-cpu-features.patch`](patches/0003-qnx-aarch64-cpu-features.patch)** — aarch64 CPU features on QNX from the ID registers (libaa64idreg).

> OpenVINO's ov::with_cpu_neon_fp16/sve/arm_dotprod/arm_i8mm and MLAS's
> dot-product check ask Linux (getauxval(AT_HWCAP)) or, in MLAS, read
> ID_AA64ISAR0_EL1 with an MRS instruction. QNX has no getauxval, and its
> kernel does not emulate EL0 reads of the ID registers: on a Raspberry Pi 5
> under QNX 8.0.6 that MRS ends the process with SIGILL, so the CPU plugin
> would die the first time MLAS initializes. (QNX's own port reads the
> system page's register dump in MLAS through an undeclared pointer, and
> returns "absent" for every feature in OpenVINO.)
>
> QNX's SDP has the API for this: <aarch64/idreg.h>, libaa64idreg, which
> answers by Arm feature name from the ID registers the startup code records
> in the system page. with_cpu_sve, with_cpu_arm_dotprod and
> with_cpu_arm_i8mm ask for FEAT_SVE, FEAT_DotProd and FEAT_I8MM on all
> CPUs of the system (a feature only some cores have counts as absent); on
> a Pi 5 (Cortex-A76) that is DotProd, and no SVE or I8MM, as the hardware
> has. DotProd and I8MM pick the KleidiAI int8/int4 kernels, which carry
> their own code.
>
> with_cpu_neon_fp16 stays false on QNX although the Pi 5 has FEAT_FP16.
> The CPU plugin's f16 layers run in the Arm Compute Library, and ACL's own
> CPU detection (src/common/cpuinfo/CpuInfo.cpp) has no QNX branch, so it
> offers no f16 kernel there. With FP16 reported, f16 became the default
> inference precision and compile_model of a MatMul failed on the Pi 5
> ("could not create a primitive descriptor for the inner product";
> ONEDNN_VERBOSE: "acl unsupported ... We could not find an optimized
> kernel for F16 input and F16 output"). Reported as absent, the default is
> f32, which ACL runs. MLAS keeps its own FP16 check (its kernels do not go
> through ACL).
>
> libopenvino and MLAS link the position-independent archive libaa64idregS.a.

Touches: `src/cmake/openvino.cmake`, `src/inference/src/system_conf.cpp`, `src/plugins/intel_cpu/thirdparty/mlas/CMakeLists.txt`, `src/plugins/intel_cpu/thirdparty/mlas/lib/platform.cpp` · Upstream status: Pending

**[`0004-acl-prebuilt-shared.patch`](patches/0004-acl-prebuilt-shared.patch)** — CPU plugin (aarch64): link a prebuilt shared Arm Compute Library.

> On aarch64 the CPU plugin always uses the Arm Compute Library (oneDNN's
> ACL backend and OpenVINO's ACL executors). With ARM_COMPUTE_LIB_DIR set
> it links a prebuilt one, but looks only for the static archive
> libarm_compute-static.a; otherwise it builds its own copy (v52.8.0) with
> SCons or CMake. The workspace has ComputeLibrary as a component of its
> own (v53.3.2, ported with QNX's changes and tested on its own), which
> installs the shared libarm_compute.so: accept that name too, as an
> imported library of unknown kind, so both forms link. The public headers
> OpenVINO and its oneDNN include (64 of them) are the same in 52.8.0 and
> 53.3.2 apart from comments, two added constants in ITensorInfo and a
> std::decay_t in Validate.h's templates. Based on QNX's port
> (qnx-ports/openvino qnx-2026.1.2), which takes libarm_compute on QNX
> and adds the bundled v52.8.0 sources to the include path; here the
> installed 53.3.2 headers are the ones used, matching the library.
>
> oneDNN reads the ACL version from */arm_compute_version.embed under
> ACL_INCLUDE_DIR with a recursive glob; for a prebuilt library that variable
> stays empty, so the glob ran over the whole file system from / (in one
> build the configure step then failed right after it, with "cmListFileCache:
> error can not open file" for oneDNN's own cmake/*.cmake). The version is now
> written to a file of that name in the build tree, from the library's CMake
> package (ArmComputeConfigVersion.cmake), and oneDNN pointed there.

Touches: `src/plugins/intel_cpu/thirdparty/ACLConfig.cmake` · Upstream status: Pending

**[`0005-onednn-xbyak-aarch64-qnx.patch`](patches/0005-onednn-xbyak-aarch64-qnx.patch)** — oneDNN (CPU plugin's copy): Xbyak_aarch64 CPU information on QNX.

> The CPU plugin's oneDNN (OpenVINO's fork, openvinotoolkit/oneDNN) JIT
> compiles its aarch64 kernels with Xbyak_aarch64, which finds the CPU's
> features, core count and caches with Linux's getauxval(AT_HWCAP) and
> /sys/devices/system/cpu, macOS's sysctl or Windows' API, and stops with
> #error "Unsupported OS" anywhere else.
>
> On QNX the kernel describes every CPU in the system page: cpuinfo.cpu
> holds MIDR_EL1, its flags the features (AARCH64_CPU_FLAG_SIMD, _LSE, _SVE),
> _syspage_ptr->num_cpu the core count, and the cacheattr entries reached
> from cpuinfo.ins_cache/data_cache the cache hierarchy. util_impl_qnx.h
> (new) reads those; it is the one ports/onednn uses for the standalone
> oneDNN 3.14.2, fitted to this Xbyak_aarch64 (Cpu holds its CpuInfo in a
> std::unique_ptr since OpenVINO 2026.5's oneDNN; the SVE vector length is
> read with one CNTB, run only when SVE is reported; setSmeLen() is called
> as on Linux and does nothing, since QNX reports no SME).
> When the startup code describes no caches (QEMU's virt machine), 64 KiB L1
> caches and a shared 1 MiB L2 are assumed for oneDNN's blocking.
>
> QNX's port (qnx-ports/intel-oneDNN, branch
> qnx-openvino-2026.1.2-6b6492b1, commits 377f58e0 and 1317aa45) has its own
> version, not used here: it compiles Xbyak_aarch64 with
> -march=armv8.2-a+sve to call svcntb(), which lets GCC put SVE instructions
> anywhere in that code (Cortex-A72/A76 of the Raspberry Pi 4/5 have no
> SVE), overwrites the L1 cache sizes with 1, and drops
> find_package(Threads), which the workspace's toolchain file answers.

Touches: `src/plugins/intel_cpu/thirdparty/onednn/third_party/xbyak_aarch64/src/util_impl.cpp`, `src/plugins/intel_cpu/thirdparty/onednn/third_party/xbyak_aarch64/src/util_impl_qnx.h`, `src/plugins/intel_cpu/thirdparty/onednn/third_party/xbyak_aarch64/xbyak_aarch64/xbyak_aarch64_util.h` · Upstream status: Pending

**[`0006-qnx-cpu-map.patch`](patches/0006-qnx-cpu-map.patch)** — QNX CPU map: physical cores from MPIDR on aarch64; a homogeneous CPU has main cores.

> QNX's qnx_system_conf.cpp (patch 0001) tells physical cores apart by the
> low byte of smp_hwcoreid. On x86-64 that is the local APIC id, but on
> aarch64 smp_hwcoreid is MPIDR_EL1, and a Cortex-A76 sets MT (bit 24) and
> numbers its cores in Aff1 with Aff0 = 0 (the Raspberry Pi 5's system page:
> 0x81000000, 0x81000100, 0x81000200, 0x81000300). All four CPUs then count
> as one physical core (by the code: 4 cores at full speed against 1
> physical core, so -3 efficient cores and 3 hyper-threading siblings), and
> compiling any model on the CPU failed with "Not enough CPU resources!"
> (seen on the board). On aarch64 the core is now Aff2:Aff1 when MT is set
> and Aff2:Aff1:Aff0 when it is not.
>
> It also tells performance cores from efficient ones by their speed in the
> system page. When all cores run at the same speed -- every x86-64 PC and
> every Raspberry Pi -- it reports all of them as *efficient* cores
> (EFFICIENT_CORE_PROC) and none as main cores, and numbers the single
> socket and NUMA node -1, the value Linux uses only for the summary row of
> a multi-socket table. OpenVINO's stream and thread planning
> (latency/throughput hints, core-type selection) reads those tables; on
> Linux and macOS a homogeneous CPU is all main cores in socket 0. Do the
> same on QNX: main cores, the logical CPUs that share a physical core
> counted as hyper-threading siblings, each core its own group, socket and
> NUMA node 0. The hybrid case (cores at different speeds) is left as QNX
> wrote it. (x86-64 with Hyper-Threading: siblings have different APIC ids
> and still count as separate cores, as in QNX's port; nothing in the
> system page says how many threads a core has.)

Touches: `src/inference/src/os/qnx/qnx_system_conf.cpp` · Upstream status: Inappropriate [fixes code that exists only in QNX's port]

**[`0007-benchmark-app-qnx-peak-memory.patch`](patches/0007-benchmark-app-qnx-peak-memory.patch)** — benchmark_app: peak memory with getrusage() on QNX.

> benchmark_app measures the memory a model takes to compile from
> /proc/self/status (VmPeak) on Linux and with getrusage()'s ru_maxrss on
> macOS, and stops with "Can't get system memory values" when it finds
> neither. QNX has no /proc/self/status but has getrusage(): take the
> macOS branch.
>
> QNX 8.0.6 leaves ru_maxrss at 0 (checked on aarch64 and x86_64
> hardware), so benchmark_app runs and prints "Peak 0 KB" for the
> compilation memory lines; the rest of its report is unaffected.

Touches: `samples/cpp/benchmark_app/main.cpp` · Upstream status: Pending

**[`0008-qcc-hardening-link-flags.patch`](patches/0008-qcc-hardening-link-flags.patch)** — Hardening link flags in a form q++ accepts.

> OpenVINO's sdl.cmake adds "-z noexecstack -z relro -z now" to every link
> with GCC, as separate driver arguments: gcc passes a bare -z on to the
> linker, q++ stops with "cc: unknown option: '-z'" (libopenvino.so did not
> link). Written as -Wl,-z,... they reach the linker with either driver; QNX's
> ld 2.43 takes all three (checked: GNU_STACK without X, GNU_RELRO, BIND_NOW).
> It also adds -pie to executables, which q++ does on its own (its
> gcc_nto*.conf links with -pie unless -nopie is given): not added on QNX.
> In QNX's port this block is never used (q++ is not taken for GCC there);
> here patch 0002 makes it apply, hence this patch.

Touches: `cmake/developer_package/compile_flags/sdl.cmake` · Upstream status: Pending

**[`0009-kleidiai-qnx-gcc12-ice.patch`](patches/0009-kleidiai-qnx-gcc12-ice.patch)** — KleidiAI without GCC 12's loop vectorizer on QNX (internal compiler error).

> QNX SDP 8.0.6's GCC 12.2 stops on KleidiAI's
> kai_lhs_quant_pack_qai8dxp_bf16_neon.c at -O3 with "internal compiler
> error: in vect_transform_reduction, at tree-vect-loop.cc:7457" (aarch64;
> reproduced with ntoaarch64-gcc-12.2.0 on that file alone; with
> -fno-tree-loop-vectorize or -fno-tree-vectorize it compiles). The loop
> vectorizer is turned off for the KleidiAI library only: its kernels are
> NEON/SVE intrinsics and assembly already, and the straight-line (SLP)
> vectorizer stays on.
> Source: QNX's port (github.com/qnx-ports/openvino, branch qnx-2026.1.2,
> commit 4f30f4c0) has the same workaround wider: -fno-tree-vectorize for
> every third-party library of the CPU plugin (oneDNN, MLAS, KleidiAI, ...).

Touches: `src/plugins/intel_cpu/thirdparty/CMakeLists.txt` · Upstream status: Inappropriate [compiler bug workaround]

**[`0010-pkgconfig-validate-without-sysroot.patch`](patches/0010-pkgconfig-validate-without-sysroot.patch)** — Validate the generated openvino.pc without the cross-compiling sysroot.

> After libopenvino links, OpenVINO writes <build>/share/openvino.pc and runs
> "pkg-config --validate <that file>". In a cross build PKG_CONFIG_SYSROOT_DIR
> is set (here to the staging tree, by env.sh), and pkg-config prepends it to
> the file argument too: "Package <stage>/<build>/share/openvino.pc was not
> found", and the build stops. The check is about a file in the build tree,
> so it runs with that variable unset; every other pkg-config call keeps it.

Touches: `src/cmake/openvino.cmake` · Upstream status: Pending

**[`0011-cpu-plugin-onednn-includes-first.patch`](patches/0011-cpu-plugin-onednn-includes-first.patch)** — CPU plugin: its own oneDNN headers before the oneDNN component's (QNX).

> The CPU plugin compiles against OpenVINO's fork of oneDNN (bundled, with
> enums and layouts of its own: dnnl_eltwise_hsigmoid, dnnl_depthwise,
> dnnl_nf4, ...) and adds the fork's include directories as SYSTEM, i.e.
> -isystem. This workspace's QNX toolchain file puts the staging tree's
> include directory in front of every compile with -isystem too, and the
> oneDNN component (ports/onednn, upstream oneDNN 3.14) has its
> oneapi/dnnl/*.h there, so q++ found those first: 292 plugin files failed
> with "'dnnl_eltwise_hsigmoid' was not declared in this scope" and the like.
> On QNX the fork's directories are added with -I, which GCC searches before
> every -isystem directory.

Touches: `src/plugins/intel_cpu/CMakeLists.txt` · Upstream status: Inappropriate [workaround for this workspace's toolchain file]

**[`0012-protobuf-release-version-check.patch`](patches/0012-protobuf-release-version-check.patch)** — Protobuf version check: accept the release number as the CMake package's version.

> OpenVINO 2026.5 checks a system protobuf (ENABLE_SYSTEM_PROTOBUF) with
> "Protobuf_VERSION_MINOR VERSION_LESS 26", expecting the C++ library's
> version form, where release 29.3 is 5.29.3. protobuf's own CMake package
> built from the v29.3 tag (the protobuf component, as staged here:
> protobuf-config-version.cmake says 29.3.0) carries the release number
> itself, so the minor is 3 and configure stops with "Protobuf 26 (5.26) or
> newer is required, but 29.3.0 is found" (OpenVINO 2026.1.2 configured
> with the same protobuf). A major of 22 or more is now taken
> as the release number (protobuf's C++ versions have majors 3 to 6); the
> 5.x/6.x form is checked as before, so the minimum (release 26) is
> unchanged.

Touches: `thirdparty/dependencies.cmake` · Upstream status: Pending

**[`0013-qnx-posix-madvise.patch`](patches/0013-qnx-posix-madvise.patch)** — Use posix_madvise() on QNX for the memory hints new in 2026.5.

> openvino_util's Linux memory code (src/os/lin, also built for QNX) now
> gives the kernel paging hints with madvise() and MADV_SEQUENTIAL,
> MADV_WILLNEED and MADV_DONTNEED. QNX 8.0's <sys/mman.h> has no madvise()
> and no MADV_* names; it has the POSIX form, posix_madvise() with
> POSIX_MADV_SEQUENTIAL, POSIX_MADV_WILLNEED and POSIX_MADV_DONTNEED. The
> calls are hints whose results are ignored (hint_evict, madvise_hint), so
> on QNX they go to posix_madvise() with the same advice.

Touches: `src/common/util/src/os/lin/lin_memory.cpp`, `src/common/util/src/os/lin/lin_mmap_object.cpp` · Upstream status: QNX-specific

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/openvino; B=build/$QNX_ARCH/openvino; mkdir -p $B
```

```bash
do_configure() { _ov_args || return 1; cmake -S "$S" -B "$B" -G Ninja "${OV_ARGS[@]}"; }
```

```bash
do_build() { cmake --build "$B" -j"$(nproc)" -- -k 0; }
```

```bash
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  # The samples are an install component of their own (samples_bin, not
  # installed by default). benchmark_app (throughput/latency of any model on
  # any device) and hello_query_device (lists the devices and their
  # properties) are tools: bin/. The other samples keep their generic names
  # (hello_classification, sync_benchmark, ...) out of bin/.
  local sb="$B/samples-install"
  rm -rf "$sb"; cmake --install "$B" --component samples_bin --prefix "$sb" || return 1
  mkdir -p "$STAGE$PREFIX/bin" "$STAGE$PREFIX/libexec/openvino"
  local f
  for f in "$sb"/samples_bin/*; do
    case $(basename "$f") in
      benchmark_app|hello_query_device) install -m 755 "$f" "$STAGE$PREFIX/bin/" ;;
      *) install -m 755 "$f" "$STAGE$PREFIX/libexec/openvino/" ;;
    esac
  done
  rm -rf "$sb"
  # Never ship a copy of another component's library (one soname, one
  # package): OpenVINO can install TBB and pugixml next to itself. ($STAGE is
  # this component's own install root here.)
  if find "$STAGE" \( -path '*/runtime/3rdparty*' -o -name 'libtbb*' -o -name 'libpugixml*' \) | grep -q .; then
    echo "OpenVINO installed third-party libraries of its own"; return 1
  fi
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- OpenVINO: Intel's toolkit for running neural networks -- the runtime (libopenvino), the CPU plugin, the model readers (IR, ONNX, TensorFlow, TensorFlow Lite, PaddlePaddle, PyTorch and GGUF front ends; the PyTorch one takes models traced in Python, the GGUF one -- llama.cpp's files, built since 2026.5 -- is loaded by name only), the C API and benchmark_app. The JAX reader is for Python only (OpenVINO installs it only with the Python package): python3-openvino has it. QNX's port is github.com/qnx-ports/openvino (branch qnx-2026.1.2) with its forks of the CPU plugin's oneDNN and MLAS; what was taken from it and what was changed is in the patches (0001, 0004, 0005: QNX's; the rest ours) and in the port notes.
- onetbb: the threading runtime (THREADING=TBB). protobuf + onnx: the ONNX, TensorFlow and PaddlePaddle readers (ONNX's own library, not the bundled copy). pugixml: the IR reader. snappy: compressed TensorFlow checkpoints. flatbuffers: the TensorFlow Lite reader (headers only). nlohmann_json, gflags, zlib: the runtime's JSON and the samples. computelibrary (aarch64 only; nothing to do on x86_64): the CPU plugin's Arm kernels, which it cannot do without on aarch64.
- What stays bundled (the git submodules of the tag), and why: - the CPU plugin's oneDNN is OpenVINO's fork (openvinotoolkit/oneDNN), with API the plugin needs that the oneDNN component does not have; it is linked statically into libopenvino_intel_cpu_plugin.so under its own library name and with hidden symbols. - MLAS (openvinotoolkit/mlas), KleidiAI (aarch64) and Xbyak (x86-64, header-only): the plugin's kernels, not separate components here. Not built: the GPU and NPU plugins (Intel graphics and NPUs, OpenCL and Level Zero; none on QNX), Python and JavaScript bindings (Python: the python3-openvino component), tests, ITT tracing (Intel VTune).
- ONNX, TensorFlow and PaddlePaddle readers compile their .proto files during the build with protoc, which must run on the build machine and be exactly the staged protobuf's version (37.1): protobuf's generated code compiles only against the same runtime. Built like the onnx component's, in the same place, so the two share it.
- The TensorFlow Lite reader compiles its schema with flatc, which must run on the build machine and be the version of the flatbuffers headers it is compiled against: the flatbuffers component's (the toolchain puts the staged headers first, so OpenVINO's bundled 24.3.25 cannot be used: its generated code stops on "Non-compatible flatbuffers version included"). So flatc and the CMake package of that same version are built for the build machine, in the build directory, and OpenVINO is pointed at them (ENABLE_SYSTEM_FLATBUFFERS; it takes the include directory and flatc from them, no library). Nothing of it is installed.
- The CMake arguments, as a function that fills OV_ARGS: python3-openvino configures this same tree with them (plus its Python options).
- -k 0: one pass shows every file that fails to compile (the build still fails).

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH openvino`.

### 5. What it installs

572 files under `/usr/local`: 26 shared-library entries, 2 programs, 526 headers.

```
/usr/local/lib/libopenvino.so
/usr/local/lib/libopenvino.so.2026.5.1
/usr/local/lib/libopenvino.so.2651
/usr/local/lib/libopenvino_c.so
/usr/local/lib/libopenvino_c.so.2026.5.1
/usr/local/lib/libopenvino_c.so.2651
/usr/local/lib/libopenvino_gguf_frontend.so
/usr/local/lib/libopenvino_gguf_frontend.so.2026.5.1
/usr/local/lib/libopenvino_gguf_frontend.so.2651
/usr/local/lib/libopenvino_ir_frontend.so.2026.5.1
/usr/local/lib/libopenvino_ir_frontend.so.2651
/usr/local/lib/libopenvino_onnx_frontend.so
/usr/local/lib/libopenvino_onnx_frontend.so.2026.5.1
/usr/local/lib/libopenvino_onnx_frontend.so.2651
/usr/local/lib/libopenvino_paddle_frontend.so
/usr/local/lib/libopenvino_paddle_frontend.so.2026.5.1
...
```

The complete list is `stage/<arch>/.manifest/openvino` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa openvino
ls dists/8.0/*/ | grep '^openvino-'
```

This writes `openvino-<ver>-r0.tar.gz` (run time) and `openvino-dev-<ver>-r0.tar.gz` (headers, pkg-config, CMake files, static libraries), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add openvino
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/openvino-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/openvino-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_openvino`](../../tests/src/) links openvino the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-openvino`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-m-z`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-openvino
/usr/local/bin/qnx-port-tests/test_openvino
```

```
== openvino ==
  ok   ...
PASS openvino
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_openvino` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_openvino`](../../tests/src/) -- a program linked against openvino the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - runtime version is 2026.5
   - headers are 2026.5
   - CPU is an available device
   - CPU full device name
   - CPU capabilities include FP32
   - IR and ONNX readers are installed
   - TensorFlow Lite, TensorFlow and PaddlePaddle readers are installed
   - compiled with f32 inference precision
   - MatMul + Add + Relu gives [[0,5.5],[5,11.5]]
   - dense layer at the default precision
   - 3x3 convolution sums the windows: 45 54 81 90
   - 2x2 max pooling: 5 7 13 15
   - softmax(1,2,3) = 0.0900 0.2447 0.6652
   - i32 Add is exact
   - dynamic batch dimension (1 and 4 rows)
   - four asynchronous requests, callbacks and results
   - temporary directory
   - save_model writes .xml and .bin
   - IR reader gives the same graph
   - the model read back from IR computes the same
   - ONNX reader: two inputs, one output
   - ONNX MatMul 2x3x4, 17x33x9, 64x64x31 match a plain loop
   - no exception from OpenVINO
   - C API: version and the CPU device

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openvino 2026.1.2-r0 | ✅ PASS | 2026-12-16 | [log](../../tests/logs/8.0.6/aarch64le/openvino-2026.1.2-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openvino 2026.5.1-r0 | ✅ PASS | 2026-12-20 | [log](../../tests/logs/8.0.6/aarch64le/openvino-2026.5.1-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openvino 2026.5.1-r1 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/aarch64le/openvino-2026.5.1-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openvino 2026.5.1-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/aarch64le/openvino-2026.5.1-r2.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openvino 2026.1.2-r0 | ✅ PASS | 2026-12-16 | [log](../../tests/logs/8.0.6/x86_64/openvino-2026.1.2-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openvino 2026.5.1-r0 | ✅ PASS | 2026-12-20 | [log](../../tests/logs/8.0.6/x86_64/openvino-2026.5.1-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openvino 2026.5.1-r1 | ✅ PASS | 2026-12-21 | [log](../../tests/logs/8.0.6/x86_64/openvino-2026.5.1-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | openvino 2026.5.1-r2 | ✅ PASS | 2026-12-25 | [log](../../tests/logs/8.0.6/x86_64/openvino-2026.5.1-r2.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2026.5.1**. Kept from earlier: `2026.1.2` ([recipe and patches](versions/2026.1.2/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add openvino=<version>`), sources in `ported/openvino/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates openvino`; port one with `scripts/port-update openvino`.

<details><summary>recipe.sh</summary>

```bash
# OpenVINO: Intel's toolkit for running neural networks -- the runtime
# (libopenvino), the CPU plugin, the model readers (IR, ONNX, TensorFlow,
# TensorFlow Lite, PaddlePaddle, PyTorch and GGUF front ends; the PyTorch one
# takes models traced in Python, the GGUF one -- llama.cpp's files, built since
# 2026.5 -- is loaded by name only), the C API and benchmark_app. The JAX reader is
# for Python only (OpenVINO installs it only with the Python package):
# python3-openvino has it.
# QNX's port is github.com/qnx-ports/openvino (branch qnx-2026.1.2) with its
# forks of the CPU plugin's oneDNN and MLAS; what was taken from it and what
# was changed is in the patches (0001, 0004, 0005: QNX's; the rest ours) and
# in the port notes.
VERSION=2026.5.1; GIT=https://github.com/openvinotoolkit/openvino.git; REF=2026.5.1
# onetbb: the threading runtime (THREADING=TBB). protobuf + onnx: the ONNX,
# TensorFlow and PaddlePaddle readers (ONNX's own library, not the bundled
# copy). pugixml: the IR reader. snappy: compressed TensorFlow checkpoints.
# flatbuffers: the TensorFlow Lite reader (headers only).
# nlohmann_json, gflags, zlib: the runtime's JSON and the samples.
# computelibrary (aarch64 only; nothing to do on x86_64): the CPU plugin's
# Arm kernels, which it cannot do without on aarch64.
DEPS="onetbb protobuf onnx flatbuffers pugixml snappy nlohmann_json gflags zlib computelibrary"
BUILDSYS=custom

# What stays bundled (the git submodules of the tag), and why:
# - the CPU plugin's oneDNN is OpenVINO's fork (openvinotoolkit/oneDNN), with
#   API the plugin needs that the oneDNN component does not have; it is
#   linked statically into libopenvino_intel_cpu_plugin.so under its own
#   library name and with hidden symbols.
# - MLAS (openvinotoolkit/mlas), KleidiAI (aarch64) and Xbyak (x86-64,
#   header-only): the plugin's kernels, not separate components here.
# Not built: the GPU and NPU plugins (Intel graphics and NPUs, OpenCL and
# Level Zero; none on QNX), Python and JavaScript bindings (Python: the
# python3-openvino component), tests, ITT tracing (Intel VTune).

# ONNX, TensorFlow and PaddlePaddle readers compile their .proto files during
# the build with protoc, which must run on the build machine and be exactly
# the staged protobuf's version (37.1): protobuf's generated code compiles
# only against the same runtime. Built like the onnx component's, in the same
# place, so the two share it.
_host_protoc() {
  local HB="$BUILD_DIR/host/protobuf" p
  p=$(find "$HB" -maxdepth 1 -name 'protoc*' -type f -perm -u+x 2>/dev/null | head -1)
  if [ -z "$p" ]; then
    local PS="$SRC_DIR/protobuf"
    [ -d "$PS" ] || git clone -q --depth 1 -b v37.1 https://github.com/protocolbuffers/protobuf.git "$PS"
    cmake -S "$PS" -B "$HB" -G Ninja -DCMAKE_BUILD_TYPE=Release -Dprotobuf_BUILD_TESTS=OFF \
      -Dprotobuf_FORCE_FETCH_DEPENDENCIES=ON -DBUILD_SHARED_LIBS=OFF >&2 && cmake --build "$HB" --target protoc >&2
    p=$(find "$HB" -maxdepth 1 -name 'protoc*' -type f -perm -u+x | head -1)
  fi
  echo "$p"
}

# The TensorFlow Lite reader compiles its schema with flatc, which must run
# on the build machine and be the version of the flatbuffers headers it is
# compiled against: the flatbuffers component's (the toolchain puts the
# staged headers first, so OpenVINO's bundled 24.3.25 cannot be used: its
# generated code stops on "Non-compatible flatbuffers version included").
# So flatc and the CMake package of that same version are built for the
# build machine, in the build directory, and OpenVINO is pointed at them
# (ENABLE_SYSTEM_FLATBUFFERS; it takes the include directory and flatc from
# them, no library). Nothing of it is installed.
_host_flatc() {
  local ref; ref=$(sed -n 's/.*REF=\(v[0-9.]*\).*/\1/p' "$WS/ports/flatbuffers/recipe.sh" | head -1)
  [ -n "$ref" ] || return 1
  local HS="$BUILD_DIR/host/flatbuffers-$ref" HI="$BUILD_DIR/host/flatbuffers-$ref-install"
  if [ ! -x "$HI/bin/flatc" ]; then
    rm -rf "$HS" "$HI"
    git clone -q --depth 1 -b "$ref" https://github.com/google/flatbuffers.git "$HS/src" >&2 || return 1
    cmake -S "$HS/src" -B "$HS/build" -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$HI" \
      -DFLATBUFFERS_BUILD_TESTS=OFF -DFLATBUFFERS_BUILD_FLATHASH=OFF -DFLATBUFFERS_BUILD_FLATC=ON \
      -DFLATBUFFERS_BUILD_FLATLIB=ON -DFLATBUFFERS_BUILD_SHAREDLIB=OFF >&2 \
      && cmake --build "$HS/build" >&2 && cmake --install "$HS/build" >&2 || return 1
  fi
  echo "$HI/lib/cmake/flatbuffers"
}

# The CMake arguments, as a function that fills OV_ARGS: python3-openvino
# configures this same tree with them (plus its Python options).
_ov_args() {
  local protoc; protoc=$(_host_protoc); [ -x "$protoc" ] || { echo "no host protoc" >&2; return 1; }
  local fbdir; fbdir=$(_host_flatc); [ -f "$fbdir/flatbuffers-config.cmake" ] || { echo "no host flatc" >&2; return 1; }
  # --compile-no-warning-as-error: OpenVINO's CI turns warnings into errors;
  # GCC 12 with libc++ warns in places its CI compilers do not.
  # CPACK_GENERATOR=CONDA-FORGE: OpenVINO's install layout for distributions
  # that package it (lib/, include/, lib/openvino-<ver>/ for the plugins,
  # lib/cmake/openvino<ver>/, no RPATH, no bundled TBB); the default layout is
  # Intel's archive one (runtime/lib/intel64/...).
  # ENABLE_SYSTEM_*: the workspace's TBB, pugixml, protobuf, snappy, gflags and
  # zlib (gflags/zlib: patch 0001); without SYSTEM_TBB OpenVINO downloads a
  # prebuilt Linux TBB. TBBBind (NUMA/hybrid pinning) is also a prebuilt
  # Linux download (with hwloc): off.
  # ENABLE_TEMPLATE: the template plugin is a sample for plugin writers.
  # CMAKE_DISABLE_FIND_PACKAGE_OpenCV: the samples (benchmark_app too) use
  # OpenCV, when they find it, only to read pictures as input; without it
  # they take random or binary input. Not looked for, so that what openvino
  # depends on does not change with what happens to be staged.
  # ENABLE_NCC_STYLE / CLANG_FORMAT: source style checks, which need
  # libclang and do not change the build.
  OV_ARGS=( --compile-no-warning-as-error
    -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN_DIR/qnx-$QNX_ARCH.cmake"
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_POLICY_VERSION_MINIMUM=3.5
    -DCPACK_GENERATOR=CONDA-FORGE
    -DENABLE_INTEL_CPU=ON -DENABLE_INTEL_GPU=OFF -DENABLE_INTEL_NPU=OFF -DENABLE_ONEDNN_FOR_GPU=OFF
    -DENABLE_PYTHON=OFF -DENABLE_WHEEL=OFF -DENABLE_JS=OFF
    -DENABLE_TESTS=OFF -DENABLE_FUNCTIONAL_TESTS=OFF -DENABLE_SAMPLES=ON -DENABLE_TEMPLATE=OFF
    -DTHREADING=TBB -DENABLE_SYSTEM_TBB=ON -DENABLE_TBBBIND_2_5=OFF
    -DENABLE_SYSTEM_PUGIXML=ON -DENABLE_SYSTEM_SNAPPY=ON -DENABLE_SYSTEM_GFLAGS=ON -DENABLE_SYSTEM_ZLIB=ON
    -DENABLE_SYSTEM_PROTOBUF=ON -DProtobuf_PROTOC_EXECUTABLE="$protoc"
    -DENABLE_SYSTEM_FLATBUFFERS=ON -DFlatbuffers_DIR="$fbdir"
    -DENABLE_OV_ONNX_FRONTEND=ON -DENABLE_OV_IR_FRONTEND=ON -DENABLE_OV_TF_FRONTEND=ON
    -DENABLE_OV_TF_LITE_FRONTEND=ON -DENABLE_OV_PADDLE_FRONTEND=ON
    -DENABLE_OV_PYTORCH_FRONTEND=ON -DENABLE_OV_JAX_FRONTEND=ON -DENABLE_OV_GGUF_FRONTEND=ON
    -DENABLE_PROFILING_ITT=OFF -DENABLE_PROFILING_FIRST_INFERENCE=OFF
    -DENABLE_NCC_STYLE=OFF -DENABLE_CLANG_FORMAT=OFF -DCMAKE_DISABLE_FIND_PACKAGE_OpenCV=ON )
  # aarch64: the CPU plugin links the ComputeLibrary component's shared
  # libarm_compute.so (patch 0004) instead of building its own copy with SCons.
  # Its headers come from the staging tree's include directory, which the
  # toolchain file puts on every compile (ARM_COMPUTE_INCLUDE_DIR would add it
  # once more, as -I, in front of OpenVINO's own oneDNN: see patch 0011).
  [ "$QNX_ARCH" = aarch64le ] && OV_ARGS+=( -DARM_COMPUTE_LIB_DIR="$STAGE_SYSROOT$PREFIX/lib" )
  return 0
}
do_configure() { _ov_args || return 1; cmake -S "$S" -B "$B" -G Ninja "${OV_ARGS[@]}"; }
# -k 0: one pass shows every file that fails to compile (the build still fails).
do_build() { cmake --build "$B" -j"$(nproc)" -- -k 0; }
do_install() {
  DESTDIR="$STAGE" cmake --install "$B" || return 1
  # The samples are an install component of their own (samples_bin, not
  # installed by default). benchmark_app (throughput/latency of any model on
  # any device) and hello_query_device (lists the devices and their
  # properties) are tools: bin/. The other samples keep their generic names
  # (hello_classification, sync_benchmark, ...) out of bin/.
  local sb="$B/samples-install"
  rm -rf "$sb"; cmake --install "$B" --component samples_bin --prefix "$sb" || return 1
  mkdir -p "$STAGE$PREFIX/bin" "$STAGE$PREFIX/libexec/openvino"
  local f
  for f in "$sb"/samples_bin/*; do
    case $(basename "$f") in
      benchmark_app|hello_query_device) install -m 755 "$f" "$STAGE$PREFIX/bin/" ;;
      *) install -m 755 "$f" "$STAGE$PREFIX/libexec/openvino/" ;;
    esac
  done
  rm -rf "$sb"
  # Never ship a copy of another component's library (one soname, one
  # package): OpenVINO can install TBB and pugixml next to itself. ($STAGE is
  # this component's own install root here.)
  if find "$STAGE" \( -path '*/runtime/3rdparty*' -o -name 'libtbb*' -o -name 'libpugixml*' \) | grep -q .; then
    echo "OpenVINO installed third-party libraries of its own"; return 1
  fi
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
