# boto3: the AWS SDK for Python (resources, clients, S3 transfers).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.44.16
TARBALL=https://files.pythonhosted.org/packages/f4/42/bd676a98ef5605d59de27e75b716d62fe7989e8f3f55a23e332e186414a1/boto3-1.44.16-py3-none-any.whl
SHA256=2cb7e76959733cdf5cc00feaf8de11c97d53e70a33bfdcb10f10ab46d9fa0a7b
DEPS="python3 python3-botocore python3-s3transfer python3-jmespath"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-botocore python3-s3transfer python3-jmespath"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
