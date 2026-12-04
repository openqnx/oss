# soapysdr: <what it is, in one line>. Ported by request; see ports/soapysdr/README.md.
# <why it is built the way it is: options, what is left out and why>
VERSION=soapy-sdr-0.9.0; GIT=https://github.com/pothosware/SoapySDR.git; REF=soapy-sdr-0.9.0
DEPS=""            # components it needs first (ports/<name>), space separated
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF )
