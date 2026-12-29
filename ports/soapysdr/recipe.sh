# soapysdr: vendor-neutral API and driver loader for software-defined radio devices, with
# SoapySDRUtil.
VERSION=soapy-sdr-0.9.0; GIT=https://github.com/pothosware/SoapySDR.git; REF=soapy-sdr-0.9.0
DEPS=""
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF )
