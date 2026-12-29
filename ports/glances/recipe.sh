# glances: one screen with processors, memory, disks and their I/O, network
# interfaces, temperatures and processes; also as text ("glances --stdout
# cpu.total,mem.percent"), as JSON for scripts, and as a web page ("glances
# -w"). Temperatures come from the service sensorsd (port qnx-sensors).
VERSION=5.0.1
TARBALL=https://files.pythonhosted.org/packages/c1/3d/47745385bf76221864d394d871eaf381a53d6f7c8f08f670a28896890af3/glances-5.0.1.tar.gz
SHA256=c6eeb2efc41a4dc3de06ab7c684c6740b2069c3dcb8ddd3216055545c1b669b1
DEPS="python3 psutil python3-requests python3-shtab python3-jinja2"
# The last five are for the web page and its API.
RUNTIME_DEPS="python3 psutil python3-requests python3-shtab python3-jinja2 python3-fastapi python3-uvicorn python3-starlette python3-msgpack python3-pyjwt"
BUILDSYS=custom
# The wheel carries the manual page and a sample glances.conf in its .data/.
source "$WS/scripts/lib/pywheel.sh"
source "$WS/scripts/lib/pywheel-data.sh"
do_fetch() { qnx_py_fetch_sdist; }
do_build() { qnx_py_wheel_pure; }
do_install() { qnx_py_install && qnx_py_install_data && qnx_py_scripts "$B"/wheel/*.whl; }
