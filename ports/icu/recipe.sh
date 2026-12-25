VERSION=79.1
# The release tarball, not the git tag: only the tarball carries the prebuilt
# data archive (source/data/in/icudt79l.dat). From git the build quietly
# produced the 7 KB stub libicudata, and every ICU user on the target had no
# locale data (Node.js: "Icu error" from Intl).
TARBALL=https://github.com/unicode-org/icu/releases/download/release-79.1/icu4c-79.1-sources.tgz
SHA256=06fa63ecb521048f8082f12ad988f6b678d90cbd88aafce24cbc94902b191d99
SUBDIR=source
BUILDSYS=custom
# ICU's cross build needs a *native* ICU build first: its data and message
# tooling (pkgdata, genrb, ...) runs on the build machine, and configure wants
# that tree handed to it via --with-cross-build.
# The native tree is kept between builds, one per ICU version: its tools must
# be the same version as the source they are run on (they read and write the
# data archive of exactly that version), so a tree left by an older version
# is never reused.
do_configure() {
  local HB="$BUILD_DIR/host/icu-$VERSION"
  if [ ! -f "$HB/config/icucross.mk" ]; then
    rm -rf "$HB"; mkdir -p "$HB"
    ( cd "$HB" && unset CC CXX CPP CFLAGS CXXFLAGS CPPFLAGS LDFLAGS \
      && "$S/configure" --enable-static --disable-shared --disable-tests \
           --disable-samples --disable-extras \
      && make -j"$(nproc)" ) >> "$LOG_DIR/icu-host.log" 2>&1 \
      || { echo "native ICU build failed -- see $LOG_DIR/icu-host.log"; return 1; }
  fi
  # No -I/-L into the staging tree: ICU needs nothing from it, and an ICU that
  # is already staged (an older version, when this one is an update) would be
  # found there first. Its <unicode/uvernum.h> came before the source's own
  # headers, so half of the declarations were renamed for the old version
  # ("icu_76::UnicodeString" inside the 79 sources) and the build failed in
  # common/; the old libicuuc/libicudata would have been linked the same way.
  cd "$B"
  CC="$QNX_HOST/usr/bin/$QNX_TRIPLE-gcc" \
  CXX="$QNX_HOST/usr/bin/$QNX_TRIPLE-g++" \
  CPPFLAGS="-D_QNX_SOURCE" \
  LDFLAGS="-shared-libgcc" \
  "$S/configure" --host="$QNX_TRIPLE" --prefix="$PREFIX" \
    --with-cross-build="$HB" \
    --enable-shared --disable-static \
    --disable-tests --disable-samples --disable-extras
}
do_build()   { make -C "$B" -j"$(nproc)"; }
do_install() { make -C "$B" DESTDIR="$STAGE" install; }
