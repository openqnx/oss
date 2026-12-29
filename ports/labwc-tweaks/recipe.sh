# labwc-tweaks: a Qt 6 settings dialog for the labwc Wayland compositor. It
# edits ~/.config/labwc/rc.xml and environment (theme, corner radius, icon and
# cursor theme, focus and placement behaviour, mouse and keyboard layout,
# key and mouse bindings, workspaces, window switcher, window rules) and asks
# the running labwc to reload them ("labwc -r").
VERSION=0.3.0; GIT=https://github.com/labwc/labwc-tweaks.git; REF=0.3.0
# glib: string and file helpers (it brings libintl, gettext). libxml2: reads
# and writes rc.xml.
DEPS="qt6 glib libxml2 gettext"
# labwc: what it configures and reloads. The theme and icon lists are read
# from share/themes and share/icons.
RUNTIME_DEPS="labwc hicolor-icon-theme adwaita-icon-theme"
QT_VER=$(sed -n 's/^VERSION=\([^;]*\).*/\1/p' "$WS/ports/qt6/recipe.sh")
# QT_HOST_PATH: the translations are compiled by the build machine's lrelease
# (Qt6LinguistTools is a host-side package; the staged Qt is the target's).
CMAKE_ARGS_EXTRA=(
  -DQT_HOST_PATH="$WS/hosttools/qt6-$QT_VER"
  -DQT_HOST_PATH_CMAKE_DIR="$WS/hosttools/qt6-$QT_VER/lib/cmake"
)
