# yq: reads, changes and converts YAML, JSON, XML, TOML, properties, CSV and
# TSV files with jq-like expressions (yq '.a.b[0]' FILE, yq -i '.x = 1' FILE,
# yq -o json FILE). This is Mike Farah's yq, one program in Go; the Python
# "yq" (a wrapper around jq) is a different program with the same name.
# Pure Go (no cgo), built with the QNX-enabled Go toolchain of ports/go
# (hosttools/go-qnx, from ports/go-cross); go.sum pins the modules
# (files/go-cli.sh). golang.org/x/sys/unix gets QNX files (files/xsys-unix-qnx).
VERSION=4.55.1; GIT=https://github.com/mikefarah/yq.git; REF=v4.55.1
COMMIT=c445872bc57a912fb752f753abb620fd249f8f09
DEPS="go"
BUILDSYS=custom
GO_QNX_TAGS="github.com/mattn/go-isatty isatty_bsd.go -isatty_others.go"
source "$RECIPE_DIR/yq/files/go-cli.sh"
do_patch() { go_cli_patch; }
do_configure() { :; }
# The shell completion files are printed by the program itself: a second yq,
# for the build machine, prints them. The manual page is not in the source
# (upstream makes it from its web pages with pandoc): "yq --help" and
# https://mikefarah.gitbook.io/yq/ have the text.
do_build() { go_cli_build yq . && go_cli_host yq .; }
do_install() {
  local D="$STAGE$PREFIX"
  install -Dm755 "$B/out/yq" "$D/bin/yq"
  install -d "$D/share/bash-completion/completions" "$D/share/fish/vendor_completions.d" "$D/share/zsh/site-functions" "$D/share/doc/yq"
  "$B/host/yq" completion bash > "$D/share/bash-completion/completions/yq" || return 1
  "$B/host/yq" completion fish > "$D/share/fish/vendor_completions.d/yq.fish" || return 1
  "$B/host/yq" completion zsh > "$D/share/zsh/site-functions/_yq" || return 1
  install -m644 "$S/README.md" "$S/LICENSE" "$D/share/doc/yq/"
  go_cli_licenses .
}
