# Steps shared by the recipes of command-line programs written in Go: the
# modules patched for QNX, the cross build and the license notices of the
# modules linked into the program. Sourced by recipe.sh, which sets
#   GO_QNX_TAGS  "<directory> <file>..." lines: files whose
#                build constraint gets qnx added, or, with a leading "-",
#                excluded
#   GO_TAGS      build tags; GO_LDFLAGS: more linker flags (-X ...)
#
# The compiler is the Linux-hosted Go with the QNX ports (hosttools/go-qnx)
# that the go component builds or unpacks (ports/go, ports/go-cross): it is
# there once go is built. A pure Go program (no cgo) needs neither qcc nor
# anything from the staging tree.
# The modules are those go.sum pins: "go mod vendor" fetches them through the
# module proxy and checks them, and the build runs with GOPROXY=off.
#
# golang.org/x/sys/unix has no QNX files; files/xsys-unix-qnx/ adds them: the
# names of Go's own syscall package for QNX, and the libc calls that package
# does not export (ioctl, the *at functions, select, poll, pseudo terminals).
GOQNX="$WS/hosttools/go-qnx"
_goarch() { [ "$QNX_CPU" = aarch64 ] && echo arm64 || echo amd64; }
# The build environment's CC, CFLAGS ... are for C projects: Go must not see
# them. Go's telemetry (local counters by default) is off.
_go() {
  local h="${GO_HOME:-$BUILD_DIR/go-home}"
  mkdir -p "$h/.config/go/telemetry" "$h/tmp" && echo off > "$h/.config/go/telemetry/mode"
  env -u CC -u CXX -u CPP -u AR -u LD -u CFLAGS -u CXXFLAGS -u CPPFLAGS -u LDFLAGS \
    -u CGO_CFLAGS -u CGO_CPPFLAGS -u CGO_CXXFLAGS -u CGO_LDFLAGS -u PKG_CONFIG \
    -u GOROOT -u GOBIN -u GOFLAGS -u GOENV -u GOEXPERIMENT -u GO111MODULE -u XDG_CONFIG_HOME \
    HOME="$h" TMPDIR="$h/tmp" GOCACHE="${GO_CACHE:-$h/cache}" GOMODCACHE="${GOMODCACHE:-$HOME/go/pkg/mod}" \
    GOTOOLCHAIN=local GOPROXY="${GO_PROXY:-off}" CGO_ENABLED=0 "$GOQNX/bin/go" "$@"
}
go_cli_patch() {
  local d f t n
  [ -x "$GOQNX/bin/go" ] || { echo "!! no $GOQNX: build the go component first (scripts/qnxbuild -f go)"; return 1; }
  ( cd "$SRCROOT" && { [ -d vendor ] || GO_PROXY=https://proxy.golang.org _go mod vendor -v; } ) || return 1
  if [ -d "$SRCROOT/vendor/golang.org/x/sys/unix" ]; then
    cp "$RECIPE_DIR/$NAME"/files/xsys-unix-qnx/*.go "$RECIPE_DIR/$NAME"/files/xsys-unix-qnx/*.s "$SRCROOT/vendor/golang.org/x/sys/unix/" || return 1
  fi
  while read -r d f; do
    [ -n "$d" ] || continue
    [ ! -d "$SRCROOT/vendor/$d" ] || d=vendor/$d
    for t in $f; do
      n=${t#-}
      # an old file with "// +build" lines only: write the same constraint anew
      if [ -e "$SRCROOT/$d/$n" ] && ! grep -q '^//go:build ' "$SRCROOT/$d/$n"; then "$GOQNX/bin/gofmt" -w "$SRCROOT/$d/$n"; fi
      grep -q '^//go:build ' "$SRCROOT/$d/$n" || { echo "!! no build constraint: $d/$n"; return 1; }
      if [ "$n" = "$t" ]; then sed -i -E 's#^//go:build (.*)$#//go:build (\1) || qnx#; /^\/\/ \+build /d' "$SRCROOT/$d/$n"
      else sed -i -E 's#^//go:build (.*)$#//go:build (\1) \&\& !qnx#; /^\/\/ \+build /d' "$SRCROOT/$d/$n"; fi
      echo "-- qnx build constraint: $d/$t"
    done
  done <<<"${GO_QNX_TAGS:-}"
  [ ! -d "$RECIPE_DIR/$NAME/files/overlay" ] || cp -r "$RECIPE_DIR/$NAME/files/overlay/." "$SRCROOT/" || return 1
  for f in "$RECIPE_DIR/$NAME"/go-patches/*.patch; do
    [ -e "$f" ] || continue
    echo "-- module patch $(basename "$f")"; patch -p1 -d "$SRCROOT" < "$f" || return 1
  done
}
# go_cli_build <program> <package>: stripped, without the build's directories
go_cli_build() {
  mkdir -p "$B/out" && cd "$S" || return 1
  GO_CACHE="$B/cache" GOOS=qnx GOARCH="$(_goarch)" _go build -mod=vendor -trimpath -buildvcs=false \
    -tags "${GO_TAGS:-}" -ldflags "-s -w ${GO_LDFLAGS:-}" -gcflags=all=-e -o "$B/out/$1" "$2" || return 1
  local h m; h=$(LC_ALL=C readelf -h -l -d "$B/out/$1") || return 1
  [ "$QNX_CPU" = aarch64 ] && m=AArch64 || m=X86-64
  grep -Eq "Machine:.*$m" <<<"$h" && grep -q 'interpreter: /usr/lib/ldqnx-64.so.2' <<<"$h" \
    || { echo "!! $1: not a QNX $m program"; return 1; }
  echo "-- $1: $m, needs$(sed -n 's/.*(NEEDED).*\[\(.*\)\]/ \1/p' <<<"$h" | tr -d '\n')"
}
# The same program for the build machine, to print the files that the
# target's program would print about itself (completions, manual pages).
go_cli_host() {
  mkdir -p "$B/host" && cd "$S" || return 1
  GO_CACHE="$B/cache" _go build -mod=vendor -trimpath -buildvcs=false -tags "${GO_TAGS:-}" \
    -ldflags "${GO_LDFLAGS:-}" -o "$B/host/$1" "$2"
}
# THIRD-PARTY-LICENSES: the notices of every module compiled into the program
# and of Go's standard library, from the sources that were built.
go_cli_licenses() {
  ( cd "$S" && GO_CACHE="$B/cache" GOOS=qnx GOARCH="$(_goarch)" _go list -mod=vendor -tags "${GO_TAGS:-}" -deps \
      -f '{{with .Module}}{{if not .Main}}{{.Path}}	{{.Version}}	{{$.Root}}{{end}}{{end}}' "$1" ) \
    | awk -F'\t' -v v="$SRCROOT/vendor" 'NF>1{print $1 "\t" $2 "\t" v "/" $1}' | sort -u > "$B/modules.txt" || return 1
  python3 "$RECIPE_DIR/$NAME/files/notices.py" go "$NAME" "$B/modules.txt" "$GOQNX" \
    > "$STAGE$PREFIX/share/doc/$NAME/THIRD-PARTY-LICENSES"
}
