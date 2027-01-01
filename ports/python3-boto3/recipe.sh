# boto3: the AWS SDK for Python (resources, clients, S3 transfers).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.45.11
TARBALL=https://files.pythonhosted.org/packages/82/e9/ded9d29041ee3c66440f3adb57893b988d510d2d03517cba95960d231dd8/boto3-1.45.11-py3-none-any.whl
SHA256=288727074da59b1950d4ad9c849511e3240a4d8fc8ab52e15fc01cd417ad0268
DEPS="python3 python3-botocore python3-s3transfer python3-jmespath"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-botocore python3-s3transfer python3-jmespath"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
