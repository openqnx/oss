# watchfiles: file change notification -- watch(), awatch(), run_process()
# and arun_process() (restart a process on changes), filters, and the
# watchfiles command. Built on the Rust notify crate as a PyO3 extension
# (watchfiles._rust_notify, abi3) with maturin for the QNX target
# (scripts/lib/pyrust.sh). Used by uvicorn's --reload and by FastMCP.
# notify has no native backend for QNX (inotify, kqueue, FSEvents and
# ReadDirectoryChangesW are other systems'): its recommended watcher there
# is a PollWatcher with a 30 s default interval, so patch 0001 makes
# watchfiles force polling on QNX, at poll_delay_ms (300 ms by default).
VERSION=1.3.0
TARBALL=https://files.pythonhosted.org/packages/b3/68/e6aa0b77d217b31f8f486ec0cdfe5e00e6e38dc0be657e7d85819b9faf0a/watchfiles-1.3.0.tar.gz
SHA256=99aee4a07847c06820765fd7b1b49ceac4f3f711ccb7d104655a33231de1c207
DEPS="python3 python3-maturin rust"
RUNTIME_DEPS="python3 python3-anyio"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc held at 0.2.191 (the lock has 0.2.169), target-lexicon at 0.13.6
# with crate-patches/ (the lock has 0.13.5; see scripts/lib/pyrust.sh).
# filetime: the lock's 0.2.24 sets file times on nto with futimes/lutimes,
# which libc has not for nto; 0.2.30 uses utimensat there, which libc
# has (0.2.30 says "nto": qnx_rust_widen_nto adds "qnx"). notify 8.0 compiles neither mio nor inotify for nto.
PYRUST_CRATES="libc|0.2.191|- target-lexicon|0.13.6|8c447be3a2abfa84b2d91680c56600bd6b2873866de27b36ec911be705e291da filetime|0.2.30|-"
do_fetch() { qnx_py_fetch_sdist; }
do_patch() { qnx_pyrust_crates "$SRCROOT"; }
do_configure() { qnx_py_venv; }
do_build() { qnx_maturin_wheel; }
# Its console script is written as a launcher in bin/ (qnx_py_scripts).
do_install() { qnx_py_install && qnx_py_scripts "$B"/wheel/*.whl; }
