# Where the work stands

Read this when picking the work up (on this PC or another one). Keep it
current: it is the hand-over, not a history (that is `git log`).

## Done

- 1279 components in `ports/` for QNX SDP 8.0, x86_64 and aarch64le (a few
  are aarch64le only or meta packages); recipes and QNX patches in `ports/`,
  original + patched sources in `ported/`.
- Packages (`dists/8.0/<arch>`, apk v2, signed with `keys/private/openqnx-oss-20261029.rsa`)
  and port tests (`test_suites/8.0/<arch>`); full suites 210/210 on both architectures.
- Checked on vanilla mkqnximage QEMU images (x86_64 and aarch64le) through apk,
  from local `dists/` and from the GitHub releases (`tests/results/<arch>.tsv`).
- Published: `main` on github.com/openqnx/oss; releases `packages-8.0.6-<arch>`,
  `apk-8.0.6-<arch>`, `tests-8.0.6-<arch>` hold the verified packages
  (`scripts/publish-github-release --verified --upload`).
- **Releases split by package name** (2026-11, published): `packages-8.0-aarch64` needed 1025 assets, GitHub allows 1000
  per release, and every version is kept. The apk and packages releases now
  hold the names 0-9, a-l (the old tag names, so existing URLs keep working
  for that half) and m-z in new `-m-z` releases (`apk-8.0.6-<arch>-m-z`,
  `packages-8.0.6-<arch>-m-z`), each a complete repository with its own signed
  index. Rule: `scripts/lib/shards.py`. apk-setup writes four repository
  lines, oss-get merges several INDEX files.
- **Four releases per kind** (2026-12-08, not published yet): the next batch
  would have passed 1000 files, so l and p get their own releases (`-l`, `-p`);
  0-9, a-k stay in the first, the rest in `-m-z`. Publish it with
  `publish-github-release --move`. Targets set up before need the two new lines.
- **Tests release split too** (2026-11-02, published):
  `tests-8.0-aarch64` needed 1175 assets. `tests-8.0.6-<arch>`
  now holds `qnx-test-<name>` with `<name>` 0-9, a-l, `tests-8.0.6-<arch>-m-z`
  the m-z ones and the runner `qnx-port-tests` (sorted as `port-tests`, in
  that shard only), each with its own `APKINDEX.tar.gz` and `INDEX`.
  Staged with `--verified`: aarch64 apk/packages a-l 720/719, m-z 549/548,
  tests a-l 675, m-z 503; x86_64 apk/packages a-l 713/712, m-z 553/552,
  tests a-l 671, m-z 503 assets per release.
  Published with `--upload --prune`: the -m-z releases were created first,
  then the m-z files that moved were removed from the old ones. Older
  revisions of m-z tests stay on the old tests release, unindexed. Targets
  set up before need the m-z lines (INSTALL.md, docs/packages.md).
- **Releases split six ways** (2026-12-26): the next batch would pass 1000 files
  in `<kind>-8.0.6-<arch>` and in `-m-z`. g moved to new `-g` releases and s-z to
  new `-s-z` ones (`scripts/lib/shards.py`; `-m-z` now holds m-r but p).
  Publish with `--move`; targets set up before need the new lines (INSTALL.md).
- **Batch of ~80 more components** (2026-11-01/02): libraries
  (apr, poco, folly, rocksdb, log4cxx, ...), services and tools (redis, ntp,
  tcpdump, inetutils, e2fsprogs, cups-filters, toybox, ...), mesa (llvmpipe,
  lavapipe; in `opt/mesa`, renamed libraries so the SDP's EGL/GLES stay in
  use), robotics/simulation (cartographer, bullet3, SIL Kit, ioquake3),
  Python (boto3, lxml, matplotlib, ...), GNOME (libadwaita, libpanel). Each
  passed its run-level test on both QEMU targets; the QNX problems the tests
  found are hazards 137-151 in docs/porting-hazards.md.
- **Minor updates** (2026-12-08, not published yet): boost 1.89, sqlite, opencv,
  libxml2 2.15.4, expat, re2, libwebsockets, at-spi2-core, fakeroot, GStreamer,
  and the ports that use them rebuilt. Also fixes ROS 2 over Fast DDS: the
  published ros2 r3 with fastcdr 2.5.0 throws BadParamException, because fastdds
  r4 was built for fastcdr 2.2.6 (fastdds 2.14.4-r5 is built for 2.5.0). After a
  library update, re-test the ports that use it but were not rebuilt.
