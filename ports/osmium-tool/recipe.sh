# osmium-tool: command line tool for OpenStreetMap data (convert, filter, extract, merge, inspect .osm/.pbf/.o5m files). Ported by request; see ports/osmium-tool/README.md.
# Built on libosmium (headers) and protozero for the PBF format; the I/O
# compressions are zlib (gzip, PBF blocks), bzip2 (.osm.bz2), expat (XML) and
# lz4 (PBF blocks written with lz4). Boost program_options parses the command
# line; nlohmann_json writes the JSON of "osmium fileinfo -j".
VERSION=1.19.1; GIT=https://github.com/osmcode/osmium-tool.git; REF=v1.19.1
DEPS="libosmium protozero boost zlib bzip2 expat lz4 nlohmann_json"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_TESTING=OFF -DWITH_LZ4=ON )
