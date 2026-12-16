# IPython: the interactive Python shell -- a prompt_toolkit line editor with
# completion (jedi) and syntax highlighting, %magics and !shell commands,
# history in SQLite, object introspection (?/??), rich tracebacks
# (stack_data), %run, %timeit, the display system and the kernel-side core
# Jupyter uses. Its console scripts (ipython, ipython3) are written as
# launchers in bin/ (qnx_py_scripts).
# psutil, which the wheel requires, is not ported: upstream psutil does not
# support QNX. IPython uses it only to find which terminal it runs in
# (inline images, IPython/core/kitty.py); wheel-patches/ skips that on QNX,
# where every interactive start otherwise logged that psutil is missing.
# Those patches are applied to the installed files (qnxbuild applies
# patches/ to a source tree, and this port has none).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=9.19.1
TARBALL=https://files.pythonhosted.org/packages/06/1f/e56e6060d8607af0ef806d026914dd8e9ba77c8abd633eef94ce6d9eb529/ipython-9.19.1-py3-none-any.whl
SHA256=06158707d8bb83f0bb0f03cc358de185dcf2fe99187bbce03e9971c22616a7c5
DEPS="python3 python3-decorator python3-ipython-pygments-lexers python3-jedi python3-matplotlib-inline python3-pexpect python3-prompt-toolkit python3-pygments python3-stack-data python3-traitlets"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-decorator python3-ipython-pygments-lexers python3-jedi python3-matplotlib-inline python3-pexpect python3-prompt-toolkit python3-pygments python3-stack-data python3-traitlets"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() {
  local p sp="$STAGE$PREFIX/lib/python$QNX_PYV/site-packages"
  qnx_py_install_pure || return 1
  for p in "$RECIPE_DIR/python3-ipython/wheel-patches"/*.patch; do
    echo "-- wheel patch $(basename "$p")"; patch -p1 -d "$sp" < "$p" || return 1
  done
  qnx_py_scripts "$SRCROOT"/*.whl
}