- **Batch of 2026-12-12..16** (verified, not published yet): 193 new
  components and 68 version updates, built from clean sources for both
  architectures, packaged, and tested on QEMU x86_64 and QEMU aarch64.
  - New: Gazebo Jetty (gz-cmake, gz-utils, gz-math, gz-common, gz-msgs,
    gz-transport, gz-plugin, gz-fuel-tools, sdformat, gz-physics, gz-rendering,
    gz-sensors, gz-gui, gz-sim 10.7.0) with ogre-next 2.3.3 (rendering on
    mesa) and dartsim 6.20.4 (gz-physics' DART engine); openvino 2026.1.2 +
    python3-openvino; perfetto 52.0; postgresql 19.0 + python3-psycopg 3.3.10
    (+ python3-psycopg-c); Jupyter (46 components: jupyter-core/-client/
    -server, ipykernel, ipython, nbformat, nbclient, nbconvert, notebook 7.6.6,
    jupyterlab 4.6.7 and what they need); python3-torch 2.15.0 (`import torch`
    on the pytorch component); Python libraries for model services (openai,
    anthropic, ollama, fastapi, mcp, fastmcp, pydantic, huggingface-hub,
    tokenizers, safetensors, scikit-learn 1.10.0, jax, sympy, networkx, ...);
    z3 5.5.0 + python3-z3-solver, gdal 3.13.3, lief 1.0.0 + python3-lief, faiss,
    radare2, sqlite-vec, ripgrep, patchelf; qnx-sensors 1.0 (temperature
    sensors as /dev/sensors), qnx-posix-publish-subscribe, python3-qnx-apis.
  - Updated: pytorch 2.15.0, onnxruntime 1.32.0, hdf5 2.3.0, harfbuzz 15.2.0,
    fmt 12.2.1, libwebsockets 5.1.0, llama.cpp 1.1.1, lely-core 3.2.0,
    pandas 3.1.2, pkgconf 3.0.11, onetbb 2023.2.0, nng 2.1.0, neovim 0.13.0,
    curl 8.24.0, piper 1.9.0, qnx-flutter-wayland 0.3 and about 50 patch-level
    updates; the old versions' recipes and patches are in
    `ports/<name>/versions/<old>/`. Ports that use a changed soname were
    rebuilt.
  - python3 3.14.0 has patches 0004-0007 (asyncio without siginterrupt,
    IOV_MAX, QNX's composite locale name, the pipe write end); m4 and tar are
    built without the fortify `%n` abort.
  - Fixes found by packaging and by installing on clean targets: mesa /
    pytorch as explicit run-time dependencies, plugin links, build-workspace
    paths in installed CMake/pkg-config/-config files (libccd, cups,
    ros2-rviz) -- hazards 222-224 in docs/porting-hazards.md.
  - Tests: one per new component (`tests/port-tests.tsv`: 1276 lines), many
    of them function-by-function unit tests; limits of the slow Python tests
    scale with `QNX_PORT_TIME_SCALE`, which `scripts/verify-on-target` hands
    on (hazard 225).
  - Known and open: test_nng fails with nng 2.1.0: every check passes, then
    `nng_fini()` does not return. nng 2.x ends its poll thread on POLLHUP of
    its wake pipe, and a QNX pipe whose write end is closed reports POLLIN
    only (read returns 0). A patch that ends the thread on a flag is drafted
    and passed 6 of 6 runs as a preloaded library; it needs a rebuild of the
    port (next batch). python3-scikit-learn's test needs more than 2 GB of
    memory on the target; python3-babel needs the time zone data at run time
    (dependency on tzdata to decide); strongswan's upstream test runner has a
    fixed 2 s limit per function that one RSA test can exceed on an emulated
    target (a scale for that limit would need a port patch).
  - Run again on 2026-12-16, all PASS now: python3-jupyterlab,
    python3-notebook and python3-jupyter-events (their tests got the
    `QNX_PORT_TIME_SCALE` limits), python3-jupyter-server (one pyzmq
    shutdown-race traceback is no longer counted), python3-huggingface-hub,
    automake, iperf2, strongswan, texinfo.
  - Verification tooling fixed on the way: `scripts/verify-on-target` no
    longer takes a target that does not answer `uname` for x86_64 (26 lines
    recorded under the wrong architecture were removed), and the VM reset
    before each batch now also removes files that no package owns (a
    leftover configuration file had made one site fail).
- **Looked at, not ported:**
  - ndash: the public source (google/ndash, 2017) bundles a 2016 Chromium
    base with much Linux-only code; nothing names it in the SDP.
  - p-net: current public releases ship only the stack core (no build
    files, no OS layer); the last complete release supports Linux only, so
    QNX would need a new network and OS abstraction.
  - valgrind: SDP 8.0 ships valgrind 3.17 (memcheck works on the QEMU
    target; pass `--extra-debuginfo-path` with libc's .sym file); a newer
    upstream needs a new OS port.
  - Go / etcd: upstream Go has no QNX target; the one public fork covers
    32-bit QNX 6.5 only. A qnx/amd64 + qnx/arm64 port is several weeks.
  - Flutter: ported (flutter-engine, qnx-flutter-wayland, examples) with CPU
    rendering on Wayland; GPU rendering and the app build tooling are open.
  - perf: QNX has no perf_event_open. can-utils: the CAN_RAW tools run on
    qnx-socketcan; the CAN_BCM, ISO-TP, J1939 and slcan tools are not built.

## In progress / next

- **After the batch of 2026-12-12..16** (in this order):
  1. Publish it: commit, the release checks (clean build with the QNX
     patches, runs on the targets, the content scans), then the verified,
     changed packages with `scripts/publish-github-release` when the user
     says so.
  2. **Relative paths in installed files** (prepared, not applied):
     `scripts/lib/fix-install-paths.py` rewrites absolute workspace paths in
     installed CMake, pkg-config and `*-config` files at the end of
     `qnxbuild`'s install step, so a staging tree works on any machine
     (hazard 224 for every port, instead of one `sed` per recipe). To do:
     wire it into `scripts/qnxbuild` (write the new file, then rename it over
     the old one, when no build runs), run its self-test and
     `scripts/check-all`, commit tool and change together; list the two files
     it cannot rewrite (pcl's `PCLConfig.cmake`, a qt6 `.pri`) in
     `scripts/lib/hostpath-allow`, then use its `--strict` mode. No port has
     to be rebuilt for it: ports get the new form when they are next built.
     Decision open: `*-config` scripts lose the `-I`/`-L` of their
     dependencies, which changes their output on the target too.
  3. **The rest of the backlog:** 35 deferred updates whose patches need a
     rebase (tensorflow-lite 2.22.0 among them; glib, gstreamer, webkitgtk,
     pango and gdk-pixbuf wait for their next stable release); 92 major
     updates in rounds of 10-20 with a soname comparison and a rebuild of the
     users (next: re2, the aws-c-* set, the Vulkan SDK set; held: gdb 14.2,
     qpdf 12, ggml); new ports: the langchain set, executorch.
  4. **On python3-torch:** python3-torchvision 0.29.2 and python3-torchaudio
     2.11.1 -- both run `import torch` in their setup.py, which a cross build
     cannot do, so they need a CMake build against `opt/pytorch`
     (`share/cmake/Torch`) or a patched setup.py; pillow, libjpeg-turbo,
     libpng, libwebp, ffmpeg and soxr are ported. Then python3-transformers
     5.27.1 (pure Python; huggingface-hub, tokenizers, safetensors, regex,
     tqdm are here; `typer`, `kernels` and `hf-xet` are not), and accelerate,
     diffusers, sentence-transformers (`importlib_metadata` is not ported).

- **oss.qnx.com list, first batch** (2026-12-04): the projects QNX's package site
  (oss.qnx.com) has and this repository lacked, easy ones first: libucontext 1.5.2,
  kleidiai 1.9.0 (aarch64le only), ode 0.16.6 (3 patches), python3-sip 6.17.3,
  python3-pyqt-builder 1.21.0, python3-looseversion 1.3.0, python3-pathvalidate 3.3.1,
  pnpm 10.34.9, font-noto-sans/-serif 2.015, font-noto-sans-mono 2.014. Verified on
  QEMU x86_64 and QEMU aarch64. Second batch: openrc 0.64.4 (2026-12-05; QNX's own
  port carried over, plus what running services on a QNX image needed: state in
  /var/run/openrc, QNX's command directories in its PATH, LD_LIBRARY_PATH kept,
  symlinks made in the real directory behind /usr/local and /var, sh's stop alias
  dropped). Next: mender, clazy, python3-tflite-runtime;
  then openjdk25, bazel6, mediapipe, jax; updates vte 0.82.2, rust 1.99.1, libinih r63.
  Known issue found on the way: node on QNX aborts ("Failed to reserve virtual memory
  for CodeRange") when several worker threads start at once; one worker works. pnpm's
  launcher defaults PNPM_MAX_WORKERS to 1; the nodejs port itself is not fixed yet.
  Also: npm's bin/npm links to npm-cli.js, whose "#!/usr/bin/env node" does not run on
  a QNX image without /usr/bin/env (its test runs node directly) -- to check.

0. **QNX-list gap** (2026-11-04/05, `reports/gap/qnx-oss-gap.tsv`, local): what QNX's
   package lists have and this repository lacked. Batches run in parallel by agents
   (`lab/agents/PORT-AGENT-RULES.txt`), each a run-level group `tests/run-level/gN-*`.
   - Committed: g7 build tools, g8 math, g9 media/graphics, g10 net/system, g11 perl,
     g12 languages, g14 python-a, g13 RViz2 (ros2-rviz, OGRE GLES2 on QNX Screen) +
     assimp (176 components); g15 robotics (+ ros2 fixes), g16 python-b, g17 Qt6 modules
     (qt6 rebuilt with Wayland, r2) (68 components). verify-on-target: 244/244 PASS on
     x86_64 and on aarch64 (2026-11-10). The earlier aarch64 failures were the VM being
     unreachable or slow; moveit2's test now plans again (up to 3 times) when the
     randomised OMPL path is rejected by ValidateSolution.
   - Published 2026-11-11: the 244 components' packages and tests
     (`publish-github-release --verified --changed --upload`), `main`, the package site
     and the Wiki. `PUBLISH_OUT=build/release scripts/check-release-sync`: 12 releases,
     0 differ, 0 not uploaded. Pitfall: publish-github-release stages in `build/release`,
     while check-release-sync and gen-pkg-site read `tmp/release-staging` by default --
     pass `PUBLISH_OUT=build/release` / `gen-pkg-site -r build/release`, then
     `deploy-pkg-site --no-gen` (a stale staging tree gave a site without the new ports).
   - The work moved to another PC on 2026-11-10 (`scripts/workspace-pack`); the SDP there
     is `~/work/qnx800`, cmake 3.28.3 comes from `uv tool install` (`~/.local/bin`).
     Pitfall: `TEST_GROUPS` takes full group names (`g15-robotics`, not `g15`); a wrong
     name rebuilds only the base tests, shortens the staged `tests.list` and bumps
     `qnx-test-ceres` (its binary is not reproducible).
   - `scripts/check-all` on 2026-11-10: only the four known findings (avahi man links,
     libfolly.pc, mesa's GLES libraries on aarch64le, libhailort's libpci). A fifth, new on
     this PC, is fixed: lanelet2 1.2.3-r2 no longer installs the source tree's path
     (mrt_cmake_modules), and overlay builds (`scripts/lib/ros2-overlay.sh`) name the
     venv's Python (CMake took `/usr/bin/python3.12` here, which has no catkin_pkg).
   - Native compiler on the target (2026-11-11, done, published 2026-11-11): `native-toolchain`
     1.0-r1 -- cc/gcc/c++/g++ wrappers for the ported clang, `clang.cfg`/`clang++.cfg` next
     to clang (`--sysroot=<prefix>/qnx-sysroot`, `/usr/local/include` and `/usr/local/lib`
     first, `-rpath-link` for GNU ld, `-z noexecstack`), `pkg-config` -> pkgconf.
     `scripts/target-sysroot <target>` copies QNX's headers, crt files, libgcc and the QNX
     OS link libraries from the user's SDP (no package carries QNX files). C++ is libc++ on
     the SDP's libc++.so.2. `test_native_toolchain` (C, C++20, threads, shared/static
     libraries, lld, fmt through pkg-config, make, cmake + ninja) passes on both VMs.
     Guide: `docs/guide/Native-compiler.md` (also on the wiki).
     Targets that run this test need `scripts/target-sysroot` once (the vanilla VMs have
     it, `vanilla-vm/run-all` calls it; the CI workflows do not yet). Not compared again with the
     Raspberry Pi 5 image (it refused SSH from this PC).
   - SocketCAN (2026-11-11, done, published 2026-11-11): `qnx-socketcan` 1.0 -- SocketCAN in user
     space. `libqsocketcan` gives a program `socket(PF_CAN, SOCK_RAW, CAN_RAW)` with bind,
     filters, loopback, receive-own, CAN FD, error filter, timestamps, `SIOCGIFINDEX` and
     `if_nametoindex`, plus the `<linux/can.h>` headers (include/qnx-socketcan,
     `pkg-config qnx-socketcan`); the daemon `qcand` carries the buses (virtual, as Linux's
     vcan; `qcanctl list|add|del`). `can-utils` 2025.01 rebuilt on it: candump, cansend,
     cangen, canplayer, cansniffer, canbusload, cansequence, canfdtest, canlogserver.
     A CAN socket is a SOCK_SEQPACKET connection to qcand and a message on it is the
     CAN frame as it is, so the library works in either link order: before libc (its own
     read/write/close: exact errors, every frame's interface and time) or after it
     (`-lc` first, as this workspace's CMake toolchain links: libc's read/write carry the
     frames, `<linux/socket.h>` redirects ioctl; the differences are listed in
     `files/src/qsocketcan.c`). A real PF_CAN domain under `/dev/socket` is not possible
     with public headers (no `<sys/sockmsg.h>` in SDP 8.0).
     Both tests pass on both VMs. Follow-ups: a bridge from a qcand bus to a QNX CAN
     driver (`/dev/canN`; a public Linux-driver host for QNX exists, dev-can-linux,
     GPL-2.0) -- today the buses are virtual only; CAN_BCM, CAN_ISOTP, CAN_J1939 and
     CAN XL are not provided (socket() fails with EPROTONOSUPPORT). A program that is not
     linked with libqsocketcan (python3's socket module) needs `LD_PRELOAD`.
   - The CAN ecosystem on top of it (2026-11-12, done, not published): 21 ports.
     Python (run with `LD_PRELOAD=libqsocketcan.so` and a running `qcand`): python3-can
     4.6.1 (socketcan interface, logger/player/viewer), python3-cantools, python3-canmatrix,
     python3-can-isotp (ISO-TP in user space over CAN_RAW), python3-udsoncan,
     python3-can-j1939, python3-obd, python3-scapy 2.8.0 (CANSocket, sniffing through
     libpcap) and their dependencies (wrapt, pyserial, bitstruct, textparser,
     argparse-addons, crccheck, flexcache, flexparser, pint). C/C++: isotp-c 1.9.3,
     libcanard 5.0.0 (OpenCyphal/CAN), cannelloni 2.1.2 (CAN over UDP/TCP/SCTP),
     canopennode 4.0 (CANopenLinux: `canopend`, `cocomm`). libpcap is 1.10.5-r1.
     Tests: test_python3_can, test_python3_canlibs, test_python3_canapps, test_isotp_c,
     test_libcanard, test_cannelloni, test_canopennode -- pass on both VMs.
     Not ported: socketcand (needs CAN_BCM), libsocketcan (netlink interface
     configuration; `qcanctl` does that here), the CAN_BCM/ISO-TP/J1939 tools of
     can-utils (no such sockets in qnx-socketcan), opendbc (large build-time
     dependencies), Wireshark/tshark, SavvyCAN, Cangaroo (GUI, large), ros2_canopen.
     Notes: Scapy needs patch 0002 because QNX's setlocale answers "C;ctype:POSIX";
     on the emulated aarch64 VM Python starts slowly, so tests wait for a ready
     signal and never for a fixed time.
   - Left: heavy ones (bazel, openjdk, ROCm, xla, tvm, mediapipe, jax, ...) need a
     feasibility check; then the 158 version updates (`scripts/check-updates`).
   - Known check-all failures (before this work): avahi man links, libfolly.pc,
     mesa embedded libc, hailort libpci. Found and not fixed: readline lacks a
     DT_NEEDED on ncurses (tgoto/tgetent), python3 strptime without LANG
     (hazard 204), RViz GLSL shaders (no point clouds / picking on GLES).

1. **`vanilla-vm/`** (done, in use): `run-all` builds vanilla QEMU images, bootstraps
   apk and installs + tests every component. x86_64 full run: 419 passed; the
   failures it found were checker bugs (fixed in `verify-on-target`: apk-tools
   removed after its own check, 644 libraries, `.o` files, QNX ldd's TLS
   teardown error) and test data (`TEST_EXTRAS`). aarch64 full run: in progress.
2. **The desktop** (`oss-desktop`, `vanilla-vm/desktop`): wlroots 0.20.2 with QNX's
   QNX Screen backend, labwc 0.20.2, swaybg, libsfdo, libdrm-headers,
   linux-headers-input-codes are ported and tested headless on the x86_64
   vanilla image (test_wlroots, test_labwc incl. swaybg, test_libsfdo pass;
   `oss-desktop --headless` brings labwc + swaybg + xfce4-panel up). Updated
   for it: wayland 1.24.0, wayland-protocols 1.47, pixman 0.46.4,
   libxkbcommon 1.8.1 (older versions kept). **Blocked on graphics:** needs a
   graphics image; then check the session on screen
   (xfconfd D-Bus activation, panel menu, every application).
   Not yet packaged/verified for aarch64 (waits for the aarch64 run).
2b. **Remote display for VirtualGL / RViz** (done, 2026-10-30): RViz rendered on a
   Linux machine (vglrun, e.g. an Ubuntu guest) shown on QNX -- over VNC:
   libvncserver (+ SDLvncviewer, straight onto QNX Screen) and gtk-vnc
   (gvncviewer on the desktop); over VirtualGL's X11 transport: xwayland
   (an X display on labwc) and virtualgl (vglclient, vglconnect; client only,
   no desktop GL on QNX). test_virtualgl runs labwc -> Xwayland -> vglclient
   and sends a frame over the VGL protocol, read back from the X server.
   Not yet seen on a screen (needs the graphics image).
3. **libunwind** (done): upstream 1.8.3 in its own prefix, /usr/local/opt/libunwind
   (the SDP's 1.8.2 stays the system libunwind.so.8); test_libunwind passes on
   both architectures.
4. **QNX's lists, ported so far** (2026-10-30/31): the X.Org libraries libxcvt,
   libxshmfence, libxkbfile, libice, libsm, libxt, libxmu, libxfont2, xkbcomp,
   xcb-util; ed, patch, lzip, wget, htop and btop (QNX's QNX platforms), libmd,
   opusfile, capstone, libaec, miniz, lcm, mimalloc and pistache (QNX's
   changes), mcap-cpp, four tree-sitter grammars, 21 pure-Python modules
   (pytest, tornado, curio, click, ...), whisper.cpp and stable-diffusion.cpp
   (QNX's changes; own prefixes), ncnn, mujoco, OpenTTD's free base sets,
   adwaita-icon-theme, docbook-xsl, perl-mozilla-ca. Each has a test with
   known answers. Not yet: doxygen, poppler, graphicsmagick (in progress),
   gnupg (+ libassuan, libksba, npth), nginx, glfw and raylib (now possible on
   the Wayland stack), asciidoc, perl-io-tty, dhcpcd, nss/nspr, the LLVM
   subprojects (lld, openmp, mlir, flang, compiler-rt), openrc, matplotlib,
   ml-dtypes, colcon, and QNX's own components (qnx-posix-publish-subscribe,
   libsysv-ipc-shim). Aliases already here: clang/llvm22 (llvm),
   libxml2.13 (libxml2), ros2-jazzy (ros2), vte3 (vte), webkit2gtk-4.1
   (webkitgtk), python3-tz (python3-pytz), python3-pandas (pandas).
5. **Compiled-in build-host paths** (2026-10-31): the cause of the data
   paths into stage/ was pkgconf's sysroot on `--variable` answers; fixed in
   `toolchain/bin/pkg-config` (porting-hazards 128) and xkbcomp, xwayland,
   gtk3, gst-plugins-base, epiphany rebuilt (both arches, not yet
   repackaged). Text files are sanitized at packaging (`scripts/qnxpkg`,
   `scripts/lib/hostpaths.py`, hazard 129) -- the next `qnxpkg` run gives the
   affected packages a new `-r` (about 30 components, ROS 2 among them).
   `check-artifacts` now fails on classes A-C in pkgroot as packaged; open
   items are in `scripts/lib/hostpath-allow` (qt6's host-Qt wrapper scripts
   and CMake files, onnx's and gtsam's CMake files, VLC's contrib
   fontconfig/gettext directories -- hazard 130). Not yet verified on a
   target.
6. **`$ORIGIN` is not expanded by QNX's loader** (porting-hazards 98):
   tensorflow-lite (94 files) and pytorch (4) rely on it and work only with
   their lib directory on LD_LIBRARY_PATH; give them absolute run paths.
7. Package trees are now checked for build-machine paths (check-artifacts):
   ncurses, geany-plugins and gflags had shipped them (fixed, -r1), several
   -dev .pc files named the old workspace (fixed). qnxpkg compares legacy
   index entries (no fingerprint) by archive contents now: it had rewritten
   published r0 names locally (repaired: those became r1).
8. qnxpkg bumps `-r` when only a package's dependencies change (same
   files, other RUNTIME_DEPS): fixed 2026-10-31, libxfce4ui -> hicolor-icon-theme.
9. Components still not verified on a target are published later with
   `publish-github-release --changed` after `verify-on-target --changed`.
10. qnxpkg kept the release number of unchanged packages but wrote their
   archives again (new gzip/tar times = new bytes under the same name);
   `--changed` does not upload names already there, while the uploaded
   indexes described the new bytes -- 683 GitHub assets stopped matching
   their index (aarch64 `zstd` failed to install). Fixed: an unchanged
   entry keeps its files and index line as they are (`unchanged()`), and
   the release assets were re-uploaded. Check after every publish: every
   asset's GitHub `digest` equals the staged file's sha256.

11. **Package site** (`scripts/gen-pkg-site` -> `tmp/pkg-site/`, static, ~34 MB):
   a pkgs.alpinelinux.org-style browser built from the staged release
   indexes (= GitHub's, checked by digest), with each package's files,
   dependencies both ways, QNX patches, license (`ports/<name>/LICENSE.id`,
   `scripts/detect-licenses`; 436 of 525 found, the rest "see upstream")
   and its on-target test log. Live at https://openqnx.github.io/oss/
   (branch gh-pages): run `scripts/deploy-pkg-site` after every publish.

- **Step 7b, batch 1 (2026-11-13, PAUSED for the SDP 8.0.6 rebuild, not published).**
  Built for both architectures, packaged and passing on both VMs: hdf5 1.14.6, sophus
  1.24.6, tsl-robin-map 1.4.1, kiss-icp 1.3.0, espeak-ng 1.52.0, piper 1.8.0 with one
  English voice (piper-voice-en-us-joe), pinocchio 3.9.0 (collision off: coal is not
  ported), opentelemetry-cpp 1.30.0, opencl-headers, opencl-icd-loader, clinfo.
  onnxruntime 1.20.1-r1 fixes wrong float/double matrix products on x86_64 (hazard
  220; the published r0 is defective); computelibrary 53.0.0-r1 leaves the OpenCL C
  headers to opencl-headers. **Open: pocl 7.2 builds and is packaged, but `test_pocl`
  fails on both VMs** (kernels build and run, results are wrong: squares, builtins,
  work-item offsets; `tests/logs/<arch>/pocl-7.2-r0.log`). Still to do for the batch:
  fix pocl, rerun the doc generators. Slow under emulation: one Piper sentence takes
  about 3 minutes on the aarch64 VM.

## Machine notes

- Targets used: vanilla QEMU VMs made by `vanilla-vm/make-vm` (`~/vm/oss-vanilla-<arch>`).
- `hosttools/` is machine-specific (paths compiled in): rebuild it on a new PC.
- Moving to another PC: `scripts/workspace-pack` here, `workspace-setup --from` there
  (`docs/build-environment.md`).
