# wayvnc: a VNC server for wlroots-based Wayland compositors (labwc, sway):
# it captures an output with the screencopy protocol and injects keyboard and
# pointer input with the virtual-keyboard and virtual-pointer protocols, so a
# running session can be watched and controlled from any VNC client. wayvncctl
# controls a running server (outputs, clients, exit).
VERSION=0.10.2; GIT=https://github.com/any1/wayvnc.git; REF=v0.10.2
DEPS="neatvnc aml wayland pixman libxkbcommon jansson libdrm-headers linux-headers-input-codes"
BUILDSYS=meson
# - screencopy-dmabuf off: GPU-side capture needs GBM; frames are copied
#   through shared memory;
# - pam off: user name and password come from the configuration file;
# - no man pages (scdoc is not a build tool here).
MESON_ARGS_EXTRA=( -Dscreencopy-dmabuf=disabled -Dpam=disabled
                   -Dman-pages=disabled -Dtests=false )
