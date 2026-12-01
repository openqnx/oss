# boto3: the AWS SDK for Python (resources, clients, S3 transfers).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.44.13
TARBALL=https://files.pythonhosted.org/packages/c4/97/e5d4a734518c75fdede6c45a54612e73377a04f80888f362652b2c74434e/boto3-1.44.13-py3-none-any.whl
SHA256=c3080e768d338da01228bdb937708a856a1f01d1a31d2ceaf5286a8f647e0624
DEPS="python3 python3-botocore python3-s3transfer python3-jmespath"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-botocore python3-s3transfer python3-jmespath"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
