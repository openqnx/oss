# shellingham: detect which shell the current process runs in (bash, zsh,
# fish, sh, ...) by walking up its parent processes; typer uses it for the
# "--install-completion" option.
# It reads the parent processes from a Linux-style /proc (stat/cmdline) or,
# failing that, from "ps"; QNX's /proc is not Linux's and the base system has
# no "ps", so there it raises ShellDetectionFailure (only typer's shell
# completion setup depends on it).
# patches/0001: upstream catches the readers' errors only before their first
# run, so without it the error leaked out as PsNotAvailable.
# Pure Python, built from the source distribution so the patch can be applied
# (see scripts/lib/pywheel.sh).
VERSION=1.5.4
TARBALL=https://files.pythonhosted.org/packages/58/15/8b3609fd3830ef7b27b655beb4b4e9c62313a4e8da8c676e142cc210d58e/shellingham-1.5.4.tar.gz
SHA256=8dbca0739d487e5bd35ab3ca4b36e11c4078f3a234bfce294b0a0291363404de
DEPS="python3"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install; }
