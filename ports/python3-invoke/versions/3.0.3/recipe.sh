# invoke: task execution -- @task functions collected in a tasks.py and
# run with the "invoke"/"inv" command (arguments parsed from the function
# signature, pre/post tasks, namespaces, configuration files), and
# Context.run() for running shell commands with captured or echoed output,
# pseudo-terminals, responders (watchers) and timeouts. paramiko (ssh
# config "Match exec") and Fabric use its runner.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=3.0.3
TARBALL=https://files.pythonhosted.org/packages/5a/de/bbc12563bbf979618d17625a4e753ff7a078523e28d870d3626daa97261a/invoke-3.0.3-py3-none-any.whl
SHA256=f11327165e5cbb89b2ad1d88d3292b5113332c43b8553b494da435d6ec6f5053
DEPS="python3"
# Context.run() starts its commands with "bash" (run.shell's default, looked
# up on PATH), so the bash port is a run-time dependency; /bin/sh is used
# only when a caller or an invoke.yaml sets run.shell.
RUNTIME_DEPS="python3 bash"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
# The wheel's console scripts (invoke, inv) as launchers in $PREFIX/bin.
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
