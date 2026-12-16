VERSION=4.1
TARBALL=https://downloads.sourceforge.net/lame/lame-4.1.tar.gz
SHA256=9e429838b6f7d222c1c8b13aba22adf51a3dbb5e85ef835a1a9dc3d17967bb11
BUILDSYS=autotools
DEPS="mpg123"   # lame (4.0 and 4.1) configure requires libmpg123 >= 1.26 (external mp3 decoder)
CONF_ARGS_EXTRA=( --enable-shared --disable-static --disable-frontend
                  --disable-gtktest --enable-nasm )
