# s3transfer: Amazon S3 transfer manager (multipart uploads/downloads) for boto3.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.19.4
TARBALL=https://files.pythonhosted.org/packages/8a/ed/8594f59638e7c96391c6faa86ed7ff69c08ee18cc384af3cfcb374b711ab/s3transfer-0.19.4-py3-none-any.whl
SHA256=9c2dbe1969cf080cbe1da01a99e96875c790dd4c98cfcc87b6f78a88b7b1d34b
DEPS="python3 python3-botocore"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-botocore"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
