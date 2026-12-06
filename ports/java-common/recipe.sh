# java-common: the "java" command and its siblings in /usr/local/bin, linked
# to whichever Java is installed under /usr/local/lib/jvm (the default-jvm
# link). Follows QNX's own package (qnx-ports/aports, extra/java-common 1.0,
# the one oss.qnx.com ships): a java link to ../lib/jvm/default-jvm/bin/java,
# and its trigger, which picks default-jvm (a user's forced-jvm first, else the
# newest java-<N>-*) and links that Java's programs into bin.
# Here the trigger's work is a script of its own, sbin/java-common-update, so
# that oss-get installs (which run no triggers) can run it by hand, and the
# test can run it on a tree of its own; apk runs it through apk.trigger when a
# package changes /usr/local/lib/jvm. QNX's trigger uses sort -V and find -L,
# which QNX's sort and find lack: the script sorts by the version number and
# finds dangling links with test -L / -e. No upstream source: the two files
# are in this directory.
VERSION=1.0
DEPS=""
APK_TRIGGERS="/usr/local/lib/jvm"
BUILDSYS=custom
do_fetch() { mkdir -p "$SRCROOT" && cp "$WS/ports/java-common/java-common-update" "$SRCROOT/"; }
do_build() { :; }
do_install() {
  install -d "$STAGE$PREFIX/bin" "$STAGE$PREFIX/sbin" "$STAGE$PREFIX/lib/jvm" && \
  install -m755 "$S/java-common-update" "$STAGE$PREFIX/sbin/java-common-update" && \
  ln -sfn ../lib/jvm/default-jvm/bin/java "$STAGE$PREFIX/bin/java" && \
  : > "$STAGE$PREFIX/lib/jvm/.keep"   # the directory the trigger watches; packages leave out empty ones
}
