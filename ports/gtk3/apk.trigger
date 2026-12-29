#!/bin/sh
# apk trigger of gtk3 (APK_TRIGGERS in recipe.sh): a package added, changed
# or removed a GTK 3 input method module (GTK's own im-wayland, im-xim, ...;
# fcitx5-gtk's im-fcitx5) -- rewrite immodules.cache. GTK 3 loads input
# method modules only from that cache: without it no module is found, not
# even its own Wayland one (text-input-v3), and every GTK 3 program falls
# back to the built-in simple context (dead keys and compose only).
#
# Runs in the install root (/data/oss under apk-setup) with only PATH set, as
# ports/gdk-pixbuf/apk.trigger. The cache names the modules by their path on
# the target (/usr/local/...): they are queried under the root, and the root
# is taken off the paths written.
r=$(pwd)
PATH=$PATH:/proc/boot:/system/bin:$r/usr/local/bin
L=$r/usr/local/lib
[ -d "$r/qnx-runtime/lib" ] && L=$L:$r/qnx-runtime/lib
dirs="$*"
for d in $dirs; do
  d=./${d#/}
  c=$(dirname "$d")/immodules.cache
  [ -d "$d" ] || { rm -f "$c"; continue; }
  set -- "$d"/*.so
  if [ -e "$1" ]; then
    LD_LIBRARY_PATH=$L ./usr/local/bin/gtk-query-immodules-3.0 "$r/${d#./}"/*.so > "$c.new" &&
      sed "s|\"$r/|\"/|" "$c.new" > "$c" && rm -f "$c.new" || exit 1
  else
    rm -f "$c"
  fi
done
exit 0
