# Noto Sans Mono (hinted TrueType, every width and weight; Latin, Greek and
# Cyrillic). Font files only. Ported by request (oss.qnx.com has font-noto).
VERSION=2.014
TARBALL=https://github.com/notofonts/latin-greek-cyrillic/releases/download/NotoSansMono-v2.014/NotoSansMono-v2.014.zip
SHA256=090cf6c5e03f337a755630ca888b1fef463e64ae7b33ee134e9309c05f978732
FONT_FILTER='*/NotoSansMono/hinted/ttf/*'
BUILDSYS=custom
source "$WS/scripts/lib/fonts.sh"
do_fetch() { qnx_data_fetch; }
do_build() { :; }
do_install() { qnx_fonts_install font-noto-sans-mono; }
