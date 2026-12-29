# antirez/dump1090 -- the original Mode S decoder for RTL-SDR dongles; this is
# the tree the qnx-ports port is based on. No releases; pinned commit.
VERSION=0-git-20261221; GIT=https://github.com/antirez/dump1090.git; COMMIT=f263dee8e600100097b500e7d42f7108bf933718
DEPS="rtl-sdr"
BUILDSYS=custom
do_build() { cp -a "$S/." "$B/" && make -C "$B" CC="qcc -V$QCC_TARGET" CFLAGS="-O2 -D_QNX_SOURCE -DQNX=1 -I$STAGE$PREFIX/include" \
  LDLIBS="-L$STAGE$PREFIX/lib -lrtlsdr -lm -lsocket"; }
do_install() { install -d "$STAGE$PREFIX/bin" && install -m755 "$B/dump1090" "$STAGE$PREFIX/bin/"; }
