# invoke: task execution -- @task functions collected in a tasks.py and
# run with the "invoke"/"inv" command (arguments parsed from the function
# signature, pre/post tasks, namespaces, configuration files), and
# Context.run() for running shell commands with captured or echoed output,
# pseudo-terminals, responders (watchers) and timeouts. paramiko (ssh
# config "Match exec") and Fabric use its runner.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=3.0.4
TARBALL=https://files.pythonhosted.org/packages/78/5a/7a30f72a1d9a85fc90c9881edb149463f0b19dcf7904e256e7feb2e532d5/invoke-3.0.4-py3-none-any.whl
SHA256=cc0ccc3e4a49f14532a0ae27a37ce0fbfdf0589e6e4124c525b154e7fbd4b6ce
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
