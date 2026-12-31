# gh: GitHub's command line: issues, pull requests, releases, gists, workflow
# runs and any API call (gh api) from the terminal, and "gh auth login" for
# git. Talks to github.com or a GitHub Enterprise server; needs git for the
# commands that work on a clone.
# Pure Go (no cgo), built with the QNX-enabled Go toolchain of ports/go
# (hosttools/go-qnx, from ports/go-cross); go.sum pins the modules
# (files/go-cli.sh). golang.org/x/sys/unix gets QNX files (files/xsys-unix-qnx).
# - No check for a new gh: upstream has it only with the build tag
#   "updateable", which is not set here.
# - Usage data is off unless the user turns it on (go-patches/0003); upstream
#   has it on, with GH_TELEMETRY, DO_NOT_TRACK and "gh config" to turn it off.
# - go-keyring has no QNX backend: gh keeps the token in its own configuration
#   file (hosts.yml, mode 0600), as it does wherever there is no keyring.
VERSION=2.108.0; GIT=https://github.com/cli/cli.git; REF=v2.108.0
COMMIT=2f28d66fec4786d7e0fe6e549407932b73435b81
DEPS="go"
RUNTIME_DEPS="git"
BUILDSYS=custom
GO_LDFLAGS="-X github.com/cli/cli/v2/internal/build.Version=2.108.0 -X github.com/cli/cli/v2/internal/build.Date=2026-12-16"
GO_QNX_TAGS="github.com/atotto/clipboard clipboard_unix.go
github.com/cli/browser -browser_unsupported.go
github.com/mattn/go-isatty isatty_bsd.go -isatty_others.go
golang.org/x/term term_unix.go term_unix_bsd.go -term_unsupported.go
github.com/charmbracelet/x/term term_unix.go term_unix_bsd.go -term_other.go
github.com/charmbracelet/x/termios termios.go termios_bsd.go termios_other.go
charm.land/bubbletea/v2 signals_unix.go tty_unix.go
github.com/muesli/cancelreader cancelreader_select.go cancelreader_unix.go -cancelreader_default.go
github.com/charmbracelet/ultraviolet terminal_unix.go -terminal_other.go tty_unix.go -tty_other.go winch_unix.go -winch_other.go poll_select.go -poll_default.go
github.com/muesli/termenv termenv_unix.go termenv_posix.go constants_unix.go
github.com/sirupsen/logrus terminal_check_bsd.go
github.com/AlecAivazis/survey/v2/terminal runereader_bsd.go"
source "$RECIPE_DIR/gh/files/go-cli.sh"
do_patch() { go_cli_patch; }
do_configure() { :; }
# Completions and manual pages come from the program's own command table: from
# a gh and a gen-docs for the build machine.
do_build() { go_cli_build gh ./cmd/gh && go_cli_host gh ./cmd/gh && go_cli_host gen-docs ./cmd/gen-docs; }
do_install() {
  local D="$STAGE$PREFIX" c="$B/host-config"
  install -Dm755 "$B/out/gh" "$D/bin/gh"
  install -d "$D/share/bash-completion/completions" "$D/share/fish/vendor_completions.d" "$D/share/zsh/site-functions" "$D/share/man/man1" "$D/share/doc/gh"
  export GH_CONFIG_DIR="$c" GH_TELEMETRY=disabled
  "$B/host/gh" completion -s bash > "$D/share/bash-completion/completions/gh" || return 1
  "$B/host/gh" completion -s fish > "$D/share/fish/vendor_completions.d/gh.fish" || return 1
  "$B/host/gh" completion -s zsh > "$D/share/zsh/site-functions/_gh" || return 1
  # gh-copilot.1 names the data directory: the reader's, not the one of the build
  env -u XDG_DATA_HOME HOME='$HOME' "$B/host/gen-docs" --man-page --doc-path "$D/share/man/man1/" || return 1
  install -m644 "$S/README.md" "$S/LICENSE" "$D/share/doc/gh/"
  go_cli_licenses ./cmd/gh
}
