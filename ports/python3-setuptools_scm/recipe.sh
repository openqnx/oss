# setuptools-scm: package versions from git/hg metadata.
# Version 10 (9.2.2 kept in versions/): the core (version schemes, the git,
# hg and jj backends, file finders, the command line) moved to
# vcs-versioning; setuptools-scm keeps the setuptools integration and
# re-exports the API (get_version, Version). Its setuptools-scm console
# script runs vcs_versioning._cli.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
# Its console scripts are written as launchers (qnx_py_scripts).
VERSION=10.3.4
TARBALL=https://files.pythonhosted.org/packages/da/f5/54538a1f17ea753c42b0928dc2e62986d463f8c393340b9a1e602f2d4dd9/setuptools_scm-10.3.4-py3-none-any.whl
SHA256=82f34c3e3084fc2b57d397200637cc13f2338004052d2fee47baa5f0e902464e
DEPS="python3 python3-packaging python3-setuptools python3-vcs-versioning"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-packaging python3-setuptools python3-vcs-versioning"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure && qnx_py_scripts "$SRCROOT"/*.whl; }
