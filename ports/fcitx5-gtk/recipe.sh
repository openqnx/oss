# fcitx5-gtk: fcitx5's input method modules for GTK 3 and GTK 4
# (GTK_IM_MODULE=fcitx) and libFcitx5GClient, the GObject client of fcitx5's
# D-Bus front end they are built on. With the module a GTK program talks to
# fcitx5 itself -- on Wayland as well as on X11 -- and draws the candidate
# window in its own process, next to the text cursor; without it a GTK program
# on Wayland reaches fcitx5 through the compositor (text-input-v3).
VERSION=5.1.8; GIT=https://github.com/fcitx/fcitx5-gtk.git; REF=5.1.8
# extra-cmake-modules: build time only. libx11: GTK 3 here has the X11
# backend, and the module then positions its window through Xlib.
DEPS="glib gtk3 gtk4 cairo pango gdk-pixbuf graphene libxkbcommon libx11 extra-cmake-modules"
# The modules are clients of the fcitx5 daemon (over the session bus).
RUNTIME_DEPS="fcitx5"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=(
  # No GTK 2 here. No GObject introspection data (FcitxG-1.0.gir/.typelib):
  # g-ir-scanner runs the library it scans, which a cross build cannot do.
  -DENABLE_GTK2_IM_MODULE=OFF -DENABLE_GTK3_IM_MODULE=ON -DENABLE_GTK4_IM_MODULE=ON -DENABLE_GIR=OFF
  # glib-genmarshal (a Python script) is looked up by the path glib's
  # pkg-config file gives, which is in the staging tree's bin -- where the
  # toolchain lets CMake find no program, since everything else there is a
  # QNX binary. Named outright.
  -DGLIB_GENMARSHAL=$STAGE$PREFIX/bin/glib-genmarshal )
