# boto3: the AWS SDK for Python (resources, clients, S3 transfers).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=1.44.22
TARBALL=https://files.pythonhosted.org/packages/f1/7f/378d770ca6d6ffc347505d3e2561180c10132b7a915d98d6f265d362f610/boto3-1.44.22-py3-none-any.whl
SHA256=f73f5901153695f79837f01ba36e2f59e7289bf55da489e752805940c8648278
DEPS="python3 python3-botocore python3-s3transfer python3-jmespath"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-botocore python3-s3transfer python3-jmespath"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
