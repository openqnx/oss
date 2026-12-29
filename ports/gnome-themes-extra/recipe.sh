# gnome-themes-extra: the GTK 3 theme names Adwaita, Adwaita-dark and
# HighContrast as directories under share/themes (each a gtk.css that imports
# or defers to the theme built into GTK 3, and an index.theme), so that settings programs
# list them and gtk-theme-name can select them, and the HighContrast icon
# theme. Data only.
VERSION=3.28
TARBALL=https://download.gnome.org/sources/gnome-themes-extra/3.28/gnome-themes-extra-3.28.tar.xz
SHA256=7c4ba0bff001f06d8983cfc105adaac42df1d1267a2591798a780bac557a5819
# The HighContrast icon theme inherits from Adwaita.
RUNTIME_DEPS="adwaita-icon-theme"
# The release archive ships every installed file ready-made (the translated
# index.theme files and the rendered icons). Upstream's configure exists for
# the two things left out here -- the GTK 2 theme engine (there is no GTK 2)
# and a program that re-renders the icons -- and demands intltool and
# gtk-update-icon-cache on the build machine for them, so the files are
# installed directly, to the places upstream's Makefiles put them.
BUILDSYS=custom
do_build() { :; }
do_install() {
  local t s d="$STAGE$PREFIX/share"
  for t in Adwaita Adwaita-dark HighContrast; do
    install -d "$d/themes/$t/gtk-3.0" || return 1
    install -m 644 "$S/themes/$t/index.theme" "$d/themes/$t/" || return 1
    install -m 644 "$S/themes/$t/gtk-3.0/gtk.css" "$d/themes/$t/gtk-3.0/" || return 1
  done
  # The icon sizes of upstream's render_sizes; index.theme lists exactly these.
  install -d "$d/icons/HighContrast" || return 1
  install -m 644 "$S/themes/HighContrast/icons/index.theme" "$d/icons/HighContrast/" || return 1
  for s in 16x16 22x22 24x24 32x32 48x48 256x256 scalable; do
    [ -d "$S/themes/HighContrast/icons/$s" ] || continue
    ( cd "$S/themes/HighContrast/icons" && find "$s" \( -name '*.png' -o -name '*.svg' \) -print0 | tar cf - --null -T - ) | tar xf - -C "$d/icons/HighContrast" || return 1
  done
  [ -f "$d/icons/HighContrast/48x48/apps/accessories-calculator.png" ] || { echo "HighContrast icons not installed"; return 1; }
}
