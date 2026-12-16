# prompt_toolkit: interactive command lines and full-screen terminal
# applications -- line editing with Emacs and Vi key bindings, history,
# completion, syntax highlighting (Pygments, optional), multi-line input,
# layouts, key bindings and the VT100 output and input it drives. The line
# editor of IPython.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=3.0.53
TARBALL=https://files.pythonhosted.org/packages/54/6f/84908cad2d6aa5144abcf7b42709fe4fdb459bc640ec7ac5786e7693dabc/prompt_toolkit-3.0.53-py3-none-any.whl
SHA256=01c0891d7f9237d5e339f7d3e42cdae80b7534abb1c7c0e3352efba6231492f2
DEPS="python3 python3-wcwidth"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-wcwidth"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
