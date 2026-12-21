# The English model of Tesseract OCR: eng.traineddata from the tessdata_fast
# set (4.1.0, the integer LSTM models Tesseract 4 and 5 use by default; what
# Debian's tesseract-ocr-eng ships). 4 MB, against 15 MB for the "best"
# float models and 23 MB for the legacy+LSTM set. Data only.
VERSION=4.1.0
TARBALL=https://github.com/tesseract-ocr/tessdata_fast/raw/4.1.0/eng.traineddata
SHA256=7d4322bd2a7749724879683fc3912cb542f19906c83bcc1a52132556427170b2
FETCH_NAME=tessdata_fast-4.1.0-eng.traineddata
BUILDSYS=custom
# One file, not an archive: downloaded under a versioned name, checked
# against the pinned SHA-256 and copied into the source directory.
do_fetch() {
  local f="$WS/dist/$FETCH_NAME"; mkdir -p "$WS/dist" "$SRCROOT"
  [ -f "$f" ] || curl -fsSL -o "$f" "$TARBALL" || return 1
  echo "$SHA256  $f" | sha256sum -c --status || { echo "checksum mismatch: $f"; rm -f "$f"; return 1; }
  cp "$f" "$SRCROOT/eng.traineddata"
}
do_build() { :; }
# share/tessdata: the model directory compiled into tesseract (TESSDATA_PREFIX=$PREFIX/share).
do_install() { install -D -m644 "$S/eng.traineddata" "$STAGE$PREFIX/share/tessdata/eng.traineddata"; }
