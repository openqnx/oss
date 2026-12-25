# boto3: the AWS SDK for Python (resources, clients, S3 transfers).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.45.8
TARBALL=https://files.pythonhosted.org/packages/59/da/6d31c04e98e91797e29415fd1379e68b83f9c2d38ad26ed633af84658507/boto3-1.45.8-py3-none-any.whl
SHA256=a431015e3ceb770c82c8742c43ab0371045576f36931ed9701698602d20dd974
DEPS="python3 python3-botocore python3-s3transfer python3-jmespath"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-botocore python3-s3transfer python3-jmespath"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
