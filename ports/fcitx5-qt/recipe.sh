# fcitx5-qt: fcitx5's input method plugin for Qt 6 (QT_IM_MODULE=fcitx) with
# the libraries it is built on (libFcitx5Qt6DBusAddons, the Qt client of
# fcitx5's D-Bus front end; libFcitx5Qt6WidgetsAddons, widgets for add-on
# configuration) and the wrapper that shows an add-on's Qt configuration
# window (fcitx5-qt6-gui-wrapper, with the quick phrase editor). With the
# plugin a Qt program talks to fcitx5 itself and draws the candidate window
# in its own process; without it a Qt program on Wayland reaches fcitx5
# through the compositor (text-input-v3).
VERSION=5.1.17; GIT=https://github.com/fcitx/fcitx5-qt.git; REF=5.1.17
# qt6-wayland: the candidate window is placed through Qt Wayland's client
# library (ENABLE_QT6_WAYLAND_WORKAROUND, on by default). fcitx5: libFcitx5Utils
# and its CMake macros. extra-cmake-modules: build time only.
DEPS="qt6 qt6-wayland wayland fcitx5 libxkbcommon gettext extra-cmake-modules"
BUILDSYS=cmake
# The Qt version ports/qt6 builds: its host tools (moc, uic, rcc,
# qdbusxml2cpp) are in hosttools/qt6-<version>.
_QT_VER=$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/qt6/recipe.sh")
CMAKE_ARGS_EXTRA=(
  # Qt 6 only: there is no Qt 4 or Qt 5 here.
  -DENABLE_QT4=OFF -DENABLE_QT5=OFF -DENABLE_QT6=ON
  # The X11 part is for Qt's xcb platform plugin, which ports/qt6 does not
  # build (-no-xcb): Qt programs here run on Wayland or on QNX Screen.
  -DENABLE_X11=OFF
  # The plugin directory is asked from qmake -- in a cross build the host
  # Qt's qmake, which answers with the host Qt's own directory. The target's:
  -DCMAKE_INSTALL_QT6PLUGINDIR=$PREFIX/plugins
  # The host tools, as scripts/lib/qt6-module.sh names them.
  -DQT_HOST_PATH=$WS/hosttools/qt6-$_QT_VER -DQT_HOST_PATH_CMAKE_DIR=$WS/hosttools/qt6-$_QT_VER/lib/cmake )
