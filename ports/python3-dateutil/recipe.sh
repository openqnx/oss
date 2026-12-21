# python-dateutil (run-time dependency of pandas).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
# 4.0: no six any more. Since 3.0 dateutil carries no time zone database:
# tz.gettz() reads the system's (dateutil.tz.TZPATH) and then the tzdata
# package -- a QNX target has no /usr/share/zoneinfo, so tzdata it is.
VERSION=4.0.0
TARBALL=https://files.pythonhosted.org/packages/2f/a9/52b89563d154433d79b51ed1eb4842bf7334cb2696891a7fe135618853d7/python_dateutil-4.0.0-py3-none-any.whl
SHA256=a5e246f79eb80475e691bf93862cead98decd8a498cf53ba0516fcdc0f50dc1c
DEPS="python3 python3-tzdata"
# tzdata is imported at run time (dateutil.tz); pure Python, so no
# DT_NEEDED shows it.
RUNTIME_DEPS="python3 python3-tzdata"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
