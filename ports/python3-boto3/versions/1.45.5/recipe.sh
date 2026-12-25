# boto3: the AWS SDK for Python (resources, clients, S3 transfers).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.45.5
TARBALL=https://files.pythonhosted.org/packages/31/78/143cd0a9182a967fd55ba17441d4d34c681b4060bdab40c5f8d7f7053443/boto3-1.45.5-py3-none-any.whl
SHA256=2c409a88c1da3402fbd6d0db87dc4bd77d0815b4ae95f9dc8a79cd7164900b82
DEPS="python3 python3-botocore python3-s3transfer python3-jmespath"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-botocore python3-s3transfer python3-jmespath"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
