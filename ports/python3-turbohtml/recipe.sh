# turbohtml: an HTML5 toolkit with a C core -- the WHATWG parser and
# tokenizer, a DOM with CSS selectors and XPath, serialisation, escaping,
# the allow-list sanitizer (turbohtml.clean, with a bleach-compatible
# migration layer), minifying, Markdown and text extraction, encoding and
# language detection. nbconvert 7.18 sanitises and strips HTML with it.
# Its extension module turbohtml/_html is compiled for the QNX target by
# meson-python (behind the python-sbom-backend build back end) with the cross file
# of scripts/lib/pywheel.sh, as numpy is; the SSE2 scan loops on x86_64,
# NEON on aarch64le.
VERSION=1.19.0
TARBALL=https://files.pythonhosted.org/packages/e8/19/9295c8f67f0d205c0b67a9853e78c8f4d9e09790405e3759151c00517226/turbohtml-1.19.0.tar.gz
SHA256=66eeb554479abd0c824ee2b7fea134c10f421ea4534927cd07c366198df021c6
DEPS="python3"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
# The build requirements of pyproject.toml (patchelf only because the build
# machine is Linux: "python -m build --no-isolation" checks them).
do_configure() {
  qnx_py_venv "meson>=1.12.1" "meson-python>=0.22.1" "ninja>=1.13.2" "patchelf>=0.11" "python-sbom>=0.6" "python-sbom-backend>=0.1" || return 1
  qnx_py_crossfile
}
# strip=true: the module is linked with --strip-all, as upstream's release
# wheels are (meson-python packs the build directory and never strips).
do_build() {
  qnx_py_wheel -Cbuild-dir="$B/build" -Csetup-args="--cross-file=$B/qnx-cross.ini" \
    -Csetup-args="--native-file=$B/qnx-native.ini" -Csetup-args="-Dstrip=true"
}
do_install() {
  qnx_py_install || return 1
  ls "$STAGE$PREFIX/lib/python$QNX_PYV/site-packages/turbohtml/"_html*.so >/dev/null
}
