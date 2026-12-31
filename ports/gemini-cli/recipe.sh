# Gemini CLI, Google's command-line AI agent for the Gemini models
# (JavaScript; runs on the target's Node.js). It needs a Google account or an
# API key, and a network connection: without them only --version, --help and
# the settings/extension subcommands do anything.
# The package is the npm release as published: one esbuild bundle (bundle/)
# with every JavaScript dependency inside it and no node_modules. Nothing is
# compiled, so both architectures get the same files.
# The release names three native addons as optional dependencies: node-pty and
# @lydell/node-pty (pseudo-terminals for the shell tool; the latter with five
# per-platform prebuilt packages, eight entries in all) and @github/keytar
# (the desktop keyring). They are not part of the tarball and are not
# installed here; the bundle loads them with import() inside try/catch and
# falls back to child_process and to its encrypted credentials file.
VERSION=0.74.1
TARBALL=https://registry.npmjs.org/@google/gemini-cli/-/gemini-cli-0.74.1.tgz
SHA256=12d15ca4ec5e94022ef7a82ea18328beb3c785d3cdb5fc1c42504f84bf2ae412
DEPS="nodejs"
# bash: the agent's shell tool runs every command as "bash -c <command>".
RUNTIME_DEPS="nodejs bash"
BUILDSYS=custom
do_build() { :; }
# Where npm install -g would put it.
GEMINI_MOD=lib/node_modules/@google/gemini-cli
# The release carries the chunks of several esbuild runs: 96 *.js files at
# the top of bundle/, of which bundle/gemini.js reaches 42 (27.0 MB). The
# other 54 (70.4 MB) cannot be reached from gemini.js: they import each
# other, but no file that stays names one of them. Most are same-sized
# copies of kept chunks under other hash names; eight have no kept chunk of
# the same size. Keep a top-level file only if its file name occurs in a file
# already kept, starting from gemini.js (esbuild writes chunk imports as
# literal "./name.js" strings). The directories under bundle/ (the worker,
# the bundled DevTools MCP server, documentation, examples, policies) are
# left as released. Fails rather than installs if the entry point or the
# expected shape is not there, so a release laid out differently is noticed.
gemini_prune_chunks() {
  ( cd "$1" && [ -f gemini.js ] || exit 1
    keep=" gemini.js "; todo=gemini.js
    while [ -n "$todo" ]; do
      next=
      for n in $(cat $todo | grep -oE '[A-Za-z0-9_-]+\.js' | sort -u); do
        case "$keep" in *" $n "*) continue;; esac
        [ -f "$n" ] || continue
        keep="$keep$n "; next="$next $n"
      done
      todo=$next
    done
    kept=0
    for f in *.js; do
      case "$keep" in *" $f "*) kept=$((kept+1));; *) rm -f "$f";; esac
    done
    echo "gemini-cli: kept $kept top-level bundle files"
    [ "$kept" -ge 10 ] )
}
# bin/gemini is a small sh launcher, not a link to bundle/gemini.js: that
# starts with "#!/usr/bin/env node", and a QNX image has no /usr/bin/env.
# What the launcher sets (the approach of the QNX launcher for Gemini CLI,
# github.com/qnx/gemini-cli-qnx, Apache-2.0, done here with the bundle's own
# environment switches and no module-loader hook):
#  - GEMINI_CLI_NO_RELAUNCH=1: by default the CLI starts itself a second time
#    with --max-old-space-size set to half of the RAM; the QNX launcher's
#    notes report a V8 allocation failure in that second node on a QNX
#    virtual machine. The CLI then runs in the first process. It
#    asks for a restart (after a login or a trust change) with exit status
#    199, which the parent process would have handled; the launcher's loop
#    does that instead.
#  - GEMINI_PTY_INFO=child_process: do not look for the node-pty addons; the
#    shell tool uses child_process. Kept if already set.
#  - GEMINI_FORCE_FILE_STORAGE=true: do not look for the keyring addon;
#    credentials go to the encrypted file under ~/.gemini. Kept if already set.
#  - GEMINI_CLI_SYSTEM_DEFAULTS_PATH: the package's own defaults file, which
#    turns off the automatic update. The CLI would otherwise take itself for
#    a global npm install and run "npm install -g @google/gemini-cli@<new>"
#    in the background, replacing the packaged files. The notice about a new
#    release stays. System defaults are the lowest settings layer, so the
#    user's settings.json still overrides it; not set if the variable is
#    already set or /etc/gemini-cli/system-defaults.json exists.
gemini_launcher() {
  cat > "$1" <<'EOF'
#!/bin/sh
# gemini launcher: runs the Gemini CLI bundle with the node next to it (no
# /usr/bin/env on QNX), in one process, and restarts it when it asks to.
d=$(dirname "$0")
m="$d/../lib/node_modules/@google/gemini-cli"
# One process: no relaunch with a larger V8 heap (reported to fail on QNX).
GEMINI_CLI_NO_RELAUNCH=1; export GEMINI_CLI_NO_RELAUNCH
# No pseudo-terminal or keyring addons in this package.
: "${GEMINI_PTY_INFO:=child_process}"; export GEMINI_PTY_INFO
: "${GEMINI_FORCE_FILE_STORAGE:=true}"; export GEMINI_FORCE_FILE_STORAGE
# Packaged install: no self-update through npm unless the user enables it.
if [ -z "$GEMINI_CLI_SYSTEM_DEFAULTS_PATH" ] && [ ! -f /etc/gemini-cli/system-defaults.json ]; then
  GEMINI_CLI_SYSTEM_DEFAULTS_PATH="$m/system-defaults.json"; export GEMINI_CLI_SYSTEM_DEFAULTS_PATH
fi
# Exit status 199 is the CLI's request to be started again.
while :; do
  "$d/node" "$m/bundle/gemini.js" "$@"
  rc=$?
  [ "$rc" -eq 199 ] || exit "$rc"
done
EOF
  chmod 755 "$1"
}
# .qnxbuild-source is the build's own stamp in the source directory, not a
# file of the release.
do_install() { install -d "$STAGE$PREFIX/$GEMINI_MOD" "$STAGE$PREFIX/bin" && cp -a "$S/." "$STAGE$PREFIX/$GEMINI_MOD/" && \
  rm -f "$STAGE$PREFIX/$GEMINI_MOD/.qnxbuild-source" && \
  gemini_prune_chunks "$STAGE$PREFIX/$GEMINI_MOD/bundle" && \
  printf '{\n  "general": {\n    "enableAutoUpdate": false\n  }\n}\n' > "$STAGE$PREFIX/$GEMINI_MOD/system-defaults.json" && \
  rm -f "$STAGE$PREFIX/bin/gemini" && gemini_launcher "$STAGE$PREFIX/bin/gemini"; }
