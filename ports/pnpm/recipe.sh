# pnpm, a Node.js package manager that keeps one content-addressed store and
# links packages from it (JavaScript; runs on the target's Node.js). Ported by
# request; see ports/pnpm/README.md.
# The 10.x line: pnpm 11 and later are native executables, released only for
# Windows, macOS, Linux and the BSDs, with no JavaScript fallback. pnpm 10 is
# one JavaScript bundle (dist/pnpm.cjs). Installed as released into
# lib/node_modules/pnpm, without the four reflink.*.node addons it carries
# (prebuilt for macOS and Windows only; elsewhere pnpm copies instead).
VERSION=10.34.9
TARBALL=https://registry.npmjs.org/pnpm/-/pnpm-10.34.9.tgz
SHA256=7e8a946108e7baab119e51d27c24d6178b46545422643dbc91e34e2f1ee32e0f
DEPS="nodejs"
RUNTIME_DEPS="nodejs"
BUILDSYS=custom
do_build() { :; }
# bin/pnpm and bin/pnpx are small sh launchers, not links to the .cjs files:
# those start with "#!/usr/bin/env node", and a QNX image has no /usr/bin/env.
# The launchers run the node next to them (bin/node of the nodejs package)
# and default PNPM_MAX_WORKERS to 1 (see the launcher's comment).
pnpm_launcher() {
  printf '#!/bin/sh\n# pnpm launcher: runs %s with the node next to it (no /usr/bin/env on QNX).\n# One unpacking worker unless PNPM_MAX_WORKERS says otherwise: with several\n# node worker threads at once, node aborts on QNX ("Failed to reserve virtual\n# memory for CodeRange"); one worker works.\n: "${PNPM_MAX_WORKERS:=1}"; export PNPM_MAX_WORKERS\nd=$(dirname "$0")\nexec "$d/node" "$d/../lib/node_modules/pnpm/bin/%s" "$@"\n' "$1" "$1" > "$2" && chmod 755 "$2"
}
do_install() { install -d "$STAGE$PREFIX/lib/node_modules/pnpm" "$STAGE$PREFIX/bin" && cp -a "$S/." "$STAGE$PREFIX/lib/node_modules/pnpm/" && \
  rm -f "$STAGE$PREFIX"/lib/node_modules/pnpm/dist/reflink.*.node && \
  rm -f "$STAGE$PREFIX/bin/pnpm" "$STAGE$PREFIX/bin/pnpx" && \
  pnpm_launcher pnpm.cjs "$STAGE$PREFIX/bin/pnpm" && pnpm_launcher pnpx.cjs "$STAGE$PREFIX/bin/pnpx"; }
