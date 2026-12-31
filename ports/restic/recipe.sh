# restic: encrypted, deduplicated backups: "restic init", "backup", "snapshots",
# "restore", "check", "forget --prune"; the repository is a local directory or
# lies on SFTP, S3, Azure, Google Cloud, Backblaze B2, a REST server or
# whatever rclone reaches.
# Pure Go (no cgo), built with the QNX-enabled Go toolchain of ports/go
# (hosttools/go-qnx, from ports/go-cross); go.sum pins the modules
# (files/go-cli.sh). golang.org/x/sys/unix gets QNX files (files/xsys-unix-qnx).
# - No "restic self-update": upstream has it only with the build tag
#   "selfupdate". restic itself never looks for a new version.
# - "restic mount" needs FUSE, which QNX does not have: the command is absent,
#   as on Windows. Extended attributes are not saved (QNX has no such calls).
VERSION=0.20.0; GIT=https://github.com/restic/restic.git; REF=v0.20.0
COMMIT=9c88ff768f10c192dc6a87619a65a16374080e33
DEPS="go"
BUILDSYS=custom
GO_LDFLAGS="-X main.version=0.20.0"
GO_QNX_TAGS="golang.org/x/term term_unix.go term_unix_bsd.go -term_unsupported.go
github.com/pkg/sftp attrs_unix.go ls_unix.go
github.com/Azure/azure-sdk-for-go/sdk/storage/azblob/internal/shared mmf_unix.go
internal/fs node_noxattr.go
internal/ui/signals signals_sysv.go"
source "$RECIPE_DIR/restic/files/go-cli.sh"
do_patch() { go_cli_patch; }
do_configure() { :; }
do_build() { go_cli_build restic ./cmd/restic; }
do_install() {
  local D="$STAGE$PREFIX"
  install -Dm755 "$B/out/restic" "$D/bin/restic"
  install -d "$D/share/man/man1" "$D/share/doc/restic"
  install -m644 "$S"/doc/man/*.1 "$D/share/man/man1/"
  rm -f "$D/share/man/man1/restic-mount.1" "$D/share/man/man1/restic-self-update.1"
  install -Dm644 "$S/doc/bash-completion.sh" "$D/share/bash-completion/completions/restic"
  install -Dm644 "$S/doc/fish-completion.fish" "$D/share/fish/vendor_completions.d/restic.fish"
  install -Dm644 "$S/doc/zsh-completion.zsh" "$D/share/zsh/site-functions/_restic"
  install -m644 "$S/README.md" "$S/CHANGELOG.md" "$S/LICENSE" "$D/share/doc/restic/"
  go_cli_licenses ./cmd/restic
}
