# xcb-imdkit: the XIM protocol (X Input Method) on XCB -- the server side that
# fcitx5's XIM front end is built on (X11 programs that type through XIM find
# the input method with XMODIFIERS=@im=fcitx), and a client side. The text
# conversions (compound text <-> UTF-8) come from Xlib's sources, inside it.
VERSION=1.0.11; GIT=https://github.com/fcitx/xcb-imdkit.git; REF=1.0.11
# extra-cmake-modules: build time only (find_package(ECM): FindXCB, ECMSetupVersion).
DEPS="libxcb xcb-util xcb-util-keysyms extra-cmake-modules"
BUILDSYS=cmake
# Its tests are build-tree programs (two of them need an X server); the hash
# table header is the copy in the source (uthash is not a component here).
CMAKE_ARGS_EXTRA=( -DENABLE_TEST=OFF -DUSE_SYSTEM_UTHASH=OFF )
