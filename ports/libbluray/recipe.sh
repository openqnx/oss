# libbluray: Blu-ray disc playback for media players -- reads the disc's
# UDF file system (a drive, an ISO image or a BDMV directory), playlists,
# clips and stream information, and runs HDMV menus; with the tools
# bd_info, bd_list_titles and bd_splice. mpv's bd:// reader uses it.
# Protected discs need libaacs/libbdplus, which libbluray loads with
# dlopen() when they are installed (not ported here).
VERSION=1.5.2; GIT=https://code.videolan.org/videolan/libbluray.git; REF=1.5.2
# freetype, fontconfig: text subtitles (TextST) are rendered with a system
# font; libxml2: the disc's metadata (title, thumbnails: bdmt_*.xml).
DEPS="freetype fontconfig libxml2"
BUILDSYS=meson
# - libudfread (the UDF reader, a git submodule in contrib/) is built as a
#   Meson subproject and linked into libbluray (embed_udfread, upstream's
#   default): no separate library is installed.
# - bdj_jar=disabled: the BD-J menus are Java (libbluray.jar, built with a
#   JDK and run in a JVM on the player); there is no Java here. HDMV menus
#   and plain title playback do not need it.
MESON_ARGS_EXTRA=( -Dbdj_jar=disabled -Denable_tools=true -Denable_docs=false -Denable_examples=false
                   -Dembed_udfread=true -Dfreetype=enabled -Dfontconfig=enabled -Dlibxml2=enabled )
