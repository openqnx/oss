# Noto Sans (hinted TrueType, every width and weight; Latin, Greek and
# Cyrillic). Font files only. Ported by request (oss.qnx.com has font-noto).
VERSION=2.015
TARBALL=https://github.com/notofonts/latin-greek-cyrillic/releases/download/NotoSans-v2.015/NotoSans-v2.015.zip
SHA256=0c34df072a3fa7efbb7cbf34950e1f971a4447cffe365d3a359e2d4089b958f5
FONT_FILTER='*/NotoSans/hinted/ttf/*'
BUILDSYS=custom
source "$WS/scripts/lib/fonts.sh"
do_fetch() { qnx_data_fetch; }
do_build() { :; }
do_install() { qnx_fonts_install font-noto-sans; }
