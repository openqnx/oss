# python3-torch 2.16.0

> PyTorch for Python: tensors, autograd, neural networks (import torch), on the pytorch component's libtorch

**🟡 Runtime-standalone** — Needs other components **to build** (listed below), but what it installs runs on the target **on its own**.

| | |
|---|---|
| Upstream | https://github.com/pytorch/pytorch.git (tag `v2.16.0`) |
| Build system | custom (see recipe) |
| QNX patches | 3 |
| Build dependencies | [`pytorch`](../pytorch/) [`python3`](../python3/) [`numpy`](../numpy/) [`python3-typing-extensions`](../python3-typing-extensions/) [`python3-sympy`](../python3-sympy/) [`python3-networkx`](../python3-networkx/) [`python3-jinja2`](../python3-jinja2/) [`python3-fsspec`](../python3-fsspec/) [`python3-filelock`](../python3-filelock/) [`python3-setuptools`](../python3-setuptools/) |
| Run-time dependencies | none (QNX SDP only) |
| Targets | QNX SDP 8.0 — `aarch64le`, `x86_64` |
| On-target test | [`test_python3_torch`](../../tests/src/) |

## Install and remove on a target

No build needed: prebuilt packages for `x86_64` and `aarch64`, installed under `/data/oss` (with `/usr/local` linked to `/data/oss/usr/local`; [INSTALL.md](../../INSTALL.md) step 1 prepares a target). Package: `python3-torch`.

Each package's page gives the exact file, URL, SHA-256 and dependencies per architecture: [`python3-torch`](https://openqnx.github.io/oss/package/x86_64/python3-torch.html) ([aarch64](https://openqnx.github.io/oss/package/aarch64/python3-torch.html)).

| Method | Install | Remove |
|---|---|---|
| **A.** [apk](../../INSTALL.md#2a-install-with-apk) | `apk add python3-torch` (dependencies come along); one version: `apk add python3-torch=<version>` | `apk del python3-torch` (also removes dependencies nothing else needs) |
| **B-1.** [oss-get](../../target/oss-get) | `oss-get update && oss-get install python3-torch` (dependencies first) | `oss-get remove python3-torch` (its files only: the dependencies stay) |
| **B-2.** by hand | download, check, save the file list, unpack (below) | delete the listed files (below) |

```sh
# on the QNX target, as root
apk add qnx-test-python3-torch && /usr/local/bin/qnx-port-tests/test_python3_torch    # its on-target test, from tests-8.0.6-<arch>-p
apk del python3-torch qnx-test-python3-torch
```

By hand (B-2), from the release `packages-8.0.6-<arch>-p`; take `<file>` and `<sha256>` from the package's page (or its release's `INDEX`: `name|version|depends|file|sha256|...`), and install its dependencies first, the same way:

```sh
GH=https://github.com/openqnx/oss/releases/download
mkdir -p /data/oss/dl /data/oss/var/lib/manual && cd /data/oss/dl
curl -fsSLO $GH/packages-8.0.6-<arch>-p/<file>
[ "$(openssl dgst -sha256 <file> | sed 's/.*= *//')" = <sha256> ] && echo OK || echo BAD
gzip -dc <file> | tar -tf - | grep -v '/$' > /data/oss/var/lib/manual/python3-torch.list
gzip -dc <file> | (cd /data/oss && tar -xf -) && rm <file>
# remove: exactly the files it installed
cd /data/oss && while read -r f; do rm -f "$f"; done < var/lib/manual/python3-torch.list
rm var/lib/manual/python3-torch.list
```

With B-1 and B-2 the dependencies stay installed after a remove: remove them too only if no other installed package needs them (`oss-get remove` refuses one that is still needed). Use one method per `/data/oss`: apk and oss-get do not know about files unpacked by hand. Then `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)` sets `PATH` and `LD_LIBRARY_PATH`; [docs/packages.md](../../docs/packages.md) has the details, and your own build can be served from `dists/` ([`scripts/serve-dists`](../../scripts/serve-dists)).

## Build it from upstream

Every step below can be run by hand. `./scripts/qnxbuild python3-torch` performs exactly the same steps (2–5) in one command.

### 1. Build environment

A Linux host with QNX SDP 8.0 installed and licensed — or the container in [`docker/`](../../docs/build-environment.md), which needs only the SDP mounted. Then, from the repository root:

```bash
export QNX_SDP_ROOT=$HOME/qnx800      # your SDP 8.0 installation
./scripts/build-host-tools.sh          # once per machine
source ./env.sh aarch64le              # or x86_64; once per shell
```

`env.sh` sets up the cross compiler (`qcc`/`q++`), the staging tree `stage/<arch>/usr/local` (= `/usr/local` on the target), pkg-config, and the CMake/Meson toolchain files.

**Build the dependencies first** (29 component(s)), or let `qnxbuild` do it:

```bash
./scripts/qnxbuild pytorch python3 numpy python3-typing-extensions python3-sympy python3-networkx python3-jinja2 python3-fsspec python3-filelock python3-setuptools
```

<details><summary>Full build chain (29)</summary>

