# shfmt: formats shell scripts (POSIX sh, bash, mksh, bats, zsh): prints the
# formatted text, lists (-l) or rewrites (-w) the files that differ, shows the
# difference (-d), and prints a script's syntax tree as JSON (--to-json).
# Pure Go (no cgo), built with the QNX-enabled Go toolchain of ports/go
# (hosttools/go-qnx, from ports/go-cross); go.sum pins the modules
# (files/go-cli.sh). golang.org/x/sys/unix gets QNX files (files/xsys-unix-qnx).
VERSION=3.15.0; GIT=https://github.com/mvdan/sh.git; REF=v3.15.0
COMMIT=967d10da4ad3279b595dfe8cb514839b2c443314
DEPS="go"
BUILDSYS=custom
GO_LDFLAGS="-X main.releaseVersion=v3.15.0"
GO_QNX_TAGS="golang.org/x/term term_unix.go term_unix_bsd.go -term_unsupported.go"
source "$RECIPE_DIR/shfmt/files/go-cli.sh"
do_patch() { go_cli_patch; }
do_configure() { :; }
# The manual page is scdoc source: a scdoc for the build machine, from the
# release that ports/scdoc builds.
SCDOC=1.11.3; SCDOC_SHA256=4c5c6136540384e5455b250f768e7ca11b03fdba1a8efc2341ee0f1111e57612
do_build() {
  local t="$WS/dist/scdoc-$SCDOC.tar.gz" h="$B/host-scdoc"
  go_cli_build shfmt ./cmd/shfmt || return 1
  mkdir -p "$h" || return 1
  [ -f "$t" ] || curl -fsSL --retry 3 -o "$t" "https://git.sr.ht/~sircmpwn/scdoc/archive/$SCDOC.tar.gz" || return 1
  echo "$SCDOC_SHA256  $t" | sha256sum -c - || { rm -f "$t"; return 1; }
  tar -xzf "$t" -C "$h" --strip-components=1 || return 1
  env -u CFLAGS -u LDFLAGS -u CPPFLAGS make -C "$h" CC=gcc LDFLAGS= scdoc || return 1
  "$h/scdoc" < "$S/cmd/shfmt/shfmt.1.scd" > "$B/out/shfmt.1"
}
do_install() {
  local D="$STAGE$PREFIX"
  install -Dm755 "$B/out/shfmt" "$D/bin/shfmt"
  install -Dm644 "$B/out/shfmt.1" "$D/share/man/man1/shfmt.1"
  install -d "$D/share/doc/shfmt"
  install -m644 "$S/README.md" "$S/CHANGELOG.md" "$S/LICENSE" "$D/share/doc/shfmt/"
  go_cli_licenses ./cmd/shfmt
}
