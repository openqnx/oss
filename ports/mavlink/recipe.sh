# mavlink: the MAVLink v2 C library -- the generated, header-only message definitions
# (common, minimal, ardupilotmega and the other dialects) that drone software uses to
# talk to a flight controller. Nothing is compiled: the headers are installed under
# include/mavlink/, so a program includes <mavlink/common/mavlink.h>.
# Upstream publishes no releases: this is a commit of the generated-headers repository,
# and the version is the date it was taken.
VERSION=0_git20261204; GIT=https://github.com/mavlink/c_library_v2.git; COMMIT=1a82fdbcbb05c6b6004056fec99c99d700e079b6
DEPS=""
BUILDSYS=custom
do_build() { :; }
do_install() {
  install -d "$STAGE$PREFIX/include/mavlink"
  ( cd "$S" && find . -name '*.h' -not -path './.git/*' | while read -r f; do install -Dm644 "$f" "$STAGE$PREFIX/include/mavlink/$f" || exit 1; done )
}
