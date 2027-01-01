# Component index

1573 components. **1571** build for both `aarch64le` and `x86_64` from upstream source, carrying 1151 QNX patches between them.

| Class | | Components |
|---|---|---|
| 🟢 **standalone** | builds with the QNX SDP only, runs on a stock target | **413** |
| 🟡 **build-deps only** | needs other components to build, runs on its own | **537** |
| 🔴 **dependent** | needs other components to build and to run | **619** |
| 📋 **planned** | recorded for porting, not ported yet | **0** |
| ⛔ **blocked** | tried; cannot be built for QNX as things stand (the recipe says why) | **1** |

How the class is decided, and every component's full chain: [DEPENDENCIES.md](DEPENDENCIES.md).

Click a component for its source URL, its patches, the exact build commands and how it is verified on a target.

| Component | What it is | Version | Build | Upstream | Patches | Class | Run-time deps | aarch64le | x86_64 |
|---|---|---|---|---|---|---|---|---|---|
| [7zip](ports/7zip/README.md) | File archiver with a high compression ratio (7-Zip command line, 7zz) | 26.07 | custom | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [abiword](ports/abiword/README.md) | AbiWord word processor: .abw, OpenDocument, Word .docx/.doc, RTF (GTK 3) | 3.0.8 | autotools | gitlab.gnome.org | 2 | 🔴 dependent | 22 | ✅ | ✅ |
| [abseil](ports/abseil/README.md) | Collection of C++ libraries augmenting the C++ standard library | 20260817.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [abuild](ports/abuild/README.md) | Alpine's tools for building APK packages | 3.17.0 | custom | github.com | 2 | 🔴 dependent | 2 | ✅ | ✅ |
| [acado](ports/acado/README.md) | ACADO Toolkit: optimal control, MPC/MHE and embedded solver code generation | 1.2.2_beta | cmake | github.com | 3 | 🟢 standalone | — | ✅ | ✅ |
| [acados](ports/acados/README.md) | — | 0.6.2 | cmake | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [ada-web-server](ports/ada-web-server/README.md) | AWS, the Ada Web Server: HTTP, HTTPS and WebSocket library and tools | 26.0.0 | custom | custom | 1 | 🔴 dependent | 5 | ✅ | ✅ |
| [ada](ports/ada/README.md) | Fast WHATWG-compliant URL parser library for C++ | 4.1.1 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [adwaita-fonts](ports/adwaita-fonts/README.md) | Adwaita Sans and Adwaita Mono, the GNOME fonts | 49.0 | custom | download.gnome.org | — | 🟢 standalone | — | ✅ | ✅ |
| [adwaita-icon-theme](ports/adwaita-icon-theme/README.md) | GNOME's Adwaita icon theme and default cursors | 51.0 | meson | download.gnome.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [alire](ports/alire/README.md) | alr, the Ada package manager: fetch, build and manage Ada crates and toolchains | 2.1.1 | custom | github.com | 5 | 🟡 build-deps only | — | ✅ | ✅ |
| [aml](ports/aml/README.md) | Event loop library for C: fd handlers, timers, signals, thread pool | 1.0.0 | meson | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [amqp-cpp](ports/amqp-cpp/README.md) | C++ library for communicating with a RabbitMQ message broker | 4.3.27 | cmake | github.com | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [aom](ports/aom/README.md) | AV1 video codec library from the Alliance for Open Media | 3.15.3 | cmake | aomedia.googlesource.com | — | 🟢 standalone | — | ✅ | ✅ |
| [apk-tools](ports/apk-tools/README.md) | Alpine Package Keeper (apk), the Alpine package manager | 3.0.8 | meson | github.com | 1 | 🔴 dependent | 3 | ✅ | ✅ |
| [appstream](ports/appstream/README.md) | Tools and libraries to work with AppStream metadata | 1.2.4 | meson | www.freedesktop.org | 2 | 🔴 dependent | 7 | ✅ | ✅ |
| [apr-util](ports/apr-util/README.md) | Apache Portable Runtime utility library | 1.6.6 | autotools | archive.apache.org | 1 | 🔴 dependent | 6 | ✅ | ✅ |
| [apr](ports/apr/README.md) | Apache Portable Runtime, a portable C API for system services | 1.7.6 | autotools | archive.apache.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [apriltag](ports/apriltag/README.md) | AprilTag visual fiducial detection library (tag families 36h11, 25h9, 16h5, Standard, Circle) | 3.4.5 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [aria2](ports/aria2/README.md) | Download utility for HTTP, FTP, SFTP, BitTorrent and Metalink | 1.37.0 | autotools | github.com | 1 | 🔴 dependent | 8 | ✅ | ✅ |
| [armadillo](ports/armadillo/README.md) | C++ linear algebra library with a MATLAB-like API (on OpenBLAS) | 15.8.1 | cmake | downloads.sourceforge.net | — | 🔴 dependent | 1 | ✅ | ✅ |
| [arp-scan](ports/arp-scan/README.md) | — | 1.10.0 | autotools | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [arrow](ports/arrow/README.md) | Apache Arrow and Parquet C++ libraries: columnar data, compute, datasets | 27.0.0 | cmake | archive.apache.org | 3 | 🔴 dependent | 12 | ✅ | ✅ |
| [asciidoc](ports/asciidoc/README.md) | Text document format for short documents, articles, books and UNIX man pages | 10.2.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [asio](ports/asio/README.md) | Header-only C++ library for asynchronous network and low-level I/O | 1-40-0 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [aspell-en](ports/aspell-en/README.md) | English dictionaries for GNU Aspell (SCOWL): en_US, en_GB, en_CA, en_AU | 2026.02.25 | custom | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [aspell](ports/aspell/README.md) | GNU Aspell spell checker and library | 0.60.8.3 | autotools | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [assimp](ports/assimp/README.md) | Open Asset Import Library: loads 3D model formats (OBJ, STL, COLLADA, glTF, FBX, ...) | 6.0.6 | cmake | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [at-spi2-core](ports/at-spi2-core/README.md) | Accessibility infrastructure: AT-SPI D-Bus interfaces, libatspi and ATK | 2.58.9 | meson | download.gnome.org | — | 🔴 dependent | 6 | ✅ | ✅ |
| [autoconf](ports/autoconf/README.md) | GNU tool for generating configure scripts from M4 macros | 2.73 | autotools | ftp.gnu.org | 1 | 🟢 standalone | — | ✅ | ✅ |
| [automake](ports/automake/README.md) | GNU tool for generating portable Makefile.in files | 1.20 | autotools | ftp.gnu.org | — | 🟢 standalone | — | ✅ | ✅ |
| [avahi](ports/avahi/README.md) | Multicast/unicast DNS-SD framework (mDNS daemon, client library and tools) | 0.9-rc5 | autotools | github.com | 4 | 🔴 dependent | 3 | ✅ | ✅ |
| [avrdude](ports/avrdude/README.md) | avrdude: programmer for AVR microcontrollers | 8.3 | cmake | github.com | — | 🔴 dependent | 7 | ✅ | ✅ |
| [avro-cpp](ports/avro-cpp/README.md) | C++ library for Apache Avro, a data serialization system | 1.12.2 | cmake | github.com | — | 🔴 dependent | 3 | ✅ | ✅ |
| [aws-c-auth](ports/aws-c-auth/README.md) | C library for AWS client-side authentication: credentials and signing | 1.2.1 | cmake | github.com | — | 🔴 dependent | 8 | ✅ | ✅ |
| [aws-c-cal](ports/aws-c-cal/README.md) | AWS crypto abstraction layer, C wrapper for cryptography primitives | 1.0.0 | cmake | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [aws-c-common](ports/aws-c-common/README.md) | Core C library of the AWS SDK: primitives, data structures, errors | 1.0.8 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [aws-c-compression](ports/aws-c-compression/README.md) | C library of compression algorithms for the AWS SDK (Huffman coding) | 1.0.0 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [aws-c-event-stream](ports/aws-c-event-stream/README.md) | C implementation of the AWS event-stream message encoding | 1.0.0 | cmake | github.com | — | 🔴 dependent | 6 | ✅ | ✅ |
| [aws-c-http](ports/aws-c-http/README.md) | C implementation of HTTP/1.1 and HTTP/2 for the AWS SDK | 1.3.3 | cmake | github.com | — | 🔴 dependent | 6 | ✅ | ✅ |
| [aws-c-io](ports/aws-c-io/README.md) | Event-driven I/O and TLS library for the AWS SDK for C | 1.1.5 | cmake | github.com | 1 | 🔴 dependent | 4 | ✅ | ✅ |
| [aws-c-mqtt](ports/aws-c-mqtt/README.md) | C implementation of the MQTT 3.1.1 and MQTT 5 protocols for AWS | 1.1.5 | cmake | github.com | — | 🔴 dependent | 7 | ✅ | ✅ |
| [aws-c-s3](ports/aws-c-s3/README.md) | Asynchronous high-throughput AWS S3 client library in C | 1.5.3 | cmake | github.com | — | 🔴 dependent | 10 | ✅ | ✅ |
| [aws-c-sdkutils](ports/aws-c-sdkutils/README.md) | C library of AWS SDK utilities: ARN parsing, AWS profile reading | 1.0.1 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [aws-checksums](ports/aws-checksums/README.md) | Hardware-accelerated CRC32 and CRC32C checksum library for the AWS SDK | 1.0.1 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [aws-crt-cpp](ports/aws-crt-cpp/README.md) | C++ wrapper around the AWS Common Runtime (aws-c-*) libraries | 0.44.9 | cmake | github.com | 1 | 🔴 dependent | 13 | ✅ | ✅ |
| [azure-iot-sdk-c](ports/azure-iot-sdk-c/README.md) | C SDK for connecting devices to Azure IoT Hub and Device Provisioning | LTS_10_2026 | cmake | github.com | 6 | 🔴 dependent | 2 | ✅ | ✅ |
| [bacnet-stack](ports/bacnet-stack/README.md) | — | 1.8.0 | cmake | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [bash-completion](ports/bash-completion/README.md) | Programmable command-line completion for bash | 2.19.0 | autotools | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [bash](ports/bash/README.md) | GNU Bourne Again shell | 5.3.9 | autotools | ftp.gnu.org | 2 | 🔴 dependent | 3 | ✅ | ✅ |
| [bat](ports/bat/README.md) | cat with syntax highlighting, line numbers and git change marks | 0.27.0 | custom | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [bazel6](ports/bazel6/README.md) | Fast, scalable build and test tool (Bazel 6, the bazel command) with the QNX port from qnx-ports | 6.6.0 | custom | github.com | 6 | 🟡 build-deps only | — | ✅ | ✅ |
| [bc](ports/bc/README.md) | GNU bc, an arbitrary-precision calculator language | 1.08.2 | autotools | ftp.gnu.org | — | 🔴 dependent | 2 | ✅ | ✅ |
| [bdwgc](ports/bdwgc/README.md) | bdwgc: Boehm-Demers-Weiser conservative garbage collector for C and C++ | 8.2.12 | autotools | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [behaviortree-cpp](ports/behaviortree-cpp/README.md) | Behavior trees in C++ for robots and games (BehaviorTree.CPP 4) | 4.11.2 | cmake | github.com | 2 | 🔴 dependent | 3 | ✅ | ✅ |
| [benchmark](ports/benchmark/README.md) | Google's C++ library for benchmarking code snippets | 1.10.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [binutils](ports/binutils/README.md) | GNU binary tools: assembler, linker, objdump, readelf and others | 2.47 | autotools | ftp.gnu.org | 10 | 🔴 dependent | 4 | ✅ | ✅ |
| [bison](ports/bison/README.md) | The GNU general-purpose parser generator | 3.8.2 | autotools | ftp.gnu.org | — | 🟢 standalone | — | ✅ | ✅ |
| [bmon](ports/bmon/README.md) | Bandwidth monitor and rate estimator for network interfaces | 5.0 | autotools | github.com | 2 | 🔴 dependent | 2 | ✅ | ✅ |
| [boost](ports/boost/README.md) | Boost peer-reviewed portable C++ source libraries | 1.89.0 | custom | archives.boost.io | 4 | 🔴 dependent | 4 | ✅ | ✅ |
| [boringssl](ports/boringssl/README.md) | Fork of OpenSSL designed to meet Google's needs (libcrypto, libssl, bssl) | 0.20261208.0 | cmake | github.com | 4 | 🟢 standalone | — | ✅ | ✅ |
| [box2d](ports/box2d/README.md) | 2D physics engine for games | 3.2.0 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [brotli](ports/brotli/README.md) | Generic lossless compression library and tool using the Brotli format | 1.2.1 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [btop](ports/btop/README.md) | Terminal resource monitor for CPU, memory, disks, network and processes | 1.4.8 | cmake | github.com | 3 | 🟢 standalone | — | ✅ | ✅ |
| [bullet3](ports/bullet3/README.md) | Bullet real-time collision detection and multi-physics simulation library | 3.25 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [busybox](ports/busybox/README.md) | Tiny versions of many common UNIX utilities in a single executable | 1.38.0 | custom | github.com | 3 | 🟢 standalone | — | ✅ | ✅ |
| [bzip2](ports/bzip2/README.md) | Block-sorting file compressor and libbz2 library | 1.0.8 | custom | gitlab.com | — | 🟢 standalone | — | ✅ | ✅ |
| [c-ares](ports/c-ares/README.md) | Asynchronous DNS resolver library in C | 1.34.9 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [c-blosc](ports/c-blosc/README.md) | Blocking, shuffling and lossless compression library | 1.21.7 | cmake | github.com | 1 | 🔴 dependent | 3 | ✅ | ✅ |
| [ca-certificates](ports/ca-certificates/README.md) | Mozilla's CA certificate bundle for TLS verification | 20261020 | custom | curl.se | — | 🟢 standalone | — | ✅ | ✅ |
| [cairo](ports/cairo/README.md) | 2D vector graphics library with multiple output backends | 1.18.6 | meson | gitlab.freedesktop.org | 1 | 🔴 dependent | 10 | ✅ | ✅ |
| [can-utils](ports/can-utils/README.md) | SocketCAN tools: candump, cansend, cangen, canplayer, cansniffer, canbusload, log converters | 2026.12 | custom | github.com | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [candb](ports/candb/README.md) | Library for parsing CAN bus database description formats | 0.1-git-20210625 | cmake | github.com | 5 | 🟡 build-deps only | — | ✅ | ✅ |
| [cannelloni](ports/cannelloni/README.md) | SocketCAN over Ethernet tunnel (UDP or TCP) between two CAN buses | 2.1.3 | cmake | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [canopennode](ports/canopennode/README.md) | CANopen protocol stack with the canopend device and the cocomm command client (CiA 301, 305, 309-3) | 4.0 | custom | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [capicxx-core-runtime](ports/capicxx-core-runtime/README.md) | COVESA CommonAPI C++ core runtime for IPC interfaces | 3.2.4 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [capicxx-someip-runtime](ports/capicxx-someip-runtime/README.md) | COVESA CommonAPI C++ SOME/IP binding runtime | 3.2.4 | cmake | github.com | 2 | 🔴 dependent | 2 | ✅ | ✅ |
| [capnproto](ports/capnproto/README.md) | Cap'n Proto data serialization format and capability-based RPC system | 1.6.1 | cmake | github.com | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [capstone](ports/capstone/README.md) | Multi-architecture disassembly framework | 5.0.9 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [cartographer](ports/cartographer/README.md) | Real-time 2D and 3D SLAM library across multiple platforms and sensors | 2.0.0 | cmake | github.com | 4 | 🔴 dependent | 8 | ✅ | ✅ |
| [casadi](ports/casadi/README.md) | CasADi: symbolic framework for nonlinear optimisation and algorithmic differentiation | 3.8.2 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [catch2](ports/catch2/README.md) | C++ unit testing framework with micro-benchmarking and BDD macros | 3.16.1 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [ccache](ports/ccache/README.md) | Compiler cache: speeds up recompilation by caching object files keyed on a hash of the input | 4.14.4 | cmake | github.com | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [cereal](ports/cereal/README.md) | Header-only C++11 library for serialization | 1.3.2 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [ceres-solver](ports/ceres-solver/README.md) | C++ library for modeling and solving large optimization problems | 2.2.0 | cmake | github.com | 1 | 🔴 dependent | 3 | ✅ | ✅ |
| [cgal](ports/cgal/README.md) | CGAL computational geometry library (header-only): hulls, triangulations, meshes, exact predicates | 6.2.1 | cmake | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [check](ports/check/README.md) | Unit testing framework for C | 0.15.2 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [chrony](ports/chrony/README.md) | NTP client and server for synchronizing the system clock | 4.9 | custom | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [chrpath](ports/chrpath/README.md) | Lists, changes or deletes the RPATH/RUNPATH of ELF binaries | 0.18 | autotools | codeberg.org | 3 | 🟢 standalone | — | ✅ | ✅ |
| [civetweb](ports/civetweb/README.md) | Embeddable C/C++ web server with optional Lua and WebSocket support | 1.16 | cmake | github.com | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [cjson](ports/cjson/README.md) | Lightweight JSON parser in ANSI C | 1.7.19 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [clapack](ports/clapack/README.md) | LAPACK linear algebra routines translated to C with f2c | 3.2.1 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [clazy](ports/clazy/README.md) | Static analyzer for Qt/C++ code: a clang plugin and clazy-standalone | 1.17.1 | custom | invent.kde.org | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [cli11](ports/cli11/README.md) | Header-only command line parser for C++11 and later | 2.7.2 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [clinfo](ports/clinfo/README.md) | Prints all properties of the available OpenCL platforms and devices (text, raw or JSON) | 3.1.26.09.26 | custom | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [cmake](ports/cmake/README.md) | Cross-platform build system generator | 4.5.2 | cmake | gitlab.kitware.com | — | 🔴 dependent | 5 | ✅ | ✅ |
| [cmocka](ports/cmocka/README.md) | Unit testing framework for C with support for mock objects | 2.0.5 | cmake | cmocka.org | — | 🟢 standalone | — | ✅ | ✅ |
| [coal](ports/coal/README.md) | Collision detection and distance computation library (successor of hpp-fcl) | 3.0.4 | cmake | github.com | 1 | 🔴 dependent | 5 | ✅ | ✅ |
| [compiler-rt](ports/compiler-rt/README.md) | LLVM compiler runtime: builtins and profiling libraries | 22.1.8 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [computelibrary](ports/computelibrary/README.md) | Arm Compute Library of optimized NEON/SVE kernels for Arm CPUs | 53.3.3 | cmake | github.com | 2 | 🟡 build-deps only | — | ✅ | n/a |
| [console_bridge](ports/console_bridge/README.md) | ROS-independent C++ logging library mirroring rosconsole calls | 1.0.2 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [coolprop](ports/coolprop/README.md) | — | 8.2.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [coreutils](ports/coreutils/README.md) | GNU coreutils: ls, cp, sort, date and the other basic file, text and shell tools | 9.13 | autotools | ftp.gnu.org | 4 | 🔴 dependent | 2 | ✅ | ✅ |
| [cpio](ports/cpio/README.md) | GNU cpio: copies files into and out of cpio and tar archives | 2.15 | autotools | ftp.gnu.org | 1 | 🟢 standalone | — | ✅ | ✅ |
| [cpp-httplib](ports/cpp-httplib/README.md) | C++ HTTP/HTTPS server and client library | 0.73.0 | cmake | github.com | — | 🔴 dependent | 4 | ✅ | ✅ |
| [cppcheck](ports/cppcheck/README.md) | Static analysis of C and C++ code | 2.23.1 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [cpputest](ports/cpputest/README.md) | C/C++ unit testing and mocking framework with memory leak detection (CppUTest) | 4.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [cppzmq](ports/cppzmq/README.md) | Header-only C++ binding for the ZeroMQ messaging library | 4.11.0 | cmake | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [cpr](ports/cpr/README.md) | C++ Requests: a simple wrapper around libcurl | 1.15.1 | cmake | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [cpuid](ports/cpuid/README.md) | Detailed information about x86 CPUs from the CPUID instruction | 20260503 | custom | www.etallen.com | 1 | 🟢 standalone | — | n/a | ✅ |
| [cpuinfo](ports/cpuinfo/README.md) | C library for detecting CPU features relevant to performance tuning | 0-git-20260730 | cmake | github.com | 3 | 🟢 standalone | — | ✅ | ✅ |
| [cronie](ports/cronie/README.md) | cron daemon with crontab, cronnext and anacron | 1.8.0 | autotools | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [csmith](ports/csmith/README.md) | Random generator of C programs for testing compilers | 2.3.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [ctags](ports/ctags/README.md) | Index of the definitions in source code, for editors (Universal Ctags) | 6.2.1 | autotools | github.com | — | 🔴 dependent | 5 | ✅ | ✅ |
| [cunit](ports/cunit/README.md) | Unit testing framework for C | 2.1-3 | custom | downloads.sourceforge.net | 1 | 🟢 standalone | — | ✅ | ✅ |
| [cups-browsed](ports/cups-browsed/README.md) | OpenPrinting cups-browsed, remote printer discovery daemon | 2.1.1 | autotools | github.com | 1 | 🔴 dependent | 10 | ✅ | ✅ |
| [cups-filters](ports/cups-filters/README.md) | OpenPrinting CUPS filters | 2.0.1 | autotools | github.com | 1 | 🔴 dependent | 8 | ✅ | ✅ |
| [cups](ports/cups/README.md) | Standards-based printing system: scheduler, libcups and command-line tools | 2.4.21 | custom | github.com | 2 | 🔴 dependent | 5 | ✅ | ✅ |
| [curl](ports/curl/README.md) | Command line tool and library for transferring data with URLs | 8.24.0 | cmake | github.com | 1 | 🔴 dependent | 9 | ✅ | ✅ |
| [cxxopts](ports/cxxopts/README.md) | Header-only C++ command line option parser | 3.3.1 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [cyclonedds](ports/cyclonedds/README.md) | Eclipse Cyclone DDS, an implementation of the OMG DDS standard | 0.10.5 | cmake | github.com | 3 | 🟢 standalone | — | ✅ | ✅ |
| [cyrus-sasl](ports/cyrus-sasl/README.md) | Cyrus SASL authentication library with its mechanism plugins and saslauthd | 2.1.28 | autotools | github.com | — | 🔴 dependent | 3 | ✅ | ✅ |
| [cython](ports/cython/README.md) | Cython: compiles Python and Cython code to C extension modules | 3.3.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [dartsim](ports/dartsim/README.md) | DART (Dynamic Animation and Robotics Toolkit): rigid-body dynamics for robotics (skeletons, constraint solver, collision through FCL/Bullet/ODE) | 6.20.6 | cmake | github.com | 4 | 🔴 dependent | 9 | ✅ | ✅ |
| [datefudge](ports/datefudge/README.md) | Runs a program with a faked current time (LD_PRELOAD library and wrapper) | 1.27 | custom | deb.debian.org | 1 | 🟢 standalone | — | ✅ | ✅ |
| [dav1d](ports/dav1d/README.md) | Fast cross-platform AV1 video decoder library | 1.6.0 | meson | code.videolan.org | — | 🟢 standalone | — | ✅ | ✅ |
| [davici](ports/davici/README.md) | Decoupled Asynchronous VICI client library for strongSwan | 1.7 | autotools | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [dbus-glib](ports/dbus-glib/README.md) | Legacy GLib bindings for D-Bus | 0.116 | autotools | dbus.freedesktop.org | — | 🔴 dependent | 4 | ✅ | ✅ |
| [dbus](ports/dbus/README.md) | D-Bus message bus daemon and library for interprocess communication | 1.16.6 | meson | gitlab.freedesktop.org | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [dconf](ports/dconf/README.md) | GSettings storage backend: dconf database, D-Bus service, GIO module and the dconf tool | 51.0 | meson | download.gnome.org | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [delta](ports/delta/README.md) | Syntax-highlighting pager for git, diff, grep and blame output | 0.26.3 | custom | github.com | — | 🔴 dependent | 3 | ✅ | ✅ |
| [desktop-file-utils](ports/desktop-file-utils/README.md) | Command line utilities for validating and installing .desktop files | 0.29 | meson | gitlab.freedesktop.org | — | 🔴 dependent | 2 | ✅ | ✅ |
| [dfu-util](ports/dfu-util/README.md) | dfu-util: USB device firmware upgrade (DFU) programmer | 0.11 | autotools | downloads.sourceforge.net | — | 🔴 dependent | 1 | ✅ | ✅ |
| [dhcpcd](ports/dhcpcd/README.md) | DHCP, DHCPv6 and IPv4LL (ZeroConf) client | 10.5.3 | custom | github.com | 5 | 🟢 standalone | — | ✅ | ✅ |
| [dialog](ports/dialog/README.md) | Text-mode dialog boxes (menus, checklists, input boxes) for shell scripts, and libdialog | 1.3-20260721 | autotools | invisible-island.net | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [diffutils](ports/diffutils/README.md) | GNU diffutils: diff, cmp, diff3 and sdiff | 3.12 | autotools | ftp.gnu.org | 1 | 🟢 standalone | — | ✅ | ✅ |
| [dlib](ports/dlib/README.md) | C++ toolkit of machine learning, optimization and image processing | 20.1 | cmake | github.com | — | 🔴 dependent | 7 | ✅ | ✅ |
| [dlt-daemon](ports/dlt-daemon/README.md) | COVESA Diagnostic Log and Trace (DLT) daemon, library and tools | 3.0.0 | cmake | github.com | 3 | 🟡 build-deps only | — | ✅ | ✅ |
| [dmidecode](ports/dmidecode/README.md) | Prints the firmware's SMBIOS/DMI table: board, BIOS, processor, memory modules | 3.7 | custom | download.savannah.gnu.org | 1 | 🟢 standalone | — | n/a | ✅ |
| [dnsmasq](ports/dnsmasq/README.md) | Lightweight DNS forwarder and DHCP server | 2.93test4 | custom | thekelleys.org.uk | 1 | 🟢 standalone | — | ✅ | ✅ |
| [dnssec-root](ports/dnssec-root/README.md) | DNSSEC root zone trust anchors (the root KSKs) from IANA | 20241105 | custom | data.iana.org | — | 🟢 standalone | — | ✅ | ✅ |
| [docbook-xml](ports/docbook-xml/README.md) | DocBook XML DTDs 4.1.2 to 4.5 with XML catalogs, for validating and transforming DocBook documents offline | 4.5 | custom | archive.docbook.org | — | 🟢 standalone | — | ✅ | ✅ |
| [docbook-xsl](ports/docbook-xsl/README.md) | DocBook XSL stylesheets for converting DocBook XML to HTML and man pages | 1.79.2 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [doctest](ports/doctest/README.md) | Single-header C++ unit testing framework | 2.5.3 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [dos2unix](ports/dos2unix/README.md) | Convert the line breaks of text files between DOS, Unix and Mac | 7.5.8 | custom | downloads.sourceforge.net | — | 🟢 standalone | — | ✅ | ✅ |
| [double-conversion](ports/double-conversion/README.md) | C++ routines for binary-decimal conversion of IEEE doubles | 3.4.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [doxygen](ports/doxygen/README.md) | Documentation generator for C, C++ and other languages | 1.19.0 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [duckdb](ports/duckdb/README.md) | In-process analytical SQL database: library and shell | 2.0.1 | cmake | github.com | 5 | 🟢 standalone | — | ✅ | ✅ |
| [duktape](ports/duktape/README.md) | Small embeddable ECMAScript (JavaScript) engine with a C API | 2.7.0 | custom | duktape.org | — | 🟢 standalone | — | ✅ | ✅ |
| [dump1090](ports/dump1090/README.md) | Mode S (ADS-B) aircraft transponder decoder for RTL-SDR devices | 0-git-20261221 | custom | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [e2fsprogs](ports/e2fsprogs/README.md) | Ext2/3/4 filesystem utilities | 1.47.4 | autotools | mirrors.edge.kernel.org | 3 | 🔴 dependent | 1 | ✅ | ✅ |
| [ecal](ports/ecal/README.md) | Publish/subscribe and client/server middleware with shared memory, UDP and TCP transport (eCAL core and command line tools) | 6.1.2 | custom | github.com | 10 | 🔴 dependent | 10 | ✅ | ✅ |
| [ed](ports/ed/README.md) | GNU ed, the POSIX line-oriented text editor | 1.22.6 | autotools | ftp.gnu.org | — | 🟢 standalone | — | ✅ | ✅ |
| [eigen](ports/eigen/README.md) | Header-only C++ template library for linear algebra | 5.0.1 | cmake | gitlab.com | — | 🟢 standalone | — | ✅ | ✅ |
| [elfutils](ports/elfutils/README.md) | Library to read and write ELF files (libelf from elfutils) | 0.193 | autotools | sourceware.org | 4 | 🔴 dependent | 1 | ✅ | ✅ |
| [elvis](ports/elvis/README.md) | Clone of the ex/vi text editor | 2.2.1-git-20240226 | custom | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [emacs](ports/emacs/README.md) | GNU Emacs extensible text editor (terminal build) | 31.1 | custom | ftp.gnu.org | 4 | 🔴 dependent | 9 | ✅ | ✅ |
| [embree](ports/embree/README.md) | High performance ray tracing kernels for the CPU (Intel Embree) | 4.5.0 | cmake | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [emulationstation](ports/emulationstation/README.md) | Graphical front-end for browsing and launching emulated games | 2.11-git-20241212 | cmake | github.com | 2 | 🔴 dependent | 6 | ✅ | ✅ |
| [enca](ports/enca/README.md) | Detects and converts the character encoding of text files | 1.22 | autotools | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [enchant](ports/enchant/README.md) | Generic spell checking library wrapping several spell checker backends | 2.8.23 | autotools | github.com | — | 🔴 dependent | 3 | ✅ | ✅ |
| [encodings](ports/encodings/README.md) | X.Org font encoding tables for libfontenc | 1.1.0 | autotools | www.x.org | — | 🟢 standalone | — | ✅ | ✅ |
| [ensmallen](ports/ensmallen/README.md) | Header-only C++ numerical optimisation library on Armadillo | 3.11.2 | cmake | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [entr](ports/entr/README.md) | Run a command when files change | 5.9 | custom | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [epiphany](ports/epiphany/README.md) | GNOME Web, a WebKitGTK-based web browser | 43.1 | meson | download.gnome.org | 6 | 🔴 dependent | 20 | ✅ | ✅ |
| [espeak-ng](ports/espeak-ng/README.md) | eSpeak NG speech synthesizer: library, espeak-ng program and voice data for 100+ languages | 1.52.0 | cmake | github.com | 4 | 🟢 standalone | — | ✅ | ✅ |
| [evince](ports/evince/README.md) | GNOME document viewer for PDF, TIFF and comic book archives (GTK 3, poppler) | 48.7 | meson | download.gnome.org | — | 🔴 dependent | 15 | ✅ | ✅ |
| [executorch](ports/executorch/README.md) | On-device inference runtime for PyTorch models (ExecuTorch) | 1.7.0 | custom | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [exiv2](ports/exiv2/README.md) | C++ library and tool for reading and writing Exif, IPTC and XMP metadata | 0.28.9 | cmake | github.com | — | 🔴 dependent | 5 | ✅ | ✅ |
| [exo](ports/exo/README.md) | Extension library and helper applications for the Xfce desktop | 4.20.0 | autotools | archive.xfce.org | — | 🔴 dependent | 11 | ✅ | ✅ |
| [expat](ports/expat/README.md) | Stream-oriented XML parser library in C | 2.11.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [extra-cmake-modules](ports/extra-cmake-modules/README.md) | Extra CMake Modules: the find modules and helper macros of KDE, needed to build fcitx5 and its add-ons | 6.33.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [faiss](ports/faiss/README.md) | Similarity search and clustering of dense vectors (CPU) | 1.16.1 | cmake | github.com | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [fakeroot](ports/fakeroot/README.md) | Runs a command in an environment faking root privileges for packaging | 2.1.4 | autotools | snapshot.debian.org | 4 | 🟢 standalone | — | ✅ | ✅ |
| [farmhash](ports/farmhash/README.md) | Google's FarmHash family of hash functions for strings | 1.1-git-20190513 | autotools | github.com | 3 | 🟢 standalone | — | ✅ | ✅ |
| [fast-float](ports/fast-float/README.md) | Fast and exact implementation of from_chars for numbers | 9.0.2 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [fastcdr](ports/fastcdr/README.md) | eProsima Fast CDR, C++ serialization library for the CDR format | 2.5.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [fastdds](ports/fastdds/README.md) | eProsima Fast DDS, C++ implementation of the OMG DDS standard | 2.14.8 | cmake | github.com | 4 | 🔴 dependent | 4 | ✅ | ✅ |
| [fastfetch](ports/fastfetch/README.md) | Like neofetch, but much faster because written in C | 2.74.0 | cmake | github.com | 7 | 🟢 standalone | — | ✅ | ✅ |
| [fcft](ports/fcft/README.md) | Font loading and glyph rasterization library on FontConfig, FreeType and pixman | 3.4.1 | meson | codeberg.org | 3 | 🔴 dependent | 5 | ✅ | ✅ |
| [fcitx5-gtk](ports/fcitx5-gtk/README.md) | GTK 3 and GTK 4 input method modules of fcitx5, and its GObject D-Bus client library (libFcitx5GClient) | 5.1.8 | cmake | github.com | — | 🔴 dependent | 13 | ✅ | ✅ |
| [fcitx5-hangul](ports/fcitx5-hangul/README.md) | Korean (Hangul) input method for fcitx5, built on libhangul: Hangul composition, Hanja conversion, symbols | 5.1.11 | cmake | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [fcitx5-qt](ports/fcitx5-qt/README.md) | Qt 6 input method plugin of fcitx5, its Qt D-Bus client and widget libraries, and the add-on configuration wrapper | 5.1.17 | cmake | github.com | — | 🔴 dependent | 5 | ✅ | ✅ |
| [fcitx5](ports/fcitx5/README.md) | Input method framework: daemon, libraries, keyboard engine, Wayland and X11 (XIM) front ends, candidate window | 5.1.25 | cmake | github.com | 8 | 🔴 dependent | 21 | ✅ | ✅ |
| [fcl](ports/fcl/README.md) | Flexible Collision Library for collision and proximity queries | 0.7.0 | cmake | github.com | 4 | 🔴 dependent | 2 | ✅ | ✅ |
| [fd](ports/fd/README.md) | Fast and simple alternative to find | 10.5.2 | custom | github.com | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [fdk-aac](ports/fdk-aac/README.md) | Fraunhofer FDK AAC audio codec library | 3.0.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [ffmpeg](ports/ffmpeg/README.md) | Libraries and tools for decoding, encoding and processing audio and video | 7.1.1 | custom | github.com | — | 🔴 dependent | 13 | ✅ | ✅ |
| [ffmpegthumbnailer](ports/ffmpegthumbnailer/README.md) | Lightweight video thumbnailer library and tool using FFmpeg | 2.4.3 | cmake | github.com | — | 🔴 dependent | 4 | ✅ | ✅ |
| [fft2d](ports/fft2d/README.md) | General purpose 1D/2D/3D FFT, DCT and DST package (Ooura) | 2006.12.28 | custom | www.kurims.kyoto-u.ac.jp | — | 🟢 standalone | — | ✅ | ✅ |
| [fftw](ports/fftw/README.md) | Discrete Fourier transform (FFT) library, double and single precision | 3.3.10 | autotools | www.fftw.org | — | 🟢 standalone | — | ✅ | ✅ |
| [file](ports/file/README.md) | File type identification tool and libmagic library | 5.48 | autotools | astron.com | — | 🔴 dependent | 4 | ✅ | ✅ |
| [findutils](ports/findutils/README.md) | GNU findutils: find, xargs, locate and updatedb | 4.11.0 | autotools | ftp.gnu.org | 1 | 🟢 standalone | — | ✅ | ✅ |
| [fio](ports/fio/README.md) | Flexible I/O tester: storage benchmark and data verification with job files | 3.43 | custom | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [flac](ports/flac/README.md) | Free Lossless Audio Codec library and tools | 1.5.0 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [flann](ports/flann/README.md) | Fast Library for Approximate Nearest Neighbors search | 1.9.2 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [flatbuffers](ports/flatbuffers/README.md) | Memory-efficient serialization library and flatc schema compiler | 26.12.11 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [flex](ports/flex/README.md) | Fast lexical analyser generator (flex) and its libfl | 2.7.29 | autotools | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [fluent-bit](ports/fluent-bit/README.md) | — | 5.2.2 | cmake | github.com | 2 | 🔴 dependent | 3 | ✅ | ✅ |
| [fluidsynth](ports/fluidsynth/README.md) | FluidSynth: real-time SoundFont 2 software synthesizer -- libfluidsynth and the fluidsynth player | 2.6.4 | cmake | github.com | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [flutter-counter-example](ports/flutter-counter-example/README.md) | Flutter's counter example app for QNX (runs with qnx-flutter-wayland) | 1.0 | custom | custom | — | 🟡 build-deps only | — | ✅ | ✅ |
| [flutter-engine](ports/flutter-engine/README.md) | The Flutter engine (embedder API, software rendering) for QNX | 3.50.4 | custom | github.com | 8 | 🟢 standalone | — | ✅ | ✅ |
| [flutter-hmi-demo](ports/flutter-hmi-demo/README.md) | A vehicle HMI mock-up in Flutter (cluster, navigation, media, climate) for QNX | 1.0 | custom | custom | — | 🟡 build-deps only | — | ✅ | ✅ |
| [fmt](ports/fmt/README.md) | Fast and safe C++ formatting library | 12.2.1 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [folly](ports/folly/README.md) | Open-source C++ library developed and used at Facebook | 2026.12.28.00 | cmake | github.com | 7 | 🔴 dependent | 12 | ✅ | ✅ |
| [font-cantarell](ports/font-cantarell/README.md) | Cantarell, the GNOME user interface font | 0.303.1 | custom | download.gnome.org | — | 🟢 standalone | — | ✅ | ✅ |
| [font-dejavu](ports/font-dejavu/README.md) | DejaVu font family (sans, serif, mono) | 2.37 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [font-hack](ports/font-hack/README.md) | Hack, a monospace font for source code | 3.003 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [font-inconsolata](ports/font-inconsolata/README.md) | Inconsolata, a monospace font for code and terminals (OpenType) | 3.000 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [font-inter](ports/font-inter/README.md) | Inter, a sans-serif font family for user interfaces | 4.1 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [font-liberation](ports/font-liberation/README.md) | Liberation fonts, metric-compatible with Arial, Times New Roman, Courier | 2.1.5 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [font-noto-emoji](ports/font-noto-emoji/README.md) | Noto Color Emoji font | 2.051 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [font-noto-sans-cjk](ports/font-noto-sans-cjk/README.md) | Noto Sans CJK fonts for Chinese, Japanese and Korean | 2.004 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [font-noto-sans-mono](ports/font-noto-sans-mono/README.md) | Noto Sans Mono, a monospaced font for Latin, Greek and Cyrillic | 2.014 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [font-noto-sans](ports/font-noto-sans/README.md) | Noto Sans fonts for Latin, Greek and Cyrillic | 2.015 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [font-noto-serif-cjk](ports/font-noto-serif-cjk/README.md) | Noto Serif CJK fonts for Chinese, Japanese and Korean | 2.003 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [font-noto-serif](ports/font-noto-serif/README.md) | Noto Serif fonts for Latin, Greek and Cyrillic | 2.015 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [font-noto](ports/font-noto/README.md) | Noto fonts for the scripts other than Latin, Greek, Cyrillic and CJK | 2026.12.01 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [font-util](ports/font-util/README.md) | X.Org font utilities and autoconf macros for building font packages | 1.4.2 | autotools | www.x.org | — | 🟢 standalone | — | ✅ | ✅ |
| [fontconfig](ports/fontconfig/README.md) | Library for font configuration, discovery and customization | 2.19.0 | meson | gitlab.freedesktop.org | 1 | 🔴 dependent | 3 | ✅ | ✅ |
| [fontenc](ports/fontenc/README.md) | X.Org font encoding library | 1.1.8 | autotools | gitlab.freedesktop.org | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [foonathan_memory](ports/foonathan_memory/README.md) | C++ memory allocator library improving on the STL allocator model | 0.7-4 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [foot](ports/foot/README.md) | Fast, lightweight and minimalistic Wayland terminal emulator | 1.29.0 | meson | codeberg.org | 6 | 🔴 dependent | 6 | ✅ | ✅ |
| [fp16](ports/fp16/README.md) | Header-only C library for converting to and from half-precision floats | 0-git-20260620 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [fping](ports/fping/README.md) | Sends ICMP echo probes to many hosts and reports which are alive | 5.6 | autotools | fping.org | 1 | 🟢 standalone | — | ✅ | ✅ |
| [freeimage](ports/freeimage/README.md) | Library for loading and saving popular image formats (PNG, JPEG, TIFF...) | 3.18.0 | custom | downloads.sourceforge.net | — | 🟢 standalone | — | ✅ | ✅ |
| [freerdp](ports/freerdp/README.md) | — | 3.35.1 | cmake | github.com | 2 | 🔴 dependent | 17 | ✅ | ✅ |
| [freetype](ports/freetype/README.md) | Portable font rendering engine library | 2-15-0 | cmake | gitlab.freedesktop.org | — | 🔴 dependent | 4 | ✅ | ✅ |
| [frei0r-plugins](ports/frei0r-plugins/README.md) | Minimalistic plugin API and collection of video sources and filters | 3.10.0 | cmake | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [fribidi](ports/fribidi/README.md) | Implementation of the Unicode Bidirectional Algorithm | 1.0.18 | meson | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [fuzzel](ports/fuzzel/README.md) | Application launcher and dmenu replacement for wlroots Wayland compositors | 1.15.1 | meson | codeberg.org | 3 | 🔴 dependent | 6 | ✅ | ✅ |
| [fxdiv](ports/fxdiv/README.md) | Header-only C library for integer division via fixed-point multiplication | 0-git-20200417 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [fzf](ports/fzf/README.md) | Command-line fuzzy finder | 0.77.0 | custom | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [g2o](ports/g2o/README.md) | — | 20241228_git | cmake | github.com | 2 | 🔴 dependent | 5 | ✅ | ✅ |
| [g3log](ports/g3log/README.md) | Asynchronous crash-safe C++ logging library | 2.6.2 | cmake | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [garcon](ports/garcon/README.md) | Freedesktop.org compliant menu library for Xfce | 4.20.0 | autotools | archive.xfce.org | — | 🔴 dependent | 11 | ✅ | ✅ |
| [gawk](ports/gawk/README.md) | GNU awk pattern scanning and text processing language | 5.4.2 | autotools | ftp.gnu.org | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [gcr](ports/gcr/README.md) | GNOME library for displaying certificates and accessing key stores | 3.41.2 | meson | gitlab.gnome.org | 1 | 🔴 dependent | 8 | ✅ | ✅ |
| [gcr4](ports/gcr4/README.md) | GNOME library for certificates and key stores, API 4 (gcr-4, gck-2) for GTK 4 | 4.4.1 | meson | gitlab.gnome.org | — | 🔴 dependent | 6 | ✅ | ✅ |
| [gd](ports/gd/README.md) | Library for the dynamic creation of images (PNG, JPEG, GIF, WebP, TIFF, AVIF, HEIF) | 2.3.3 | cmake | github.com | 1 | 🔴 dependent | 9 | ✅ | ✅ |
| [gdal](ports/gdal/README.md) | Geospatial Data Abstraction Library: raster and vector formats, coordinate transformation, gdal/ogr2ogr tools | 3.13.4 | cmake | github.com | 3 | 🔴 dependent | 13 | ✅ | ✅ |
| [gdb](ports/gdb/README.md) | GNU debugger | 14.2 | autotools | ftp.gnu.org | 3 | 🔴 dependent | 10 | ✅ | ✅ |
| [gdbm](ports/gdbm/README.md) | GNU dbm key/value database library | 1.26 | autotools | ftp.gnu.org | — | 🟢 standalone | — | ✅ | ✅ |
| [gdk-pixbuf](ports/gdk-pixbuf/README.md) | GTK library for loading and scaling images | 2.44.8 | meson | gitlab.gnome.org | — | 🔴 dependent | 4 | ✅ | ✅ |
| [geany-plugins](ports/geany-plugins/README.md) | Collection of plugins for the Geany IDE | 2.1 | autotools | plugins.geany.org | 1 | 🔴 dependent | 10 | ✅ | ✅ |
| [geany](ports/geany/README.md) | Fast and lightweight IDE using GTK | 2.1 | autotools | download.geany.org | 1 | 🔴 dependent | 9 | ✅ | ✅ |
| [gemini-cli](ports/gemini-cli/README.md) | Gemini CLI, an AI agent for the terminal (needs a Google account or API key, and network access) | 0.74.1 | custom | registry.npmjs.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [gemmlowp](ports/gemmlowp/README.md) | Small self-contained low-precision (8-bit) GEMM library | 0-git-20231103 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [geographiclib](ports/geographiclib/README.md) | Small C++ library for geodesic and other geographic conversions | 2.8 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [geoip](ports/geoip/README.md) | Legacy MaxMind GeoIP library: look up countries and cities by IP address | 1.6.12 | autotools | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [geos](ports/geos/README.md) | — | 3.15.1 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [gettext](ports/gettext/README.md) | GNU internationalization tools and libraries for translated messages | 1.0 | autotools | ftp.gnu.org | 3 | 🔴 dependent | 3 | ✅ | ✅ |
| [gflags](ports/gflags/README.md) | C++ library for command line flags processing | 2.3.1 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [gh](ports/gh/README.md) | GitHub's command-line tool | 2.108.0 | custom | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [ghostscript](ports/ghostscript/README.md) | PostScript and PDF interpreter and converter (gs, ps2pdf, libgs) with printer and image drivers | 10.08.1 | autotools | github.com | 1 | 🔴 dependent | 14 | ✅ | ✅ |
| [giflib](ports/giflib/README.md) | Library and tools for reading and writing GIF images | 6.1.3 | custom | downloads.sourceforge.net | — | 🟢 standalone | — | ✅ | ✅ |
| [git](ports/git/README.md) | Fast distributed version control system | 2.98.0 | custom | mirrors.edge.kernel.org | 1 | 🔴 dependent | 6 | ✅ | ✅ |
| [gklib](ports/gklib/README.md) | Helper routines library used by METIS and related software | 5.1.1-git-20230326 | cmake | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [glances](ports/glances/README.md) | System monitor: processors, memory, disks, network, temperatures, processes; also as web page and JSON | 5.0.1 | custom | files.pythonhosted.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [glfw](ports/glfw/README.md) | Multi-platform library for OpenGL, OpenGL ES and Vulkan windowing | 3.5.1 | cmake | github.com | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [glib-networking](ports/glib-networking/README.md) | TLS (GnuTLS) and proxy support modules for GLib's GIO | 2.90.1 | meson | gitlab.gnome.org | — | 🔴 dependent | 4 | ✅ | ✅ |
| [glib-typelibs](ports/glib-typelibs/README.md) | GObject introspection data (typelibs and GIR files) of the ported GLib, for PyGObject | 2.90.3 | custom | gitlab.gnome.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [glib](ports/glib/README.md) | Low-level core C library of GTK and GNOME: data types, main loop, GIO | 2.90.3 | meson | gitlab.gnome.org | 6 | 🔴 dependent | 5 | ✅ | ✅ |
| [glm](ports/glm/README.md) | Header-only C++ mathematics library for graphics based on GLSL | 1.0.3 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [glog](ports/glog/README.md) | Google's C++ application-level logging library | 0.7.1 | cmake | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [gloo](ports/gloo/README.md) | Gloo collective communications library (allreduce, broadcast, barrier) with the TCP transport | 0_git20261104 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [glslang](ports/glslang/README.md) | Khronos reference front end for GLSL, ESSL and HLSL, and SPIR-V generator | 1.4.370.0 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [gmp](ports/gmp/README.md) | GNU Multiple Precision arithmetic library | 6.3.0 | autotools | gmplib.org | — | 🟢 standalone | — | ✅ | ✅ |
| [gnat-cross](ports/gnat-cross/README.md) | GNAT Ada cross compiler (GCC 14.3.0) for QNX SDP 8.0, aarch64le and x86_64 targets (build-machine tool) | 14.3.0 | custom | ftp.gnu.org | 10 | — | — | n/a | n/a |
| [gnat-runtime](ports/gnat-runtime/README.md) | GNAT Ada run-time shared libraries (libgnat, libgnarl) from GCC 14.3.0 | 14.3.0 | custom | custom | — | 🟢 standalone | — | ✅ | ✅ |
| [gnat](ports/gnat/README.md) | GNAT, the GCC Ada compiler, running on QNX | 14.3.0 | custom | ftp.gnu.org | — | 🔴 dependent | 6 | ✅ | ✅ |
| [gnatcoll-bindings](ports/gnatcoll-bindings/README.md) | GNAT Components Collection: bindings to GMP, iconv, Python, zlib and others | 26.0.0 | custom | github.com | — | 🔴 dependent | 9 | ✅ | ✅ |
| [gnatcoll-core](ports/gnatcoll-core/README.md) | GNAT Components Collection: core packages (JSON, VFS, traces, projects) | 26.0.0 | custom | github.com | 1 | 🔴 dependent | 3 | ✅ | ✅ |
| [gnatcoll-db](ports/gnatcoll-db/README.md) | GNAT Components Collection: SQL database packages and tools | 26.0.0 | custom | github.com | — | 🔴 dependent | 8 | ✅ | ✅ |
| [gnome-keyring](ports/gnome-keyring/README.md) | GNOME Keyring: the session secret store daemon (org.freedesktop.secrets) | 51.1 | meson | download.gnome.org | 2 | 🔴 dependent | 4 | ✅ | ✅ |
| [gnome-themes-extra](ports/gnome-themes-extra/README.md) | GTK 3 theme names Adwaita, Adwaita-dark, HighContrast and the HighContrast icon theme | 3.28 | custom | download.gnome.org | — | 🟢 standalone | — | ✅ | ✅ |
| [gnumeric](ports/gnumeric/README.md) | GNOME spreadsheet: formulas, charts, Excel/OpenDocument/CSV files, ssconvert | 1.12.63 | autotools | download.gnome.org | — | 🔴 dependent | 13 | ✅ | ✅ |
| [gnupg](ports/gnupg/README.md) | GNU Privacy Guard 2: OpenPGP and S/MIME encryption and signing tools | 2.5.25 | autotools | gnupg.org | 2 | 🔴 dependent | 11 | ✅ | ✅ |
| [gnutls](ports/gnutls/README.md) | GNU TLS/SSL protocol implementation library | 3.8.14 | autotools | www.gnupg.org | — | 🔴 dependent | 9 | ✅ | ✅ |
| [go-cross](ports/go-cross/README.md) | Go 1.27.5 cross toolchain for QNX OS 8.0 (GOOS=qnx; amd64 and arm64), running on Linux x86_64 (build-machine tool) | 1.27.5 | custom | go.dev | 2 | — | — | n/a | n/a |
| [go](ports/go/README.md) | Go 1.27.5 programming language toolchain (go, gofmt, compiler and linker, standard library source) for QNX OS 8.0 | 1.27.5 | custom | custom | — | 🟢 standalone | — | ✅ | ✅ |
| [gobject-introspection](ports/gobject-introspection/README.md) | GObject Introspection library and tools for API metadata | 1.86.0 | meson | gitlab.gnome.org | — | 🔴 dependent | 2 | ✅ | ✅ |
| [godot](ports/godot/README.md) | Godot game engine runtime (export templates) for 2D and 3D games | 4.4.1 | custom | github.com | 1 | 🔴 dependent | 17 | ✅ | ✅ |
| [goffice](ports/goffice/README.md) | GNOME office library: charts and graphs, canvas, number formats (Gnumeric's base) | 0.10.63 | autotools | download.gnome.org | — | 🔴 dependent | 14 | ✅ | ✅ |
| [googletest](ports/googletest/README.md) | Google's C++ testing and mocking framework (GoogleTest, GoogleMock) | 1.18.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [gperf](ports/gperf/README.md) | GNU perfect hash function generator | 3.3 | autotools | ftp.gnu.org | — | 🟢 standalone | — | ✅ | ✅ |
| [gpgme](ports/gpgme/README.md) | GnuPG Made Easy | 2.3.1 | autotools | gnupg.org | — | 🔴 dependent | 2 | ✅ | ✅ |
| [gprbuild](ports/gprbuild/README.md) | Project-file build tool for Ada and mixed-language programs | 26.0.0 | custom | custom | 2 | 🟡 build-deps only | — | ✅ | ✅ |
| [gpsd](ports/gpsd/README.md) | — | 3.28 | custom | gitlab.com | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [graphene](ports/graphene/README.md) | Thin layer of math types (vectors, matrices, points) for graphics libraries | 1.10.8 | meson | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [graphicsmagick](ports/graphicsmagick/README.md) | Image processing tools and libraries (gm, Magick++) | 1.3.46 | autotools | downloads.sourceforge.net | — | 🔴 dependent | 14 | ✅ | ✅ |
| [graphite2](ports/graphite2/README.md) | Font rendering engine for complex scripts (SIL Graphite smart fonts) | 1.3.15 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [graphviz](ports/graphviz/README.md) | Graph visualization tools: dot, neato and other layout engines | 16.1.3 | cmake | gitlab.com | 1 | 🔴 dependent | 15 | ✅ | ✅ |
| [grep](ports/grep/README.md) | GNU grep, searches files for lines matching a pattern | 3.12 | autotools | ftp.gnu.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [grim](ports/grim/README.md) | Screenshot tool for Wayland compositors (PNG, JPEG, PPM) | 1.5.0 | meson | gitlab.freedesktop.org | — | 🔴 dependent | 4 | ✅ | ✅ |
| [groff](ports/groff/README.md) | GNU troff document formatting system | 1.25.0 | autotools | ftp.gnu.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [grpc](ports/grpc/README.md) | Remote procedure call (RPC) framework from Google | 1.86.1 | custom | github.com | 2 | 🔴 dependent | 6 | ✅ | ✅ |
| [gsettings-desktop-schemas](ports/gsettings-desktop-schemas/README.md) | GSettings schemas for settings shared by desktop components | 51.0 | meson | gitlab.gnome.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [gsl](ports/gsl/README.md) | GNU Scientific Library: numerical routines for C | 2.9 | autotools | ftp.gnu.org | — | 🟢 standalone | — | ✅ | ✅ |
| [gsm](ports/gsm/README.md) | GSM 06.10 lossy speech compression library | 1.0.24 | custom | www.quut.com | — | 🟢 standalone | — | ✅ | ✅ |
| [gspell](ports/gspell/README.md) | Spell checking for GTK 3 text views and entries (Enchant, ICU) | 1.14.6 | meson | download.gnome.org | — | 🔴 dependent | 6 | ✅ | ✅ |
| [gst-libav](ports/gst-libav/README.md) | GStreamer plugin for FFmpeg (libav) codecs and formats | 1.28.10 | meson | custom | — | 🔴 dependent | 4 | ✅ | ✅ |
| [gst-plugins-bad](ports/gst-plugins-bad/README.md) | GStreamer plugins of lesser quality or maturity (bad set) | 1.28.10 | meson | custom | — | 🔴 dependent | 20 | ✅ | ✅ |
| [gst-plugins-base](ports/gst-plugins-base/README.md) | Essential GStreamer plugins and helper libraries (base set) | 1.28.10 | meson | custom | — | 🔴 dependent | 9 | ✅ | ✅ |
| [gst-plugins-good](ports/gst-plugins-good/README.md) | Well-supported GStreamer plugins under preferred licenses (good set) | 1.28.10 | meson | custom | — | 🔴 dependent | 20 | ✅ | ✅ |
| [gst-plugins-ugly](ports/gst-plugins-ugly/README.md) | Quality GStreamer plugins with possible licensing issues (ugly set) | 1.28.10 | meson | custom | — | 🔴 dependent | 7 | ✅ | ✅ |
| [gst-rtsp-server](ports/gst-rtsp-server/README.md) | GStreamer RTSP server library and the rtspclientsink element | 1.28.10 | meson | custom | — | 🔴 dependent | 3 | ✅ | ✅ |
| [gstreamer](ports/gstreamer/README.md) | GStreamer streaming media framework core | 1.28.10 | meson | gitlab.freedesktop.org | 2 | 🔴 dependent | 2 | ✅ | ✅ |
| [gthumb](ports/gthumb/README.md) | Image viewer and organizer for GNOME | 3.12.12 | meson | download.gnome.org | 4 | 🔴 dependent | 13 | ✅ | ✅ |
| [gtk-layer-shell](ports/gtk-layer-shell/README.md) | Library for using the Wayland layer shell protocol with GTK 3 | 0.10.1 | meson | github.com | — | 🔴 dependent | 3 | ✅ | ✅ |
| [gtk-vnc](ports/gtk-vnc/README.md) | VNC client library and GTK 3 widget, with the gvncviewer viewer | 1.6.1 | meson | gitlab.gnome.org | — | 🔴 dependent | 9 | ✅ | ✅ |
| [gtk3](ports/gtk3/README.md) | GTK 3 multi-platform toolkit for graphical user interfaces | 3.24.52 | meson | gitlab.gnome.org | 1 | 🔴 dependent | 21 | ✅ | ✅ |
| [gtk4](ports/gtk4/README.md) | GTK 4 multi-platform toolkit for graphical user interfaces | 4.16.13 | meson | download.gnome.org | 1 | 🔴 dependent | 15 | ✅ | ✅ |
| [gtkada](ports/gtkada/README.md) | Ada binding of GTK 3 | 26.0.0 | custom | github.com | — | 🔴 dependent | 10 | ✅ | ✅ |
| [gtksourceview4](ports/gtksourceview4/README.md) | GTK 3 source-code editing widget: syntax highlighting, line numbers, search and undo (GtkSourceView 4) | 4.8.4 | meson | download.gnome.org | — | 🔴 dependent | 9 | ✅ | ✅ |
| [gtsam](ports/gtsam/README.md) | Georgia Tech Smoothing and Mapping library for robotics and SLAM | 4.3.0 | cmake | github.com | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [gumbo-parser](ports/gumbo-parser/README.md) | HTML5 parsing library in pure C99 | 0.14.1 | meson | codeberg.org | — | 🟢 standalone | — | ✅ | ✅ |
| [gvfs](ports/gvfs/README.md) | GIO virtual file system: trash, recent, network, sftp, ftp, http/dav, smb and archive backends | 1.62.0 | meson | download.gnome.org | 5 | 🔴 dependent | 8 | ✅ | ✅ |
| [gyp](ports/gyp/README.md) | GYP meta-build system: generates Makefiles and Ninja files from .gyp files | 0.23.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [gz-cmake](ports/gz-cmake/README.md) | CMake modules and macros shared by the Gazebo (gz-*) libraries | 5.2.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [gz-common](ports/gz-common/README.md) | Gazebo common library: console, filesystem, events, meshes and mesh loaders, images, heightmaps, audio/video, profiler | 7.4.0 | cmake | github.com | 1 | 🔴 dependent | 10 | ✅ | ✅ |
| [gz-fuel-tools](ports/gz-fuel-tools/README.md) | Gazebo Fuel client: list, download and cache simulation models and worlds from Gazebo Fuel servers | 11.0.2 | cmake | github.com | — | 🔴 dependent | 14 | ✅ | ✅ |
| [gz-gui](ports/gz-gui/README.md) | Gazebo GUI: Qt Quick application framework and GUI plugins for Gazebo tools | 10.2.0 | cmake | github.com | 1 | 🔴 dependent | 14 | ✅ | ✅ |
| [gz-math](ports/gz-math/README.md) | Gazebo math library: vectors, quaternions, poses, matrices, shapes, inertia, PID, splines, spherical coordinates | 9.3.0 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [gz-msgs](ports/gz-msgs/README.md) | Gazebo messages: protobuf message definitions, the generated C++ library and message factory, descriptor set, Python modules | 12.1.0 | custom | github.com | 1 | 🔴 dependent | 5 | ✅ | ✅ |
| [gz-physics](ports/gz-physics/README.md) | Gazebo physics: feature-based physics plugin API with the TPE, Bullet and Bullet Featherstone engine plugins | 9.6.1 | cmake | github.com | — | 🔴 dependent | 18 | ✅ | ✅ |
| [gz-plugin](ports/gz-plugin/README.md) | Gazebo plugin library: register plugins in a shared library and load them at run time | 4.0.0 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [gz-rendering](ports/gz-rendering/README.md) | Gazebo rendering: scene, camera and sensor rendering abstraction with render engine plugins | 10.1.0 | cmake | github.com | 2 | 🔴 dependent | 8 | ✅ | ✅ |
| [gz-sensors](ports/gz-sensors/README.md) | Gazebo sensors: sensor models (IMU, lidar, cameras, NavSat, ...) with noise models and transport publishers | 10.2.0 | cmake | github.com | — | 🔴 dependent | 13 | ✅ | ✅ |
| [gz-sim](ports/gz-sim/README.md) | Gazebo Sim: the robot simulator (ECS server, physics/sensor/control systems, GUI plugins, websocket server) | 10.7.0 | cmake | github.com | 4 | 🔴 dependent | 22 | ✅ | ✅ |
| [gz-transport](ports/gz-transport/README.md) | Gazebo transport: topics and services over ZeroMQ with multicast discovery, topic logging to SQLite, parameters, command-line tools | 15.2.1 | cmake | github.com | 1 | 🔴 dependent | 10 | ✅ | ✅ |
| [gz-utils](ports/gz-utils/README.md) | Gazebo utilities: environment and subprocess helpers, command-line (CLI11) and logging (spdlog) components | 4.0.0 | cmake | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [gzip](ports/gzip/README.md) | GNU gzip: gzip, gunzip, zcat and the z* helper scripts | 1.15 | autotools | ftp.gnu.org | — | 🟢 standalone | — | ✅ | ✅ |
| [hackrf](ports/hackrf/README.md) | — | 2026.01.3 | cmake | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [hailo8-pcie-driver](ports/hailo8-pcie-driver/README.md) | QNX's PCIe driver for the Hailo-8 AI accelerator (/dev/hailo for HailoRT 4.14); recipe only, no package is published | 4.14.0-git-20261210 | custom | github.com | — | — | — | — | — |
| [hailort](ports/hailort/README.md) | Light-weight, high-performance inference framework for Hailo devices | 4.14.0 | cmake | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [haproxy](ports/haproxy/README.md) | haproxy: TCP and HTTP reverse proxy and load balancer | 3.4.11 | custom | www.haproxy.org | 3 | 🔴 dependent | 4 | ✅ | ✅ |
| [harfbuzz](ports/harfbuzz/README.md) | OpenType text shaping engine | 15.2.0 | meson | github.com | — | 🔴 dependent | 6 | ✅ | ✅ |
| [hdf5](ports/hdf5/README.md) | HDF5 library and tools for self-describing binary files of large numerical data (C, C++ and high-level APIs) | 2.3.1 | cmake | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [help2man](ports/help2man/README.md) | Generates man pages from a program's --help and --version output | 1.49.3 | autotools | ftp.gnu.org | — | 🟢 standalone | — | ✅ | ✅ |
| [hicolor-icon-theme](ports/hicolor-icon-theme/README.md) | Freedesktop.org default fallback icon theme | 0.18 | meson | gitlab.freedesktop.org | — | 🟢 standalone | — | ✅ | ✅ |
| [hidapi](ports/hidapi/README.md) | C library for USB HID devices (libusb backend) | 0.16.0 | cmake | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [highway](ports/highway/README.md) | Performance-portable C++ SIMD/vector intrinsics library | 1.4.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [highwayhash](ports/highwayhash/README.md) | Fast strong hash functions: SipHash/HighwayHash | 0_git20240418 | cmake | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [hiredis](ports/hiredis/README.md) | Minimalistic C client library for Redis and Valkey | 1.5.1 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [htop](ports/htop/README.md) | Interactive process viewer | 3.5.3 | autotools | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [http-parser](ports/http-parser/README.md) | HTTP request/response parser library in C (from Node.js) | 2.9.4 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [hunspell-en](ports/hunspell-en/README.md) | English Hunspell dictionaries (SCOWL): en_US, en_GB, en_GB-ize, en_CA, en_AU | 2026.02.25 | custom | custom | — | 🟢 standalone | — | ✅ | ✅ |
| [hunspell](ports/hunspell/README.md) | Hunspell spell checker and morphological analyzer library and program | 1.7.6 | autotools | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [hwdata](ports/hwdata/README.md) | Hardware identification databases (pci.ids, usb.ids, pnp.ids, OUI) | 0.414 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [hwloc](ports/hwloc/README.md) | Topology of processors, caches and memory (lstopo, hwloc-bind) and its library | 2.16.0 | autotools | download.open-mpi.org | 1 | 🟢 standalone | — | ✅ | ✅ |
| [hyperfine](ports/hyperfine/README.md) | Command-line benchmarking tool | 2.0.0 | custom | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [hyphen](ports/hyphen/README.md) | Hyphenation library using converted TeX hyphenation patterns | 2.8.8 | autotools | downloads.sourceforge.net | — | 🟢 standalone | — | ✅ | ✅ |
| [i2c-tools](ports/i2c-tools/README.md) | i2cdetect, i2cget, i2cset, i2cdump, i2ctransfer and libi2c: I2C/SMBus devices from the command line | 4.4 | custom | mirrors.edge.kernel.org | 3 | 🟢 standalone | — | ✅ | ✅ |
| [iceoryx](ports/iceoryx/README.md) | Eclipse iceoryx, true zero-copy inter-process communication middleware | 2.95.8 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [icon-naming-utils](ports/icon-naming-utils/README.md) | Maps legacy GNOME/KDE icon names to the freedesktop.org icon naming specification | 0.8.90 | autotools | tango.freedesktop.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [icu](ports/icu/README.md) | International Components for Unicode: Unicode and locale support libraries | 79.1 | custom | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [iftop](ports/iftop/README.md) | Bandwidth used on a network interface, by pair of hosts | 1.0pre4 | autotools | www.ex-parrot.com | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [imagemagick](ports/imagemagick/README.md) | imagemagick: convert, edit and compose images (magick, MagickCore, Magick++) | 7.1.2-39 | autotools | github.com | 1 | 🔴 dependent | 20 | ✅ | ✅ |
| [imath](ports/imath/README.md) | C++ library of 2D/3D vector, matrix and half-float math for computer graphics | 3.2.3 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [imgui](ports/imgui/README.md) | Dear ImGui: immediate mode graphical user interface for C++ | 1.93.1 | cmake | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [inetutils](ports/inetutils/README.md) | A collection of common network programs (GNU inetutils) | 2.8 | autotools | ftp.gnu.org | 3 | 🔴 dependent | 3 | ✅ | ✅ |
| [intltool](ports/intltool/README.md) | Translation tools for non-C files: intltool-merge, -extract, -update, intltoolize | 0.51.0 | autotools | launchpad.net | — | 🟢 standalone | — | ✅ | ✅ |
| [iperf2](ports/iperf2/README.md) | Tool for measuring network bandwidth, TCP and UDP performance (iperf 2) | 2.2.2 | autotools | downloads.sourceforge.net | — | 🟢 standalone | — | ✅ | ✅ |
| [iperf3](ports/iperf3/README.md) | TCP, UDP and SCTP network bandwidth measurement tool | 3.22.2 | autotools | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [ippusbxd](ports/ippusbxd/README.md) | Daemon for IPP over USB printer support | 1.34 | cmake | github.com | 1 | 🔴 dependent | 4 | ✅ | ✅ |
| [iso-codes](ports/iso-codes/README.md) | Lists of ISO country, language, script and currency codes with translations | 4.18.0 | autotools | salsa.debian.org | — | 🟢 standalone | — | ✅ | ✅ |
| [isotp-c](ports/isotp-c/README.md) | ISO 15765-2 (ISO-TP) transport protocol for CAN in C: segmentation, flow control, CAN FD | 1.9.6 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [itstool](ports/itstool/README.md) | Translates XML documents with PO files using W3C ITS rules | 2.0.7 | autotools | files.itstool.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [jansson](ports/jansson/README.md) | C library for encoding, decoding and manipulating JSON data | 2.15.1 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [java-cacerts](ports/java-cacerts/README.md) | Java trust store (JKS cacerts) of the Mozilla CA certificates from ca-certificates | 1.1 | custom | custom | — | 🟡 build-deps only | — | ✅ | ✅ |
| [java-common](ports/java-common/README.md) | Links java and the other JDK programs into /usr/local/bin for the Java in use (default-jvm) | 1.0 | custom | custom | — | 🟢 standalone | — | ✅ | ✅ |
| [javascriptcore](ports/javascriptcore/README.md) | WebKit's JavaScriptCore JavaScript engine (standalone JSCOnly port) | 2.54.6 | cmake | webkitgtk.org | 6 | 🔴 dependent | 1 | ✅ | ✅ |
| [jemalloc](ports/jemalloc/README.md) | jemalloc: scalable memory allocator (je_malloc, not a replacement of malloc) | 5.4.0 | autotools | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [jq](ports/jq/README.md) | Command line JSON processor and libjq library | 1.8.2 | autotools | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [json-c](ports/json-c/README.md) | JSON implementation in C | 0.19-20260627 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [json-glib](ports/json-glib/README.md) | JSON parser and generator library for GLib | 1.10.8 | meson | gitlab.gnome.org | — | 🔴 dependent | 2 | ✅ | ✅ |
| [jsoncpp](ports/jsoncpp/README.md) | C++ library for reading and writing JSON | 1.9.8 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [just](ports/just/README.md) | Command runner for project-specific recipes | 1.60.0 | custom | github.com | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [kanshi](ports/kanshi/README.md) | Applies output profiles on hotplug in wlroots Wayland compositors | 1.9.0 | meson | gitlab.freedesktop.org | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [kineto](ports/kineto/README.md) | PyTorch profiler library (libkineto) for CPU performance tracing | 0-git-20250214 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [kiss-icp](ports/kiss-icp/README.md) | KISS-ICP LiDAR odometry C++ core: point-to-point ICP with adaptive threshold on a voxel hash map | 1.3.0 | cmake | github.com | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [kleidiai](ports/kleidiai/README.md) | Arm micro-kernels for AI workloads (matrix multiplication, packing) | 1.35.0 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | n/a |
| [krb5](ports/krb5/README.md) | MIT Kerberos 5: Kerberos and GSS-API libraries, client tools (kinit, klist, kvno, ktutil, kadmin) and the KDC | 1.22.5 | autotools | kerberos.org | 3 | 🔴 dependent | 2 | ✅ | ✅ |
| [ktx-software](ports/ktx-software/README.md) | Create, inspect and load KTX texture files (Khronos): libktx, ktx, toktx and tools | 4.4.2 | cmake | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [labwc-tweaks](ports/labwc-tweaks/README.md) | Qt 6 settings dialog for the labwc compositor | 0.3.0 | cmake | github.com | — | 🔴 dependent | 4 | ✅ | ✅ |
| [labwc](ports/labwc/README.md) | Stacking Wayland compositor (window manager) based on wlroots | 0.20.4 | meson | github.com | 2 | 🔴 dependent | 10 | ✅ | ✅ |
| [lame](ports/lame/README.md) | LAME MP3 audio encoder and library | 4.1 | autotools | downloads.sourceforge.net | — | 🔴 dependent | 1 | ✅ | ✅ |
| [lanelet2](ports/lanelet2/README.md) | Lanelet2 HD map framework for automated driving: maps, OSM I/O, projection, traffic rules, routing | 1.2.3 | custom | custom | — | 🔴 dependent | 3 | ✅ | ✅ |
| [lazygit](ports/lazygit/README.md) | Terminal user interface for git | 0.69.0 | custom | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [lcm](ports/lcm/README.md) | Lightweight Communications and Marshalling: message passing for real time | 1.5.3 | cmake | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [lcms2](ports/lcms2/README.md) | Little CMS, small-footprint ICC color management engine | 2.17 | meson | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [lcov](ports/lcov/README.md) | Front end to gcov coverage data: tracefile tools (lcov, geninfo) and HTML reports (genhtml) | 2.6 | custom | github.com | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [ldns](ports/ldns/README.md) | DNS library with DNSSEC and DANE support, the drill query tool and the ldns-* zone and key tools | 1.9.2 | autotools | nlnetlabs.nl | — | 🔴 dependent | 2 | ✅ | ✅ |
| [lely-core](ports/lely-core/README.md) | Lely C/C++ libraries for CANopen, CAN, event loop and I/O | 3.2.0 | autotools | gitlab.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [leptonica](ports/leptonica/README.md) | Image processing and analysis library (the image layer of Tesseract OCR) | 1.87.0 | cmake | github.com | 1 | 🔴 dependent | 7 | ✅ | ✅ |
| [less](ports/less/README.md) | Terminal pager for viewing text files one screen at a time | 691 | autotools | www.greenwoodsoftware.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [leveldb](ports/leveldb/README.md) | Fast ordered key-value storage library from Google | 1.23 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [lib60870](ports/lib60870/README.md) | IEC 60870-5-101/104 telecontrol protocol library (client, server, master, slave) | 2.4.1 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [libadwaita](ports/libadwaita/README.md) | Building blocks for modern GNOME applications | 1.6.10 | meson | download.gnome.org | — | 🔴 dependent | 7 | ✅ | ✅ |
| [libaec](ports/libaec/README.md) | Adaptive Entropy Coding library for lossless compression, SZIP compatible | 1.1.8 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libarchive](ports/libarchive/README.md) | Library and tools (bsdtar, bsdcpio) for reading and writing archives | 3.8.12 | cmake | github.com | 1 | 🔴 dependent | 9 | ✅ | ✅ |
| [libass](ports/libass/README.md) | Subtitle renderer library for the ASS/SSA subtitle format | 0.17.5 | autotools | github.com | 2 | 🔴 dependent | 6 | ✅ | ✅ |
| [libassuan](ports/libassuan/README.md) | IPC library used by GnuPG and related software | 3.0.2 | autotools | gnupg.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libasyncns](ports/libasyncns/README.md) | Asynchronous name service query library | 0.8 | autotools | 0pointer.de | — | 🟢 standalone | — | ✅ | ✅ |
| [libavif](ports/libavif/README.md) | Library for encoding and decoding AVIF images | 1.4.2 | cmake | github.com | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [libb2](ports/libb2/README.md) | BLAKE2 cryptographic hash library (BLAKE2b, BLAKE2s, BLAKE2bp, BLAKE2sp) | 0.98.1 | autotools | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [libbluray](ports/libbluray/README.md) | libbluray: Blu-ray disc playback library (navigation, playlists, menus without BD-J) and bd_info tools | 1.5.2 | meson | code.videolan.org | 1 | 🔴 dependent | 3 | ✅ | ✅ |
| [libcaca](ports/libcaca/README.md) | Graphics library that outputs text instead of pixels | 0.99.beta20 | autotools | github.com | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [libcamera](ports/libcamera/README.md) | Raspberry Pi camera image processing algorithms from libcamera | 0.8.0+rpt20261104 | custom | github.com | 3 | 🔴 dependent | 1 | ✅ | n/a |
| [libcanard](ports/libcanard/README.md) | OpenCyphal/CAN (formerly UAVCAN) protocol stack in C: transfers over classic CAN and CAN FD | 5.0.0 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libcanberra](ports/libcanberra/README.md) | XDG sound theme event sounds (GStreamer output), GTK 3 helpers and canberra-gtk-play | 0.30 | autotools | 0pointer.de | 2 | 🔴 dependent | 13 | ✅ | ✅ |
| [libcbor](ports/libcbor/README.md) | C library for parsing and generating CBOR binary data | 0.15.2 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libccd](ports/libccd/README.md) | Library for collision detection between convex shapes | 2.1 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libcdio-paranoia](ports/libcdio-paranoia/README.md) | libcdio-paranoia: CD audio extraction with jitter and error correction (cdparanoia on libcdio) | 2.0.2 | autotools | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [libcdio](ports/libcdio/README.md) | GNU libcdio: CD-ROM and CD image access (ISO 9660, UDF, BIN/CUE, NRG) with the iso-info/iso-read/cd-info tools | 2.4.0 | autotools | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libcoap](ports/libcoap/README.md) | C implementation of the Constrained Application Protocol (CoAP) | 4.3.5a | cmake | github.com | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [libconfig](ports/libconfig/README.md) | C/C++ library for processing structured configuration files | 1.8.3 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libconfuse](ports/libconfuse/README.md) | Configuration file parser library | 3.4 | autotools | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [libcupsfilters](ports/libcupsfilters/README.md) | OpenPrinting CUPS filter functions library | 2.2.1 | autotools | github.com | 4 | 🔴 dependent | 8 | ✅ | ✅ |
| [libdaemon](ports/libdaemon/README.md) | Lightweight C library that eases the writing of UNIX daemons | 0.14 | autotools | 0pointer.de | 2 | 🟢 standalone | — | ✅ | ✅ |
| [libdatrie](ports/libdatrie/README.md) | Double-array trie data structure library | 0.2.14 | autotools | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libdazzle](ports/libdazzle/README.md) | Companion library of extra widgets and utilities for GObject and GTK 3 | 3.44.0 | meson | gitlab.gnome.org | — | 🔴 dependent | 6 | ✅ | ✅ |
| [libde265](ports/libde265/README.md) | H.265/HEVC video decoder library | 1.1.3 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libdecor](ports/libdecor/README.md) | Client-side decorations library for Wayland clients | 0.2.5 | meson | gitlab.freedesktop.org | 1 | 🔴 dependent | 6 | ✅ | ✅ |
| [libdeflate](ports/libdeflate/README.md) | Fast library for DEFLATE, zlib and gzip compression and decompression | 1.27 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libdisplay-info](ports/libdisplay-info/README.md) | EDID and DisplayID parsing library | 0.4.0 | meson | gitlab.freedesktop.org | 1 | 🟢 standalone | — | ✅ | ✅ |
| [libdrm-headers](ports/libdrm-headers/README.md) | Headers for the DRM kernel interface and the libdrm API (headers only) | 2.4.129 | custom | gitlab.freedesktop.org | — | 🟢 standalone | — | ✅ | ✅ |
| [libdvdnav](ports/libdvdnav/README.md) | libdvdnav: DVD-Video navigation (menus, titles, chapters) on libdvdread | 7.0.0 | meson | code.videolan.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libdvdread](ports/libdvdread/README.md) | libdvdread: reading DVD-Video disc structures (IFO, VOB, UDF) from discs, images and directories | 7.1.2 | meson | code.videolan.org | 1 | 🟢 standalone | — | ✅ | ✅ |
| [libebml](ports/libebml/README.md) | libEBML: C++ library for parsing and writing EBML, the binary markup under Matroska | 1.4.7 | cmake | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [libedit](ports/libedit/README.md) | Command line editor library: line editing, history and tokenization | 20240808-3.1 | autotools | thrysoee.dk | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [libepoxy](ports/libepoxy/README.md) | Library for managing OpenGL, EGL and GLX function pointers | 1.5.10 | meson | github.com | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [libetpan](ports/libetpan/README.md) | — | 2.0.1 | autotools | github.com | — | 🔴 dependent | 3 | ✅ | ✅ |
| [libev](ports/libev/README.md) | Full-featured event loop library for C | 4.33 | autotools | dist.schmorp.de | — | 🟢 standalone | — | ✅ | ✅ |
| [libevent](ports/libevent/README.md) | Asynchronous event notification library | 2.1.12 | cmake | github.com | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [libevents](ports/libevents/README.md) | MAVLink events interface: event definition parser and health/arming checks (C++) | 0_git20260928 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libexif](ports/libexif/README.md) | Library for parsing, editing and saving EXIF data | 0.6.26 | autotools | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libfdt](ports/libfdt/README.md) | Device Tree Compiler (dtc) and libfdt for flat device trees | 1.8.1 | meson | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libffi](ports/libffi/README.md) | Portable foreign function interface library | 3.8.3 | autotools | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [libftdi](ports/libftdi/README.md) | libftdi: library for the USB chips of FTDI (serial, bit-bang, MPSSE) | 1.5 | cmake | www.intra2net.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [libfyaml](ports/libfyaml/README.md) | YAML 1.2 parser and emitter library in C, with the fy-tool program | 0.9.6 | cmake | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [libgcrypt](ports/libgcrypt/README.md) | GNU general purpose cryptographic library | 1.12.5 | autotools | gnupg.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libgit2](ports/libgit2/README.md) | Portable C library implementing the Git core methods | 2.0.0 | cmake | github.com | 1 | 🔴 dependent | 3 | ✅ | ✅ |
| [libgme](ports/libgme/README.md) | Video game music file emulation and playback library | 0.6.6 | cmake | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [libgpg-error](ports/libgpg-error/README.md) | Common error values and runtime library for GnuPG components | 1.62 | autotools | gnupg.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libgpr](ports/libgpr/README.md) | GNAT project file library | 26.0.0 | custom | github.com | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [libgsf](ports/libgsf/README.md) | Library for reading and writing structured files (MS OLE, Zip) | 1.14.62 | autotools | gitlab.gnome.org | — | 🔴 dependent | 5 | ✅ | ✅ |
| [libhandy](ports/libhandy/README.md) | GTK 3 widgets for adaptive and mobile user interfaces | 1.8.3 | meson | gitlab.gnome.org | — | 🔴 dependent | 8 | ✅ | ✅ |
| [libhangul](ports/libhangul/README.md) | — | 0.2.0 | cmake | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [libheif](ports/libheif/README.md) | HEIF and AVIF image file format decoder and encoder | 1.23.7 | cmake | github.com | — | 🔴 dependent | 13 | ✅ | ✅ |
| [libhevc](ports/libhevc/README.md) | Android's HEVC (H.265) video decoder and encoder libraries | 1.8.8 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [libical](ports/libical/README.md) | — | 4.0.9 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libice](ports/libice/README.md) | X Inter-Client Exchange (ICE) protocol library | 1.1.2 | autotools | xorg.freedesktop.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [libiconv](ports/libiconv/README.md) | GNU character set conversion library (iconv) | 1.19.1 | autotools | ftp.gnu.org | — | 🟢 standalone | — | ✅ | ✅ |
| [libidn2](ports/libidn2/README.md) | Library for internationalized domain names (IDNA2008, Punycode, TR46) | 2.3.8 | autotools | ftp.gnu.org | — | 🔴 dependent | 3 | ✅ | ✅ |
| [libiec61850](ports/libiec61850/README.md) | IEC 61850 MMS client/server, GOOSE and Sampled Values library | 1.6.3 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [libimobiledevice-glue](ports/libimobiledevice-glue/README.md) | — | 1.4.0 | autotools | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libimobiledevice](ports/libimobiledevice/README.md) | — | 1.4.0 | autotools | github.com | — | 🔴 dependent | 6 | ✅ | ✅ |
| [libinih](ports/libinih/README.md) | Simple INI file parser library for C and C++ | 58 | meson | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libjpeg-turbo](ports/libjpeg-turbo/README.md) | SIMD-accelerated JPEG codec library and tools (libjpeg, TurboJPEG APIs) | 3.2.2 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libjson](ports/libjson/README.md) | Small streaming JSON parser and printer in C | 0.8-git-20260512 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libjwt](ports/libjwt/README.md) | JSON Web Token (JWT, JWK/JWKS, JWE) library for C, with command line tools | 3.8.0 | cmake | github.com | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [libjxl](ports/libjxl/README.md) | JPEG XL image format reference library and tools | 0.13.0 | cmake | github.com | — | 🔴 dependent | 3 | ✅ | ✅ |
| [libksba](ports/libksba/README.md) | Library to access X.509 certificates and CMS data | 1.9.3 | autotools | gnupg.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libmatroska](ports/libmatroska/README.md) | libMatroska: C++ library for parsing and writing Matroska (MKV/WebM) files | 1.7.2 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libmavlike](ports/libmavlike/README.md) | MAVLink library with a message set defined at run time (fork of libmav for MAVSDK) | 0.1.0-git-20260928 | cmake | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [libmd](ports/libmd/README.md) | Message digest functions from BSD systems (MD5, SHA-1, SHA-2, RIPEMD) | 1.3.0 | autotools | libbsd.freedesktop.org | — | 🟢 standalone | — | ✅ | ✅ |
| [libmetal](ports/libmetal/README.md) | Abstraction library for device access, interrupts and shared memory | 2026.10.1 | cmake | github.com | 3 | 🟢 standalone | — | ✅ | ✅ |
| [libmicrohttpd](ports/libmicrohttpd/README.md) | GNU C library for embedding an HTTP server | 1.0.11 | autotools | ftp.gnu.org | — | 🟢 standalone | — | ✅ | ✅ |
| [libmodbus](ports/libmodbus/README.md) | Library for communicating with Modbus devices over serial or TCP | 3.2.0 | autotools | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libmtp](ports/libmtp/README.md) | — | 1.1.23 | autotools | github.com | 1 | 🔴 dependent | 3 | ✅ | ✅ |
| [libnfc](ports/libnfc/README.md) | — | 1.8.0 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [libnice](ports/libnice/README.md) | libnice: ICE (RFC 8445), STUN and TURN for NAT traversal, with the GStreamer nicesrc/nicesink elements | 0.1.24 | meson | gitlab.freedesktop.org | — | 🔴 dependent | 3 | ✅ | ✅ |
| [libnotify](ports/libnotify/README.md) | Library for sending desktop notifications | 0.8.9 | meson | gitlab.gnome.org | — | 🔴 dependent | 2 | ✅ | ✅ |
| [libogg](ports/libogg/README.md) | Library for the Ogg multimedia bitstream container format | 1.3.6 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libopenmpt](ports/libopenmpt/README.md) | libopenmpt: tracker module (MOD, S3M, XM, IT, MPTM ...) decoding library and the openmpt123 player | 0.8.11 | autotools | lib.openmpt.org | — | 🔴 dependent | 7 | ✅ | ✅ |
| [libosmium](ports/libosmium/README.md) | — | 2.23.1 | cmake | github.com | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [libpanel](ports/libpanel/README.md) | Dock/panel library for GTK 4 | 1.10.4 | meson | download.gnome.org | — | 🔴 dependent | 6 | ✅ | ✅ |
| [libpaper](ports/libpaper/README.md) | Paper size library and the paper command | 2.3.1 | autotools | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libpcap](ports/libpcap/README.md) | Portable network traffic capture library | 1.11.1 | autotools | www.tcpdump.org | 1 | 🟢 standalone | — | ✅ | ✅ |
| [libpipeline](ports/libpipeline/README.md) | C library for setting up and running pipelines of processes | 1.5.8 | autotools | download.savannah.gnu.org | — | 🟢 standalone | — | ✅ | ✅ |
| [libplacebo](ports/libplacebo/README.md) | GPU-accelerated video and image rendering library (the renderer of mpv) | 7.387.0 | meson | code.videolan.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libplist](ports/libplist/README.md) | — | 2.9.1 | autotools | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libpng](ports/libpng/README.md) | C library for reading and writing PNG images | 1.6.59 | autotools | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libportal](ports/libportal/README.md) | GIO-style client library for XDG desktop portals | 0.11.0 | meson | github.com | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [libppd](ports/libppd/README.md) | OpenPrinting PPD file support library | 2.1.1 | autotools | github.com | — | 🔴 dependent | 7 | ✅ | ✅ |
| [libproxy](ports/libproxy/README.md) | Library for automatic proxy configuration management | 0.5.12 | meson | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [libpsl](ports/libpsl/README.md) | C library for handling the Public Suffix List | 0.23.3 | meson | github.com | — | 🔴 dependent | 3 | ✅ | ✅ |
| [libraqm](ports/libraqm/README.md) | Library for complex text layout (bidirectional text, shaping) | 0.11.0 | meson | github.com | — | 🔴 dependent | 3 | ✅ | ✅ |
| [librdkafka](ports/librdkafka/README.md) | — | 2.16.0 | cmake | github.com | 1 | 🔴 dependent | 5 | ✅ | ✅ |
| [librealsense](ports/librealsense/README.md) | Library and tools for RealSense depth cameras | 2.59.2 | cmake | github.com | 1 | 🔴 dependent | 3 | ✅ | ✅ |
| [libretro-2048](ports/libretro-2048/README.md) | 2048 puzzle game as a libretro core for RetroArch | 0-git-20260819 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libretro-fake08](ports/libretro-fake08/README.md) | fake-08 PICO-8 emulator as a libretro core for RetroArch | 0-git-20260613 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libretro-mrboom](ports/libretro-mrboom/README.md) | Mr.Boom, an 8-player Bomberman clone, as a libretro core | 0-git-20260625 | custom | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [libretro-retro8](ports/libretro-retro8/README.md) | retro8 PICO-8 fantasy console emulator as a libretro core | 0-git-20260912 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libretro-samples](ports/libretro-samples/README.md) | libretro sample cores: test patterns and input/audio tests | 0-git-20221110 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [librevenge](ports/librevenge/README.md) | — | 0.0.5 | autotools | downloads.sourceforge.net | — | 🔴 dependent | 1 | ✅ | ✅ |
| [librsvg](ports/librsvg/README.md) | SVG rendering library (Rust) with rsvg-convert and the gdk-pixbuf SVG loader | 2.60.3 | meson | download.gnome.org | — | 🔴 dependent | 5 | ✅ | ✅ |
| [libsamplerate](ports/libsamplerate/README.md) | Audio sample rate conversion library (Secret Rabbit Code) | 0.2.2 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libsass](ports/libsass/README.md) | LibSass, a C/C++ Sass (SCSS) to CSS compiler library | 3.6.6 | autotools | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libscfg](ports/libscfg/README.md) | C library for the scfg configuration file format | 0.2.0 | meson | codeberg.org | 1 | 🟢 standalone | — | ✅ | ✅ |
| [libsecret](ports/libsecret/README.md) | GObject library for storing and retrieving secrets via Secret Service | 0.21.8.2 | meson | gitlab.gnome.org | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [libserialport](ports/libserialport/README.md) | Cross-platform serial port access library (sigrok) | 0.1.2 | autotools | github.com | 3 | 🟢 standalone | — | ✅ | ✅ |
| [libsfdo](ports/libsfdo/README.md) | Libraries implementing freedesktop.org desktop entry, icon and basedir specs | 0.1.4 | meson | gitlab.freedesktop.org | — | 🟢 standalone | — | ✅ | ✅ |
| [libshumate](ports/libshumate/README.md) | — | 1.7.1 | meson | gitlab.gnome.org | — | 🔴 dependent | 11 | ✅ | ✅ |
| [libsixel](ports/libsixel/README.md) | libsixel: SIXEL terminal graphics encoder/decoder, with img2sixel and sixel2png | 1.10.5 | meson | github.com | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [libsm](ports/libsm/README.md) | X Session Management library | 1.2.6 | autotools | xorg.freedesktop.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libsndfile](ports/libsndfile/README.md) | C library for reading and writing sampled audio files | 1.2.2 | cmake | github.com | — | 🔴 dependent | 4 | ✅ | ✅ |
| [libsodium](ports/libsodium/README.md) | Easy-to-use library for encryption, signatures and password hashing | 1.0.23 | autotools | download.libsodium.org | — | 🟢 standalone | — | ✅ | ✅ |
| [libsoup](ports/libsoup/README.md) | GLib-based HTTP client and server library | 3.8.2 | meson | gitlab.gnome.org | — | 🔴 dependent | 8 | ✅ | ✅ |
| [libspectre](ports/libspectre/README.md) | PostScript rendering library on top of Ghostscript (evince's PostScript backend) | 0.2.12 | autotools | libspectre.freedesktop.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libsrtp](ports/libsrtp/README.md) | SRTP/SRTCP (RFC 3711): encryption, authentication and replay protection of RTP | 2.8.3 | meson | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libssh](ports/libssh/README.md) | C library implementing the SSH client and server protocols | 0.11.5 | cmake | www.libssh.org | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [libssh2](ports/libssh2/README.md) | Client-side C library implementing the SSH2 protocol | 1.11.1 | cmake | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [libtasn1](ports/libtasn1/README.md) | GNU library for ASN.1 and DER manipulation | 4.21.0 | autotools | ftp.gnu.org | — | 🟢 standalone | — | ✅ | ✅ |
| [libtatsu](ports/libtatsu/README.md) | — | 1.2.0 | autotools | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [libtermkey](ports/libtermkey/README.md) | Keyboard entry processing library for terminal programs | 0.22 | custom | www.leonerd.org.uk | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libthai](ports/libthai/README.md) | Thai language support library (word breaking, input, sorting) | 0.1.30 | autotools | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libtheora](ports/libtheora/README.md) | Theora video codec library | 1.2.0 | autotools | downloads.xiph.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libtiff](ports/libtiff/README.md) | Library for reading and writing TIFF images | 4.7.2 | cmake | gitlab.com | — | 🔴 dependent | 5 | ✅ | ✅ |
| [libtomcrypt](ports/libtomcrypt/README.md) | Public-domain modular cryptographic toolkit written in C | 1.18.2 | custom | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libtommath](ports/libtommath/README.md) | Multiple-precision integer library written in portable C | 1.3.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libtool](ports/libtool/README.md) | GNU libltdl, a portable dynamic module loading library | 2.6.2 | autotools | ftp.gnu.org | — | 🟢 standalone | — | ✅ | ✅ |
| [libucontext](ports/libucontext/README.md) | User-space context switching: getcontext, makecontext, swapcontext | 1.5.2 | meson | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libunibreak](ports/libunibreak/README.md) | Implementation of Unicode line, word and grapheme breaking algorithms | 8.0.1 | autotools | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libunistring](ports/libunistring/README.md) | GNU library for manipulating Unicode strings | 1.5 | autotools | ftp.gnu.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libunwind](ports/libunwind/README.md) | Library for determining and unwinding the call chain of a program | 1.8.3 | autotools | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libusb-compat](ports/libusb-compat/README.md) | libusb-compat: libusb 0.1 interface on top of libusb 1.0 | 0.1.9 | autotools | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [libusb](ports/libusb/README.md) | C library for accessing USB devices from user space | 1.0.30 | autotools | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [libusbmuxd](ports/libusbmuxd/README.md) | — | 2.1.1 | autotools | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [libutempter](ports/libutempter/README.md) | Privileged helper and library for utmp/wtmp updates by terminal emulators | 1.2.3 | custom | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [libuuid](ports/libuuid/README.md) | Library for generating and handling UUIDs (from util-linux) | 2.42.4 | autotools | mirrors.edge.kernel.org | — | 🟢 standalone | — | ✅ | ✅ |
| [libuv](ports/libuv/README.md) | Multi-platform support library for asynchronous I/O | 1.53.0 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [libuvc](ports/libuvc/README.md) | libuvc: library for USB video class (UVC) cameras | 0.0.10 | cmake | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [libvalkey](ports/libvalkey/README.md) | Valkey client library in C (with cluster and TLS support) | 0.6.0 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libvncserver](ports/libvncserver/README.md) | C libraries for implementing VNC servers and clients | 0.9.15 | cmake | github.com | — | 🔴 dependent | 8 | ✅ | ✅ |
| [libvorbis](ports/libvorbis/README.md) | Ogg Vorbis audio codec libraries | 1.3.7 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libvpx](ports/libvpx/README.md) | WebM VP8/VP9 video codec library and tools | 1.17.0 | custom | chromium.googlesource.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libvterm](ports/libvterm/README.md) | Abstract VT220/xterm/ECMA-48 terminal emulator library | 0.3.3 | custom | www.leonerd.org.uk | 1 | 🟢 standalone | — | ✅ | ✅ |
| [libwebp](ports/libwebp/README.md) | Library and tools for the WebP image format | 1.6.0 | cmake | chromium.googlesource.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [libwebsockets](ports/libwebsockets/README.md) | Lightweight C library for HTTP, WebSocket and MQTT clients and servers | 5.1.0 | cmake | github.com | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [libwpd](ports/libwpd/README.md) | — | 0.10.3 | autotools | downloads.sourceforge.net | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libx11](ports/libx11/README.md) | Core X11 protocol client library (Xlib) | 1.8.14 | autotools | gitlab.freedesktop.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libxau](ports/libxau/README.md) | X authorization file management library | 1.0.12 | autotools | gitlab.freedesktop.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [libxaw](ports/libxaw/README.md) | X Athena Widgets (Xaw7) toolkit library for X11 clients such as xterm | 1.0.16 | autotools | xorg.freedesktop.org | — | 🔴 dependent | 5 | ✅ | ✅ |
| [libxcb](ports/libxcb/README.md) | X protocol C-language binding (XCB) libraries | 1.17.0 | autotools | gitlab.freedesktop.org | — | 🔴 dependent | 2 | ✅ | ✅ |
| [libxcomposite](ports/libxcomposite/README.md) | X Composite extension client library | 0.4.7 | autotools | gitlab.freedesktop.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libxcrypt](ports/libxcrypt/README.md) | Extended crypt library for one-way password hashing | 4.5.2 | autotools | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [libxcursor](ports/libxcursor/README.md) | X cursor management library | 1.2.3 | autotools | gitlab.freedesktop.org | — | 🔴 dependent | 3 | ✅ | ✅ |
| [libxcvt](ports/libxcvt/README.md) | Library and tool for generating VESA CVT standard timing modelines | 0.1.3 | meson | xorg.freedesktop.org | — | 🟢 standalone | — | ✅ | ✅ |
| [libxdamage](ports/libxdamage/README.md) | X Damage extension client library | 1.1.7 | autotools | gitlab.freedesktop.org | — | 🔴 dependent | 2 | ✅ | ✅ |
| [libxdmcp](ports/libxdmcp/README.md) | X Display Manager Control Protocol library | 1.1.5 | autotools | gitlab.freedesktop.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [libxext](ports/libxext/README.md) | X11 library for common protocol extensions | 1.3.7 | autotools | gitlab.freedesktop.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libxfce4ui](ports/libxfce4ui/README.md) | Shared widgets library for Xfce applications | 4.20.3 | autotools | archive.xfce.org | — | 🔴 dependent | 11 | ✅ | ✅ |
| [libxfce4util](ports/libxfce4util/README.md) | Non-GUI utility library for the Xfce desktop | 4.20.1 | autotools | archive.xfce.org | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [libxfce4windowing](ports/libxfce4windowing/README.md) | X11/Wayland windowing abstraction library for Xfce | 4.20.7 | autotools | archive.xfce.org | — | 🔴 dependent | 10 | ✅ | ✅ |
| [libxfixes](ports/libxfixes/README.md) | X Fixes extension client library | 6.0.2 | autotools | gitlab.freedesktop.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libxfont2](ports/libxfont2/README.md) | X font handling library for X servers and utilities | 2.0.10 | autotools | xorg.freedesktop.org | — | 🔴 dependent | 3 | ✅ | ✅ |
| [libxft](ports/libxft/README.md) | X FreeType library for anti-aliased font rendering in X clients | 2.3.9 | autotools | gitlab.freedesktop.org | — | 🔴 dependent | 4 | ✅ | ✅ |
| [libxi](ports/libxi/README.md) | X Input extension client library | 1.8.4 | autotools | gitlab.freedesktop.org | — | 🔴 dependent | 2 | ✅ | ✅ |
| [libxinerama](ports/libxinerama/README.md) | Xinerama extension client library for multi-monitor X displays | 1.1.6 | autotools | gitlab.freedesktop.org | — | 🔴 dependent | 2 | ✅ | ✅ |
| [libxkbcommon-x11](ports/libxkbcommon-x11/README.md) | X11 support library of libxkbcommon: keymap and state of an X display keyboard through the XKB extension | 1.8.1 | meson | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [libxkbcommon](ports/libxkbcommon/README.md) | Keyboard keymap compiler and support library (XKB) | 1.8.1 | meson | github.com | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [libxkbfile](ports/libxkbfile/README.md) | Library for reading, writing and compiling XKB keyboard descriptions | 1.2.0 | meson | xorg.freedesktop.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libxlsxwriter](ports/libxlsxwriter/README.md) | — | 1.2.5 | cmake | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [libxml2-utils](ports/libxml2-utils/README.md) | xmllint and xmlcatalog, the command-line tools of libxml2 | 2.15.4 | cmake | gitlab.gnome.org | — | 🔴 dependent | 2 | ✅ | ✅ |
| [libxml2](ports/libxml2/README.md) | XML parser and toolkit library in C | 2.15.4 | cmake | gitlab.gnome.org | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [libxmlb](ports/libxmlb/README.md) | Library to help create and query binary XML blobs | 0.3.30 | meson | github.com | — | 🔴 dependent | 3 | ✅ | ✅ |
| [libxmu](ports/libxmu/README.md) | X miscellaneous utility routines library | 1.3.1 | autotools | xorg.freedesktop.org | — | 🔴 dependent | 3 | ✅ | ✅ |
| [libxo](ports/libxo/README.md) | Library for generating text, XML, JSON, and HTML output | 2.3.0 | autotools | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [libxpm](ports/libxpm/README.md) | X PixMap (XPM) image format library for X11 clients | 3.5.20 | autotools | xorg.freedesktop.org | — | 🔴 dependent | 3 | ✅ | ✅ |
| [libxrandr](ports/libxrandr/README.md) | X Resize, Rotate and Reflect (RandR) extension client library | 1.5.5 | autotools | gitlab.freedesktop.org | — | 🔴 dependent | 3 | ✅ | ✅ |
| [libxrender](ports/libxrender/README.md) | X Render extension client library | 0.9.13 | autotools | gitlab.freedesktop.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libxscrnsaver](ports/libxscrnsaver/README.md) | X11 Screen Saver (MIT-SCREEN-SAVER) extension client library | 1.2.5 | autotools | gitlab.freedesktop.org | — | 🔴 dependent | 2 | ✅ | ✅ |
| [libxshmfence](ports/libxshmfence/README.md) | Shared memory fence synchronization library for X | 1.3.3 | autotools | xorg.freedesktop.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [libxslt](ports/libxslt/README.md) | XSLT processor library based on libxml2, with EXSLT extensions | 1.1.45 | cmake | gitlab.gnome.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [libxt](ports/libxt/README.md) | X Toolkit Intrinsics library (Xt) | 1.3.1 | autotools | xorg.freedesktop.org | — | 🔴 dependent | 3 | ✅ | ✅ |
| [libxtst](ports/libxtst/README.md) | X XTEST and RECORD extensions client library | 1.2.6 | autotools | gitlab.freedesktop.org | — | 🔴 dependent | 3 | ✅ | ✅ |
| [libyaml](ports/libyaml/README.md) | C library for parsing and emitting YAML | 0.2.7 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [libyuv](ports/libyuv/README.md) | Library for YUV scaling and color space conversion | stable | cmake | chromium.googlesource.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [libzip](ports/libzip/README.md) | C library for reading, creating and modifying zip archives | 1.12.1 | cmake | github.com | — | 🔴 dependent | 5 | ✅ | ✅ |
| [libzmq](ports/libzmq/README.md) | ZeroMQ lightweight messaging library | 4.3.5 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [lief](ports/lief/README.md) | Library to parse, modify and rebuild ELF, PE and Mach-O executables | 1.0.0 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [lighttpd](ports/lighttpd/README.md) | Lightweight, flexible web server | 1.4.85 | cmake | git.lighttpd.net | 1 | 🔴 dependent | 4 | ✅ | ✅ |
| [linux-headers-input-codes](ports/linux-headers-input-codes/README.md) | Linux input event codes header (input-event-codes.h), header only | 6.12 | custom | git.kernel.org | — | 🟢 standalone | — | ✅ | ✅ |
| [liquid-dsp](ports/liquid-dsp/README.md) | — | 1.8.4 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [litehtml](ports/litehtml/README.md) | Fast and lightweight HTML/CSS rendering engine | 0.10 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [llama.cpp](ports/llama.cpp/README.md) | LLM inference in C/C++ | 1.3.0 | cmake | github.com | 7 | 🔴 dependent | 1 | ✅ | ✅ |
| [lldpd](ports/lldpd/README.md) | Implementation of IEEE 802.1ab (LLDP) | 1.0.23 | autotools | github.com | 8 | 🔴 dependent | 1 | ✅ | ✅ |
| [llvm](ports/llvm/README.md) | LLVM compiler infrastructure with the Clang compiler and LLD linker | 22.1.8 | custom | github.com | 1 | 🔴 dependent | 3 | ✅ | ✅ |
| [lmbench](ports/lmbench/README.md) | Suite of micro-benchmarks for operating system and hardware performance | 3.0-git-20261120 | custom | github.com | 5 | 🟢 standalone | — | ✅ | ✅ |
| [lmdb](ports/lmdb/README.md) | Lightning Memory-Mapped Database: embedded transactional key-value store | 1.0.2 | custom | github.com | 3 | 🟢 standalone | — | ✅ | ✅ |
| [lnav](ports/lnav/README.md) | Log file viewer for the terminal with filters and SQL queries | 0.14.1 | autotools | github.com | 2 | 🔴 dependent | 7 | ✅ | ✅ |
| [log4cpp](ports/log4cpp/README.md) | C++ logging library modelled on log4j | 1.1.6 | autotools | downloads.sourceforge.net | — | 🟢 standalone | — | ✅ | ✅ |
| [log4cxx](ports/log4cxx/README.md) | C++ logging framework modeled after Apache log4j | 1.8.0 | cmake | github.com | — | 🔴 dependent | 4 | ✅ | ✅ |
| [lua-compat53](ports/lua-compat53/README.md) | Lua 5.3-style standard library functions for Lua 5.1, 5.2 and LuaJIT | 0.15.1 | custom | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [lua-lpeg](ports/lua-lpeg/README.md) | Parsing Expression Grammars (LPeg) module for Lua | 1.1.0 | custom | www.inf.puc-rio.br | — | 🟡 build-deps only | — | ✅ | ✅ |
| [lua](ports/lua/README.md) | Lua 5.4 scripting language interpreter and library | 5.5.1 | custom | www.lua.org | — | 🟢 standalone | — | ✅ | ✅ |
| [lua5.1](ports/lua5.1/README.md) | Lua 5.1 scripting language interpreter and library | 5.1.5 | custom | www.lua.org | 1 | 🟢 standalone | — | ✅ | ✅ |
| [lua5.2](ports/lua5.2/README.md) | Lua 5.2 scripting language interpreter and library | 5.2.4 | custom | www.lua.org | — | 🟢 standalone | — | ✅ | ✅ |
| [lua5.3](ports/lua5.3/README.md) | Lua 5.3 scripting language interpreter and library | 5.3.6 | custom | www.lua.org | 1 | 🟢 standalone | — | ✅ | ✅ |
| [luajit](ports/luajit/README.md) | Just-in-time compiler for the Lua programming language | 2.1.c6ffc141 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [luarocks](ports/luarocks/README.md) | LuaRocks, the package manager for Lua modules (rocks) | 3.13.0 | custom | luarocks.org | — | 🟢 standalone | — | ✅ | ✅ |
| [luv](ports/luv/README.md) | libuv bindings for Lua and LuaJIT | 1.53.0-1 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [lvgl](ports/lvgl/README.md) | Light and Versatile Graphics Library: embedded GUI with widgets, drawn by the CPU | 9.6.1 | cmake | github.com | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [lxde-icon-theme](ports/lxde-icon-theme/README.md) | LXDE (nuoveXT) icon theme | 0.5.2 | autotools | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [lynx](ports/lynx/README.md) | Text-mode web browser | 2.9.2 | autotools | invisible-mirror.net | 1 | 🔴 dependent | 7 | ✅ | ✅ |
| [lz4](ports/lz4/README.md) | Fast lossless compression library and tool (LZ4) | 1.12.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [lzip](ports/lzip/README.md) | Lossless data compressor based on LZMA, with integrity checking | 1.26 | autotools | download.savannah.gnu.org | — | 🟢 standalone | — | ✅ | ✅ |
| [lzo](ports/lzo/README.md) | LZO real-time data compression library | 2.10 | autotools | www.oberhumer.com | — | 🟢 standalone | — | ✅ | ✅ |
| [m4](ports/m4/README.md) | GNU implementation of the Unix m4 macro processor | 1.4.21 | autotools | ftp.gnu.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [maelstrom](ports/maelstrom/README.md) | Maelstrom, the Asteroids-like arcade game from Ambrosia Software (SDL2, network play) | 3.0.7-git-20251116 | autotools | github.com | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [magic_enum](ports/magic_enum/README.md) | Header-only C++17 library for static reflection of enums | 0.10.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [make](ports/make/README.md) | GNU make build automation tool | 4.4.1 | autotools | ftp.gnu.org | — | 🟢 standalone | — | ✅ | ✅ |
| [mame](ports/mame/README.md) | MAME multi-purpose arcade and computer emulator | 0.281 | custom | github.com | 2 | 🔴 dependent | 4 | ✅ | ✅ |
| [man-db](ports/man-db/README.md) | Manual page reader suite (man, apropos, whatis) | 2.13.3 | autotools | download.savannah.gnu.org | — | 🔴 dependent | 4 | ✅ | ✅ |
| [mariadb-connector-c](ports/mariadb-connector-c/README.md) | mariadb-connector-c: MariaDB and MySQL client library (libmariadb, the mysql_* C API) and its plugins | 3.4.12 | cmake | github.com | — | 🔴 dependent | 5 | ✅ | ✅ |
| [masscan](ports/masscan/README.md) | — | 1.3.2 | custom | github.com | 3 | 🟢 standalone | — | ✅ | ✅ |
| [mate-calc](ports/mate-calc/README.md) | MATE desktop calculator | 1.28.0 | autotools | pub.mate-desktop.org | 3 | 🔴 dependent | 13 | ✅ | ✅ |
| [mate-common](ports/mate-common/README.md) | Autoconf macros and bootstrap scripts for MATE desktop modules | 1.28.0 | autotools | pub.mate-desktop.org | — | 🟢 standalone | — | ✅ | ✅ |
| [mavlink](ports/mavlink/README.md) | — | 0_git20261227 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [mavsdk](ports/mavsdk/README.md) | C++ library for MAVLink systems: drones, cameras, ground stations (MAVSDK) | 4.8.0 | cmake | github.com | 3 | 🔴 dependent | 4 | ✅ | ✅ |
| [mbedtls](ports/mbedtls/README.md) | Small C library for cryptography, X.509 and TLS/DTLS | 4.3.0 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [mc](ports/mc/README.md) | Midnight Commander, a two-panel file manager with editor and viewer | 4.8.33 | autotools | ftp.midnight-commander.org | 4 | 🔴 dependent | 4 | ✅ | ✅ |
| [mcap-cpp](ports/mcap-cpp/README.md) | Header-only C++ library for the MCAP robotics message log format | 2.1.3 | custom | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [md4c](ports/md4c/README.md) | CommonMark Markdown parser in C, with Markdown-to-HTML library and md2html | 0.6.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [mediapipe](ports/mediapipe/README.md) | MediaPipe perception pipelines with LiteRT inference on the CPU: the vision tasks' C API and QNX's hand tracking example | 1.5.0 | custom | github.com | 7 | 🔴 dependent | 1 | ✅ | ✅ |
| [memtester](ports/memtester/README.md) | Userspace memory tester: finds faulty RAM | 4.7.1 | custom | pyropus.ca | — | 🟢 standalone | — | ✅ | ✅ |
| [mender](ports/mender/README.md) | — | 5.2.1 | cmake | github.com | 1 | 🔴 dependent | 5 | ✅ | ✅ |
| [mesa](ports/mesa/README.md) | Mesa 3D: software OpenGL, GLES, EGL (llvmpipe) and Vulkan (lavapipe) | 26.3.3 | meson | archive.mesa3d.org | 6 | 🔴 dependent | 6 | ✅ | ✅ |
| [meson](ports/meson/README.md) | Meson build system | 1.13.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [metis](ports/metis/README.md) | Programs and library for partitioning graphs and finite element meshes | 5.2.1 | cmake | github.com | 3 | 🔴 dependent | 1 | ✅ | ✅ |
| [micro-xrce-dds-agent](ports/micro-xrce-dds-agent/README.md) | — | 3.0.2 | cmake | github.com | 1 | 🔴 dependent | 3 | ✅ | ✅ |
| [mimalloc](ports/mimalloc/README.md) | Compact general-purpose memory allocator from Microsoft | 3.7.3 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [minicom](ports/minicom/README.md) | Menu-driven serial communication program and terminal emulator | 2.11.1 | autotools | salsa.debian.org | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [minisign](ports/minisign/README.md) | Sign files and verify signatures | 2.0.1 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [miniz](ports/miniz/README.md) | Single-file zlib/Deflate compression library with ZIP archive support | 3.1.2 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [mkfontscale](ports/mkfontscale/README.md) | Creates fonts.scale and fonts.dir index files for X11 font directories | 1.2.4 | autotools | www.x.org | — | 🔴 dependent | 3 | ✅ | ✅ |
| [mkvtoolnix](ports/mkvtoolnix/README.md) | MKVToolNix: mkvmerge, mkvinfo, mkvextract and mkvpropedit -- create, inspect, split and edit Matroska files | 104.0 | custom | mkvtoolnix.download | 1 | 🔴 dependent | 14 | ✅ | ✅ |
| [mlpack](ports/mlpack/README.md) | C++ machine learning library and command-line programs (on Armadillo) | 4.9.0 | cmake | github.com | 3 | 🔴 dependent | 1 | ✅ | ✅ |
| [mnn](ports/mnn/README.md) | Lightweight deep learning inference engine from Alibaba | 3.6.3 | cmake | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [mosh](ports/mosh/README.md) | Mobile shell that supports roaming and intelligent local echo | 1.4.0 | autotools | github.com | 1 | 🔴 dependent | 6 | ✅ | ✅ |
| [mosquitto](ports/mosquitto/README.md) | Eclipse Mosquitto MQTT broker, client libraries and pub/sub utilities | 2.1.4 | cmake | github.com | 1 | 🔴 dependent | 5 | ✅ | ✅ |
| [mousepad](ports/mousepad/README.md) | Xfce text editor: tabs, syntax highlighting, search and replace (GTK 3) | 0.6.5 | meson | archive.xfce.org | — | 🔴 dependent | 7 | ✅ | ✅ |
| [mpc](ports/mpc/README.md) | GNU MPC library for complex number arithmetic with arbitrary precision | 1.4.1 | autotools | ftp.gnu.org | — | 🔴 dependent | 2 | ✅ | ✅ |
| [mpfr](ports/mpfr/README.md) | C library for multiple-precision floating-point computations | 4.2.2 | autotools | ftp.gnu.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [mpg123](ports/mpg123/README.md) | MPEG audio (MP3) decoder library and signal synthesis library | 1.34.1 | autotools | www.mpg123.de | — | 🟢 standalone | — | ✅ | ✅ |
| [mpv](ports/mpv/README.md) | Command-line media player and libmpv client library | 0.42.0 | meson | github.com | 5 | 🔴 dependent | 24 | ✅ | ✅ |
| [msgpack-c](ports/msgpack-c/README.md) | MessagePack binary object serialization library for C | 6.1.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [mtr-gtk](ports/mtr-gtk/README.md) | Window (GTK 3) for the mtr network diagnostic tool | 0.97 | autotools | custom | — | 🔴 dependent | 11 | ✅ | ✅ |
| [mtr](ports/mtr/README.md) | Traceroute and ping in one program, live in the terminal or as a report | 0.97 | autotools | github.com | 2 | 🔴 dependent | 2 | ✅ | ✅ |
| [mujoco](ports/mujoco/README.md) | MuJoCo physics engine for multi-joint dynamics with contact | 4.2.0 | cmake | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [mujs](ports/mujs/README.md) | MuJS: small embeddable JavaScript (ES5) interpreter -- libmujs and the mujs shell | 1.3.7 | custom | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [mupdf](ports/mupdf/README.md) | — | 1.28.7 | custom | github.com | 3 | 🟢 standalone | — | ✅ | ✅ |
| [muslflt](ports/muslflt/README.md) | musl's libm and float conversion routines as a separate library | 1.0-git-20240802 | custom | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [mythes](ports/mythes/README.md) | MyThes thesaurus library (OpenOffice/LibreOffice thesaurus format) | 1.2.4 | autotools | downloads.sourceforge.net | — | 🟡 build-deps only | — | ✅ | ✅ |
| [nano](ports/nano/README.md) | GNU nano, a small and simple terminal text editor | 8.7.1 | autotools | www.nano-editor.org | — | 🔴 dependent | 3 | ✅ | ✅ |
| [nanoflann](ports/nanoflann/README.md) | Header-only C++ KD-tree library for nearest-neighbour search | 2.1.1 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [nanomq](ports/nanomq/README.md) | — | 0.25.7 | cmake | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [nanomsg](ports/nanomsg/README.md) | Socket library that provides several common communication patterns | 1.3.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [nanopb](ports/nanopb/README.md) | Protocol Buffers runtime in plain C for small systems, with its code generator | 0.4.9.3 | cmake | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [nanosvg](ports/nanosvg/README.md) | Header-only SVG parser and rasterizer | 0-git-20260709 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [nasm](ports/nasm/README.md) | Netwide Assembler: x86 and x86-64 assembler and disassembler (ndisasm) | 2.16.03 | custom | www.nasm.us | — | 🟢 standalone | — | ✅ | ✅ |
| [native-toolchain](ports/native-toolchain/README.md) | cc, c++, gcc and g++ on the target: clang set up for QNX programs | 1.0 | custom | custom | — | 🟡 build-deps only | — | ✅ | ✅ |
| [nats-c](ports/nats-c/README.md) | — | 3.15.0 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [ncdu](ports/ncdu/README.md) | Disk usage analyzer with an ncurses interface | 1.22 | autotools | dev.yorhel.nl | — | 🔴 dependent | 1 | ✅ | ✅ |
| [ncnn](ports/ncnn/README.md) | Neural network inference framework for mobile and embedded devices | 20261020 | cmake | github.com | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [ncurses-ada](ports/ncurses-ada/README.md) | AdaCurses, the Ada binding of ncurses | 6.6 | custom | ftp.gnu.org | — | 🔴 dependent | 2 | ✅ | ✅ |
| [ncurses](ports/ncurses/README.md) | Terminal handling and text user interface library | 6.6 | autotools | ftp.gnu.org | 3 | 🟢 standalone | — | ✅ | ✅ |
| [neatvnc](ports/neatvnc/README.md) | VNC server library: Tight, ZRLE, JPEG, TLS, WebSocket | 1.0.4 | meson | github.com | 3 | 🔴 dependent | 7 | ✅ | ✅ |
| [neon](ports/neon/README.md) | HTTP and WebDAV client library, with a C interface | 0.37.1 | autotools | notroj.github.io | — | 🔴 dependent | 3 | ✅ | ✅ |
| [neovim](ports/neovim/README.md) | Vim-based extensible text editor | 0.13.0 | custom | github.com | 4 | 🔴 dependent | 6 | ✅ | ✅ |
| [net-snmp](ports/net-snmp/README.md) | net-snmp: SNMP tools, agent (snmpd), trap receiver and libraries | 5.9.5.2 | autotools | downloads.sourceforge.net | 1 | 🔴 dependent | 3 | ✅ | ✅ |
| [netcat-openbsd](ports/netcat-openbsd/README.md) | — | 1.239 | custom | deb.debian.org | 1 | 🟢 standalone | — | ✅ | ✅ |
| [netmap](ports/netmap/README.md) | netmap apps (pkt-gen, bridge, lb, nmreplay, tlem) for io-sock's netmap | 14.0-git-20261027 | custom | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [nettle](ports/nettle/README.md) | Low-level cryptographic library | 4.0 | autotools | ftp.gnu.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [nghttp2](ports/nghttp2/README.md) | HTTP/2 protocol implementation library in C | 1.72.0 | cmake | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [nghttp3](ports/nghttp3/README.md) | HTTP/3 library with QPACK header compression, in C | 1.20.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [nginx](ports/nginx/README.md) | HTTP web server, reverse proxy, load balancer and TCP/UDP/mail proxy | 1.31.11 | custom | nginx.org | 2 | 🔴 dependent | 4 | ✅ | ✅ |
| [ngrep](ports/ngrep/README.md) | grep for network traffic: shows packets whose payload matches a pattern | 1.49.0 | custom | github.com | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [ngtcp2](ports/ngtcp2/README.md) | QUIC protocol library in C, with an OpenSSL crypto backend | 1.27.1 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [ninja](ports/ninja/README.md) | Small build system with a focus on speed | 1.13.2 | cmake | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [nload](ports/nload/README.md) | Graphs of the traffic of the network interfaces in the terminal | 0.7.4 | autotools | github.com | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [nlohmann_json](ports/nlohmann_json/README.md) | Header-only JSON library for modern C++ | 3.12.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [nlopt](ports/nlopt/README.md) | — | 2.11.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [nng](ports/nng/README.md) | nanomsg-next-gen lightweight messaging library (pub/sub, req/rep and more) | 2.1.0 | cmake | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [nnn](ports/nnn/README.md) | Small and fast terminal file manager | 5.3 | custom | github.com | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [nodejs](ports/nodejs/README.md) | Node.js cross-platform JavaScript runtime environment | 26.15.1 | custom | github.com | 13 | 🔴 dependent | 13 | ✅ | ✅ |
| [npm](ports/npm/README.md) | Package manager for JavaScript and Node.js | 11.11.0 | custom | registry.npmjs.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [npth](ports/npth/README.md) | New GNU Portable Threads library | 1.8 | autotools | gnupg.org | — | 🟢 standalone | — | ✅ | ✅ |
| [nspr](ports/nspr/README.md) | Netscape Portable Runtime | 4.39 | autotools | ftp.mozilla.org | 3 | 🟢 standalone | — | ✅ | ✅ |
| [nss](ports/nss/README.md) | Mozilla Network Security Services | 3.131.1 | custom | ftp.mozilla.org | 1 | 🔴 dependent | 3 | ✅ | ✅ |
| [nsync](ports/nsync/README.md) | C library of synchronization primitives (locks, condition variables) | 1.30.0 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [ntp](ports/ntp/README.md) | Network Time Protocol reference implementation: ntpd, ntpq, ntpdate | 4.2.8p18 | autotools | downloads.nwtime.org | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [ntpsec](ports/ntpsec/README.md) | Hardened implementation of the Network Time Protocol | 1.2.6 | custom | gitlab.com | 3 | 🔴 dependent | 1 | ✅ | ✅ |
| [ntttcp-for-linux](ports/ntttcp-for-linux/README.md) | Multi-threaded Linux network throughput benchmark (NTTTCP for Linux) | 1.4.0-git-20230613 | cmake | github.com | 4 | 🟢 standalone | — | ✅ | ✅ |
| [numpy](ports/numpy/README.md) | Fundamental package for array computing in Python | 2.5.5 | custom | github.com | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [nuspell](ports/nuspell/README.md) | Nuspell spell checking library and program for Hunspell dictionaries | 5.1.9 | cmake | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [octomap](ports/octomap/README.md) | Probabilistic 3D mapping framework based on octrees | 2.0.1 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [ode](ports/ode/README.md) | Open Dynamics Engine: rigid-body physics and collision detection | 0.16.6 | cmake | bitbucket.org | 3 | 🟢 standalone | — | ✅ | ✅ |
| [ogre-next](ports/ogre-next/README.md) | OGRE-Next 2.3: 3D rendering engine (HLMS PBS/Unlit, compositor, overlays) with the headless EGL OpenGL 3+ render system | 2.3.3 | cmake | github.com | 8 | 🔴 dependent | 2 | ✅ | ✅ |
| [ompl](ports/ompl/README.md) | Open Motion Planning Library: sampling-based motion planners (RRT, PRM, KPIECE, BIT*) | 2.0.3 | cmake | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [onednn](ports/onednn/README.md) | oneAPI Deep Neural Network Library | 3.15 | cmake | github.com | 3 | 🟢 standalone | — | ✅ | ✅ |
| [onetbb](ports/onetbb/README.md) | oneAPI Threading Building Blocks, C++ library for parallel programming | 2023.3.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [oniguruma](ports/oniguruma/README.md) | Regular expression library | 6.9.10 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [onnx](ports/onnx/README.md) | Open Neural Network Exchange (ONNX) format library for AI models | 1.24.0 | cmake | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [onnxruntime](ports/onnxruntime/README.md) | Cross-platform machine learning inference engine for ONNX models | 1.32.0 | custom | github.com | 5 | 🔴 dependent | 2 | ✅ | ✅ |
| [open-amp](ports/open-amp/README.md) | OpenAMP framework for asymmetric multiprocessing (remoteproc, RPMsg) | 2026.10.1 | cmake | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [open1722](ports/open1722/README.md) | IEEE 1722 (AVTP) protocol library: audio/video, CAN, LIN and sensor data over Ethernet (COVESA) | 0.9.8 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [open62541](ports/open62541/README.md) | C implementation of OPC UA (IEC 62541) clients and servers | 1.5.11 | cmake | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [openal-soft](ports/openal-soft/README.md) | Cross-platform 3D audio library implementing the OpenAL API | 1.25.2 | cmake | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [openblas](ports/openblas/README.md) | Optimized BLAS linear algebra library based on GotoBLAS2 | 0.3.34 | cmake | github.com | 3 | 🟢 standalone | — | ✅ | ✅ |
| [opencl-headers](ports/opencl-headers/README.md) | Khronos OpenCL C API headers (CL/cl.h and extensions, OpenCL 1.0 to 3.0) | 2026.12.21 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [opencl-icd-loader](ports/opencl-icd-loader/README.md) | Khronos OpenCL ICD loader (libOpenCL.so): dispatches OpenCL calls to the installed implementations | 2026.12.21 | cmake | github.com | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [opencv](ports/opencv/README.md) | Open Source Computer Vision library | 4.14.0 | cmake | github.com | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [openexr](ports/openexr/README.md) | High dynamic-range (HDR) image file format library and tools | 3.5.5 | cmake | github.com | 1 | 🔴 dependent | 4 | ✅ | ✅ |
| [openh264](ports/openh264/README.md) | H.264 video encoding and decoding library for real-time use | 2.7.0 | meson | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [openjdk25](ports/openjdk25/README.md) | Headless OpenJDK 25 (javac, java, jar, jshell, keytool) with the QNX port from qnx-ports | 25.0.2+10 | custom | github.com | 5 | 🔴 dependent | 5 | ✅ | ✅ |
| [openjpeg](ports/openjpeg/README.md) | JPEG 2000 image codec library and tools | 2.5.4 | cmake | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [openjph](ports/openjph/README.md) | HTJ2K (High-Throughput JPEG 2000) encoder and decoder library | 0.33.0 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [openldap](ports/openldap/README.md) | OpenLDAP: LDAP client libraries and tools, and the slapd directory server | 2.7.2 | autotools | www.openldap.org | 3 | 🔴 dependent | 4 | ✅ | ✅ |
| [openmp](ports/openmp/README.md) | LLVM OpenMP runtime library (libomp) | 22.1.8 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [openocd](ports/openocd/README.md) | openocd: on-chip debugger and flash programmer for JTAG and SWD adapters | 0.12.0 | autotools | downloads.sourceforge.net | 2 | 🔴 dependent | 4 | ✅ | ✅ |
| [openpam](ports/openpam/README.md) | BSD-licensed implementation of the Pluggable Authentication Modules API | 20250531 | autotools | git.des.dev | — | 🟢 standalone | — | ✅ | ✅ |
| [openrc](ports/openrc/README.md) | Dependency-based service manager (rc-service, rc-update, rc-status, start-stop-daemon) | 0.64.4 | meson | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [openresolv](ports/openresolv/README.md) | resolvconf: manages resolv.conf from several DNS information sources | 3.17.4 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [openssh](ports/openssh/README.md) | OpenSSH client and server for secure remote login and file transfer | 10.7p2 | autotools | cdn.openbsd.org | 2 | 🔴 dependent | 4 | ✅ | ✅ |
| [openssl](ports/openssl/README.md) | Toolkit and libraries for TLS, DTLS, QUIC and general cryptography | 4.1.1 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [opentelemetry-cpp](ports/opentelemetry-cpp/README.md) | OpenTelemetry C++ client: tracing, metrics and logs API, SDK, OTLP (HTTP, gRPC, file), ostream and in-memory exporters | 1.30.0 | cmake | github.com | 1 | 🔴 dependent | 8 | ✅ | ✅ |
| [openttd-opengfx](ports/openttd-opengfx/README.md) | OpenGFX, the free base graphics set for OpenTTD | 8.0 | custom | cdn.openttd.org | — | 🟢 standalone | — | ✅ | ✅ |
| [openttd-openmsx](ports/openttd-openmsx/README.md) | OpenMSX, the free base music set for OpenTTD | 0.4.2 | custom | cdn.openttd.org | — | 🟢 standalone | — | ✅ | ✅ |
| [openttd-opensfx](ports/openttd-opensfx/README.md) | OpenSFX, the free base sound set for OpenTTD | 1.0.3 | custom | cdn.openttd.org | — | 🟢 standalone | — | ✅ | ✅ |
| [openttd](ports/openttd/README.md) | OpenTTD, an open source simulation game based on Transport Tycoon Deluxe | 16.0 | custom | github.com | 2 | 🔴 dependent | 11 | ✅ | ✅ |
| [openvino](ports/openvino/README.md) | Intel OpenVINO runtime with CPU plugin and IR/ONNX/TensorFlow/TFLite/PaddlePaddle model readers | 2026.5.1 | custom | github.com | 13 | 🔴 dependent | 8 | ✅ | ✅ |
| [openvpn](ports/openvpn/README.md) | OpenVPN: SSL/TLS virtual private network daemon (client and server, tun and tap tunnels) | 2.7.10 | autotools | github.com | 2 | 🔴 dependent | 3 | ✅ | ✅ |
| [opus](ports/opus/README.md) | Opus interactive speech and audio codec library | 1.6.1 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [opusfile](ports/opusfile/README.md) | High-level library for decoding and seeking in Ogg Opus files | 0.12 | autotools | downloads.xiph.org | 1 | 🔴 dependent | 3 | ✅ | ✅ |
| [orc](ports/orc/README.md) | Oil Runtime Compiler library for optimized inner loops (SIMD) | 0.4.44 | meson | gitlab.freedesktop.org | 1 | 🟢 standalone | — | ✅ | ✅ |
| [orocos-kdl](ports/orocos-kdl/README.md) | Orocos Kinematics and Dynamics Library for robot kinematic chains | 1.5.4 | cmake | github.com | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [osmium-tool](ports/osmium-tool/README.md) | — | 1.19.1 | cmake | github.com | — | 🔴 dependent | 5 | ✅ | ✅ |
| [osqp](ports/osqp/README.md) | OSQP: operator splitting solver for convex quadratic programs (with QDLDL) | 1.0.0 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [oss-desktop-applications](ports/oss-desktop-applications/README.md) | Desktop applications: web browser, media players, IDE plugins | 2.0 | custom | custom | — | 🟡 build-deps only | — | ✅ | ✅ |
| [oss-desktop-core](ports/oss-desktop-core/README.md) | Desktop session set: labwc, Xfce panel/session/settings, file manager, terminal, D-Bus | 2.0 | custom | custom | — | 🟡 build-deps only | — | ✅ | ✅ |
| [oss-desktop-developer](ports/oss-desktop-developer/README.md) | Developer tools on the target: compiler, CMake, Python, Git, GDB, Node.js | 2.0 | custom | custom | — | 🟡 build-deps only | — | ✅ | ✅ |
| [oss-desktop-extras](ports/oss-desktop-extras/README.md) | Desktop extras: remote view of the desktop, VNC viewer, SSH, sudo | 2.0 | custom | custom | — | 🟡 build-deps only | — | ✅ | ✅ |
| [oss-desktop-flutter](ports/oss-desktop-flutter/README.md) | Desktop Flutter set: Flutter engine, the Wayland embedder for QNX, two sample applications | 2.0 | custom | custom | — | 🟡 build-deps only | — | ✅ | ✅ |
| [oss-desktop-graphics](ports/oss-desktop-graphics/README.md) | Media and graphics stack: GStreamer plugin sets, FFmpeg, Mesa | 2.0 | custom | custom | — | 🟡 build-deps only | — | ✅ | ✅ |
| [oss-desktop-preferences](ports/oss-desktop-preferences/README.md) | Desktop services and settings: printing, service discovery, time | 2.0 | custom | custom | — | 🟡 build-deps only | — | ✅ | ✅ |
| [oss-desktop-theme](ports/oss-desktop-theme/README.md) | Desktop look: icon themes and fonts, with CJK and emoji | 2.0 | custom | custom | — | 🟡 build-deps only | — | ✅ | ✅ |
| [oss-desktop-utilities](ports/oss-desktop-utilities/README.md) | Desktop utilities: text editor, image viewer, calculator, archives, task monitor | 2.0 | custom | custom | — | 🟡 build-deps only | — | ✅ | ✅ |
| [oss-desktop](ports/oss-desktop/README.md) | Complete desktop for QNX: session, applications, developer tools (meta package) | 2.0 | custom | custom | — | 🟡 build-deps only | — | ✅ | ✅ |
| [oss-greeter](ports/oss-greeter/README.md) | Log-in screen for the QNX desktop (users, password through PAM, restart, shut down) | 1.0 | custom | custom | — | 🔴 dependent | 11 | ✅ | ✅ |
| [oss-network-plugin](ports/oss-network-plugin/README.md) | Xfce panel plugin "Network": connection state, addresses, gateway, DNS, DHCP renewal | 1.0 | custom | custom | — | 🔴 dependent | 11 | ✅ | ✅ |
| [oss-software](ports/oss-software/README.md) | Add or Remove Software: a GTK 3 front end to apk (browse, install, remove, update) | 1.0 | custom | custom | — | 🔴 dependent | 10 | ✅ | ✅ |
| [p11-kit](ports/p11-kit/README.md) | Library and proxy module for loading and sharing PKCS#11 modules | 0.26.6 | meson | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [paho.mqtt.c](ports/paho.mqtt.c/README.md) | Eclipse Paho MQTT client library for C | 1.3.17 | cmake | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [paho.mqtt.cpp](ports/paho.mqtt.cpp/README.md) | Eclipse Paho MQTT client library for C++ | 1.7.0 | cmake | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [pandas](ports/pandas/README.md) | Python data analysis library with labeled data structures | 3.1.2 | custom | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [pango](ports/pango/README.md) | Library for layout and rendering of internationalized text | 1.58.3 | meson | gitlab.gnome.org | — | 🔴 dependent | 9 | ✅ | ✅ |
| [parole](ports/parole/README.md) | Xfce media player (GTK 3, GStreamer) | 4.20.1 | meson | archive.xfce.org | 1 | 🔴 dependent | 14 | ✅ | ✅ |
| [patch](ports/patch/README.md) | GNU patch, applies diff files to original files | 2.8.1 | autotools | ftp.gnu.org | — | 🟢 standalone | — | ✅ | ✅ |
| [patchelf](ports/patchelf/README.md) | Modifies the dynamic loader, RPATH, needed libraries and soname of ELF binaries | 0.19.3 | autotools | github.com | 3 | 🟢 standalone | — | ✅ | ✅ |
| [pax-utils](ports/pax-utils/README.md) | ELF security and QA utilities (scanelf, lddtree) | 1.3.9 | meson | dev.gentoo.org | 3 | 🟢 standalone | — | ✅ | ✅ |
| [pciutils](ports/pciutils/README.md) | lspci: lists the PCI devices with their names, registers and capabilities | 3.15.0 | custom | mirrors.edge.kernel.org | 1 | 🟢 standalone | — | ✅ | ✅ |
| [pcl](ports/pcl/README.md) | Point Cloud Library for 2D/3D point cloud processing | 1.15.1 | cmake | github.com | 3 | 🔴 dependent | 3 | ✅ | ✅ |
| [pcre](ports/pcre/README.md) | Perl compatible regular expressions library (legacy PCRE1 API) | 8.45 | autotools | downloads.sourceforge.net | — | 🟢 standalone | — | ✅ | ✅ |
| [pcre2](ports/pcre2/README.md) | Perl compatible regular expressions library (PCRE2 API) | 10.50 | cmake | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [pdfio](ports/pdfio/README.md) | PDF read/write library | 1.6.7 | custom | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [pdfium](ports/pdfium/README.md) | PDFium, Chromium's PDF rendering library | 0-git-84a8011 | custom | pdfium.googlesource.com | — | 🟢 standalone | — | ✅ | ✅ |
| [perfetto](ports/perfetto/README.md) | Perfetto system-wide tracing: the tracing service (traced, traced_relay), the perfetto command-line client, QNX kernel events (traced_qnx_probes), the trace processor (SQL over traces), traceconv, and the client SDKs (C++ libperfetto.a, C libperfetto_c.so) | 60.0 | custom | github.com | 7 | 🔴 dependent | 3 | ✅ | ✅ |
| [perl-b-cow](ports/perl-b-cow/README.md) | B::COW, Perl's copy-on-write string internals (is a scalar COW, its refcount) | 0.007 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-b-hooks-endofscope](ports/perl-b-hooks-endofscope/README.md) | B::Hooks::EndOfScope, executes code after a scope finished compilation | 0.28 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-capture-tiny](ports/perl-capture-tiny/README.md) | Capture::Tiny, captures STDOUT and STDERR of Perl code, XS code and external programs | 0.50 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-class-data-inheritable](ports/perl-class-data-inheritable/README.md) | Class::Data::Inheritable, inheritable, overridable class data | 0.10 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-class-inspector](ports/perl-class-inspector/README.md) | Class::Inspector, information about loaded Perl classes and their methods | 1.37_01 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-class-singleton](ports/perl-class-singleton/README.md) | Class::Singleton, base class for classes with a single instance | 1.6 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-clone](ports/perl-clone/README.md) | Clone, recursive deep copy of Perl data structures (XS) | 0.53 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-cpan-requirements-dynamic](ports/perl-cpan-requirements-dynamic/README.md) | CPAN::Requirements::Dynamic, dynamic prerequisites for Perl distributions (used by Module::Build::Tiny) | 0.003 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-datetime-locale](ports/perl-datetime-locale/README.md) | DateTime::Locale, localization data (CLDR) for DateTime | 1.47 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-datetime-timezone](ports/perl-datetime-timezone/README.md) | DateTime::TimeZone, time zone objects for DateTime, with the IANA time zone database compiled into Perl modules | 2.73 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-datetime](ports/perl-datetime/README.md) | DateTime, a date and time object for Perl | 1.71 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-devel-stacktrace](ports/perl-devel-stacktrace/README.md) | Devel::StackTrace, an object representing a stack trace | 2.05 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-dist-checkconflicts](ports/perl-dist-checkconflicts/README.md) | Dist::CheckConflicts, declares version conflicts for a distribution | 0.11 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-encode-locale](ports/perl-encode-locale/README.md) | Encode::Locale, the encodings of the current locale and console for Perl | 1.05 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-error](ports/perl-error/README.md) | Error.pm, try/catch style exception handling for Perl | 0.17032 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-eval-closure](ports/perl-eval-closure/README.md) | Eval::Closure, safely and cleanly creates closures via string eval | 0.14 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-exception-class](ports/perl-exception-class/README.md) | Exception::Class, declares real exception classes in Perl | 1.46 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-extutils-config](ports/perl-extutils-config/README.md) | ExtUtils::Config, a wrapper for Perl's configuration (used by Perl module builders) | 0.010 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-extutils-hascompiler](ports/perl-extutils-hascompiler/README.md) | ExtUtils::HasCompiler, checks whether Perl can compile and load an XS module | 0.025 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-extutils-helpers](ports/perl-extutils-helpers/README.md) | ExtUtils::Helpers, portable file and argument helpers for Perl module builders | 0.028 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-extutils-installpaths](ports/perl-extutils-installpaths/README.md) | ExtUtils::InstallPaths, where a Perl distribution's files are installed | 0.015 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-fcgi](ports/perl-fcgi/README.md) | FCGI, the FastCGI application interface for Perl (XS, bundles the fcgi client library) | 0.82 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-file-listing](ports/perl-file-listing/README.md) | File::Listing, parses directory listings (ls -l, FTP LIST output) for Perl | 6.16 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-file-sharedir-install](ports/perl-file-sharedir-install/README.md) | File::ShareDir::Install, installs a Perl distribution's shared data files (a Makefile.PL helper) | 0.14 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-file-sharedir](ports/perl-file-sharedir/README.md) | File::ShareDir, locates the per-distribution shared data files of Perl modules | 1.118 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-html-parser](ports/perl-html-parser/README.md) | HTML::Parser, an event-driven HTML parser for Perl (XS), with HTML::Entities and HTML::LinkExtor | 3.87 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-html-tagset](ports/perl-html-tagset/README.md) | HTML::Tagset, data tables about HTML elements for Perl HTML parsers | 3.24 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-http-cookiejar](ports/perl-http-cookiejar/README.md) | HTTP::CookieJar, a minimalist RFC 6265 HTTP cookie jar for Perl | 0.014 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-http-cookies](ports/perl-http-cookies/README.md) | HTTP::Cookies, the HTTP cookie jar of libwww-perl (LWP) | 6.12 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-http-daemon](ports/perl-http-daemon/README.md) | HTTP::Daemon, a simple HTTP/1.1 server class for Perl | 6.17 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-http-date](ports/perl-http-date/README.md) | HTTP::Date, date conversion routines for HTTP (RFC 1123/850, ISO 8601) in Perl | 6.08 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-http-message](ports/perl-http-message/README.md) | HTTP::Message, HTTP request, response and header objects for Perl (libwww-perl) | 7.04 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-http-negotiate](ports/perl-http-negotiate/README.md) | HTTP::Negotiate, HTTP content negotiation (choose a variant by Accept headers) for Perl | 6.01 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-io-html](ports/perl-io-html/README.md) | IO::HTML, opens an HTML file with its encoding detected (BOM, <meta charset>) | 1.004 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-io-socket-ssl](ports/perl-io-socket-ssl/README.md) | IO::Socket::SSL, TLS sockets for Perl on top of Net::SSLeay (OpenSSL) | 2.100 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-io-tty](ports/perl-io-tty/README.md) | Perl IO::Tty and IO::Pty: pseudo-terminals and terminal constants | 1.31 | custom | cpan.metacpan.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-libwww](ports/perl-libwww/README.md) | libwww-perl (LWP), the World-Wide Web library for Perl: LWP::UserAgent and the lwp-* tools | 6.83 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-lwp-mediatypes](ports/perl-lwp-mediatypes/README.md) | LWP::MediaTypes, guesses the media type (MIME type) of a file or URL for Perl | 6.05 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-mime-base32](ports/perl-mime-base32/README.md) | MIME::Base32, Base32 encoding (RFC 4648) for Perl (URI::otpauth uses it) | 1.303 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-module-build-tiny](ports/perl-module-build-tiny/README.md) | Module::Build::Tiny, a tiny Build.PL based build tool for Perl modules | 0.054 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-module-build](ports/perl-module-build/README.md) | Module::Build, the Build.PL based build and install system for Perl modules | 0.4234 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-module-implementation](ports/perl-module-implementation/README.md) | Module::Implementation, loads one of several alternate implementations of a module | 0.09 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-module-runtime](ports/perl-module-runtime/README.md) | Module::Runtime, run-time module handling: module name checks, require_module, use_module | 0.018 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-mozilla-ca](ports/perl-mozilla-ca/README.md) | Mozilla's CA certificate bundle for Perl (Mozilla::CA) | 20261204 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-mro-compat](ports/perl-mro-compat/README.md) | MRO::Compat, the mro::* interface on every Perl version | 0.15 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-namespace-autoclean](ports/perl-namespace-autoclean/README.md) | namespace::autoclean, keeps imports out of a package namespace | 0.31 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-namespace-clean](ports/perl-namespace-clean/README.md) | namespace::clean, keeps imports and functions out of a package namespace | 0.27 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-net-http](ports/perl-net-http/README.md) | Net::HTTP, the low-level HTTP/1.1 client connection class of libwww-perl | 6.24 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-net-ssleay](ports/perl-net-ssleay/README.md) | Net::SSLeay, Perl bindings to OpenSSL's libssl and libcrypto (XS) | 2.00 | custom | cpan.metacpan.org | — | 🔴 dependent | 2 | ✅ | ✅ |
| [perl-package-stash](ports/perl-package-stash/README.md) | Package::Stash, routines for manipulating symbol tables (stashes) | 0.40 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-params-validationcompiler](ports/perl-params-validationcompiler/README.md) | Params::ValidationCompiler, builds an optimized subroutine parameter validator | 0.31 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-protocol-websocket](ports/perl-protocol-websocket/README.md) | Protocol::WebSocket, the WebSocket protocol (handshake and frames, RFC 6455) for Perl | 0.26 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-role-tiny](ports/perl-role-tiny/README.md) | Role::Tiny, minimal role composition for Perl classes | 2.002005 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-specio](ports/perl-specio/README.md) | Specio, type constraints and coercions for Perl | 0.53 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-sub-exporter-progressive](ports/perl-sub-exporter-progressive/README.md) | Sub::Exporter::Progressive, exports with Exporter and loads Sub::Exporter only when its features are used | 0.001013 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-sub-quote](ports/perl-sub-quote/README.md) | Sub::Quote, Sub::Quote and Sub::Defer: efficient generation of subroutines via string eval | 2.006009 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-test-deep](ports/perl-test-deep/README.md) | Test::Deep, deep comparison of data structures with patterns, for Perl tests | 1.205 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-test-fatal](ports/perl-test-fatal/README.md) | Test::Fatal, captures exceptions in Perl tests | 0.019 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-test-leaktrace](ports/perl-test-leaktrace/README.md) | Test::LeakTrace, finds memory leaks (leaked SVs) in Perl code (XS) | 0.17 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-test-needs](ports/perl-test-needs/README.md) | Test::Needs, skips Perl tests when optional modules are missing | 0.002010 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-test-requires](ports/perl-test-requires/README.md) | Test::Requires, skips Perl tests when required modules are missing | 0.11 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-test-requiresinternet](ports/perl-test-requiresinternet/README.md) | Test::RequiresInternet, skips Perl tests when the network is not reachable | 0.05 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-test-warnings](ports/perl-test-warnings/README.md) | Test::Warnings, tests for (unexpected) warnings in Perl tests | 0.038 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-timedate](ports/perl-timedate/README.md) | TimeDate, Date::Parse, Date::Format and Time::Zone: date and time parsing and formatting | 2.40 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-try-tiny](ports/perl-try-tiny/README.md) | Try::Tiny, minimal try/catch/finally with proper $@ handling for Perl | 0.32 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-uri](ports/perl-uri/README.md) | URI, uniform resource identifiers (parse, build, normalise, resolve) for Perl | 5.40 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-www-robotrules](ports/perl-www-robotrules/README.md) | WWW::RobotRules, parses robots.txt files for Perl web robots | 6.03 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl-xml-parser](ports/perl-xml-parser/README.md) | XML::Parser, the Perl interface to the Expat XML parser (XS) | 2.61 | custom | cpan.metacpan.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [perl-xml-simple](ports/perl-xml-simple/README.md) | XML::Simple, reads and writes XML as Perl data structures (on XML::Parser) | 2.25 | custom | cpan.metacpan.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [perl](ports/perl/README.md) | Perl 5 programming language interpreter | 5.44.0 | custom | www.cpan.org | 4 | 🔴 dependent | 1 | ✅ | ✅ |
| [picocom](ports/picocom/README.md) | Minimal dumb-terminal emulator for serial ports | 3.1 | custom | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [picosha2](ports/picosha2/README.md) | Header-only SHA-256 implementation for C++ | 1.0.1-git-20250712 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [picotool](ports/picotool/README.md) | picotool: inspect, convert, sign and load programs of Raspberry Pi microcontrollers | 2.3.1 | cmake | github.com | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [pigz](ports/pigz/README.md) | gzip that compresses in parallel on all processors | 2.8 | custom | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [pinentry](ports/pinentry/README.md) | PIN and passphrase entry dialogs for GnuPG (curses and tty) | 1.3.3 | autotools | gnupg.org | 1 | 🔴 dependent | 4 | ✅ | ✅ |
| [pinocchio](ports/pinocchio/README.md) | Rigid body dynamics library (kinematics, RNEA, CRBA, ABA, URDF models, collision and distance queries on Coal) on Eigen | 4.2.0 | cmake | github.com | — | 🔴 dependent | 4 | ✅ | ✅ |
| [piper-voice-en-us-joe](ports/piper-voice-en-us-joe/README.md) | Piper voice en_US-joe-medium: U.S. English, male, 22050 Hz (CC0 recordings) | 1.0.0 | custom | custom | — | 🟢 standalone | — | ✅ | ✅ |
| [piper](ports/piper/README.md) | Piper neural text to speech: libpiper (C API) and the piper_exe program, on ONNX Runtime and espeak-ng | 1.9.3 | cmake | github.com | 4 | 🔴 dependent | 2 | ✅ | ✅ |
| [pistache](ports/pistache/README.md) | C++ REST framework for HTTP servers and clients | 0.4.26 | meson | github.com | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [pixman](ports/pixman/README.md) | Low-level pixel manipulation library (compositing, rasterization) | 0.46.4 | meson | gitlab.freedesktop.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [pkgconf](ports/pkgconf/README.md) | Tool and library for managing compiler and linker flags (pkg-config) | 3.0.12 | meson | distfiles.ariadne.space | — | 🟢 standalone | — | ✅ | ✅ |
| [pnpm](ports/pnpm/README.md) | Fast, disk space efficient Node.js package manager | 10.34.9 | custom | registry.npmjs.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [pocl](ports/pocl/README.md) | Portable Computing Language: OpenCL 3.0 on the CPU, kernels compiled at run time with Clang/LLVM | 7.2 | custom | github.com | 6 | 🔴 dependent | 4 | ✅ | ✅ |
| [poco](ports/poco/README.md) | Cross-platform C++ libraries for network-based applications | 1.15.4 | cmake | github.com | — | 🔴 dependent | 5 | ✅ | ✅ |
| [poppler](ports/poppler/README.md) | PDF rendering library and command line tools | 26.12.0 | cmake | gitlab.freedesktop.org | — | 🔴 dependent | 14 | ✅ | ✅ |
| [portaudio](ports/portaudio/README.md) | Portable cross-platform library for real-time audio input and output | 19.7.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [postgresql](ports/postgresql/README.md) | PostgreSQL object-relational database: server, client programs (psql, pg_dump, pgbench), libpq and contrib extensions | 19.0 | meson | ftp.postgresql.org | 5 | 🔴 dependent | 9 | ✅ | ✅ |
| [pqiv](ports/pqiv/README.md) | Minimal command line image viewer based on GTK 3 | 2.13.3 | custom | github.com | — | 🔴 dependent | 10 | ✅ | ✅ |
| [proj](ports/proj/README.md) | — | 9.9.1 | cmake | github.com | — | 🔴 dependent | 3 | ✅ | ✅ |
| [protobuf-c](ports/protobuf-c/README.md) | Protocol Buffers implementation in C (runtime library) | 1.5.2 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [protobuf](ports/protobuf/README.md) | Google's Protocol Buffers data serialization library and compiler | 37.1 | custom | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [protozero](ports/protozero/README.md) | — | 1.8.2 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [psmisc](ports/psmisc/README.md) | killall: send a signal to all processes with a given name | 23.7 | custom | gitlab.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [pstree](ports/pstree/README.md) | Process viewer that prints the running processes as a tree | 2.40 | custom | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [psutil](ports/psutil/README.md) | Cross-platform process and system utilities module for Python | 7.2.2 | custom | github.com | 3 | 🟡 build-deps only | — | ✅ | ✅ |
| [psychrolib](ports/psychrolib/README.md) | — | 2.5.0 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [pthread-stubs](ports/pthread-stubs/README.md) | pkg-config file for pthread symbols needed by X libraries | 0.5 | autotools | xorg.freedesktop.org | — | 🟢 standalone | — | ✅ | ✅ |
| [pthreadpool](ports/pthreadpool/README.md) | Portable thread pool library in C | 0-git-20260909 | cmake | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [ptpd](ports/ptpd/README.md) | Precision Time Protocol (IEEE 1588) daemon | 2.3.1 | autotools | github.com | 4 | 🟢 standalone | — | ✅ | ✅ |
| [publicsuffix-list](ports/publicsuffix-list/README.md) | Public Suffix List: the cross-vendor database of public domain suffixes | 20261223 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [pugixml](ports/pugixml/README.md) | Lightweight XML parser for C++ with XPath support | 1.16 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [pv](ports/pv/README.md) | Monitor the progress of data through a pipe | 1.12.7 | autotools | www.ivarch.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [pybind11](ports/pybind11/README.md) | Seamless operability between C++11 and Python (header-only) | 3.1.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [pygame](ports/pygame/README.md) | Python game development library on SDL2 | 2.6.1_git20251005 | custom | github.com | 2 | 🔴 dependent | 7 | ✅ | ✅ |
| [python3-absl-py](ports/python3-absl-py/README.md) | Abseil Python common libraries: command-line flags, logging, app and test helpers | 2.5.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-accelerate](ports/python3-accelerate/README.md) | Hugging Face Accelerate: one PyTorch training loop on CPU, GPUs or several machines | 1.16.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-aiofile](ports/python3-aiofile/README.md) | Asynchronous file operations for asyncio | 3.14.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-aiohappyeyeballs](ports/python3-aiohappyeyeballs/README.md) | Happy Eyeballs (RFC 8305) connection racing for asyncio | 2.7.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-aiohttp](ports/python3-aiohttp/README.md) | Asynchronous HTTP client and server for Python's asyncio, with WebSockets | 3.14.5 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-aiosignal](ports/python3-aiosignal/README.md) | Lists of asynchronous callbacks for Python (aiohttp's signals) | 1.4.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-aiosqlite](ports/python3-aiosqlite/README.md) | asyncio bridge to the standard sqlite3 module | 0.22.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-annotated-doc](ports/python3-annotated-doc/README.md) | Inline documentation for parameters and attributes with Annotated | 0.0.7 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-annotated-types](ports/python3-annotated-types/README.md) | Reusable constraint types for typing.Annotated (Gt, Le, Len, MultipleOf, Predicate ...) | 0.9.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-anthropic](ports/python3-anthropic/README.md) | Anthropic API client library for Python (Messages API, tool use, streaming) | 2.25.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-anyio](ports/python3-anyio/README.md) | Structured concurrency and networking on top of asyncio (task groups, cancel scopes, streams) | 4.17.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-appdirs](ports/python3-appdirs/README.md) | The platform's user data directories (platformdirs' predecessor) | 1.4.4 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-argcomplete](ports/python3-argcomplete/README.md) | Bash tab completion for argparse | 3.9.3 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-argon2-cffi-bindings](ports/python3-argon2-cffi-bindings/README.md) | Low-level CFFI bindings for the Argon2 password hash | 26.2.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-argon2-cffi](ports/python3-argon2-cffi/README.md) | Argon2 password hashing for Python | 25.1.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-argparse-addons](ports/python3-argparse-addons/README.md) | Additional argparse types and actions for Python | 0.12.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-arrow](ports/python3-arrow/README.md) | Dates and times with time zones for Python | 1.4.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-astor](ports/python3-astor/README.md) | Python module for reading, rewriting and writing Python ASTs as source | 0.8.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-asttokens](ports/python3-asttokens/README.md) | Annotate Python AST nodes with the source positions and tokens they come from | 3.0.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-async-generator](ports/python3-async-generator/README.md) | Python async generators and async context managers backport | 1.10 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-async-lru](ports/python3-async-lru/README.md) | LRU cache for asyncio coroutines | 2.5.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-attrs](ports/python3-attrs/README.md) | Classes without boilerplate | 26.2.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-babel](ports/python3-babel/README.md) | Internationalization utilities and CLDR locale data for Python | 2.19.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-bcrypt](ports/python3-bcrypt/README.md) | bcrypt password hashing and bcrypt_pbkdf key derivation for Python, in Rust | 5.1.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-beartype](ports/python3-beartype/README.md) | Fast runtime type checking for Python annotations | 0.23.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-beautifulsoup4](ports/python3-beautifulsoup4/README.md) | Screen-scraping library: HTML and XML trees for Python | 4.15.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-beniget](ports/python3-beniget/README.md) | Static analysis of Python code: definition-use chains on a gast tree | 0.5.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-bitstruct](ports/python3-bitstruct/README.md) | Pack and unpack values as bit fields into bytes for Python | 8.24.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-blinker](ports/python3-blinker/README.md) | Fast in-process signal/event dispatching for Python | 1.9.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-boto3](ports/python3-boto3/README.md) | The AWS SDK for Python | 1.45.11 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-botocore](ports/python3-botocore/README.md) | Low-level, data-driven core of boto 3 | 1.45.11 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-bracex](ports/python3-bracex/README.md) | Bash-style brace expansion for Python | 3.4 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-build](ports/python3-build/README.md) | A simple PEP 517 package builder (pyproject-build) | 1.6.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-cachetools](ports/python3-cachetools/README.md) | Memoizing collections and decorators (LRU, LFU, TTL caches) | 8.0.5 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-caio](ports/python3-caio/README.md) | Asynchronous file I/O for asyncio (thread-pool backend) | 1.0.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-cairo](ports/python3-cairo/README.md) | Python bindings for the cairo 2D graphics library | 1.29.2 | custom | files.pythonhosted.org | — | 🔴 dependent | 2 | ✅ | ✅ |
| [python3-calver](ports/python3-calver/README.md) | Calendar versioning for setuptools | 2025.10.20 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-can-isotp](ports/python3-can-isotp/README.md) | ISO-TP (ISO 15765-2) transport protocol for Python | 2.0.7 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-can-j1939](ports/python3-can-j1939/README.md) | SAE J1939 protocol stack for Python | 2.0.12 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-can](ports/python3-can/README.md) | Controller Area Network interface module for Python (python-can), with a SocketCAN interface for QNX | 4.7.0 | custom | files.pythonhosted.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-canmatrix](ports/python3-canmatrix/README.md) | CAN matrix (database) conversion and comparison for Python: canconvert, cancompare | 1.4.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-cantools](ports/python3-cantools/README.md) | CAN bus tools for Python: DBC, KCD, SYM, ARXML and CDD databases, message encoding and decoding | 46.0.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-capstone](ports/python3-capstone/README.md) | Python binding of the Capstone disassembly engine (on the system libcapstone) | 5.0.9 | custom | files.pythonhosted.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-catkin-pkg](ports/python3-catkin-pkg/README.md) | Library for catkin packages (package.xml parsing) | 1.1.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-cattrs](ports/python3-cattrs/README.md) | Structuring and unstructuring of attrs classes and dataclasses | 26.2.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-certifi](ports/python3-certifi/README.md) | Mozilla's root certificates as a Python package (the CA bundle requests uses) | 2026.11.20 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-cffi](ports/python3-cffi/README.md) | C foreign function interface for Python (ABI and API mode, on libffi) | 2.1.1 | custom | files.pythonhosted.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [python3-charset-normalizer](ports/python3-charset-normalizer/README.md) | Detects the character encoding of text (the chardet replacement requests uses) | 3.5.3 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-click](ports/python3-click/README.md) | Python package for creating composable command line interfaces | 8.5.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-cloudpickle](ports/python3-cloudpickle/README.md) | Extended pickling for Python: lambdas, closures, interactively defined classes | 3.1.3 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-colcon-argcomplete](ports/python3-colcon-argcomplete/README.md) | Completion for colcon command lines using argcomplete | 0.3.3 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-colcon-bash](ports/python3-colcon-bash/README.md) | Extension for colcon to provide Bash scripts | 0.5.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-colcon-cd](ports/python3-colcon-cd/README.md) | Shell function for colcon to change to a package's directory | 0.1.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-colcon-cmake](ports/python3-colcon-cmake/README.md) | Extension for colcon to support CMake packages | 0.2.30 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-colcon-common-extensions](ports/python3-colcon-common-extensions/README.md) | Meta package aggregating colcon-core and common extensions | 0.3.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-colcon-core](ports/python3-colcon-core/README.md) | Command line tool to build sets of software packages | 0.21.4 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-colcon-defaults](ports/python3-colcon-defaults/README.md) | Extension for colcon to read defaults from a config file | 0.2.9 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-colcon-devtools](ports/python3-colcon-devtools/README.md) | Extension for colcon to list its extension points and extensions | 0.3.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-colcon-library-path](ports/python3-colcon-library-path/README.md) | Extension for colcon adding an environment variable to find libraries | 0.2.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-colcon-metadata](ports/python3-colcon-metadata/README.md) | Extension for colcon to read package metadata from files | 0.3.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-colcon-notification](ports/python3-colcon-notification/README.md) | Extension for colcon to provide status notifications | 0.3.3 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-colcon-output](ports/python3-colcon-output/README.md) | Extension for colcon to customize the output in various ways | 0.2.15 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-colcon-package-information](ports/python3-colcon-package-information/README.md) | Extension for colcon to output package information | 0.4.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-colcon-package-selection](ports/python3-colcon-package-selection/README.md) | Extension for colcon to select the packages to process | 0.2.10 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-colcon-parallel-executor](ports/python3-colcon-parallel-executor/README.md) | Extension for colcon to process packages in parallel | 0.4.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-colcon-pkg-config](ports/python3-colcon-pkg-config/README.md) | Extension for colcon adding an environment variable for pkg-config files | 0.1.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-colcon-powershell](ports/python3-colcon-powershell/README.md) | Extension for colcon to provide PowerShell scripts | 0.5.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-colcon-python-setup-py](ports/python3-colcon-python-setup-py/README.md) | Extension for colcon to support Python packages described by setup.py | 0.2.9 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-colcon-recursive-crawl](ports/python3-colcon-recursive-crawl/README.md) | Extension for colcon to recursively crawl for packages | 0.2.3 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-colcon-ros](ports/python3-colcon-ros/README.md) | Extension for colcon to support ROS packages | 0.5.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-colcon-test-result](ports/python3-colcon-test-result/README.md) | Extension for colcon to provide information about the test results | 0.3.8 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-colcon-zsh](ports/python3-colcon-zsh/README.md) | Extension for colcon to provide Z shell scripts | 0.5.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-colorzero](ports/python3-colorzero/README.md) | Colour manipulation for Python (RGB, HLS, HSV, YUV, CIE Lab conversions and colour differences) | 2.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-comm](ports/python3-comm/README.md) | Jupyter Python comm implementation | 0.2.3 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-contourpy](ports/python3-contourpy/README.md) | Python library for calculating contours of 2D quadrilateral grids | 1.4.0 | custom | files.pythonhosted.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [python3-coverage](ports/python3-coverage/README.md) | Code coverage measurement for Python | 7.18.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-cparser](ports/python3-cparser/README.md) | C parser in pure Python (cffi parses C declarations with it) | 3.12 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-cppy](ports/python3-cppy/README.md) | C++ helper headers for writing Python C extensions | 1.3.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-crccheck](ports/python3-crccheck/README.md) | CRC and checksum calculation library for Python | 1.3.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-cryptography](ports/python3-cryptography/README.md) | Cryptographic recipes and primitives for Python (X.509, Fernet, AEAD, keys) on OpenSSL | 51.0.1 | custom | files.pythonhosted.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [python3-curio](ports/python3-curio/README.md) | Coroutine-based Python library for concurrent systems programming | 1.6_git20251221 | custom | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-cycler](ports/python3-cycler/README.md) | Composable style cycles for Python (matplotlib's property cycler) | 0.12.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-cyclopts](ports/python3-cyclopts/README.md) | Command-line interfaces from Python type hints and docstrings | 5.11.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-dateutil](ports/python3-dateutil/README.md) | Python extensions to the standard datetime module | 4.0.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-dbus](ports/python3-dbus/README.md) | Python bindings for D-Bus (libdbus), with GLib main loop integration | 1.5.1 | custom | files.pythonhosted.org | — | 🔴 dependent | 3 | ✅ | ✅ |
| [python3-debugpy](ports/python3-debugpy/README.md) | Debug Adapter Protocol implementation for Python | 1.8.23 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-decorator](ports/python3-decorator/README.md) | Signature-preserving function decorators and decorator factories | 5.3.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-deepagents](ports/python3-deepagents/README.md) | Deep Agents: LangGraph agents with planning, a virtual file system and subagents | 0.7.58 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-defusedxml](ports/python3-defusedxml/README.md) | XML bomb protection for Python stdlib modules | 0.7.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-diffusers](ports/python3-diffusers/README.md) | Hugging Face Diffusers: diffusion models, noise schedulers and pipelines for PyTorch | 0.44.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-distlib](ports/python3-distlib/README.md) | Distribution utilities | 0.4.5 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-distro](ports/python3-distro/README.md) | OS distribution information (name, version, ID) for Python | 1.9.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-dnspython](ports/python3-dnspython/README.md) | DNS toolkit for Python (queries, resolver, zones, records) | 2.9.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-docstring-parser](ports/python3-docstring-parser/README.md) | Parse Python docstrings in reST, Google, Numpydoc and Epydoc style | 0.18.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-docutils](ports/python3-docutils/README.md) | Python documentation utilities (reStructuredText processing) | 0.23.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-editables](ports/python3-editables/README.md) | Editable installs for build backends | 0.6 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-email-validator](ports/python3-email-validator/README.md) | Email address syntax and deliverability validation | 2.4.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-empy](ports/python3-empy/README.md) | Templating system for Python | 4.2.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-exceptiongroup](ports/python3-exceptiongroup/README.md) | Backport of PEP 654 exception groups, with catch() and suppress() | 1.3.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-execnet](ports/python3-execnet/README.md) | Distributed Python execution over channels (pytest-xdist's workers) | 2.1.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-executing](ports/python3-executing/README.md) | Find the AST node that a frame is executing (used by stack_data, icecream) | 2.3.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-fastapi](ports/python3-fastapi/README.md) | Web framework for building APIs with Python type hints (OpenAPI, validation) | 0.170.9 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-fastjsonschema](ports/python3-fastjsonschema/README.md) | Fast JSON schema validator for Python | 2.22.3 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-fastmcp-slim](ports/python3-fastmcp-slim/README.md) | FastMCP framework code: MCP servers and clients from Python functions | 4.2.12 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-fastmcp](ports/python3-fastmcp/README.md) | FastMCP: build MCP servers and clients in Python (complete installation) | 4.2.12 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-filelock](ports/python3-filelock/README.md) | A platform independent file lock | 4.7.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-flake8-blind-except](ports/python3-flake8-blind-except/README.md) | flake8 plugin that reports blind except clauses | 0.2.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-flake8-builtins](ports/python3-flake8-builtins/README.md) | flake8 plugin that reports names shadowing Python builtins | 3.2.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-flake8-class-newline](ports/python3-flake8-class-newline/README.md) | flake8 plugin requiring a blank line after a class definition | 1.6.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-flake8-comprehensions](ports/python3-flake8-comprehensions/README.md) | flake8 plugin that suggests better comprehensions | 3.17.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-flake8-deprecated](ports/python3-flake8-deprecated/README.md) | flake8 plugin that reports deprecated method names | 2.4.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-flake8-docstrings](ports/python3-flake8-docstrings/README.md) | flake8 plugin running the pydocstyle docstring checks | 1.7.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-flake8-import-order](ports/python3-flake8-import-order/README.md) | flake8 plugin that checks the order of import statements | 0.19.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-flake8-quotes](ports/python3-flake8-quotes/README.md) | flake8 plugin that checks string quote consistency | 3.4.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-flake8](ports/python3-flake8/README.md) | Python linter combining pyflakes, pycodestyle and mccabe, with plugins | 7.5.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-flaky](ports/python3-flaky/README.md) | A pytest plugin that reruns flaky tests | 3.8.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-flask](ports/python3-flask/README.md) | Lightweight WSGI web application framework (Werkzeug + Jinja) | 3.1.3 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-flatbuffers](ports/python3-flatbuffers/README.md) | Python run-time library for FlatBuffers (code generated by flatc --python) | 26.12.11 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-flexcache](ports/python3-flexcache/README.md) | Cache on disk for files converted by Python, keyed by modification time or content | 0.3 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-flexparser](ports/python3-flexparser/README.md) | Parsing made fun, using typing, for Python | 0.4 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-flit-core](ports/python3-flit-core/README.md) | The PEP 517 build backend of Flit | 4.2.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-fonttools](ports/python3-fonttools/README.md) | Library to manipulate font files from Python | 4.69.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-fqdn](ports/python3-fqdn/README.md) | Validates fully-qualified domain names against RFC 1123 | 1.6.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-frozenlist](ports/python3-frozenlist/README.md) | List for Python that can be frozen (made immutable) after it is filled | 1.8.0 | custom | files.pythonhosted.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-fs](ports/python3-fs/README.md) | PyFilesystem2: a common interface to memory, OS, archive and other filesystems | 2.4.16 | custom | files.pythonhosted.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-fsspec](ports/python3-fsspec/README.md) | Filesystem interfaces for Python: local, memory, zip, caching, remote | 2026.9.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-gast](ports/python3-gast/README.md) | Python AST that is the same across Python versions | 0.7.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-gobject3](ports/python3-gobject3/README.md) | Python bindings for GObject-based libraries through GObject introspection (PyGObject) | 3.58.2 | custom | files.pythonhosted.org | — | 🔴 dependent | 4 | ✅ | ✅ |
| [python3-gpep517](ports/python3-gpep517/README.md) | A minimal PEP 517 backend runner for distribution packaging | 23 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-gpiozero-qnx](ports/python3-gpiozero-qnx/README.md) | gpiozero pin factory for the Raspberry Pi 5 on QNX: header GPIOs through the RP1 registers (levels, pulls, edge detection, software PWM), with a register simulator for machines without the board | 1.0 | custom | custom | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-gpiozero](ports/python3-gpiozero/README.md) | The Raspberry Pi GPIO library for Python: LEDs, buttons, motors, sensors and SPI devices on a pin factory (mock pins everywhere; real pins on QNX with python3-gpiozero-qnx) | 2.0.1.post3 | custom | files.pythonhosted.org | 2 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-greenlet](ports/python3-greenlet/README.md) | Lightweight in-process coroutines for Python (explicit stack switching) | 3.5.6 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-griffelib](ports/python3-griffelib/README.md) | Python API structure extraction and breaking-change detection (griffe library) | 2.5.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-grpcio](ports/python3-grpcio/README.md) | gRPC for Python: HTTP/2-based RPC framework (channels, servers, asyncio API) | 1.86.1 | custom | files.pythonhosted.org | 3 | 🔴 dependent | 5 | ✅ | ✅ |
| [python3-h11](ports/python3-h11/README.md) | Pure-Python HTTP/1.1 protocol library (bring your own I/O) | 0.16.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-h5py](ports/python3-h5py/README.md) | Pythonic interface to the HDF5 binary data format (on the system libhdf5) | 3.16.0 | custom | files.pythonhosted.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [python3-hatch-fancy-pypi-readme](ports/python3-hatch-fancy-pypi-readme/README.md) | README composition for hatchling | 25.1.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-hatch-vcs](ports/python3-hatch-vcs/README.md) | Version from version control for hatchling | 0.5.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-hatchling](ports/python3-hatchling/README.md) | The build backend of Hatch | 1.33.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-httpcore](ports/python3-httpcore/README.md) | Minimal low-level HTTP client: connection pooling, HTTP/1.1, sync and async | 1.0.9 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-httpcore2](ports/python3-httpcore2/README.md) | Minimal low-level HTTP client: connection pooling, HTTP/1.1 (httpx2's core) | 2.18.4 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-httptools](ports/python3-httptools/README.md) | HTTP request/response and URL parsers for Python (llhttp, http-parser) | 0.9.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-httpx](ports/python3-httpx/README.md) | HTTP client for Python with sync and async APIs | 0.29.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-httpx2](ports/python3-httpx2/README.md) | HTTP client for Python with sync and async APIs (successor of httpx) | 2.18.4 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-huggingface-hub](ports/python3-huggingface-hub/README.md) | Client for the Hugging Face Hub: download, cache and upload models and datasets | 2.9.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-hypothesis](ports/python3-hypothesis/README.md) | Property-based testing library for Python | 6.184.3 | custom | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-idna](ports/python3-idna/README.md) | Python support for internationalized domain names (IDNA 2008, UTS 46) | 3.22 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-ifaddr](ports/python3-ifaddr/README.md) | Network interface and IP address enumeration for Python | 0.2.0 | custom | files.pythonhosted.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-iniconfig](ports/python3-iniconfig/README.md) | Minimal INI file parsing module for Python | 2.3.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-installer](ports/python3-installer/README.md) | Installs Python wheels | 1.1.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-invoke](ports/python3-invoke/README.md) | Task runner and shell command execution library for Python (invoke, inv) | 3.0.4 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-ipykernel](ports/python3-ipykernel/README.md) | IPython kernel for Jupyter | 7.4.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-ipython-pygments-lexers](ports/python3-ipython-pygments-lexers/README.md) | Pygments lexers for IPython code and console sessions | 1.2.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-ipython](ports/python3-ipython/README.md) | IPython: interactive Python shell with magics, completion and rich tracebacks | 9.19.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-isoduration](ports/python3-isoduration/README.md) | Operations with ISO 8601 durations | 20.11.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-itsdangerous](ports/python3-itsdangerous/README.md) | Signs data so it can be passed through untrusted environments and back | 2.2.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-jax](ports/python3-jax/README.md) | JAX: composable transformations of NumPy programs (grad, jit, vmap), the Python package, with the QNX port from qnx-ports | 0.4.30 | custom | github.com | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-jaxlib](ports/python3-jaxlib/README.md) | jaxlib: XLA compiler and runtime with its Python bindings, the compiled half of JAX, with the QNX port from qnx-ports | 0.4.30 | custom | github.com | 3 | 🔴 dependent | 1 | ✅ | ✅ |
| [python3-jedi](ports/python3-jedi/README.md) | Static analysis of Python code: completion, goto, references, signatures | 0.20.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-jinja2](ports/python3-jinja2/README.md) | Jinja2 template engine for Python (HTML, configuration and code generation) | 3.1.6 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-jiter](ports/python3-jiter/README.md) | Fast iterable JSON parser for Python, written in Rust (partial JSON, big ints, decimals) | 0.21.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-jmespath](ports/python3-jmespath/README.md) | JSON Matching Expressions | 1.1.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-joblib](ports/python3-joblib/README.md) | Lightweight pipelining for Python: parallel loops, memoisation, persistence | 1.6.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-joserfc](ports/python3-joserfc/README.md) | JOSE implementation: JWS, JWE, JWK, JWA and JWT | 1.8.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-json5](ports/python3-json5/README.md) | A Python implementation of the JSON5 data format | 0.18.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-jsonpatch](ports/python3-jsonpatch/README.md) | Apply and create JSON Patches (RFC 6902) | 1.49 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-jsonpointer](ports/python3-jsonpointer/README.md) | Identify specific nodes in a JSON document (RFC 6901) | 3.13 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-jsonref](ports/python3-jsonref/README.md) | Automatic dereferencing of JSON Reference ($ref) objects | 1.1.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-jsonschema-path](ports/python3-jsonschema-path/README.md) | Object-oriented paths into JSON Schema documents, following $ref | 0.5.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-jsonschema-specifications](ports/python3-jsonschema-specifications/README.md) | JSON Schema meta-schemas and vocabularies as a referencing registry | 2025.9.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-jsonschema](ports/python3-jsonschema/README.md) | JSON Schema validation for Python (drafts 3 to 2020-12) | 4.26.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-jupyter-builder](ports/python3-jupyter-builder/README.md) | Build tools for JupyterLab extensions | 1.4.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-jupyter-client](ports/python3-jupyter-client/README.md) | Jupyter protocol implementation and client libraries | 8.10.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-jupyter-core](ports/python3-jupyter-core/README.md) | Jupyter core package: base application, paths and the jupyter command | 5.9.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-jupyter-events](ports/python3-jupyter-events/README.md) | Jupyter event system library | 0.12.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-jupyter-lsp](ports/python3-jupyter-lsp/README.md) | Multi-language server WebSocket proxy for Jupyter Server | 2.3.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-jupyter-server-terminals](ports/python3-jupyter-server-terminals/README.md) | Terminals for Jupyter Server | 0.5.4 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-jupyter-server](ports/python3-jupyter-server/README.md) | The back end for Jupyter web applications | 2.21.3 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-jupyterlab-pygments](ports/python3-jupyterlab-pygments/README.md) | Pygments theme using JupyterLab CSS variables | 0.3.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-jupyterlab-server](ports/python3-jupyterlab-server/README.md) | Server components for JupyterLab and JupyterLab-like applications | 2.29.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-jupyterlab](ports/python3-jupyterlab/README.md) | JupyterLab: the next-generation Jupyter web interface | 4.7.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-kiwisolver](ports/python3-kiwisolver/README.md) | Fast implementation of the Cassowary constraint solver | 1.5.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-langchain-anthropic](ports/python3-langchain-anthropic/README.md) | LangChain integration for Anthropic's Messages API: ChatAnthropic | 1.9.3 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-langchain-core](ports/python3-langchain-core/README.md) | Core abstractions of LangChain: messages, prompts, Runnables (LCEL), output parsers, tools | 1.9.8 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-langchain-ollama](ports/python3-langchain-ollama/README.md) | LangChain integration for Ollama: ChatOllama, OllamaLLM, OllamaEmbeddings | 1.2.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-langchain-openai](ports/python3-langchain-openai/README.md) | LangChain integration for OpenAI and OpenAI-compatible servers: ChatOpenAI, OpenAIEmbeddings | 1.8.11 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-langchain-protocol](ports/python3-langchain-protocol/README.md) | Python bindings (typed dictionaries) for the LangChain agent streaming protocol | 0.0.22 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-langchain-text-splitters](ports/python3-langchain-text-splitters/README.md) | LangChain text splitters: character, recursive, code, Markdown, HTML and JSON | 1.2.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-langchain](ports/python3-langchain/README.md) | LangChain: agents (create_agent) with middleware, and init_chat_model for any provider | 1.7.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-langgraph-checkpoint](ports/python3-langgraph-checkpoint/README.md) | Checkpoint savers for LangGraph: base interface, in-memory saver, msgpack serializer | 4.4.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-langgraph-prebuilt](ports/python3-langgraph-prebuilt/README.md) | Prebuilt LangGraph components: ToolNode, tools_condition, ReAct agent | 1.2.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-langgraph-sdk](ports/python3-langgraph-sdk/README.md) | Python client for the LangGraph (Agent Server) REST API | 0.4.17 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-langgraph](ports/python3-langgraph/README.md) | Build stateful, multi-actor agent graphs: StateGraph, checkpoints, interrupts | 1.3.6 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-langsmith](ports/python3-langsmith/README.md) | Client SDK for the LangSmith tracing and evaluation platform | 0.18.5 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-lark](ports/python3-lark/README.md) | A parsing toolkit (Earley and LALR(1) parsers from EBNF grammars) | 1.3.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-lief](ports/python3-lief/README.md) | Python binding of LIEF: parse, modify and write ELF, PE and Mach-O executables | 1.0.0 | custom | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-looseversion](ports/python3-looseversion/README.md) | distutils' LooseVersion, packaged on its own | 1.3.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-lxml](ports/python3-lxml/README.md) | Pythonic XML processing library combining libxml2/libxslt with ElementTree | 6.2.1 | custom | files.pythonhosted.org | — | 🔴 dependent | 3 | ✅ | ✅ |
| [python3-lz4](ports/python3-lz4/README.md) | LZ4 compression bindings for Python (frame and block formats, on the system lz4) | 4.4.5 | custom | files.pythonhosted.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [python3-markdown-it-py](ports/python3-markdown-it-py/README.md) | CommonMark Markdown parser for Python (port of markdown-it) | 4.4.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-markupsafe](ports/python3-markupsafe/README.md) | MarkupSafe: HTML/XML-safe strings for Python, with its C speedups (Jinja2's escaping) | 3.0.4 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-matplotlib-inline](ports/python3-matplotlib-inline/README.md) | Inline Matplotlib backend for IPython and Jupyter | 0.2.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-matplotlib](ports/python3-matplotlib/README.md) | Comprehensive library for static and animated visualizations in Python | 3.11.2 | custom | files.pythonhosted.org | — | 🔴 dependent | 4 | ✅ | ✅ |
| [python3-maturin](ports/python3-maturin/README.md) | Build tool for Rust extension modules of Python (build host, with the QNX 8 targets) | 1.17.3 | custom | files.pythonhosted.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-mcap-protobuf-support](ports/python3-mcap-protobuf-support/README.md) | Protocol Buffers message support for MCAP in Python: writer, decoder and reader | 0.6.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-mcap-ros2-support](ports/python3-mcap-ros2-support/README.md) | ROS 2 message support for MCAP in Python: CDR decoder, reader and writer without a ROS 2 installation | 0.7.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-mcap](ports/python3-mcap/README.md) | MCAP container format for Python: reader and writer for timestamped multi-channel message logs | 1.7.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-mccabe](ports/python3-mccabe/README.md) | McCabe complexity checker for Python code (flake8 plugin) | 0.7.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-mcp-types](ports/python3-mcp-types/README.md) | Model Context Protocol wire types as pydantic models | 2.4.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-mcp](ports/python3-mcp/README.md) | Model Context Protocol (MCP) SDK for Python: servers and clients | 2.4.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-mdurl](ports/python3-mdurl/README.md) | URL utilities for markdown-it-py | 0.1.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-meson-python](ports/python3-meson-python/README.md) | The PEP 517 build backend for Meson projects | 0.22.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-meteorjson](ports/python3-meteorjson/README.md) | Fast JSON library in Rust (orjson fork): dataclasses, datetimes, numpy, UUIDs | 3.13.0 | custom | files.pythonhosted.org | 2 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-mistune](ports/python3-mistune/README.md) | A fast Markdown parser for Python | 3.4.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-ml-dtypes](ports/python3-ml-dtypes/README.md) | NumPy dtype extensions for machine learning (bfloat16, float8, int4) | 0.7.0 | custom | files.pythonhosted.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-mpmath](ports/python3-mpmath/README.md) | Arbitrary-precision floating-point arithmetic for Python | 1.3.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-msgpack](ports/python3-msgpack/README.md) | MessagePack binary serialisation for Python, with its C extension | 1.2.4 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-multidict](ports/python3-multidict/README.md) | Multi-valued dictionaries for Python (MultiDict, CIMultiDict), as HTTP headers need | 7.3.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-mypy-extensions](ports/python3-mypy-extensions/README.md) | Type system extensions for programs checked with mypy | 1.2.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-narwhals](ports/python3-narwhals/README.md) | Lightweight compatibility layer between dataframe libraries | 2.31.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-nbclient](ports/python3-nbclient/README.md) | A client library for executing notebooks | 0.11.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-nbconvert](ports/python3-nbconvert/README.md) | Convert Jupyter notebooks to other formats | 7.18.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-nbformat](ports/python3-nbformat/README.md) | The Jupyter notebook format | 5.11.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-nest-asyncio2](ports/python3-nest-asyncio2/README.md) | Patch asyncio to allow nested event loops | 1.7.4 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-netifaces](ports/python3-netifaces/README.md) | Portable network interface information for Python | 0.11.0 | custom | files.pythonhosted.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-networkx](ports/python3-networkx/README.md) | Creation, manipulation and study of graphs and networks in Python | 3.7 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-notebook-shim](ports/python3-notebook-shim/README.md) | A shim layer for notebook traits and config | 0.2.4 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-notebook](ports/python3-notebook/README.md) | Jupyter Notebook: a web-based notebook environment | 7.7.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-obd](ports/python3-obd/README.md) | OBD-II serial module for reading engine data through an ELM327 adapter (python-OBD) | 0.7.3 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-ollama](ports/python3-ollama/README.md) | Python client for the Ollama local LLM server API | 0.6.5 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-onnxruntime](ports/python3-onnxruntime/README.md) | Python module of ONNX Runtime | 1.32.0 | custom | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [python3-openai](ports/python3-openai/README.md) | OpenAI API client library for Python (chat, responses, embeddings, streaming) | 3.77.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-openapi-pydantic](ports/python3-openapi-pydantic/README.md) | OpenAPI 3.0/3.1 schemas as pydantic models | 0.6.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-opencv](ports/python3-opencv/README.md) | OpenCV Python bindings (the cv2 module) for the ported python3 and numpy | 4.14.0 | custom | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [python3-opentelemetry-api](ports/python3-opentelemetry-api/README.md) | OpenTelemetry API for Python: tracing, metrics, logs, context and propagation | 1.46.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-opentelemetry-sdk](ports/python3-opentelemetry-sdk/README.md) | OpenTelemetry SDK for Python: tracer, meter and logger providers, processors, exporters | 1.46.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-opentelemetry-semantic-conventions](ports/python3-opentelemetry-semantic-conventions/README.md) | OpenTelemetry semantic conventions for Python (attribute and metric names) | 0.67b2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-openvino](ports/python3-openvino/README.md) | OpenVINO Python bindings (the openvino package) for the ported python3 and numpy | 2026.5.1 | custom | github.com | — | 🔴 dependent | 3 | ✅ | ✅ |
| [python3-opt-einsum](ports/python3-opt-einsum/README.md) | Optimised tensor contraction order for einsum expressions | 3.4.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-orjson](ports/python3-orjson/README.md) | Fast, correct JSON library for Python (dataclasses, datetimes, numpy), in Rust | 3.13.0 | custom | files.pythonhosted.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-ormsgpack](ports/python3-ormsgpack/README.md) | Fast MessagePack library in Rust: dataclasses, datetimes, numpy, pydantic | 1.13.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-packaging](ports/python3-packaging/README.md) | Core utilities for Python packages: versions, specifiers, markers | 26.4 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-paho-mqtt](ports/python3-paho-mqtt/README.md) | Eclipse Paho MQTT 3.1/3.1.1/5.0 client for Python | 2.2.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pandocfilters](ports/python3-pandocfilters/README.md) | Utilities for writing pandoc filters in Python | 1.5.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-paramiko](ports/python3-paramiko/README.md) | SSH2 protocol library for Python (client, server, SFTP) | 5.1.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-parso](ports/python3-parso/README.md) | Python parser with error recovery and round-trip (used by jedi) | 0.8.8 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pathable](ports/python3-pathable/README.md) | Object-oriented paths over nested data and the file system | 0.6.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pathspec](ports/python3-pathspec/README.md) | Gitignore-style path pattern matching | 1.1.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pathvalidate](ports/python3-pathvalidate/README.md) | Validate and sanitize file names and paths | 3.3.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pefile](ports/python3-pefile/README.md) | Python module to read and work with Portable Executable (PE) files | 2024.8.26 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pexpect](ports/python3-pexpect/README.md) | Drives interactive child programs through a pseudo terminal | 4.9.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pillow](ports/python3-pillow/README.md) | Python Imaging Library (fork): image processing and file formats | 13.0.0 | custom | files.pythonhosted.org | — | 🔴 dependent | 8 | ✅ | ✅ |
| [python3-pint](ports/python3-pint/README.md) | Physical quantities for Python: units, conversions, dimensional analysis | 0.26.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pip](ports/python3-pip/README.md) | Python package installer | 26.3.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-platformdirs](ports/python3-platformdirs/README.md) | The platform's user and site data/config/cache directories | 4.16.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pluggy](ports/python3-pluggy/README.md) | Plugin and hook calling mechanism for Python (used by pytest) | 1.7.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-ply](ports/python3-ply/README.md) | PLY: lex and yacc parsing tools for Python | 3.11 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pretend](ports/python3-pretend/README.md) | Python library for creating test stubs | 1.0.9 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-prometheus-client](ports/python3-prometheus-client/README.md) | Python client for the Prometheus monitoring system | 0.27.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-prompt-toolkit](ports/python3-prompt-toolkit/README.md) | Library for interactive command lines and full-screen terminal applications | 3.0.53 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-propcache](ports/python3-propcache/README.md) | Fast cached properties for Python (cached_property, under_cached_property) | 0.5.4 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-protobuf](ports/python3-protobuf/README.md) | Protocol Buffers runtime for Python, with the upb C extension | 7.37.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-psycopg-c](ports/python3-psycopg-c/README.md) | C implementation of psycopg 3, the PostgreSQL adapter for Python (faster, same API) | 3.3.11 | custom | files.pythonhosted.org | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [python3-psycopg](ports/python3-psycopg/README.md) | PostgreSQL adapter for Python (psycopg 3: pure-Python implementation over libpq) | 3.3.11 | custom | files.pythonhosted.org | 2 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-ptyprocess](ports/python3-ptyprocess/README.md) | Runs a subprocess in a pseudo terminal | 0.7.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pure-eval](ports/python3-pure-eval/README.md) | Safely evaluate AST nodes without side effects | 0.2.4 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-py-key-value-aio](ports/python3-py-key-value-aio/README.md) | Async key-value store interface with pluggable backends | 0.5.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-py](ports/python3-py/README.md) | Legacy pylib: py.path local paths and related helpers | 1.11.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pyarrow](ports/python3-pyarrow/README.md) | Python library of Apache Arrow: arrays, tables, Parquet, datasets | 27.0.0 | custom | archive.apache.org | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [python3-pycodestyle](ports/python3-pycodestyle/README.md) | PEP 8 style checker for Python code | 2.15.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pycups](ports/python3-pycups/README.md) | Python bindings for libcups (import cups) | 2.0.4 | custom | files.pythonhosted.org | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [python3-pydantic-core](ports/python3-pydantic-core/README.md) | Core validation and serialisation engine of pydantic 2, written in Rust | 2.50.5 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pydantic-settings](ports/python3-pydantic-settings/README.md) | Settings management with pydantic (environment, .env files, secrets) | 2.16.4 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pydantic](ports/python3-pydantic/README.md) | Data validation with Python type hints (models, validation, serialisation, JSON Schema) | 2.14.4 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pydbus](ports/python3-pydbus/README.md) | Pythonic D-Bus library built on GDBus through PyGObject | 0.6.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pydocstyle](ports/python3-pydocstyle/README.md) | PEP 257 docstring style checker | 6.3.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pyelftools](ports/python3-pyelftools/README.md) | Library for analysing ELF files and DWARF debugging information | 0.33 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pyflakes](ports/python3-pyflakes/README.md) | Passive checker for errors in Python programs | 4.1.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pygments](ports/python3-pygments/README.md) | Python syntax highlighter for many languages | 2.21.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pyjwt](ports/python3-pyjwt/README.md) | JSON Web Token (JWT) implementation in Python | 2.15.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pymodbus](ports/python3-pymodbus/README.md) | Modbus protocol stack for Python (TCP/TLS/UDP/serial clients and servers) | 3.17.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pynacl](ports/python3-pynacl/README.md) | Python binding to libsodium (boxes, signatures, hashing, password hashing) | 1.6.2 | custom | files.pythonhosted.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [python3-pyparsing](ports/python3-pyparsing/README.md) | Classes and methods to define and execute parsing grammars | 3.3.4 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pyperclip](ports/python3-pyperclip/README.md) | Cross-platform plain-text clipboard copy and paste | 1.11.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pyproject-hooks](ports/python3-pyproject-hooks/README.md) | Calls PEP 517 build backend hooks | 1.3.3 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pyproject-metadata](ports/python3-pyproject-metadata/README.md) | PEP 621 metadata from pyproject.toml | 0.12.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pyqt-builder](ports/python3-pyqt-builder/README.md) | The PEP 517 build system for PyQt and other sip bindings | 1.22.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pyqt6-sip](ports/python3-pyqt6-sip/README.md) | The sip extension module for PyQt6 (PyQt6.sip) | 13.13.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pyqt6](ports/python3-pyqt6/README.md) | Python bindings for Qt 6 (QtCore, QtGui, QtWidgets, QtNetwork, QtQml, QtQuick and more), pyuic6, pylupdate6 | 6.12.2 | custom | files.pythonhosted.org | 2 | 🔴 dependent | 3 | ✅ | ✅ |
| [python3-pysdl2](ports/python3-pysdl2/README.md) | Python bindings for SDL2 (ctypes), with the sdl2.ext convenience layer | 0.9.17 | custom | files.pythonhosted.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pyserial](ports/python3-pyserial/README.md) | Python serial port extension | 3.5 | custom | files.pythonhosted.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pytest-cov](ports/python3-pytest-cov/README.md) | pytest plugin for measuring code coverage | 7.1.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pytest-mock](ports/python3-pytest-mock/README.md) | The mocker fixture for pytest | 3.17.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pytest-repeat](ports/python3-pytest-repeat/README.md) | pytest plugin for repeating tests | 0.9.4 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pytest-rerunfailures](ports/python3-pytest-rerunfailures/README.md) | pytest plugin to re-run tests to eliminate flaky failures | 16.7 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pytest-tornasync](ports/python3-pytest-tornasync/README.md) | pytest plugin for testing tornado coroutines | 0.6.0.post2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pytest-xdist](ports/python3-pytest-xdist/README.md) | Runs pytest tests in parallel worker processes (-n) | 3.9.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pytest](ports/python3-pytest/README.md) | Python testing framework | 9.2.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-python-discovery](ports/python3-python-discovery/README.md) | Finds and inspects Python interpreters (used by virtualenv) | 1.9.16 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-python-dotenv](ports/python3-python-dotenv/README.md) | Read key-value pairs from .env files into the environment | 1.2.5 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-python-json-logger](ports/python3-python-json-logger/README.md) | JSON formatter for the Python logging module | 4.2.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-python-multipart](ports/python3-python-multipart/README.md) | Streaming multipart/form-data and urlencoded form parser for Python | 0.0.37 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pytokens](ports/python3-pytokens/README.md) | Fast spec-compliant Python 3.12+ tokenizer | 0.4.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pytz](ports/python3-pytz/README.md) | World timezone definitions for Python | 2026.6 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pyyaml](ports/python3-pyyaml/README.md) | YAML parser and emitter for Python | 6.0.5 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-pyzmq](ports/python3-pyzmq/README.md) | Python binding of the ZeroMQ messaging library | 27.3.0 | custom | files.pythonhosted.org | — | 🔴 dependent | 2 | ✅ | ✅ |
| [python3-qnx-apis](ports/python3-qnx-apis/README.md) | cv2-style camera capture (libcamapi) and window display (Screen, GLES) for Python on QNX | 0.0.1 | custom | github.com | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [python3-referencing](ports/python3-referencing/README.md) | JSON reference ($ref) resolution across JSON Schema drafts | 0.37.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-regex](ports/python3-regex/README.md) | Alternative regular expression module for Python (fuzzy matching, Unicode properties) | 2026.12.32 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-requests-toolbelt](ports/python3-requests-toolbelt/README.md) | Utilities for requests: streaming multipart encoder and decoder, adapters, user agent | 1.0.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-requests](ports/python3-requests/README.md) | HTTP for Python: sessions, JSON, redirects, TLS verification, on urllib3 | 2.34.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-rfc3339-validator](ports/python3-rfc3339-validator/README.md) | A pure Python RFC 3339 validator | 0.1.4 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-rfc3986-validator](ports/python3-rfc3986-validator/README.md) | A pure Python RFC 3986 validator | 0.1.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-rfc3987-syntax](ports/python3-rfc3987-syntax/README.md) | RFC 3987 IRI syntax validation with Lark | 1.1.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-rich-rst](ports/python3-rich-rst/README.md) | reStructuredText renderer for rich | 2.2.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-rich](ports/python3-rich/README.md) | Rich text, tables, progress bars and syntax highlighting in the terminal | 15.0.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-rosdistro](ports/python3-rosdistro/README.md) | Library for ROS distribution files (index, distributions, caches) | 1.1.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-rospkg](ports/python3-rospkg/README.md) | ROS package library: package and stack lookup, OS detection | 1.6.3 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-rpds-py](ports/python3-rpds-py/README.md) | Persistent immutable data structures for Python (HashTrieMap, List, ...), in Rust | 2026.12.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-s3transfer](ports/python3-s3transfer/README.md) | An Amazon S3 Transfer Manager | 0.19.5 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-safetensors](ports/python3-safetensors/README.md) | Safe, fast tensor file format (safetensors) for Python, written in Rust | 0.8.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-scapy](ports/python3-scapy/README.md) | Interactive packet manipulation program and library for Python | 2.8.0 | custom | files.pythonhosted.org | 2 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-scikit-build-core](ports/python3-scikit-build-core/README.md) | The PEP 517 build backend for CMake projects | 1.2.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-scikit-build](ports/python3-scikit-build/README.md) | Build system for Python extensions that drives CMake from setuptools (classic scikit-build) | 1.0.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-scikit-learn](ports/python3-scikit-learn/README.md) | Machine learning in Python: classification, regression, clustering, model selection | 1.10.0 | custom | files.pythonhosted.org | 2 | 🔴 dependent | 2 | ✅ | ✅ |
| [python3-scipy](ports/python3-scipy/README.md) | Scientific computing for Python: linear algebra, optimisation, FFT, signal processing, statistics | 1.18.1 | custom | files.pythonhosted.org | — | 🔴 dependent | 2 | ✅ | ✅ |
| [python3-semantic-version](ports/python3-semantic-version/README.md) | Semantic versioning (SemVer 2.0) for Python: versions, specifications and comparisons | 2.10.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-send2trash](ports/python3-send2trash/README.md) | Send files to the trash natively | 2.3.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-sentence-transformers](ports/python3-sentence-transformers/README.md) | Sentence Transformers: text embeddings, similarity search and rerankers | 6.3.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-sentencepiece](ports/python3-sentencepiece/README.md) | Python module of the SentencePiece text tokenizer (encode, decode, train) | 0.2.3 | custom | files.pythonhosted.org | 1 | 🔴 dependent | 3 | ✅ | ✅ |
| [python3-setuptools-rust](ports/python3-setuptools-rust/README.md) | setuptools plugin for Rust extension modules (PyO3, cffi) and Rust programs | 1.14.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-setuptools](ports/python3-setuptools/README.md) | Python library and tools for building and distributing packages | 84.2.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-setuptools_scm](ports/python3-setuptools_scm/README.md) | Package versions from git/hg metadata | 10.3.4 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-shellingham](ports/python3-shellingham/README.md) | Detect the shell a Python process runs in | 1.5.4 | custom | files.pythonhosted.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-shtab](ports/python3-shtab/README.md) | Shell completion scripts from Python argparse parsers | 1.14.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-sip](ports/python3-sip/README.md) | Generate Python bindings for C and C++ libraries | 6.17.5 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-six](ports/python3-six/README.md) | Python 2 and 3 compatibility library | 1.17.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-smbus](ports/python3-smbus/README.md) | smbus module for Python: SMBus/I2C devices through libi2c (i2c-tools) | 4.4 | custom | mirrors.edge.kernel.org | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [python3-smbus2](ports/python3-smbus2/README.md) | smbus2: I2C and SMBus from Python (SMBus class), on QNX through the I2C devctl commands | 0.6.1 | custom | files.pythonhosted.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-sniffio](ports/python3-sniffio/README.md) | Detects which async library a Python program is running under | 1.3.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-snowballstemmer](ports/python3-snowballstemmer/README.md) | Snowball stemming algorithms in pure Python | 3.2.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-sortedcontainers](ports/python3-sortedcontainers/README.md) | Sorted list, dict and set types in pure Python | 2.4.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-sounddevice](ports/python3-sounddevice/README.md) | Play and record sound with Python through PortAudio | 0.5.6 | custom | files.pythonhosted.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-soundfile](ports/python3-soundfile/README.md) | Read and write sound files as NumPy arrays through libsndfile | 0.14.0 | custom | files.pythonhosted.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-soupsieve](ports/python3-soupsieve/README.md) | A CSS selector library for Beautiful Soup | 4.1.6 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-spidev-qnx](ports/python3-spidev-qnx/README.md) | The spidev Python module (SpiDev class) for QNX: SPI devices through io-spi's devctl commands | 1.0 | custom | custom | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-sqlalchemy](ports/python3-sqlalchemy/README.md) | Python SQL toolkit and object relational mapper (Core, ORM, asyncio) | 2.1.10 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-sse-starlette](ports/python3-sse-starlette/README.md) | Server-sent events (SSE) for Starlette and FastAPI | 5.0.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-stack-data](ports/python3-stack-data/README.md) | Extract data from stack frames and tracebacks for informative displays | 0.6.3 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-starlette](ports/python3-starlette/README.md) | Lightweight ASGI framework/toolkit for async web services in Python | 1.11.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-sympy](ports/python3-sympy/README.md) | Computer algebra system written in pure Python | 1.14.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-tenacity](ports/python3-tenacity/README.md) | Retry code until it succeeds: decorators and loops with stop, wait and retry strategies | 9.2.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-terminado](ports/python3-terminado/README.md) | Tornado websocket back end for terminal emulators | 0.19.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-textparser](ports/python3-textparser/README.md) | Text parser library for Python | 0.26.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-tflite-runtime](ports/python3-tflite-runtime/README.md) | TensorFlow Lite Python runtime (tflite_runtime.interpreter) | 2.22.1 | custom | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [python3-threadpoolctl](ports/python3-threadpoolctl/README.md) | Introspects and limits the thread pools of BLAS and OpenMP libraries | 3.8.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-tiktoken](ports/python3-tiktoken/README.md) | Fast byte pair encoding tokenizer of OpenAI models (cl100k_base, o200k_base, ...) | 0.14.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-time-machine](ports/python3-time-machine/README.md) | Mocks the clock in Python tests (time-machine, a C extension) | 3.6.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-tkinter](ports/python3-tkinter/README.md) | Python's Tk interface: the _tkinter module for tkinter, turtle and IDLE | 3.14.0 | custom | www.python.org | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [python3-tokenizers](ports/python3-tokenizers/README.md) | Fast tokenizers of Hugging Face (BPE, WordPiece, Unigram, WordLevel): training and encoding | 0.23.3 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-tomli](ports/python3-tomli/README.md) | A TOML parser | 2.5.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-torch](ports/python3-torch/README.md) | PyTorch for Python: tensors, autograd, neural networks (import torch), on the pytorch component's libtorch | 2.16.0 | custom | github.com | 3 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-torchaudio](ports/python3-torchaudio/README.md) | Audio signal processing for PyTorch: spectrograms, resampling, filters, Kaldi features (import torchaudio), on python3-torch | 2.11.1 | custom | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-torchvision](ports/python3-torchvision/README.md) | Image operators, image file decoding/encoding and transforms for PyTorch (import torchvision), on python3-torch | 0.29.2 | custom | github.com | — | 🔴 dependent | 3 | ✅ | ✅ |
| [python3-tornado](ports/python3-tornado/README.md) | Python web framework and asynchronous networking library | 6.6.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-tqdm](ports/python3-tqdm/README.md) | Fast, extensible progress bar for loops and command lines | 4.70.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-traitlets](ports/python3-traitlets/README.md) | Typed, validated and observable attributes for Python configuration | 5.16.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-transformers](ports/python3-transformers/README.md) | Hugging Face Transformers: pretrained text, vision and audio models for PyTorch | 5.27.1 | custom | files.pythonhosted.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-trove-classifiers](ports/python3-trove-classifiers/README.md) | The canonical list of PyPI trove classifiers | 2026.9.21.13 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-truststore](ports/python3-truststore/README.md) | Verify TLS certificates with the system trust store (ssl.SSLContext API) | 0.10.5 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-turbohtml](ports/python3-turbohtml/README.md) | Fast HTML5 toolkit with a C core: parser, DOM, CSS selectors, sanitizer | 1.19.0 | custom | files.pythonhosted.org | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [python3-typeguard](ports/python3-typeguard/README.md) | Run-time type checking | 4.8.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-typer](ports/python3-typer/README.md) | Command-line programs from Python type hints | 0.35.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-typing-extensions](ports/python3-typing-extensions/README.md) | Backported and experimental type hints (typing_extensions) | 4.16.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-typing-inspection](ports/python3-typing-inspection/README.md) | Runtime inspection of type annotations (typing and typing_extensions forms) | 0.4.5 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-tzdata](ports/python3-tzdata/README.md) | IANA time zone database as a Python package | 2026.6 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-udsoncan](ports/python3-udsoncan/README.md) | Unified Diagnostic Services (ISO 14229) client for Python | 1.26.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-uncalled-for](ports/python3-uncalled-for/README.md) | Async dependency injection for Python functions | 0.8.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-uri-template](ports/python3-uri-template/README.md) | RFC 6570 URI template processor | 1.3.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-urllib3](ports/python3-urllib3/README.md) | HTTP library with thread-safe connection pooling, file post, and more | 2.8.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-urwid](ports/python3-urwid/README.md) | Library for full-screen text interfaces in Python | 5.4.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-uuid-utils](ports/python3-uuid-utils/README.md) | Fast UUID generation in Rust: uuid1 to uuid8, a drop-in for the uuid module | 1.3.0 | custom | files.pythonhosted.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-uvicorn](ports/python3-uvicorn/README.md) | ASGI web server for Python (HTTP/1.1 via h11, asyncio event loop) | 0.58.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-uvloop](ports/python3-uvloop/README.md) | Fast asyncio event loop for Python, built on libuv | 0.24.0 | custom | files.pythonhosted.org | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [python3-vcs-versioning](ports/python3-vcs-versioning/README.md) | Package versions from version control (git, Mercurial), the core of setuptools-scm | 2.6.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-versioneer](ports/python3-versioneer/README.md) | Python tool for deriving version strings from version-control tags | 0.30 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-virtualenv](ports/python3-virtualenv/README.md) | Isolated Python environments | 21.19.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-watchfiles](ports/python3-watchfiles/README.md) | File change notification for Python (watch, awatch, run_process), in Rust | 1.3.0 | custom | files.pythonhosted.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-wcmatch](ports/python3-wcmatch/README.md) | Wildcard and glob matching: extended patterns, brace expansion, globstar, file walking | 13.0.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-wcwidth](ports/python3-wcwidth/README.md) | Terminal column width of Unicode characters (wcwidth/wcswidth in Python) | 0.9.7 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-webcolors](ports/python3-webcolors/README.md) | HTML and CSS color names and value formats | 26.12.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-websocket-client](ports/python3-websocket-client/README.md) | WebSocket client for Python | 1.9.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-websockets](ports/python3-websockets/README.md) | WebSocket client and server library for Python (RFC 6455, 7692) | 17.4 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-werkzeug](ports/python3-werkzeug/README.md) | WSGI web application toolkit: requests, responses, routing, test client | 3.1.9 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-wheel](ports/python3-wheel/README.md) | Command line tool and library for the Python wheel package format | 0.48.0 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-wrapt](ports/python3-wrapt/README.md) | Module for decorators, wrappers and monkey patching | 2.5.2 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-xxhash](ports/python3-xxhash/README.md) | Python binding for the xxHash non-cryptographic hash functions (on the system libxxhash) | 4.1.0 | custom | files.pythonhosted.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [python3-yarl](ports/python3-yarl/README.md) | Immutable URL class for Python (parsing, building, quoting; aiohttp's URL type) | 1.25.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-z3-solver](ports/python3-z3-solver/README.md) | Python API of the Z3 theorem prover (on the system libz3) | 5.5.0 | custom | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-zeroconf](ports/python3-zeroconf/README.md) | Multicast DNS service discovery (mDNS/DNS-SD) for Python | 0.154.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [python3-zstandard](ports/python3-zstandard/README.md) | Zstandard compression bindings for Python (C backend on the system zstd) | 0.26.0 | custom | files.pythonhosted.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [python3](ports/python3/README.md) | Python 3 programming language interpreter and standard library | 3.14.0 | autotools | www.python.org | 8 | 🔴 dependent | 13 | ✅ | ✅ |
| [pythran](ports/pythran/README.md) | Ahead-of-time compiler of Python/numpy kernels to C++ extension modules | 0.19.0 | custom | files.pythonhosted.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [pytorch](ports/pytorch/README.md) | PyTorch tensor computation and deep learning library | 2.16.0 | custom | github.com | 4 | 🔴 dependent | 3 | ✅ | ✅ |
| [qdirstat](ports/qdirstat/README.md) | Qt-based directory statistics: disk usage with a treemap | 2.0.1 | custom | github.com | 2 | 🔴 dependent | 3 | ✅ | ✅ |
| [qhull](ports/qhull/README.md) | Computational geometry: convex hulls, Delaunay triangulation, Voronoi | 8.0.2 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [qnx-fancontrol](ports/qnx-fancontrol/README.md) | Temperature controlled cooling fan for QNX on the Raspberry Pi 5: a daemon that steps the fan speed with the SoC temperature and a command for status, manual speed and the temperature/speed table | 1.0 | custom | custom | — | 🟢 standalone | — | ✅ | ✅ |
| [qnx-flutter-wayland](ports/qnx-flutter-wayland/README.md) | A small Flutter embedder for QNX: Flutter apps in a Wayland window (software rendering; OpenGL ES on request) | 0.3 | custom | custom | — | 🔴 dependent | 3 | ✅ | ✅ |
| [qnx-posix-publish-subscribe](ports/qnx-posix-publish-subscribe/README.md) | QNX POSIX PubSub Service (qpp): publish and subscribe to topics and signals through files. LICENSE.md is Apache-2.0; README and source headers still say "All rights reserved". | 1.1.0 | meson | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [qnx-resmon](ports/qnx-resmon/README.md) | CPU and memory monitor for QNX: total, per core, per process and per thread, live, as text or JSON | 1.0 | custom | custom | — | 🟢 standalone | — | ✅ | ✅ |
| [qnx-rpi-samples](ports/qnx-rpi-samples/README.md) | QNX's Raspberry Pi hardware component samples for I2C and SPI parts (LCD 1602, BH1750, SHT3x, BNO055, ICM-20948, PCF8591, PCA9685, MAX7219, MCP3008, WS281x strips) and their C libraries librpi_i2c, librpi_spi, librpi_ws281x, libpca9685 | 0-git-20261210 | custom | custom | 3 | 🟢 standalone | — | ✅ | n/a |
| [qnx-sensors](ports/qnx-sensors/README.md) | Temperature sensors for QNX: a resource manager (/dev/sensors) and a `sensors`-like command (Intel Haswell CPU, ITE Super I/O, NVIDIA Pascal GPU, Raspberry Pi 5 SoC) | 1.0 | custom | custom | — | 🟢 standalone | — | ✅ | ✅ |
| [qnx-socketcan](ports/qnx-socketcan/README.md) | Linux SocketCAN for QNX programs: CAN_RAW sockets, <linux/can.h>, virtual CAN buses | 1.0 | custom | custom | — | 🟢 standalone | — | ✅ | ✅ |
| [qpdf](ports/qpdf/README.md) | PDF Transformation System | 12.4.4 | cmake | github.com | 1 | 🔴 dependent | 3 | ✅ | ✅ |
| [qpid-proton](ports/qpid-proton/README.md) | — | 0.41.1 | cmake | github.com | — | 🔴 dependent | 4 | ✅ | ✅ |
| [qt6-3d](ports/qt6-3d/README.md) | Qt 6 3D: a 3D scene graph and rendering framework (Qt 3D) for C++ and QML | 6.8.1 | custom | download.qt.io | — | 🔴 dependent | 2 | ✅ | ✅ |
| [qt6-datavis3d](ports/qt6-datavis3d/README.md) | Qt 6 Data Visualization: 3D bar, scatter and surface graphs | 6.8.1 | custom | download.qt.io | — | 🔴 dependent | 1 | ✅ | ✅ |
| [qt6-graphs](ports/qt6-graphs/README.md) | Qt 6 Graphs: 2D and 3D graphs for Qt Quick, on Qt Quick 3D | 6.8.1 | custom | download.qt.io | — | 🔴 dependent | 2 | ✅ | ✅ |
| [qt6-httpserver](ports/qt6-httpserver/README.md) | Qt 6 HTTP Server: embed a small HTTP/1.1 server with routing in a Qt application | 6.8.1 | custom | download.qt.io | — | 🔴 dependent | 1 | ✅ | ✅ |
| [qt6-location](ports/qt6-location/README.md) | Qt 6 Location: maps, places, routing and geocoding from C++ and QML | 6.8.1 | custom | download.qt.io | — | 🔴 dependent | 3 | ✅ | ✅ |
| [qt6-lottie](ports/qt6-lottie/README.md) | Qt 6 Lottie Animation: render Bodymovin (After Effects) JSON animations in Qt Quick | 6.8.1 | custom | download.qt.io | — | 🔴 dependent | 2 | ✅ | ✅ |
| [qt6-mqtt](ports/qt6-mqtt/README.md) | Qt 6 MQTT: an MQTT 3.1, 3.1.1 and 5 client for Qt applications | 6.8.1 | custom | code.qt.io | — | 🔴 dependent | 1 | ✅ | ✅ |
| [qt6-networkauth](ports/qt6-networkauth/README.md) | Qt 6 Network Authorization: OAuth 1 and OAuth 2 client support | 6.8.1 | custom | download.qt.io | — | 🔴 dependent | 1 | ✅ | ✅ |
| [qt6-positioning](ports/qt6-positioning/README.md) | Qt 6 Positioning: geographic coordinates, positions, areas and position sources | 6.8.1 | custom | download.qt.io | — | 🔴 dependent | 2 | ✅ | ✅ |
| [qt6-quickeffectmaker](ports/qt6-quickeffectmaker/README.md) | Qt 6 Quick Effect Maker: a tool to compose shader effects for Qt Quick, and its runtime module | 6.8.1 | custom | download.qt.io | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [qt6-remoteobjects](ports/qt6-remoteobjects/README.md) | Qt 6 Remote Objects: share QObjects' properties, signals and slots between processes and devices | 6.8.1 | custom | download.qt.io | 3 | 🔴 dependent | 1 | ✅ | ✅ |
| [qt6-scxml](ports/qt6-scxml/README.md) | Qt 6 SCXML and State Machine: state machines from SCXML documents and the QStateMachine framework | 6.8.1 | custom | download.qt.io | — | 🔴 dependent | 2 | ✅ | ✅ |
| [qt6-sensors](ports/qt6-sensors/README.md) | Qt 6 Sensors: access to sensor hardware (accelerometer, gyroscope, ...) from C++ and QML | 6.8.1 | custom | download.qt.io | — | 🔴 dependent | 1 | ✅ | ✅ |
| [qt6-translations](ports/qt6-translations/README.md) | Qt 6 translations: the .qm message catalogs of Qt's own user-visible strings | 6.8.1 | custom | download.qt.io | — | 🟡 build-deps only | — | ✅ | ✅ |
| [qt6-wayland](ports/qt6-wayland/README.md) | Qt 6 Wayland: the wayland platform plugin, so Qt programs run on Wayland compositors (labwc) | 6.8.1 | custom | download.qt.io | 1 | 🔴 dependent | 3 | ✅ | ✅ |
| [qt6-webchannel](ports/qt6-webchannel/README.md) | Qt 6 WebChannel: expose QObjects to JavaScript clients (web pages, QML) over a transport | 6.8.1 | custom | download.qt.io | — | 🔴 dependent | 1 | ✅ | ✅ |
| [qt6](ports/qt6/README.md) | Qt 6 cross-platform application and UI framework | 6.8.1 | custom | download.qt.io | 5 | 🔴 dependent | 23 | ✅ | ✅ |
| [quake3](ports/quake3/README.md) | ioquake3, the maintained open-source Quake III Arena engine | 1.36-git-20261226 | cmake | github.com | 4 | 🔴 dependent | 1 | ✅ | ✅ |
| [quickjs-ng](ports/quickjs-ng/README.md) | Small and embeddable JavaScript engine | 0.19.0 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [rabbitmq-c](ports/rabbitmq-c/README.md) | — | 0.18.2 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [radare2](ports/radare2/README.md) | Reverse engineering framework: disassembler, analysis, binary inspection and patching (r2, rabin2, rasm2, rax2, ...) | 6.2.6 | meson | github.com | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [rapidjson](ports/rapidjson/README.md) | Header-only fast JSON parser and generator for C++ (SAX and DOM APIs) | 1.1.0-24b5e7a | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [raspi-utils](ports/raspi-utils/README.md) | Raspberry Pi tools for the Raspberry Pi 5 on QNX: vcgencmd and vcmailbox (VideoCore firmware queries: temperature, voltages, clocks, throttling, board revision) and pinctrl (the RP1 header GPIOs) | 0-git-20261222 | cmake | github.com | 4 | 🟢 standalone | — | ✅ | n/a |
| [raylib](ports/raylib/README.md) | Simple and easy-to-use library to enjoy videogames programming | 6.2 | cmake | github.com | 3 | 🔴 dependent | 1 | ✅ | ✅ |
| [rclone](ports/rclone/README.md) | Copies and synchronizes files to and from cloud storage | 1.76.1 | custom | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [re2](ports/re2/README.md) | Fast, safe, thread-friendly regular expression library | 2026-12-08 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [re2c](ports/re2c/README.md) | Lexer generator for C, C++, Go, Rust and other languages | 4.6 | autotools | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [readline](ports/readline/README.md) | GNU Readline library for command line editing and history | 8.3.001 | autotools | ftp.gnu.org | 3 | 🔴 dependent | 1 | ✅ | ✅ |
| [redis](ports/redis/README.md) | Advanced key-value store (server and command-line client) | 8.12.2 | custom | github.com | 5 | 🔴 dependent | 1 | ✅ | ✅ |
| [restbed](ports/restbed/README.md) | C++ framework for building HTTP and HTTPS client and server applications | 5.0.0 | cmake | github.com | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [restic](ports/restic/README.md) | Fast, encrypted and deduplicating backup program | 0.20.0 | custom | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [retroarch](ports/retroarch/README.md) | RetroArch, the libretro frontend for emulators and games | 1.15-git-20230408 | custom | github.com | 5 | 🔴 dependent | 7 | ✅ | ✅ |
| [retropie](ports/retropie/README.md) | RetroPie retro gaming stack: RetroArch, EmulationStation, cores, configs | 0.3 | custom | custom | — | 🟡 build-deps only | — | ✅ | ✅ |
| [rhash](ports/rhash/README.md) | Hash sum and magnet link tool (rhash) and the LibRHash library: CRC32, MD5, SHA-1/2/3, BLAKE2/3, TTH, BTIH and more | 1.4.7 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [riegeli](ports/riegeli/README.md) | File format for storing a sequence of records, typically protocol buffers | 0_git20261218 | custom | github.com | — | 🔴 dependent | 10 | ✅ | ✅ |
| [ripgrep](ports/ripgrep/README.md) | Recursively searches directories for a regex pattern, respecting ignore files (rg) | 16.0.0 | custom | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [rlwrap](ports/rlwrap/README.md) | Line editing and history for any terminal command, with GNU readline | 0.48 | autotools | github.com | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [rocksdb](ports/rocksdb/README.md) | Embeddable, persistent key-value store for fast storage | 11.14.0 | cmake | github.com | 1 | 🔴 dependent | 3 | ✅ | ✅ |
| [ros2-jazzy-control](ports/ros2-jazzy-control/README.md) | ros2_control and ros2_controllers for ROS 2 Jazzy: controller manager, hardware interfaces, standard controllers | 20260128 | custom | custom | — | 🔴 dependent | 7 | ✅ | ✅ |
| [ros2-jazzy-moveit2](ports/ros2-jazzy-moveit2/README.md) | MoveIt 2 for ROS 2 Jazzy (headless core): motion planning (OMPL, Pilz, CHOMP, STOMP), kinematics, collision checking, move_group, Servo | 20260128 | custom | custom | — | 🔴 dependent | 16 | ✅ | ✅ |
| [ros2-jazzy-nav2](ports/ros2-jazzy-nav2/README.md) | Nav2 for ROS 2 Jazzy: navigation servers, planners, controllers, costmaps, BehaviorTree navigator | 20260128 | custom | custom | — | 🔴 dependent | 15 | ✅ | ✅ |
| [ros2-rviz](ports/ros2-rviz/README.md) | RViz 2 for ROS 2 Jazzy: the 3D visualiser, drawn natively on QNX Screen (OGRE on OpenGL ES) | 14.1.24 | custom | custom | — | 🔴 dependent | 7 | ✅ | ✅ |
| [ros2](ports/ros2/README.md) | ROS 2 Jazzy core: robotics middleware, client libraries and tools | jazzy | custom | custom | — | 🔴 dependent | 13 | ✅ | ✅ |
| [rsync](ports/rsync/README.md) | Fast local and remote file copying tool using delta transfer | 3.5.3 | autotools | download.samba.org | — | 🔴 dependent | 6 | ✅ | ✅ |
| [rtklib](ports/rtklib/README.md) | — | 2.5.1 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [rtl-sdr](ports/rtl-sdr/README.md) | Library and tools turning RTL2832 DVB dongles into SDR receivers | 2.0.3 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [rubberband](ports/rubberband/README.md) | Rubber Band: audio time-stretching and pitch-shifting library and command-line tool | 4.0.0 | meson | github.com | 1 | 🔴 dependent | 3 | ✅ | ✅ |
| [ruby](ports/ruby/README.md) | Ruby programming language: interpreter, standard library, extensions and gems | 3.4.13 | autotools | cache.ruby-lang.org | 5 | 🔴 dependent | 6 | ✅ | ✅ |
| [ruckig](ports/ruckig/README.md) | Ruckig: time-optimal, jerk-limited online trajectory generation for robots | 0.19.4 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [ruff](ports/ruff/README.md) | An extremely fast Python linter and code formatter, written in Rust (ruff) | 0.17.8 | custom | github.com | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [rust](ports/rust/README.md) | Rust cross toolchain: rustc and cargo for the host, std for the targets | 1.100.1 | custom | static.rust-lang.org | 1 | 🟢 standalone | — | ✅ | ✅ |
| [ruy](ports/ruy/README.md) | Matrix multiplication library for neural network inference | 0-git-20240321 | cmake | github.com | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [s-tui](ports/s-tui/README.md) | Processor load and temperature graphs in the terminal, with a stress test | 1.5.1 | custom | files.pythonhosted.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [s2n-tls](ports/s2n-tls/README.md) | Small, fast C99 implementation of the TLS/SSL protocols from AWS | 1.7.17 | cmake | github.com | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [samba](ports/samba/README.md) | SMB/CIFS file sharing: client tools, libsmbclient and the smbd/nmbd server | 4.25.4 | custom | download.samba.org | 7 | 🔴 dependent | 7 | ✅ | ✅ |
| [sane-airscan](ports/sane-airscan/README.md) | SANE driver for eSCL (AirScan) and WSD network scanners | 0.99.38 | meson | github.com | 5 | 🔴 dependent | 6 | ✅ | ✅ |
| [sane-backends](ports/sane-backends/README.md) | Scanner access library (SANE API), scanner drivers, scanimage and saned | 1.4.0 | autotools | gitlab.com | 3 | 🔴 dependent | 7 | ✅ | ✅ |
| [sassc](ports/sassc/README.md) | SassC, the command-line Sass (SCSS) to CSS compiler over LibSass | 3.6.2 | autotools | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [scdoc](ports/scdoc/README.md) | Man page generator: scdoc markup to roff | 1.11.3 | custom | git.sr.ht | — | 🟢 standalone | — | ✅ | ✅ |
| [scons](ports/scons/README.md) | Software construction tool with Python build scripts | 4.11.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [screen](ports/screen/README.md) | Terminal multiplexer (GNU Screen) | 5.0.4 | autotools | ftp.gnu.org | 5 | 🔴 dependent | 2 | ✅ | ✅ |
| [sdformat](ports/sdformat/README.md) | SDFormat: parser and object model of the Simulation Description Format (worlds, models, sensors), URDF import, gz-sdf tool | 16.1.0 | cmake | github.com | — | 🔴 dependent | 4 | ✅ | ✅ |
| [sdl2-compat](ports/sdl2-compat/README.md) | SDL2 compatibility layer implemented on top of SDL3 | 2.32.76 | cmake | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [sdl2-image](ports/sdl2-image/README.md) | Image loading library for SDL2 | 2.8.12 | cmake | github.com | — | 🔴 dependent | 4 | ✅ | ✅ |
| [sdl2-mixer](ports/sdl2-mixer/README.md) | Audio mixer library for SDL2 (WAV, FLAC, MP3, Ogg Vorbis, Opus, MIDI) | 2.8.2 | cmake | github.com | — | 🔴 dependent | 4 | ✅ | ✅ |
| [sdl2-net](ports/sdl2-net/README.md) | Portable network library for SDL2 | 2.4.0 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [sdl2-ttf](ports/sdl2-ttf/README.md) | TrueType font rendering library for SDL2 using FreeType and HarfBuzz | 2.24.0 | cmake | github.com | — | 🔴 dependent | 3 | ✅ | ✅ |
| [sdl2](ports/sdl2/README.md) | Simple DirectMedia Layer 2, cross-platform multimedia and input library | 2.32.10 | cmake | github.com | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [sdl3-image](ports/sdl3-image/README.md) | Image loading and saving library for SDL3 | 3.4.10 | cmake | github.com | 1 | 🔴 dependent | 8 | ✅ | ✅ |
| [sdl3-mixer](ports/sdl3-mixer/README.md) | Audio mixer library for SDL3 (WAV, FLAC, MP3, Ogg Vorbis, Opus, WavPack, MIDI) | 3.2.6 | cmake | github.com | — | 🔴 dependent | 4 | ✅ | ✅ |
| [sdl3-net](ports/sdl3-net/README.md) | Portable network library for SDL3 | 3.2.0 | cmake | github.com | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [sdl3-ttf](ports/sdl3-ttf/README.md) | TrueType font rendering library for SDL3 using FreeType and HarfBuzz | 3.2.2 | cmake | github.com | — | 🔴 dependent | 3 | ✅ | ✅ |
| [sdl3](ports/sdl3/README.md) | Simple DirectMedia Layer 3, cross-platform multimedia and input library | 3.4.22 | cmake | github.com | 8 | 🔴 dependent | 10 | ✅ | ✅ |
| [sed](ports/sed/README.md) | GNU sed, the stream editor | 4.10 | autotools | ftp.gnu.org | — | 🟢 standalone | — | ✅ | ✅ |
| [sentencepiece](ports/sentencepiece/README.md) | Unsupervised text tokenizer for neural network-based text generation | 0.2.3 | cmake | github.com | 2 | 🔴 dependent | 2 | ✅ | ✅ |
| [shaderc](ports/shaderc/README.md) | Tools and libraries for Vulkan shader compilation (glslc, libshaderc) | 2026.5 | cmake | github.com | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [shared-mime-info](ports/shared-mime-info/README.md) | Freedesktop.org shared MIME type database and update-mime-database | 2.4 | meson | gitlab.freedesktop.org | — | 🔴 dependent | 2 | ✅ | ✅ |
| [sherpa-onnx](ports/sherpa-onnx/README.md) | Offline speech recognition, synthesis and speaker tools on ONNX Runtime | 2.0.4 | cmake | github.com | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [shfmt](ports/shfmt/README.md) | Shell script parser and formatter | 3.15.0 | custom | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [silkit-adapters-tap](ports/silkit-adapters-tap/README.md) | SIL Kit adapter connecting TAP network devices to SIL Kit Ethernet networks | 1.2.1 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [silkit](ports/silkit/README.md) | Open-source library for connecting software-in-the-loop simulations | 5.0.9 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [simdjson](ports/simdjson/README.md) | SIMD-accelerated JSON parsing library for C++ | 5.6.1 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [simdutf](ports/simdutf/README.md) | Fast SIMD Unicode validation and transcoding library | 9.6.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [skalibs](ports/skalibs/README.md) | Set of general-purpose C programming libraries for skarnet.org software | 2.16.0.0 | custom | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [sleef](ports/sleef/README.md) | SIMD library of vectorized elementary math functions and DFT | 3.9.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [slurp](ports/slurp/README.md) | Selects a screen region in a Wayland compositor and prints its geometry | 1.5.0 | meson | github.com | 2 | 🔴 dependent | 3 | ✅ | ✅ |
| [smartmontools](ports/smartmontools/README.md) | smartctl and smartd: read the SMART health data, attributes and logs of SATA and NVMe disks | 8.0 | autotools | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [snappy](ports/snappy/README.md) | Fast compression and decompression library | 1.3.1 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [soapysdr](ports/soapysdr/README.md) | — | soapy-sdr-0.9.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [socat](ports/socat/README.md) | Multipurpose relay for binary protocols (SOcket CAT) | 1.8.1.3 | autotools | www.dest-unreach.org | 3 | 🔴 dependent | 2 | ✅ | ✅ |
| [soem](ports/soem/README.md) | Simple Open EtherCAT Master library and tools | 2.0.1 | cmake | github.com | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [sophus](ports/sophus/README.md) | C++ Lie groups (SO2, SO3, SE2, SE3, Sim3) for 2D and 3D geometry on Eigen, header-only | 1.24.6 | cmake | github.com | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [sox](ports/sox/README.md) | sox: command line sound converter, player, recorder and effects (SoX_ng) | 14.9.0.2 | autotools | codeberg.org | 2 | 🔴 dependent | 14 | ✅ | ✅ |
| [soxr](ports/soxr/README.md) | SoX Resampler, high quality one-dimensional sample-rate conversion library | 0.1.3 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [spdlog](ports/spdlog/README.md) | Fast C++ logging library | 1.17.0 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [speex](ports/speex/README.md) | Speex speech codec (libspeex) and the speexenc/speexdec Ogg Speex tools | 1.2.1 | autotools | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [speexdsp](ports/speexdsp/README.md) | Speech processing DSP library for the Speex codec | 1.2.1 | autotools | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [spirv-headers](ports/spirv-headers/README.md) | Machine-readable headers and grammar files for the SPIR-V registry | 1.4.370.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [spirv-tools](ports/spirv-tools/README.md) | SPIR-V assembler, disassembler, validator, optimizer and linker | 1.4.370.0 | cmake | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [sqlite-vec](ports/sqlite-vec/README.md) | Vector search SQLite extension: vec0 virtual tables (KNN, metadata, partition keys) and vector SQL functions | 0.1.9 | custom | github.com | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [sqlite](ports/sqlite/README.md) | SQLite embedded SQL database engine and command line shell | 3.51.3 | autotools | www.sqlite.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [sqlite_orm](ports/sqlite_orm/README.md) | Header-only SQLite ORM library for modern C++ | 1.10 | cmake | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [srt](ports/srt/README.md) | SRT (Secure Reliable Transport): low-latency video transport over UDP -- libsrt and srt-live-transmit | 1.5.7 | cmake | github.com | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [sscep](ports/sscep/README.md) | Simple SCEP client for certificate enrollment | 0.10.0 | cmake | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [sshpass](ports/sshpass/README.md) | Noninteractive ssh password auth | 1.10 | autotools | downloads.sourceforge.net | 2 | 🟢 standalone | — | ✅ | ✅ |
| [stable-diffusion.cpp](ports/stable-diffusion.cpp/README.md) | Stable Diffusion and FLUX image generation inference in C/C++ | 0_git20261227 | cmake | github.com | 6 | 🔴 dependent | 1 | ✅ | ✅ |
| [starship](ports/starship/README.md) | Fast, customizable prompt for any shell | 1.28.1 | custom | github.com | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [stress-ng](ports/stress-ng/README.md) | Stress tests for CPU, memory, I/O and the operating system | 0.22.03 | custom | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [stringencoders](ports/stringencoders/README.md) | Fast C string encoders and decoders (base64, base85, URL, JSON, ...) | 3.10.3-git-20180306 | autotools | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [strongswan](ports/strongswan/README.md) | IPsec-based VPN solution | 6.2.0 | autotools | github.com | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [stunnel](ports/stunnel/README.md) | stunnel: TLS tunnel for programs without TLS of their own | 5.83 | autotools | www.stunnel.org | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [sudo](ports/sudo/README.md) | Runs commands with the privileges of another user | 1.9.17p2 | autotools | www.sudo.ws | 4 | 🔴 dependent | 3 | ✅ | ✅ |
| [suitesparse](ports/suitesparse/README.md) | Suite of sparse matrix algorithms and factorization libraries | 7.14.1 | cmake | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [svt-av1](ports/svt-av1/README.md) | Scalable Video Technology AV1 encoder library and tool | 4.3.0 | cmake | gitlab.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [swaybg](ports/swaybg/README.md) | Wallpaper utility for wlroots-based Wayland compositors | 1.2.2 | meson | github.com | 1 | 🔴 dependent | 4 | ✅ | ✅ |
| [swayidle](ports/swayidle/README.md) | Idle management daemon for wlroots Wayland compositors (runs commands on idle and resume) | 1.9.1 | meson | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [swaylock](ports/swaylock/README.md) | Screen locker for wlroots Wayland compositors (ext-session-lock, PAM) | 1.8.6 | meson | github.com | 3 | 🔴 dependent | 6 | ✅ | ✅ |
| [swig](ports/swig/README.md) | Simplified Wrapper and Interface Generator: C/C++ bindings for Python, Perl, Lua, Tcl and more | 4.5.1 | autotools | downloads.sourceforge.net | — | 🔴 dependent | 1 | ✅ | ✅ |
| [sysbench](ports/sysbench/README.md) | Scriptable multi-threaded benchmark tool for CPU, memory, I/O and threads | 1.0.20-git-20250309 | autotools | github.com | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [taglib](ports/taglib/README.md) | Library for reading and editing audio file metadata tags | 2.3.2 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [tahu](ports/tahu/README.md) | — | 1.0.23 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [tar](ports/tar/README.md) | GNU tar archiving utility | 1.35 | autotools | ftp.gnu.org | 2 | 🔴 dependent | 1 | ✅ | ✅ |
| [tcl](ports/tcl/README.md) | Tcl scripting language: tclsh, the embeddable libtcl and the bundled packages | 8.6.17 | autotools | downloads.sourceforge.net | — | 🔴 dependent | 1 | ✅ | ✅ |
| [tcpdump](ports/tcpdump/README.md) | A tool for network monitoring and data acquisition | 4.99.7 | autotools | www.tcpdump.org | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [tcpreplay](ports/tcpreplay/README.md) | tcpreplay: edit and replay captured network traffic | 4.6.4 | autotools | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [tdb](ports/tdb/README.md) | Samba's trivial database: a small multi-process key/value store | 1.4.16 | custom | download.samba.org | 1 | 🟢 standalone | — | ✅ | ✅ |
| [tensorflow-lite](ports/tensorflow-lite/README.md) | TensorFlow Lite C/C++ runtime for machine learning inference | 2.22.1 | custom | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [tesseract-data-eng](ports/tesseract-data-eng/README.md) | English trained model (tessdata_fast) for Tesseract OCR | 4.1.0 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [tesseract](ports/tesseract/README.md) | Tesseract OCR engine (libtesseract and the tesseract program) | 5.5.6 | cmake | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [texinfo](ports/texinfo/README.md) | GNU documentation system: makeinfo/texi2any, the info reader, install-info, texindex | 7.3 | autotools | ftp.gnu.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [tftp-hpa](ports/tftp-hpa/README.md) | TFTP client and server | 7.2 | custom | git.kernel.org | 2 | 🔴 dependent | 2 | ✅ | ✅ |
| [thonny](ports/thonny/README.md) | Python IDE for beginners (tkinter) | 5.0.1 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [thorvg](ports/thorvg/README.md) | Lightweight library for rendering vector graphics, SVG and Lottie | 1.2.0 | meson | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [thrift](ports/thrift/README.md) | Cross-language RPC and serialization framework: C++ library and compiler | 0.25.0 | cmake | github.com | — | 🔴 dependent | 3 | ✅ | ✅ |
| [thunar](ports/thunar/README.md) | Thunar, the Xfce file manager, and its extension library | 4.20.11 | autotools | archive.xfce.org | — | 🔴 dependent | 20 | ✅ | ✅ |
| [tig](ports/tig/README.md) | Text-mode browser for Git repositories | 2.6.1 | custom | github.com | — | 🔴 dependent | 4 | ✅ | ✅ |
| [time](ports/time/README.md) | GNU time: runs a program and reports the resources it used | 1.10 | autotools | ftp.gnu.org | — | 🟢 standalone | — | ✅ | ✅ |
| [tinymembench](ports/tinymembench/README.md) | Memory bandwidth and latency benchmark | 0.4 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [tinyxml](ports/tinyxml/README.md) | Simple, small, C++ XML parser (the original TinyXML) | 2.6.2 | custom | downloads.sourceforge.net | 2 | 🟢 standalone | — | ✅ | ✅ |
| [tinyxml2](ports/tinyxml2/README.md) | Small C++ XML parser | 11.0.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [tk](ports/tk/README.md) | Tk graphical toolkit for Tcl: wish and libtk (X11) | 8.6.17 | autotools | downloads.sourceforge.net | — | 🔴 dependent | 5 | ✅ | ✅ |
| [tl-expected](ports/tl-expected/README.md) | Header-only C++ implementation of std::expected with monadic extensions | 1.3.1 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [tllist](ports/tllist/README.md) | Typed linked list C header library | 1.1.0 | meson | codeberg.org | — | 🟢 standalone | — | ✅ | ✅ |
| [tmux](ports/tmux/README.md) | Terminal multiplexer | 3.8a | autotools | github.com | 3 | 🔴 dependent | 2 | ✅ | ✅ |
| [tokei](ports/tokei/README.md) | Counts lines of code, comments and blanks by language | 15.0.0 | custom | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [tomlplusplus](ports/tomlplusplus/README.md) | Header-only TOML configuration file parser and serializer for C++17 | 3.5.3 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [toybox](ports/toybox/README.md) | Many common Linux command line utilities in a single BSD-licensed binary | 0.8.15 | custom | landley.net | 6 | 🟢 standalone | — | ✅ | ✅ |
| [tree-sitter-bash](ports/tree-sitter-bash/README.md) | Bash grammar for tree-sitter | 0.25.1 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [tree-sitter-c](ports/tree-sitter-c/README.md) | C grammar for tree-sitter | 0.24.2 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [tree-sitter-cmake](ports/tree-sitter-cmake/README.md) | CMake grammar for tree-sitter | 0.7.7 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [tree-sitter-cpp](ports/tree-sitter-cpp/README.md) | tree-sitter grammar for C++ (parser library for editors and code tools) | 0.23.4 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [tree-sitter-lua](ports/tree-sitter-lua/README.md) | Lua grammar for tree-sitter | 0.5.0 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [tree-sitter-make](ports/tree-sitter-make/README.md) | Makefile grammar for tree-sitter | 1.1.1 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [tree-sitter-markdown](ports/tree-sitter-markdown/README.md) | Markdown and inline Markdown grammars for tree-sitter | 0.5.4 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [tree-sitter-python](ports/tree-sitter-python/README.md) | Python grammar for tree-sitter | 0.25.0 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [tree-sitter-query](ports/tree-sitter-query/README.md) | Tree-sitter query file grammar for tree-sitter | 0.8.0 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [tree-sitter-vim](ports/tree-sitter-vim/README.md) | Vimscript grammar for tree-sitter | 0.8.1 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [tree-sitter-vimdoc](ports/tree-sitter-vimdoc/README.md) | Vim help file grammar for tree-sitter | 4.3.0 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [tree-sitter](ports/tree-sitter/README.md) | Incremental parsing library for programming tools | 0.27.3 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [tree](ports/tree/README.md) | Displays directory contents as an indented tree | 2.3.2 | custom | gitlab.com | — | 🟢 standalone | — | ✅ | ✅ |
| [trompeloeil](ports/trompeloeil/README.md) | Header-only C++14 mocking framework | 50 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [tsl-robin-map](ports/tsl-robin-map/README.md) | tsl::robin_map and tsl::robin_set: fast C++ hash map and set with robin hood hashing, header-only | 1.4.1 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [ttyplot](ports/ttyplot/README.md) | Real-time graph in the terminal of numbers read from standard input | 1.9.1 | custom | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [tumbler](ports/tumbler/README.md) | D-Bus thumbnailing service for Xfce applications | 4.20.2 | autotools | archive.xfce.org | — | 🔴 dependent | 14 | ✅ | ✅ |
| [tzdata](ports/tzdata/README.md) | IANA time zone database (zoneinfo TZif files) with zic and zdump | 2026f | custom | data.iana.org | — | 🟢 standalone | — | ✅ | ✅ |
| [uchardet](ports/uchardet/README.md) | uchardet: character encoding detection library and command-line tool (Mozilla's universal charset detector) | 0.0.8 | cmake | gitlab.freedesktop.org | — | 🟢 standalone | — | ✅ | ✅ |
| [unbound](ports/unbound/README.md) | Validating, recursive and caching DNS resolver and library | 1.26.3 | autotools | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [unibilium](ports/unibilium/README.md) | Basic terminfo library for reading terminfo files and format strings | 2.1.4 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [unifdef](ports/unifdef/README.md) | Removes preprocessor conditionals from C/C++ source for given symbols | 2.12 | custom | dotat.at | — | 🟢 standalone | — | ✅ | ✅ |
| [unity](ports/unity/README.md) | Unit testing framework for C, small enough for embedded targets (ThrowTheSwitch) | 2.7.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [unzip](ports/unzip/README.md) | Info-ZIP UnZip: lists, tests and extracts .zip archives (unzip, zipinfo, funzip, unzipsfx, zipgrep) | 6.0 | custom | downloads.sourceforge.net | 1 | 🟢 standalone | — | ✅ | ✅ |
| [up-core-api](ports/up-core-api/README.md) | uProtocol data model and core service APIs (protobuf, compiled for C++) | 1.6.0-alpha.7 | cmake | github.com | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [up-cpp](ports/up-cpp/README.md) | Eclipse uProtocol C++ library: data model and communication APIs | 1.0.1 | cmake | github.com | 1 | 🔴 dependent | 3 | ✅ | ✅ |
| [up-transport-zenoh-cpp](ports/up-transport-zenoh-cpp/README.md) | uProtocol transport over Eclipse Zenoh for up-cpp (zenoh-cpp on zenoh-c) | 1.0.0-git-20250319 | cmake | github.com | 2 | 🔴 dependent | 7 | ✅ | ✅ |
| [urdfdom](ports/urdfdom/README.md) | Unified Robot Description Format (URDF) parser | 6.0.2 | cmake | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [urdfdom_headers](ports/urdfdom_headers/README.md) | Header-only C++ data structures for the Unified Robot Description Format | 3.0.1 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [uriparser](ports/uriparser/README.md) | Strictly RFC 3986 compliant URI parsing and handling library | 1.0.3 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [urw-base35-fonts](ports/urw-base35-fonts/README.md) | URW++ base 35 PostScript standard fonts (OpenType) with fontconfig aliases | 20200910 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [usbmuxd](ports/usbmuxd/README.md) | — | 1.1.1 | autotools | github.com | 3 | 🔴 dependent | 3 | ✅ | ✅ |
| [usbutils](ports/usbutils/README.md) | lsusb and usbhid-dump: list USB devices and decode their descriptors | 020 | meson | github.com | 4 | 🔴 dependent | 2 | ✅ | ✅ |
| [usrsctp](ports/usrsctp/README.md) | usrsctp: SCTP in user space (UDP encapsulation, raw IP, or packets handed to the application as for WebRTC data channels) -- libusrsctp | 0.9.5.0 | meson | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [utf8proc](ports/utf8proc/README.md) | C library for Unicode normalization, case-folding and UTF-8 processing | 2.12.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [uthash](ports/uthash/README.md) | Hash tables, lists, dynamic arrays, strings, stacks and ring buffers for C structures, as headers | 2.4.0 | custom | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [util-macros](ports/util-macros/README.md) | X.Org autoconf macros (xorg-macros.m4) | 1.20.2 | autotools | www.x.org | — | 🟢 standalone | — | ✅ | ✅ |
| [uvgrtp](ports/uvgrtp/README.md) | Open-source RTP library written in C++ (Ultra Video Group) | 4.0.2 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [uxplay](ports/uxplay/README.md) | — | 1.73.7 | cmake | github.com | 1 | 🔴 dependent | 12 | ✅ | ✅ |
| [vala](ports/vala/README.md) | Vala compiler (valac), translating Vala to C over GLib/GObject | 0.56.19 | autotools | download.gnome.org | — | 🔴 dependent | 2 | ✅ | ✅ |
| [valkey](ports/valkey/README.md) | High-performance key/value data store forked from Redis (server, client, benchmark) | 9.2.2 | custom | github.com | 10 | 🔴 dependent | 1 | ✅ | ✅ |
| [vcstool](ports/vcstool/README.md) | Command-line tool for working with many version-controlled repositories | 0.3.0 | custom | files.pythonhosted.org | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [vidstab](ports/vidstab/README.md) | Video stabilization library for FFmpeg and Transcode | 1.1.2 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [vim](ports/vim/README.md) | Vi IMproved, a highly configurable text editor | 9.2.1646 | autotools | github.com | — | 🔴 dependent | 12 | ✅ | ✅ |
| [virtualgl](ports/virtualgl/README.md) | VirtualGL client (vglclient) for displaying remotely rendered OpenGL | 3.1.5 | cmake | github.com | 2 | 🔴 dependent | 3 | ✅ | ✅ |
| [vlc](ports/vlc/README.md) | VLC media player and libvlc multimedia engine | 3.0.24 | custom | code.videolan.org | 48 | 🔴 dependent | 4 | ✅ | ✅ |
| [vsomeip](ports/vsomeip/README.md) | COVESA SOME/IP protocol stack for automotive communication | 3.8.0 | cmake | github.com | 5 | 🔴 dependent | 1 | ✅ | ✅ |
| [vte](ports/vte/README.md) | Virtual terminal widget library for GTK | 0.78.7 | meson | download.gnome.org | 5 | 🔴 dependent | 14 | ✅ | ✅ |
| [vulkan-tools](ports/vulkan-tools/README.md) | Vulkan utilities: vulkaninfo, the vkcube demos and a mock driver | 1.4.370.0 | cmake | github.com | 3 | 🟢 standalone | — | ✅ | ✅ |
| [vulkanscenegraph](ports/vulkanscenegraph/README.md) | Vulkan scene graph library for real-time 3D graphics, in C++ | 1.1.18 | cmake | github.com | 1 | 🔴 dependent | 2 | ✅ | ✅ |
| [w3m](ports/w3m/README.md) | w3m: text-mode web browser and pager | 0.5.3+git20230121 | autotools | github.com | 1 | 🔴 dependent | 4 | ✅ | ✅ |
| [wakaama](ports/wakaama/README.md) | — | 20260526 | custom | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [wavpack](ports/wavpack/README.md) | WavPack lossless/hybrid audio codec (libwavpack) and the wavpack/wvunpack/wvgain/wvtag tools | 5.9.0 | cmake | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [wayland-protocols](ports/wayland-protocols/README.md) | Extension protocol definitions for Wayland (XML files) | 1.50 | meson | gitlab.freedesktop.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [wayland](ports/wayland/README.md) | Wayland display protocol client and server libraries | 1.26.0 | meson | gitlab.freedesktop.org | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [wayvnc](ports/wayvnc/README.md) | VNC server for wlroots-based Wayland compositors (labwc, sway) | 0.10.2 | meson | github.com | 2 | 🔴 dependent | 6 | ✅ | ✅ |
| [webkitgtk](ports/webkitgtk/README.md) | WebKitGTK web content engine for GTK applications | 2.54.6 | cmake | webkitgtk.org | 11 | 🔴 dependent | 31 | ✅ | ✅ |
| [webp-pixbuf-loader](ports/webp-pixbuf-loader/README.md) | WebP image loader for gdk-pixbuf (stills and animations, read and save) | 0.2.7 | meson | github.com | — | 🔴 dependent | 3 | ✅ | ✅ |
| [webrtc-screencast](ports/webrtc-screencast/README.md) | Watch the desktop in a web browser over WebRTC (view only) | 1.1 | custom | custom | — | 🔴 dependent | 2 | ✅ | ✅ |
| [webrtc](ports/webrtc/README.md) | WebRTC native C++ library for real-time audio, video and data | m132-afaf497 | custom | webrtc.googlesource.com | — | 🟢 standalone | — | ✅ | ✅ |
| [weston](ports/weston/README.md) | Weston, the reference Wayland compositor | 13.0.3 | — | gitlab.freedesktop.org | — | ⛔ blocked | — | — | — |
| [wget](ports/wget/README.md) | GNU Wget, non-interactive HTTP, HTTPS and FTP downloader | 1.25.0 | autotools | ftp.gnu.org | 1 | 🔴 dependent | 7 | ✅ | ✅ |
| [which](ports/which/README.md) | GNU which: shows the full path of commands | 2.26 | autotools | ftp.gnu.org | — | 🟢 standalone | — | ✅ | ✅ |
| [whisper.cpp](ports/whisper.cpp/README.md) | OpenAI Whisper speech recognition inference in C/C++ | 1.9.6 | cmake | github.com | 6 | 🟢 standalone | — | ✅ | ✅ |
| [wireshark](ports/wireshark/README.md) | Wireshark command line tools: tshark, dumpcap, editcap, mergecap, capinfos, text2pcap and the dissector libraries | 5.0.1 | cmake | www.wireshark.org | 4 | 🔴 dependent | 18 | ✅ | ✅ |
| [wl-clipboard](ports/wl-clipboard/README.md) | Command-line copy and paste for Wayland (wl-copy, wl-paste) | 2.3.0 | meson | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [wlr-protocols](ports/wlr-protocols/README.md) | Wayland protocol extensions from wlroots (XML files) | 0-git-20250702 | custom | gitlab.freedesktop.org | — | 🟢 standalone | — | ✅ | ✅ |
| [wlr-randr](ports/wlr-randr/README.md) | Lists and configures the outputs of wlroots Wayland compositors (xrandr counterpart) | 0.5.0 | meson | gitlab.freedesktop.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [wlroots](ports/wlroots/README.md) | Modular library for building Wayland compositors | 0.20.3 | meson | gitlab.freedesktop.org | 1 | 🔴 dependent | 4 | ✅ | ✅ |
| [woff2](ports/woff2/README.md) | Library and tools for WOFF2 font compression and decompression | 1.0.3 | cmake | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [wolfssl](ports/wolfssl/README.md) | Lightweight embedded SSL/TLS library in C | 5.7.6 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [wv](ports/wv/README.md) | Library and converters for Microsoft Word 97-2003 (.doc) documents | 1.2.9 | autotools | deb.debian.org | 2 | 🔴 dependent | 6 | ✅ | ✅ |
| [wvkbd](ports/wvkbd/README.md) | On-screen keyboard for wlroots compositors (labwc): layer-shell panel, virtual keyboard | 0.21.1 | custom | github.com | — | 🔴 dependent | 7 | ✅ | ✅ |
| [x264](ports/x264/README.md) | H.264/MPEG-4 AVC video encoder library | stable | custom | code.videolan.org | 1 | 🟢 standalone | — | ✅ | ✅ |
| [x265](ports/x265/README.md) | H.265/HEVC video encoder library | 4.2 | cmake | bitbucket.org | 1 | 🟢 standalone | — | ✅ | ✅ |
| [xarchiver](ports/xarchiver/README.md) | GTK 3 archive manager: a front end for tar, 7-Zip, zip, xz and other archivers | 0.5.4.27 | autotools | github.com | 3 | 🔴 dependent | 9 | ✅ | ✅ |
| [xcb-imdkit](ports/xcb-imdkit/README.md) | XIM (X Input Method) protocol library on XCB, server and client side; used by fcitx5 | 1.0.11 | cmake | github.com | — | 🔴 dependent | 2 | ✅ | ✅ |
| [xcb-proto](ports/xcb-proto/README.md) | XML-XCB protocol descriptions used to generate libxcb | 1.17.0 | autotools | gitlab.freedesktop.org | — | 🟢 standalone | — | ✅ | ✅ |
| [xcb-util-keysyms](ports/xcb-util-keysyms/README.md) | XCB utility library for X11 keysyms: keyboard mapping table, key code and keysym lookups | 0.4.1 | autotools | xorg.freedesktop.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [xcb-util-wm](ports/xcb-util-wm/README.md) | XCB utility libraries for window managers and their clients: ICCCM properties and EWMH hints | 0.4.2 | autotools | xorg.freedesktop.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [xcb-util](ports/xcb-util/README.md) | XCB utility libraries: atom cache, events and convenience functions | 0.4.1 | autotools | xorg.freedesktop.org | — | 🔴 dependent | 1 | ✅ | ✅ |
| [xdg-desktop-portal-gtk](ports/xdg-desktop-portal-gtk/README.md) | GTK 3 backend for xdg-desktop-portal: file chooser, app chooser, print, notification and settings | 1.15.3 | meson | github.com | — | 🔴 dependent | 5 | ✅ | ✅ |
| [xdg-desktop-portal](ports/xdg-desktop-portal/README.md) | D-Bus portal frontend: file chooser, open-uri, settings, notifications and more for sandboxed and host apps | 1.22.2 | meson | github.com | 5 | 🔴 dependent | 6 | ✅ | ✅ |
| [xdg-user-dirs](ports/xdg-user-dirs/README.md) | Well-known user directories (Desktop, Downloads, Documents, ...): xdg-user-dirs-update and xdg-user-dir | 0.20 | meson | gitlab.freedesktop.org | 2 | 🔴 dependent | 2 | ✅ | ✅ |
| [xdg-utils](ports/xdg-utils/README.md) | Desktop integration scripts such as xdg-open | 1.2.1 | autotools | gitlab.freedesktop.org | 2 | 🟢 standalone | — | ✅ | ✅ |
| [xfce4-alsa-plugin](ports/xfce4-alsa-plugin/README.md) | Xfce panel plugin: ALSA volume control (scroll to change, click for a slider, mute) | 0.4.0 | meson | github.com | 2 | 🔴 dependent | 4 | ✅ | ✅ |
| [xfce4-appfinder](ports/xfce4-appfinder/README.md) | Xfce application finder and launcher | 4.20.0 | autotools | archive.xfce.org | — | 🔴 dependent | 8 | ✅ | ✅ |
| [xfce4-cpugraph-plugin](ports/xfce4-cpugraph-plugin/README.md) | Xfce panel plugin: CPU load graph and per-processor bars | 1.3.1 | meson | archive.xfce.org | 2 | 🔴 dependent | 8 | ✅ | ✅ |
| [xfce4-dev-tools](ports/xfce4-dev-tools/README.md) | Xfce build tools: XDT autoconf macros, xdt-autogen, xdt-csource | 4.21.4 | meson | archive.xfce.org | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [xfce4-genmon-plugin](ports/xfce4-genmon-plugin/README.md) | Xfce panel plugin showing the output of a command or script, run periodically | 4.3.1 | meson | archive.xfce.org | — | 🔴 dependent | 7 | ✅ | ✅ |
| [xfce4-notifyd](ports/xfce4-notifyd/README.md) | Xfce notification daemon (org.freedesktop.Notifications), log, settings and panel plugin | 0.9.7 | meson | archive.xfce.org | — | 🔴 dependent | 14 | ✅ | ✅ |
| [xfce4-panel](ports/xfce4-panel/README.md) | Xfce panel with launchers, menus and workspace switcher | 4.20.9 | autotools | archive.xfce.org | — | 🔴 dependent | 15 | ✅ | ✅ |
| [xfce4-screenshooter](ports/xfce4-screenshooter/README.md) | Xfce screenshot tool: screen, window or region, to a file or the clipboard; also a panel plugin | 1.11.4 | meson | archive.xfce.org | 2 | 🔴 dependent | 12 | ✅ | ✅ |
| [xfce4-session](ports/xfce4-session/README.md) | Xfce session manager | 4.20.5 | autotools | archive.xfce.org | 3 | 🔴 dependent | 14 | ✅ | ✅ |
| [xfce4-settings](ports/xfce4-settings/README.md) | Xfce settings daemon, manager and editor | 4.20.5 | autotools | archive.xfce.org | — | 🔴 dependent | 14 | ✅ | ✅ |
| [xfce4-taskmanager](ports/xfce4-taskmanager/README.md) | Xfce task manager: processes with CPU and memory use, end/kill/renice, CPU and memory graphs | 1.6.1 | meson | archive.xfce.org | 1 | 🔴 dependent | 7 | ✅ | ✅ |
| [xfce4-terminal](ports/xfce4-terminal/README.md) | Xfce terminal emulator | 1.1.5 | meson | archive.xfce.org | 2 | 🔴 dependent | 13 | ✅ | ✅ |
| [xfconf](ports/xfconf/README.md) | Hierarchical configuration storage system for Xfce | 4.20.0 | autotools | archive.xfce.org | 2 | 🔴 dependent | 3 | ✅ | ✅ |
| [xfdesktop](ports/xfdesktop/README.md) | Xfce desktop manager: background, desktop icons, applications menu and window list | 4.20.3 | meson | archive.xfce.org | 1 | 🔴 dependent | 16 | ✅ | ✅ |
| [xkbcomp](ports/xkbcomp/README.md) | XKB keymap compiler | 1.5.0 | meson | xorg.freedesktop.org | — | 🔴 dependent | 2 | ✅ | ✅ |
| [xkeyboard-config](ports/xkeyboard-config/README.md) | XKB keyboard configuration data: rules, layouts, symbols | 2.49 | meson | gitlab.freedesktop.org | — | 🟢 standalone | — | ✅ | ✅ |
| [xmlada](ports/xmlada/README.md) | XML/Ada: Unicode, SAX, DOM and XML Schema for Ada | 26.0.0 | custom | github.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [xmlto](ports/xmlto/README.md) | Tool for converting DocBook XML files to man pages, HTML and other formats | 0.0.29 | autotools | pagure.io | 2 | 🟢 standalone | — | ✅ | ✅ |
| [xnnpack](ports/xnnpack/README.md) | Optimized neural network inference operators for ARM and x86 | 0-git-20260909 | cmake | github.com | 1 | 🔴 dependent | 1 | ✅ | ✅ |
| [xorgproto](ports/xorgproto/README.md) | X Window System core and extension protocol headers | 2026.2 | meson | gitlab.freedesktop.org | — | 🟢 standalone | — | ✅ | ✅ |
| [xsimd](ports/xsimd/README.md) | Header-only C++ wrappers for SIMD intrinsics and vectorised math | 14.3.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [xsltproc](ports/xsltproc/README.md) | Command-line XSLT processor from libxslt | 1.1.45 | cmake | gitlab.gnome.org | — | 🔴 dependent | 2 | ✅ | ✅ |
| [xtensor](ports/xtensor/README.md) | Header-only C++ multi-dimensional arrays with NumPy-style broadcasting | 0.28.0 | cmake | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [xterm](ports/xterm/README.md) | Terminal emulator for the X Window System | 415 | autotools | invisible-island.net | 1 | 🔴 dependent | 12 | ✅ | ✅ |
| [xtl](ports/xtl/README.md) | Basic tools, containers and algorithms for C++ (header-only, xtensor) | 0.8.2 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [xtrans](ports/xtrans/README.md) | Header-only X network transport layer code shared by X libraries | 1.6.0 | autotools | gitlab.freedesktop.org | — | 🟢 standalone | — | ✅ | ✅ |
| [xvidcore](ports/xvidcore/README.md) | Xvid MPEG-4 Part 2 video codec library | 1.3.7 | custom | downloads.xvid.com | — | 🟢 standalone | — | ✅ | ✅ |
| [xwayland](ports/xwayland/README.md) | X server running as a Wayland client (Xwayland) | 26.1.0 | meson | gitlab.freedesktop.org | 5 | 🔴 dependent | 6 | ✅ | ✅ |
| [xxhash](ports/xxhash/README.md) | Fast non-cryptographic hash algorithm library | 0.8.4 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [xz](ports/xz/README.md) | XZ Utils, LZMA compression library and tools | 5.8.5 | cmake | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [yaml-cpp](ports/yaml-cpp/README.md) | YAML parser and emitter for C++ | 0.9.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [yara](ports/yara/README.md) | Pattern-matching rule engine for classifying files and memory buffers (libyara, yara, yarac) | 4.6.0 | autotools | github.com | 1 | 🔴 dependent | 3 | ✅ | ✅ |
| [yq](ports/yq/README.md) | Command-line processor for YAML, JSON, XML, CSV and properties files | 4.55.1 | custom | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [yt-dlp](ports/yt-dlp/README.md) | Download or stream video and audio from YouTube and other sites | 2026.12.12 | custom | files.pythonhosted.org | — | 🟡 build-deps only | — | ✅ | ✅ |
| [yubico-c-client](ports/yubico-c-client/README.md) | YubiKey one-time password validation client library (libykclient) | 2.15 | autotools | developers.yubico.com | — | 🔴 dependent | 1 | ✅ | ✅ |
| [z3](ports/z3/README.md) | SMT solver (theorem prover) library and command-line tool | 5.5.0 | cmake | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [zenity](ports/zenity/README.md) | Dialog boxes for shell scripts (GTK 4): messages, entries, lists, forms, progress | 4.2.2 | meson | download.gnome.org | — | 🔴 dependent | 5 | ✅ | ✅ |
| [zenoh-c](ports/zenoh-c/README.md) | C bindings for Eclipse Zenoh pub/sub, storage and query protocol | 1.10.2 | custom | github.com | 1 | 🟡 build-deps only | — | ✅ | ✅ |
| [zenoh-cpp](ports/zenoh-cpp/README.md) | C++ bindings for Eclipse Zenoh (header-only, over zenoh-c or zenoh-pico) | 1.10.2 | cmake | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [zenoh-pico](ports/zenoh-pico/README.md) | Eclipse Zenoh pub/sub, store/query and compute protocol for microcontrollers | 1.10.2 | cmake | github.com | 2 | 🟢 standalone | — | ✅ | ✅ |
| [zenoh-router](ports/zenoh-router/README.md) | zenohd, the Eclipse Zenoh router (pub/sub, queries, liveliness across TCP/UDP/QUIC/TLS/WS) | 1.10.2 | custom | github.com | 2 | 🟡 build-deps only | — | ✅ | ✅ |
| [zerotier-one](ports/zerotier-one/README.md) | ZeroTier network virtualization service | 1.16.2 | custom | github.com | 3 | 🟢 standalone | — | ✅ | ✅ |
| [zimg](ports/zimg/README.md) | Library for image scaling, colorspace conversion and dithering | 3.0.6 | autotools | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |
| [zip](ports/zip/README.md) | Info-ZIP zip: creates and updates .zip archives (zip, zipnote, zipsplit, zipcloak) | 3.0 | custom | downloads.sourceforge.net | — | 🟢 standalone | — | ✅ | ✅ |
| [zlib-ng](ports/zlib-ng/README.md) | zlib data compression library for next generation systems, native API | 2.3.3 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [zlib](ports/zlib/README.md) | General purpose data compression library | 1.4 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [zoxide](ports/zoxide/README.md) | cd command that learns the directories you use | 0.11.0 | custom | github.com | — | 🟡 build-deps only | — | ✅ | ✅ |
| [zserio](ports/zserio/README.md) | C++ runtime library of zserio, a serialization framework for binary data | 2.20.1 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [zsh](ports/zsh/README.md) | Z shell | 5.9.2 | autotools | downloads.sourceforge.net | 3 | 🔴 dependent | 2 | ✅ | ✅ |
| [zstd](ports/zstd/README.md) | Fast real-time lossless compression library (Zstandard) | 1.6.0 | cmake | github.com | — | 🟢 standalone | — | ✅ | ✅ |
| [zxing-cpp](ports/zxing-cpp/README.md) | Barcode and QR code reading and writing library (C++20, C API) | 3.2.3 | cmake | github.com | 1 | 🟢 standalone | — | ✅ | ✅ |

