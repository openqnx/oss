# fzf: an interactive filter for the terminal: it reads lines, narrows them
# while you type (fuzzy matching) and prints the chosen ones; "fzf --filter
# QUERY" does the same without a terminal. With fzf-tmux, the preview script,
# and key bindings and completion for bash, zsh and fish.
# Pure Go (no cgo), built with the QNX-enabled Go toolchain of ports/go
# (hosttools/go-qnx, from ports/go-cross); go.sum pins the modules
# (files/go-cli.sh). golang.org/x/sys/unix gets QNX files (files/xsys-unix-qnx).
# Only the default renderer: the optional tcell one (build tag "tcell") is for
# Windows.
VERSION=0.77.0; GIT=https://github.com/junegunn/fzf.git; REF=v0.77.0
COMMIT=d93e5f50dda634a158f4f857a8df397a3e22c4a8
DEPS="go"
BUILDSYS=custom
GO_LDFLAGS="-X main.version=0.77.0 -X main.revision=d93e5f50"
GO_QNX_TAGS="github.com/mattn/go-isatty isatty_bsd.go -isatty_others.go
golang.org/x/term term_unix.go term_unix_bsd.go -term_unsupported.go"
source "$RECIPE_DIR/fzf/files/go-cli.sh"
do_patch() { go_cli_patch; }
do_configure() { :; }
do_build() { go_cli_build fzf .; }
do_install() {
  local D="$STAGE$PREFIX"
  install -Dm755 "$B/out/fzf" "$D/bin/fzf"
  install -m755 "$S/bin/fzf-tmux" "$S/bin/fzf-preview.sh" "$D/bin/"
  install -d "$D/share/man/man1" "$D/share/fzf/shell" "$D/share/doc/fzf"
  install -m644 "$S/man/man1/fzf.1" "$S/man/man1/fzf-tmux.1" "$D/share/man/man1/"
  install -m644 "$S"/shell/{key-bindings,completion}.{bash,zsh,fish} "$D/share/fzf/shell/"
  install -m644 "$S/README.md" "$S/ADVANCED.md" "$S/CHANGELOG.md" "$S/LICENSE" "$D/share/doc/fzf/"
  go_cli_licenses .
}