[`abseil`](../abseil/) [`bzip2`](../bzip2/) [`expat`](../expat/) [`gdbm`](../gdbm/) [`gettext`](../gettext/) [`libffi`](../libffi/) [`libiconv`](../libiconv/) [`libunistring`](../libunistring/) [`ncurses`](../ncurses/) [`numpy`](../numpy/) [`openblas`](../openblas/) [`openssl`](../openssl/) [`protobuf`](../protobuf/) [`python3`](../python3/) [`python3-filelock`](../python3-filelock/) [`python3-fsspec`](../python3-fsspec/) [`python3-jinja2`](../python3-jinja2/) [`python3-markupsafe`](../python3-markupsafe/) [`python3-mpmath`](../python3-mpmath/) [`python3-networkx`](../python3-networkx/) [`python3-setuptools`](../python3-setuptools/) [`python3-sympy`](../python3-sympy/) [`python3-typing-extensions`](../python3-typing-extensions/) [`pytorch`](../pytorch/) [`readline`](../readline/) [`sqlite`](../sqlite/) [`xz`](../xz/) [`zlib`](../zlib/) [`zstd`](../zstd/)
</details>

### 2. Get the upstream source

```bash
git clone --depth 1 -b v2.16.0 --recurse-submodules --shallow-submodules \
    https://github.com/pytorch/pytorch.git src/python3-torch
```

### 3. Apply the QNX patches

3 patch(es), each a separate file in [`patches/`](patches/), applied in order:

```bash
patch -p1 -d src/python3-torch < ports/python3-torch/patches/0001-dataloader-sa-restart.patch
patch -p1 -d src/python3-torch < ports/python3-torch/patches/0002-byte-order-qnx-swap-value.patch
patch -p1 -d src/python3-torch < ports/python3-torch/patches/0003-libtorchless-use-rpc-with-distributed.patch
```

**[`0001-dataloader-sa-restart.patch`](patches/0001-dataloader-sa-restart.patch)** — DataLoader: SA_RESTART on QNX

> torch/csrc/DataLoader.cpp installs the DataLoader workers' SIGBUS, SIGSEGV,
> SIGFPE and SIGTERM handlers with SA_RESTART. QNX 8.0's <signal.h> has that
> flag commented out ("not supported yet"), so the file does not compile
> ("'SA_RESTART' was not declared in this scope"). The handlers never return
> to the interrupted call -- they re-raise the signal with its default action
> or call _exit() -- so no call is ever restarted and the flag is defined as 0
> on QNX.

Touches: `torch/csrc/DataLoader.cpp` · Upstream status: QNX-specific

**[`0002-byte-order-qnx-swap-value.patch`](patches/0002-byte-order-qnx-swap-value.patch)** — byte_order.h: byte swaps that return a value on QNX

> The QNX branch of torch/csrc/utils/byte_order.h (from the pytorch
> component's QNX patch) defines thp_bswap16/32/64 as ENDIAN_SWAP16/32/64
> without including <gulliver.h>, where QNX declares them -- and those macros
> take a pointer and swap in place, while thp_bswap*() is used as an
> expression that returns the swapped value. libtorch never expands the
> macros, so it builds; the Python bindings do (Storage.byteswap in
> torch/csrc/StorageMethods.cpp): "'ENDIAN_SWAP16' was not declared in this
> scope". The compiler's __builtin_bswap16/32/64 are used instead (QNX's
> compiler is GCC; they are what <gulliver.h>'s value-returning ENDIAN_RET*
> expand to), which keeps <gulliver.h> and what it includes out of this
> widely included header.

Touches: `torch/csrc/utils/byte_order.h` · Upstream status: QNX-specific

**[`0003-libtorchless-use-rpc-with-distributed.patch`](patches/0003-libtorchless-use-rpc-with-distributed.patch)** — torch_python: USE_RPC only with USE_DISTRIBUTED when libtorch is prebuilt

> With BUILD_LIBTORCHLESS (the Python bindings built against an installed
> libtorch) torch/CMakeLists.txt repeats the compile definitions torch_cpu
> would have exported. caffe2/CMakeLists.txt gives torch_cpu USE_RPC only
> inside if(USE_DISTRIBUTED); the repeated one is unconditional (NOT WIN32).
> The QNX libtorch is built with USE_DISTRIBUTED=OFF, so the bindings got
> USE_RPC without the distributed headers: "torch/csrc/jit/python/
> pybind_utils.h:505: error: 'distributed' is not a member of 'torch'".
> Same condition as torch_cpu's.
>
> USE_DISTRIBUTED=OFF on any platform has it)

