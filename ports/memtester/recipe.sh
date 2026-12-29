# memtester: allocates memory, locks it and runs pattern tests over it to
# find faulty RAM. "memtester 100M 1" tests 100 MiB once. Locking needs root;
# without it the test goes on with unlocked memory and says so.
VERSION=4.7.1
TARBALL=https://pyropus.ca/software/memtester/old-versions/memtester-4.7.1.tar.gz
SHA256=e427de663f7bd22d1ebee8af12506a852c010bd4fcbca1e0e6b02972d298b5bb
BUILDSYS=custom
# The two sources are compiled directly: upstream's makefile first builds and
# runs a program that prints the type of the machine, which a cross build
# cannot do. The definitions are those of upstream's conf-cc, less
# _POSIX_C_SOURCE, which only narrows what QNX's headers declare.
do_build() {
  mkdir -p "$B" && cd "$S" && \
  "$QNX_HOST/usr/bin/qcc" -V"$QCC_TARGET" -D_QNX_SOURCE -O2 -Wall -Wno-parentheses $QNX_PREFIX_MAP_FLAGS \
    -DPOSIX -D_FILE_OFFSET_BITS=64 -DTEST_NARROW_WRITES -o "$B/memtester" memtester.c tests.c
}
do_install() {
  install -Dm755 "$B/memtester" "$STAGE$PREFIX/bin/memtester" && \
  install -Dm644 "$S/memtester.8" "$STAGE$PREFIX/share/man/man8/memtester.8"
}
