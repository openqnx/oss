# rclone: copies, synchronises, checks and serves files between local
# directories and cloud storage (S3, SFTP, WebDAV, FTP, Google Drive, OneDrive,
# Dropbox, Azure and many more), with encryption (crypt), compression, splitting
# and caching layers over any of them.
# Pure Go (no cgo), built with the QNX-enabled Go toolchain of ports/go
# (hosttools/go-qnx, from ports/go-cross); go.sum pins the modules
# (files/go-cli.sh). golang.org/x/sys/unix gets QNX files (files/xsys-unix-qnx).
# - No "rclone selfupdate": upstream's build tag noselfupdate, for packages.
#   rclone looks for a new version only when asked ("rclone version --check").
# - "rclone mount" needs FUSE, which QNX does not have: rclone says so. "rclone
#   serve" (http, webdav, sftp, ftp, nfs, ...) works without it.
VERSION=1.76.1; GIT=https://github.com/rclone/rclone.git; REF=v1.76.1
COMMIT=90b51bb9bccc1df9ab0edb9524b30345315ab00b
DEPS="go"
BUILDSYS=custom
GO_TAGS=noselfupdate
GO_LDFLAGS="-X github.com/rclone/rclone/fs.Version=v1.76.1"
GO_QNX_TAGS="github.com/atotto/clipboard clipboard_unix.go
github.com/mattn/go-isatty isatty_bsd.go -isatty_others.go
golang.org/x/term term_unix.go term_unix_bsd.go -term_unsupported.go
github.com/gdamore/tcell/v3 tscreen_unix.go
github.com/gdamore/tcell/v3/tty tty_unix.go stdin_unix.go nonblock_bsd.go
github.com/gofrs/flock flock_unix.go -flock_others.go
github.com/sirupsen/logrus terminal_check_bsd.go
github.com/spf13/afero const_bsds.go -const_win_unix.go
github.com/adrg/xdg paths_unix.go
github.com/adrg/xdg/internal/pathutil pathutil_unix.go
github.com/adrg/xdg/internal/userdirs config_unix.go
github.com/pkg/sftp attrs_unix.go ls_unix.go
github.com/diskfs/go-diskfs/filesystem/squashfs finalize_unix.go
github.com/Azure/azure-sdk-for-go/sdk/storage/azblob/internal/shared mmf_unix.go
github.com/Azure/azure-sdk-for-go/sdk/storage/azfile/file mmf_unix.go
github.com/willscott/go-nfs/file file_unix.go -file_other.go
fs/log -redirect_stderr.go
backend/local metadata_unix.go read_device_unix.go -read_device_other.go
fs/config/configfile configfile_unix.go -configfile_other.go
fs/accounting accounting_unix.go -accounting_other.go
vfs/vfscommon vfsflags_unix.go -vfsflags_non_unix.go"
source "$RECIPE_DIR/rclone/files/go-cli.sh"
do_patch() { go_cli_patch; }
do_configure() { :; }
do_build() { go_cli_build rclone . && go_cli_host rclone .; }
do_install() {
  local D="$STAGE$PREFIX" r="$B/host/rclone"
  install -Dm755 "$B/out/rclone" "$D/bin/rclone"
  install -Dm644 "$S/rclone.1" "$D/share/man/man1/rclone.1"
  install -d "$D/share/bash-completion/completions" "$D/share/fish/vendor_completions.d" "$D/share/zsh/site-functions" "$D/share/doc/rclone"
  export RCLONE_CONFIG="$B/no-config"
  "$r" completion bash - > "$D/share/bash-completion/completions/rclone" || return 1
  "$r" completion fish - > "$D/share/fish/vendor_completions.d/rclone.fish" || return 1
  "$r" completion zsh - > "$D/share/zsh/site-functions/_rclone" || return 1
  install -m644 "$S/README.md" "$S/COPYING" "$S/MANUAL.txt" "$D/share/doc/rclone/"
  # github.com/cloudsoda/sddl (SMB) is LGPL-3.0, which refers to the text of the GPL-3.0
  install -m644 "$RECIPE_DIR/rclone/files/COPYING.GPL-3" "$D/share/doc/rclone/"
  go_cli_licenses .
}
