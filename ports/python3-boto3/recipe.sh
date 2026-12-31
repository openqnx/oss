# boto3: the AWS SDK for Python (resources, clients, S3 transfers).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.45.10
TARBALL=https://files.pythonhosted.org/packages/f0/d4/041bf29700c6efc6e5a87976cd897a12e9115401c14a8212085d58c4dc57/boto3-1.45.10-py3-none-any.whl
SHA256=03ee394fcb7d3afe7b3c77b4f107275f0794ec87ed0c238c1551b3dfcca330de
DEPS="python3 python3-botocore python3-s3transfer python3-jmespath"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-botocore python3-s3transfer python3-jmespath"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