Touches: `torch/CMakeLists.txt` · Upstream status: not submitted (a build with BUILD_LIBTORCHLESS=ON and

### 4. Configure, build and install into the staging tree

This component uses its own build steps (`do_configure`, `do_build`, `do_install`), run with `S` = the source tree, `B` = the build directory:

```bash
S=src/python3-torch; B=build/$QNX_ARCH/python3-torch; mkdir -p $B
```

```bash
do_configure() {
  local lt="$STAGE$PT_LIBDIR" sp="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages" pt i args=()
  local npv; npv=$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/numpy/recipe.sh")
  [ -f "$lt/libtorch.so" ] && [ -f "$lt/libtorch_cpu.so" ] && [ -f "$lt/libc10.so" ] || { echo "no staged libtorch in $lt: build the pytorch component first"; return 1; }
  [ -f "$sp/numpy/_core/include/numpy/arrayobject.h" ] || { echo "staged numpy headers missing"; return 1; }
  # The build venv: PyTorch's build requirements (pyproject.toml,
  # [build-system] requires). numpy is the build machine's, of the target's
  # version: the code generators only need it importable; the headers used
  # are the staged ones (Python_NumPy_INCLUDE_DIR below).
  qnx_py_venv "scikit-build-core>=1.0" "packaging>=24.2" pyyaml "typing-extensions>=4.13.0" six "numpy==$npv" || return 1
  # The pytorch component's configuration: its do_configure is run with
  # "cmake" replaced by a function that prints the arguments of its last
  # command, the configure of the PyTorch tree. Everything before that is
  # done for real, and is needed here too: SLEEF's build-machine helper
  # programs (kept in build/host, built only when missing), the check for the
  # build-machine protoc, and the copy of the bundled XNNPACK headers in
  # $B/xnnpack-include that its CFLAGS name.
  mapfile -t pt < <( source "$RECIPE_DIR/pytorch/recipe.sh" >/dev/null 2>&1
                     printf '%s\n' "$VERSION"
                     cmake() { printf '%s\n' "CFLAGS=$CFLAGS" "CXXFLAGS=$CXXFLAGS" "$@" >&3; }
                     do_configure 3>&1 1>&2 )
  [ "${pt[0]}" = "$VERSION" ] || { echo "ports/pytorch builds ${pt[0]}, this recipe $VERSION: update the two together"; return 1; }
  [ "${#pt[@]}" -gt 20 ] && [[ "${pt[1]}" == CFLAGS=* ]] && [[ "${pt[2]}" == CXXFLAGS=* ]] || { echo "no CMake arguments from ports/pytorch"; return 1; }
  for ((i = 3; i < ${#pt[@]}; i++)); do
    case "${pt[i]}" in
      -S|-B|-G) i=$((i + 1)) ;;          # source, build directory, generator: scikit-build-core's
      *) args+=( "${pt[i]}" ) ;;
    esac
  done
  # pytorch's arguments first: a later -D wins.
  args+=(
    -DBUILD_PYTHON=ON -DBUILD_LIBTORCHLESS=ON -DUSE_NUMPY=ON
    # torch_python is linked with ${TORCH_LIB} alone, and libtorch.so is only
    # a stub that needs libtorch_cpu.so. Naming all three puts all three in
    # libtorch_python.so's DT_NEEDED, where its own run path finds them:
    # libtorch.so's run path is $ORIGIN, which QNX's loader does not follow
    # to libtorch_cpu.so.
    "-DTORCH_LIB:STRING=$lt/libtorch.so;$lt/libtorch_cpu.so;$lt/libc10.so"
    # The build machine's Python 3.14 of the venv runs the code generators;
    # the headers are the target's (the build machine's pyconfig.h is
    # Linux's), and so are numpy's.
    -DPython_EXECUTABLE="$B/venv/bin/python"
    -DPython_INCLUDE_DIR="$STAGE$PREFIX/include/python$QNX_PYV"
    -DPython_NumPy_INCLUDE_DIR="$sp/numpy/_core/include"
  )
  # Kept for do_build: the arguments as CMAKE_ARGS (scikit-build-core splits
  # it like a shell; it drops the CMAKE_INSTALL_PREFIX of pytorch's
  # arguments, which the wheel build sets itself), and pytorch's compiler
  # flags.
  printf '%q ' "${args[@]}" > "$B/cmake-args" || return 1
  printf '%s\n' "${pt[1]#CFLAGS=}" > "$B/cflags"; printf '%s\n' "${pt[2]#CXXFLAGS=}" > "$B/cxxflags"
  echo "-- CMake arguments: $(cat "$B/cmake-args")"
}
```

```bash
do_build() {
  CMAKE_ARGS="$(cat "$B/cmake-args")" CMAKE_GENERATOR=Ninja \
  CFLAGS="$(cat "$B/cflags")" CXXFLAGS="$(cat "$B/cxxflags")" \
  LDFLAGS="-Wl,-rpath,$PT_LIBDIR -Wl,-rpath,$PT_PYDIR/lib -Wl,-rpath-link,$STAGE$PT_LIBDIR" \
  LIBTORCH_LIB_PATH="$STAGE$PT_LIBDIR" \
  PYTORCH_BUILD_VERSION="$VERSION" PYTORCH_BUILD_NUMBER=1 \
  qnx_py_wheel --skip-dependency-check -Cbuild.tool-args=-k0 -Cbuild-dir="$B/build" -Ccmake.python-hints=false -Csearch.site-packages=false
}
```

```bash
do_install() {
  local sp="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages" re="$QNX_HOST/usr/bin/nto${QNX_CPU}-readelf" t f n
  grep -q '^USE_NUMPY:BOOL=ON' "$B/build/CMakeCache.txt" || { echo "the build turned USE_NUMPY off (numpy headers not found)"; return 1; }
  qnx_py_install || return 1
  t="$sp/torch"
  [ -f "$t/_C.cpython-${QNX_PYV/./}.so" ] || { echo "no torch/_C.cpython-${QNX_PYV/./}.so: $(ls "$t" | grep '^_C\.')"; return 1; }
  [ -f "$t/lib/libtorch_python.so" ] && [ -f "$t/lib/libshm.so" ] && [ -f "$t/bin/torch_shm_manager" ] || { echo "libtorch_python.so, libshm.so or torch_shm_manager missing"; return 1; }
  chmod 755 "$t/bin/torch_shm_manager"       # unzipping does not keep the mode
  rm -rf "$t/include" "$t/share" "$t/lib/cmake" "$t/lib/pkgconfig" "$t/lib/libnnapi_backend.so"
  find "$t/lib" -name '*.a' -delete
  # Nothing of libtorch itself may be in this package (one copy per soname).
  for f in libtorch.so libtorch_cpu.so libc10.so libtorch_global_deps.so; do
    [ ! -e "$t/lib/$f" ] || { echo "the wheel carries its own $f"; return 1; }
  done
  echo "-- shared objects and programs of the package:"; find "$sp" -type f \( -name '*.so' -o -name '*.so.*' -o -path '*/bin/*' \) | sed "s#^$sp/#   #" | LC_ALL=C sort
  # Their run paths and what they need.
  for f in "$t/_C.cpython-${QNX_PYV/./}.so" "$t/lib/libtorch_python.so" "$t/lib/libshm.so" "$t/bin/torch_shm_manager"; do
    echo "-- $(basename "$f"):"; "$re" -d "$f" | grep -E 'NEEDED|RPATH|RUNPATH' | sed 's/^ *0x[0-9a-f]* */   /'
    "$re" -d "$f" | grep -E 'RPATH|RUNPATH' | grep -qF "$PT_LIBDIR" || { echo "$(basename "$f") has no run path $PT_LIBDIR"; return 1; }
    ! "$re" -d "$f" | grep -q 'NEEDED.*libpython' || { echo "$(basename "$f") links libpython"; return 1; }
  done
  for n in libtorch.so libtorch_cpu.so libc10.so; do
    "$re" -d "$t/lib/libtorch_python.so" | grep -q "NEEDED.*\[$n\]" || { echo "libtorch_python.so does not need $n"; return 1; }
  done
  # From torch/lib up to $PREFIX (lib/python3.14/site-packages/torch/lib);
  # the link's target is in the pytorch component.
  ln -s "../../../../../opt/pytorch/lib/libtorch_global_deps.so" "$t/lib/libtorch_global_deps.so"
  [ -f "$STAGE_SYSROOT$PT_LIBDIR/libtorch_global_deps.so" ] || { echo "no staged libtorch_global_deps.so for the link"; return 1; }
  "$WS/hosttools/bin/python$QNX_PYV" - "$sp" <<'PY' || return 1
import base64, csv, glob, hashlib, os, sys
sp = sys.argv[1]
rec, = glob.glob(os.path.join(sp, "torch-*.dist-info", "RECORD"))
rows = []
for r in csv.reader(open(rec, newline="")):
    p = os.path.join(sp, r[0])
    if not os.path.isfile(p):
        continue                     # taken out above
    if r[1]:
        d = open(p, "rb").read()
        r = [r[0], "sha256=" + base64.urlsafe_b64encode(hashlib.sha256(d).digest()).rstrip(b"=").decode(), str(len(d))]
    rows.append(r)
csv.writer(open(rec, "w", newline=""), lineterminator="\n").writerows(rows)
print("-- RECORD: %d files" % len(rows))
PY
  # torchrun, torchfrtrace
  qnx_py_scripts "$B"/wheel/*.whl
}
```

Why the configuration looks like this (from [`recipe.sh`](recipe.sh)):

- PyTorch's Python package (import torch: tensors, autograd, torch.nn, torch.optim, torch.jit, save/load, the numpy bridge) for the ported python3 and numpy -- as a component of its own, so that the pytorch component (the C++ library, libtorch) does not come to depend on python3. What is built: PyTorch's "Python only" build (BUILD_LIBTORCHLESS, upstream's BUILD_PYTHON_ONLY split): libtorch_python.so, the extension module torch/_C.cpython-314.so, libshm.so and torch_shm_manager, linked to the libtorch.so, libtorch_cpu.so and libc10.so the pytorch component installed (LIBTORCH_LIB_PATH). None of those three is built or packaged here: there is one copy of libtorch on a target, in /usr/local/opt/pytorch/lib. The same release, the same QNX patches and the same CMake options as the pytorch component (the VERSION/GIT/REF line above must be that of ports/pytorch/recipe.sh): the headers this build compiles against, the generated ones included, have to describe the libtorch it links. The patches and the options are read from ports/pytorch, not copied. patches/ here holds only what the Python sources (torch/csrc, torch/lib/libshm) need on QNX. The source tree is this component's own: the wheel build writes generated files into it (torch/version.py, the .pyi stubs).
- numpy: torch.from_numpy()/Tensor.numpy() are compiled in (USE_NUMPY) against numpy's C API headers. The others are what the torch wheel requires at run time (upstream's metadata: tools/metadata/dependencies.py).
- Python modules are imported, not linked: what they need is named here. libtorch lives in opt/pytorch/lib, which packages do not list as provided libraries, so the pytorch component is named here too.
- Where things are on a target. QNX's loader does not expand $ORIGIN (the run path upstream gives these binaries), so they get absolute run paths: libtorch's directory, and torch/lib for _C -> libtorch_python.so and torch_shm_manager -> libshm.so.
- The wheel, by PyTorch's own build (pyproject.toml: scikit-build-core, which configures, builds and installs the CMake project and collects the Python packages torch, torchgen and functorch), run by the build venv with the target's sysconfig data (qnx_py_wheel): the extension suffix (.cpython-314.so) and the wheel's platform come from there. - cmake.python-hints=false, search.site-packages=false: scikit-build-core otherwise gives CMake the build machine's Python headers and puts the venv's site-packages on CMAKE_PREFIX_PATH. - PYTORCH_BUILD_VERSION/NUMBER: torch.__version__ is "2.16.0", as in upstream's release wheels (the tag's version.txt says 2.16.0a0, and a build from git appends the commit). - BUILD_PYTHON_ONLY is not set in the environment (BUILD_LIBTORCHLESS=ON is given to CMake instead): from the environment it also adds upstream's separate libtorch wheel ("torch_no_python") to the wheel's requirements, which is not how libtorch is installed here. - --skip-dependency-check: the build requirements are in the venv; CMake and Ninja are the build image's, not Python packages. - build.tool-args=-k0: Ninja goes on after a failed file, so one run of this half-hour build lists every file that does not compile. - LDFLAGS: the absolute run paths (see PT_LIBDIR above). CMake keeps them when it replaces its build run path at install. And -rpath-link to the staged libtorch: torch_shm_manager is linked with libshm.so, which needs libtorch_cpu.so, and the linker has to find that to link a program ("libtorch_cpu.so, needed by lib/libshm.so, not found").
- The wheel is unpacked into site-packages, then: - what belongs to the pytorch component is taken out: the C++ headers and CMake package files (torch/include, torch/share/cmake; pytorch has them in /usr/local/opt/pytorch) and the static third_party libraries; - libnnapi_backend.so (the Android NNAPI delegate) is left out; - torch/lib/libtorch_global_deps.so becomes a link to the pytorch component's: "import torch" loads it by that path first, and in upstream's split the libtorch wheel puts it there; - RECORD lists what is left.

Or all of steps 2–4 at once: `./scripts/qnxbuild -a $QNX_ARCH python3-torch`.

### 5. What it installs

2846 files under `/usr/local`, 2 programs.

```
/usr/local/bin/torchfrtrace
/usr/local/bin/torchrun
```

The complete list is `stage/<arch>/.manifest/python3-torch` after a build.

### 6. Package it for the target

```bash
./scripts/qnxpkg -a $QNX_ARCH --key keys/private/<key>.rsa python3-torch
ls dists/8.0/*/ | grep '^python3-torch-'
```

This writes `python3-torch-<ver>-r0.tar.gz` (run time), the matching `.apk` files, and updates the repository index. The run-time dependencies recorded in the package are computed from the binaries.

## Run it on a target

Serve your build from `dists/` and install it with apk:

```bash
./scripts/serve-dists &                                  # on the build host: http://<host>:8000
./scripts/target-bootstrap <target> -r http://<host>:8000  # once per target
```
```sh
# on the target
. /data/oss/etc/oss-env.sh
apk update && apk add python3-torch
```

or copy the tarball and unpack it yourself:

```bash
scp dists/8.0/aarch64/python3-torch-*-r0.tar.gz root@<target>:/data/
ssh root@<target> 'mkdir -p /data/oss && cd /data/oss && tar xzf /data/python3-torch-*-r0.tar.gz'
```

QNX has no `ld.so.conf`; make the libraries findable with `. /data/oss/etc/oss-env.sh` (apk) or `eval $(oss-get env)`.

### Test

[`test_python3_torch`](../../tests/src/) links python3-torch the way an application would and checks its core API on the target. It is a package of its own, `qnx-test-python3-torch`, in the tests repository (`test_suites/8.0/<arch>/`, `scripts/qnxpkg --tests`; on GitHub the release `tests-8.0.6-<arch>-p`), which apk-setup adds next to the package repository:

```sh
# on the target
apk add qnx-test-python3-torch
/usr/local/bin/qnx-port-tests/test_python3_torch
```

```
== python3-torch ==
  ok   ...
PASS python3-torch
```

`apk add qnx-port-tests` adds `run-on-target.sh`, which runs every installed test. Without apk: `./tests/build-tests.sh $QNX_ARCH`, copy `stage/$QNX_ARCH/usr/local/bin/qnx-port-tests/test_python3_torch` over and run it with `LD_LIBRARY_PATH=/usr/local/lib`; `./tests/make-bundle.sh && ./tests/deploy-and-run.sh <arch> <target>` runs every test at once.

## How it was verified

1. **Built** from the original source with the patches above for `aarch64le`, `x86_64`, by `scripts/qnxbuild` from a clean build directory.
2. **Staging audits** (`scripts/check-all`) over what it installs: every undefined symbol resolvable, no library taken from the SDP where this tree builds one, development links present, no duplicate files, no host binaries or build paths, no private copies of libc, every DT_NEEDED a plain soname.
3. **On the target**: [`test_python3_torch`](../../tests/src/) -- a program linked against python3-torch the way an application would be -- run on QNX 8.0, each check printing `ok`/`FAIL`:

   - torch.__version__ is 2.16.0 (…)
   - the installed distribution \"torch\" is 2.16.0
   - torch.__config__.show() describes the build
   - CPU only: torch.cuda.is_available() is False
   - built with the numpy bridge
   - arange(12).reshape(3,4): int64, sum 66
   - transpose
   - integer matrix product a @ a.T
   - broadcasting a row over a matrix
   - boolean mask and slices
   - float32 mean 2.5, product 24
   - exp/log, sqrt, sin^2 + cos^2
   - std 1.29099 and Frobenius norm sqrt(30)
   - sort with indices
   - argmax along a dimension
   - cat and stack
   - dtype conversions
   - round half to even
   - einsum matrix product
   - complex tensors
   - inf and nan
   - in-place updates
   - linspace, eye
   - where and clamp
   - Storage.byteswap of 16, 32 and 64-bit elements
   - ... and 57 more

Results recorded in [`tests/results/`](../../tests/results/) (`scripts/record-results`, `scripts/verify-on-target`):

| Arch | Target | Installed from | Version | Result | Date | Log |
|---|---|---|---|---|---|---|
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-torch 2.15.0-r0 | ❌ FAIL | 2026-12-15 | [log](../../tests/logs/8.0.6/aarch64le/python3-torch-2.15.0-r0.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-torch 2.15.0-r1 | ✅ PASS | 2026-12-16 | [log](../../tests/logs/8.0.6/aarch64le/python3-torch-2.15.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-torch 2.15.0-r1 | ✅ PASS | 2026-12-18 | [log](../../tests/logs/8.0.6/aarch64le/python3-torch-2.15.0-r1.log) |
| aarch64le | QEMU aarch64le, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-torch 2.16.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/aarch64le/python3-torch-2.16.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-torch 2.15.0-r0 | ❌ FAIL | 2026-12-15 | [log](../../tests/logs/8.0.6/x86_64/python3-torch-2.15.0-r0.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-torch 2.15.0-r1 | ✅ PASS | 2026-12-16 | [log](../../tests/logs/8.0.6/x86_64/python3-torch-2.15.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-torch 2.15.0-r1 | ✅ PASS | 2026-12-18 | [log](../../tests/logs/8.0.6/x86_64/python3-torch-2.15.0-r1.log) |
| x86_64 | QEMU x86_64, vanilla mkqnximage image (SDP 8.0.6) | apk:local-dists | python3-torch 2.16.0-r0 | ✅ PASS | 2026-12-29 | [log](../../tests/logs/8.0.6/x86_64/python3-torch-2.16.0-r0.log) |

The targets are stock QNX SDP 8.0 QEMU images; [docs/qemu-test-vms.md](../../docs/qemu-test-vms.md) shows how to build the same ones and run the same commands yourself.

## Versions

This recipe builds **2.16.0**. Kept from earlier: `2.15.0` ([recipe and patches](versions/2.15.0/)). Every version stays available: packages in `dists/8.0/<arch>/` (`apk add python3-torch=<version>`), sources in `ported/python3-torch/<version>/`, results per version in `tests/results/`. Newer upstream releases: `scripts/check-updates python3-torch`; port one with `scripts/port-update python3-torch`.

<details><summary>recipe.sh</summary>

```bash
VERSION=2.16.0; GIT=https://github.com/pytorch/pytorch.git; REF=v2.16.0
# PyTorch's Python package (import torch: tensors, autograd, torch.nn,
# torch.optim, torch.jit, save/load, the numpy bridge) for the ported python3
# and numpy -- as a component of its own, so that the pytorch component (the
# C++ library, libtorch) does not come to depend on python3.
#
# What is built: PyTorch's "Python only" build (BUILD_LIBTORCHLESS, upstream's
# BUILD_PYTHON_ONLY split): libtorch_python.so, the extension module
# torch/_C.cpython-314.so, libshm.so and torch_shm_manager, linked to the
# libtorch.so, libtorch_cpu.so and libc10.so the pytorch component installed
# (LIBTORCH_LIB_PATH). None of those three is built or packaged here: there is
# one copy of libtorch on a target, in /usr/local/opt/pytorch/lib.
#
# The same release, the same QNX patches and the same CMake options as the
# pytorch component (the VERSION/GIT/REF line above must be that of
# ports/pytorch/recipe.sh): the headers this build compiles against, the
# generated ones included, have to describe the libtorch it links. The patches
# and the options are read from ports/pytorch, not copied. patches/ here holds
# only what the Python sources (torch/csrc, torch/lib/libshm) need on QNX.
# The source tree is this component's own: the wheel build writes generated
# files into it (torch/version.py, the .pyi stubs).
do_fetch() {
  local p
  git clone -q --depth 1 --branch "$REF" "$GIT" "$SRCROOT" || return 1
  git -C "$SRCROOT" submodule update -q --init --recursive --depth 1 || return 1
  for p in "$RECIPE_DIR"/pytorch/patches/*.patch; do
    echo "-- patch (pytorch) $(basename "$p")"
    patch -p1 -d "$SRCROOT" < "$p" || { rm -rf "$SRCROOT"; return 1; }
  done
  # ... and the pytorch recipe's do_patch: the QNX changes to the third_party
  # submodules (ports/pytorch/deps).
  ( source "$RECIPE_DIR/pytorch/recipe.sh" >/dev/null && do_patch ) || { rm -rf "$SRCROOT"; return 1; }
}
# numpy: torch.from_numpy()/Tensor.numpy() are compiled in (USE_NUMPY) against
# numpy's C API headers. The others are what the torch wheel requires at run
# time (upstream's metadata: tools/metadata/dependencies.py).
DEPS="pytorch python3 numpy python3-typing-extensions python3-sympy python3-networkx python3-jinja2 python3-fsspec python3-filelock python3-setuptools"
# Python modules are imported, not linked: what they need is named here.
# libtorch lives in opt/pytorch/lib, which packages do not list as provided
# libraries, so the pytorch component is named here too.
RUNTIME_DEPS="pytorch python3 numpy python3-typing-extensions python3-sympy python3-networkx python3-jinja2 python3-fsspec python3-filelock python3-setuptools"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"      # QNX_PYV, the build venv, qnx_py_wheel
# Where things are on a target. QNX's loader does not expand $ORIGIN (the run
# path upstream gives these binaries), so they get absolute run paths:
# libtorch's directory, and torch/lib for _C -> libtorch_python.so and
# torch_shm_manager -> libshm.so.
PT_LIBDIR="$PREFIX/opt/pytorch/lib"
PT_PYDIR="$PREFIX/lib/python$QNX_PYV/site-packages/torch"
do_configure() {
  local lt="$STAGE$PT_LIBDIR" sp="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages" pt i args=()
  local npv; npv=$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/numpy/recipe.sh")
  [ -f "$lt/libtorch.so" ] && [ -f "$lt/libtorch_cpu.so" ] && [ -f "$lt/libc10.so" ] || { echo "no staged libtorch in $lt: build the pytorch component first"; return 1; }
  [ -f "$sp/numpy/_core/include/numpy/arrayobject.h" ] || { echo "staged numpy headers missing"; return 1; }
  # The build venv: PyTorch's build requirements (pyproject.toml,
  # [build-system] requires). numpy is the build machine's, of the target's
  # version: the code generators only need it importable; the headers used
  # are the staged ones (Python_NumPy_INCLUDE_DIR below).
  qnx_py_venv "scikit-build-core>=1.0" "packaging>=24.2" pyyaml "typing-extensions>=4.13.0" six "numpy==$npv" || return 1
  # The pytorch component's configuration: its do_configure is run with
  # "cmake" replaced by a function that prints the arguments of its last
  # command, the configure of the PyTorch tree. Everything before that is
  # done for real, and is needed here too: SLEEF's build-machine helper
  # programs (kept in build/host, built only when missing), the check for the
  # build-machine protoc, and the copy of the bundled XNNPACK headers in
  # $B/xnnpack-include that its CFLAGS name.
  mapfile -t pt < <( source "$RECIPE_DIR/pytorch/recipe.sh" >/dev/null 2>&1
                     printf '%s\n' "$VERSION"
                     cmake() { printf '%s\n' "CFLAGS=$CFLAGS" "CXXFLAGS=$CXXFLAGS" "$@" >&3; }
                     do_configure 3>&1 1>&2 )
  [ "${pt[0]}" = "$VERSION" ] || { echo "ports/pytorch builds ${pt[0]}, this recipe $VERSION: update the two together"; return 1; }
  [ "${#pt[@]}" -gt 20 ] && [[ "${pt[1]}" == CFLAGS=* ]] && [[ "${pt[2]}" == CXXFLAGS=* ]] || { echo "no CMake arguments from ports/pytorch"; return 1; }
  for ((i = 3; i < ${#pt[@]}; i++)); do
    case "${pt[i]}" in
      -S|-B|-G) i=$((i + 1)) ;;          # source, build directory, generator: scikit-build-core's
      *) args+=( "${pt[i]}" ) ;;
    esac
  done
  # pytorch's arguments first: a later -D wins.
  args+=(
    -DBUILD_PYTHON=ON -DBUILD_LIBTORCHLESS=ON -DUSE_NUMPY=ON
    # torch_python is linked with ${TORCH_LIB} alone, and libtorch.so is only
    # a stub that needs libtorch_cpu.so. Naming all three puts all three in
    # libtorch_python.so's DT_NEEDED, where its own run path finds them:
    # libtorch.so's run path is $ORIGIN, which QNX's loader does not follow
    # to libtorch_cpu.so.
    "-DTORCH_LIB:STRING=$lt/libtorch.so;$lt/libtorch_cpu.so;$lt/libc10.so"
    # The build machine's Python 3.14 of the venv runs the code generators;
    # the headers are the target's (the build machine's pyconfig.h is
    # Linux's), and so are numpy's.
    -DPython_EXECUTABLE="$B/venv/bin/python"
    -DPython_INCLUDE_DIR="$STAGE$PREFIX/include/python$QNX_PYV"
    -DPython_NumPy_INCLUDE_DIR="$sp/numpy/_core/include"
  )
  # Kept for do_build: the arguments as CMAKE_ARGS (scikit-build-core splits
  # it like a shell; it drops the CMAKE_INSTALL_PREFIX of pytorch's
  # arguments, which the wheel build sets itself), and pytorch's compiler
  # flags.
  printf '%q ' "${args[@]}" > "$B/cmake-args" || return 1
  printf '%s\n' "${pt[1]#CFLAGS=}" > "$B/cflags"; printf '%s\n' "${pt[2]#CXXFLAGS=}" > "$B/cxxflags"
  echo "-- CMake arguments: $(cat "$B/cmake-args")"
}
# The wheel, by PyTorch's own build (pyproject.toml: scikit-build-core, which
# configures, builds and installs the CMake project and collects the Python
# packages torch, torchgen and functorch), run by the build venv with the
# target's sysconfig data (qnx_py_wheel): the extension suffix
# (.cpython-314.so) and the wheel's platform come from there.
#  - cmake.python-hints=false, search.site-packages=false: scikit-build-core
#    otherwise gives CMake the build machine's Python headers and puts the
#    venv's site-packages on CMAKE_PREFIX_PATH.
#  - PYTORCH_BUILD_VERSION/NUMBER: torch.__version__ is "2.16.0", as in
#    upstream's release wheels (the tag's version.txt says 2.16.0a0, and a
#    build from git appends the commit).
#  - BUILD_PYTHON_ONLY is not set in the environment (BUILD_LIBTORCHLESS=ON
#    is given to CMake instead): from the environment it also adds upstream's
#    separate libtorch wheel ("torch_no_python") to the wheel's requirements,
#    which is not how libtorch is installed here.
#  - --skip-dependency-check: the build requirements are in the venv; CMake
#    and Ninja are the build image's, not Python packages.
#  - build.tool-args=-k0: Ninja goes on after a failed file, so one run of
#    this half-hour build lists every file that does not compile.
#  - LDFLAGS: the absolute run paths (see PT_LIBDIR above). CMake keeps them
#    when it replaces its build run path at install. And -rpath-link to the
#    staged libtorch: torch_shm_manager is linked with libshm.so, which
#    needs libtorch_cpu.so, and the linker has to find that to link a
#    program ("libtorch_cpu.so, needed by lib/libshm.so, not found").
do_build() {
  CMAKE_ARGS="$(cat "$B/cmake-args")" CMAKE_GENERATOR=Ninja \
  CFLAGS="$(cat "$B/cflags")" CXXFLAGS="$(cat "$B/cxxflags")" \
  LDFLAGS="-Wl,-rpath,$PT_LIBDIR -Wl,-rpath,$PT_PYDIR/lib -Wl,-rpath-link,$STAGE$PT_LIBDIR" \
  LIBTORCH_LIB_PATH="$STAGE$PT_LIBDIR" \
  PYTORCH_BUILD_VERSION="$VERSION" PYTORCH_BUILD_NUMBER=1 \
  qnx_py_wheel --skip-dependency-check -Cbuild.tool-args=-k0 -Cbuild-dir="$B/build" -Ccmake.python-hints=false -Csearch.site-packages=false
}
# The wheel is unpacked into site-packages, then:
#  - what belongs to the pytorch component is taken out: the C++ headers and
#    CMake package files (torch/include, torch/share/cmake; pytorch has them
#    in /usr/local/opt/pytorch) and the static third_party libraries;
#  - libnnapi_backend.so (the Android NNAPI delegate) is left out;
#  - torch/lib/libtorch_global_deps.so becomes a link to the pytorch
#    component's: "import torch" loads it by that path first, and in
#    upstream's split the libtorch wheel puts it there;
#  - RECORD lists what is left.
do_install() {
  local sp="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages" re="$QNX_HOST/usr/bin/nto${QNX_CPU}-readelf" t f n
  grep -q '^USE_NUMPY:BOOL=ON' "$B/build/CMakeCache.txt" || { echo "the build turned USE_NUMPY off (numpy headers not found)"; return 1; }
  qnx_py_install || return 1
  t="$sp/torch"
  [ -f "$t/_C.cpython-${QNX_PYV/./}.so" ] || { echo "no torch/_C.cpython-${QNX_PYV/./}.so: $(ls "$t" | grep '^_C\.')"; return 1; }
  [ -f "$t/lib/libtorch_python.so" ] && [ -f "$t/lib/libshm.so" ] && [ -f "$t/bin/torch_shm_manager" ] || { echo "libtorch_python.so, libshm.so or torch_shm_manager missing"; return 1; }
  chmod 755 "$t/bin/torch_shm_manager"       # unzipping does not keep the mode
  rm -rf "$t/include" "$t/share" "$t/lib/cmake" "$t/lib/pkgconfig" "$t/lib/libnnapi_backend.so"
  find "$t/lib" -name '*.a' -delete
  # Nothing of libtorch itself may be in this package (one copy per soname).
  for f in libtorch.so libtorch_cpu.so libc10.so libtorch_global_deps.so; do
    [ ! -e "$t/lib/$f" ] || { echo "the wheel carries its own $f"; return 1; }
  done
  echo "-- shared objects and programs of the package:"; find "$sp" -type f \( -name '*.so' -o -name '*.so.*' -o -path '*/bin/*' \) | sed "s#^$sp/#   #" | LC_ALL=C sort
  # Their run paths and what they need.
  for f in "$t/_C.cpython-${QNX_PYV/./}.so" "$t/lib/libtorch_python.so" "$t/lib/libshm.so" "$t/bin/torch_shm_manager"; do
    echo "-- $(basename "$f"):"; "$re" -d "$f" | grep -E 'NEEDED|RPATH|RUNPATH' | sed 's/^ *0x[0-9a-f]* */   /'
    "$re" -d "$f" | grep -E 'RPATH|RUNPATH' | grep -qF "$PT_LIBDIR" || { echo "$(basename "$f") has no run path $PT_LIBDIR"; return 1; }
    ! "$re" -d "$f" | grep -q 'NEEDED.*libpython' || { echo "$(basename "$f") links libpython"; return 1; }
  done
  for n in libtorch.so libtorch_cpu.so libc10.so; do
    "$re" -d "$t/lib/libtorch_python.so" | grep -q "NEEDED.*\[$n\]" || { echo "libtorch_python.so does not need $n"; return 1; }
  done
  # From torch/lib up to $PREFIX (lib/python3.14/site-packages/torch/lib);
  # the link's target is in the pytorch component.
  ln -s "../../../../../opt/pytorch/lib/libtorch_global_deps.so" "$t/lib/libtorch_global_deps.so"
  [ -f "$STAGE_SYSROOT$PT_LIBDIR/libtorch_global_deps.so" ] || { echo "no staged libtorch_global_deps.so for the link"; return 1; }
  "$WS/hosttools/bin/python$QNX_PYV" - "$sp" <<'PY' || return 1
import base64, csv, glob, hashlib, os, sys
sp = sys.argv[1]
rec, = glob.glob(os.path.join(sp, "torch-*.dist-info", "RECORD"))
rows = []
for r in csv.reader(open(rec, newline="")):
    p = os.path.join(sp, r[0])
    if not os.path.isfile(p):
        continue                     # taken out above
    if r[1]:
        d = open(p, "rb").read()
        r = [r[0], "sha256=" + base64.urlsafe_b64encode(hashlib.sha256(d).digest()).rstrip(b"=").decode(), str(len(d))]
    rows.append(r)
csv.writer(open(rec, "w", newline=""), lineterminator="\n").writerows(rows)
print("-- RECORD: %d files" % len(rows))
PY
  # torchrun, torchfrtrace
  qnx_py_scripts "$B"/wheel/*.whl
}
```
</details>

---
<sub>Generated by <code>scripts/gen-port-docs</code> from <code>recipe.sh</code>, <code>patches/</code> and the build manifest. Edit those, not this file.</sub>
