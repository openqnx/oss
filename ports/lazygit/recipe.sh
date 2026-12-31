# lazygit: git in a terminal window: files, branches, commits and stash side by
# side, with one-key staging of single lines, commit, rebase, cherry-pick,
# conflict resolution and undo. Runs the git program for everything it does.
# Pure Go (no cgo), built with the QNX-enabled Go toolchain of ports/go
# (hosttools/go-qnx, from ports/go-cross); go.sum pins the modules
# (files/go-cli.sh). golang.org/x/sys/unix gets QNX files (files/xsys-unix-qnx).
# - No check for a new release at startup (go-patches/0002): "update: {days: 1}"
#   in the configuration turns it on. lazygit sends no usage data.
# - The pseudo terminal of the diff view (for pagers such as delta) comes from
#   posix_openpt() (files/overlay, creack/pty).
VERSION=0.69.0; GIT=https://github.com/jesseduffield/lazygit.git; REF=v0.69.0
COMMIT=2edbc5edcdf0fe93cdb046454191a621ed71dcbb
DEPS="go"
RUNTIME_DEPS="git"
BUILDSYS=custom
GO_LDFLAGS="-X main.version=0.69.0 -X main.commit=2edbc5edcdf0fe93cdb046454191a621ed71dcbb -X main.date=2026-12-25"
GO_QNX_TAGS="github.com/atotto/clipboard clipboard_unix.go
github.com/mattn/go-isatty isatty_bsd.go -isatty_others.go
golang.org/x/term term_unix.go term_unix_bsd.go -term_unsupported.go
github.com/sirupsen/logrus terminal_check_bsd.go
github.com/spf13/afero const_bsds.go -const_win_unix.go
github.com/adrg/xdg paths_unix.go
github.com/adrg/xdg/internal/pathutil pathutil_unix.go
github.com/adrg/xdg/internal/userdirs config_unix.go
github.com/stefanhaller/tcell/v3 tscreen_unix.go
github.com/stefanhaller/tcell/v3/tty tty_unix.go stdin_unix.go nonblock_bsd.go
github.com/cloudfoundry/jibber_jabber jibber_jabber_unix.go
github.com/creack/pty -pty_unsupported.go -ioctl_inner.go"
source "$RECIPE_DIR/lazygit/files/go-cli.sh"
do_patch() { go_cli_patch; }
do_configure() { :; }
do_build() { go_cli_build lazygit .; }
do_install() {
  local D="$STAGE$PREFIX"
  install -Dm755 "$B/out/lazygit" "$D/bin/lazygit"
  install -d "$D/share/doc/lazygit/keybindings"
  install -m644 "$S/README.md" "$S/LICENSE" "$S"/docs/*.md "$D/share/doc/lazygit/"
  install -m644 "$S"/docs/keybindings/*_en.md "$D/share/doc/lazygit/keybindings/"
  go_cli_licenses .
}
