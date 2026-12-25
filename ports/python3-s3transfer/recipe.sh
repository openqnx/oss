# s3transfer: Amazon S3 transfer manager (multipart uploads/downloads) for boto3.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=0.19.5
TARBALL=https://files.pythonhosted.org/packages/00/a2/a963e6be366a7252a6a503a6871f6e10d0838ac305ae6371b056dfb487a8/s3transfer-0.19.5-py3-none-any.whl
SHA256=0b4f8516a5dda809eba31d0838da0222a267363f9d7666fb7f8e03aeed69790f
DEPS="python3 python3-botocore"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-botocore"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
