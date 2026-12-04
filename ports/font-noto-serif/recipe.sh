# Noto Serif (hinted TrueType, every width and weight; Latin, Greek and
# Cyrillic). Font files only. Ported by request (oss.qnx.com has font-noto).
VERSION=2.015
TARBALL=https://github.com/notofonts/latin-greek-cyrillic/releases/download/NotoSerif-v2.015/NotoSerif-v2.015.zip
SHA256=0e9a43c8a4b94ac76f55069ed1d7385bbcaf6b99527a94deb5619e032b7e76c1
FONT_FILTER='*/NotoSerif/hinted/ttf/*'
BUILDSYS=custom
source "$WS/scripts/lib/fonts.sh"
do_fetch() { qnx_data_fetch; }
do_build() { :; }
do_install() { qnx_fonts_install font-noto-serif; }
