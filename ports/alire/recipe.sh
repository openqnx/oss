# alire: alr, the command-line tool of Alire, the source package manager for Ada and SPARK
# (crates from the community index or from private indexes, dependency solving, builds
# with GPRbuild), running on QNX.
#
# alr itself has no compiler: on the target it drives the gnat and gprbuild components as
# "external" tools, the way it does on FreeBSD and OpenBSD (the compilers that the
# community index offers for download are Linux, macOS and Windows programs).
#   - gprbuild is in /usr/local/bin. GNAT lives in /usr/local/gnat/bin, which is not in
#     the default PATH; when the PATH has no gnat, alr puts that directory in front of the
#     PATH of its own process and of the builds it starts (patch 0001), so nothing has to be
#     set up. As for GNAT itself, QNX's headers and link libraries must be in
#     /usr/local/qnx-sysroot (scripts/target-sysroot, see the gnat component).
#   - The index says how to detect them (crates gnat_external and gprbuild). With network
#     access alr fetches the community index with git on first use, and
#     "alr toolchain --select" then offers gnat_external and gprbuild as found.
#   - Without network access:
#       alr settings --global --set index.auto_community false
#       alr index --add /usr/local/share/alire/toolchain-index --name toolchain
#     adds a small index with just these two definitions (the ones of the community
#     index); private indexes with crates can be added next to it the same way.
# The operating system of manifests (case(os)) and of crate configurations
# (Alire_Host_OS) is "qnx"; host-arch is x86_64 or aarch64.
#
# Programs alr runs by name: gprbuild and gnat (builds), git (indexes, crates kept in git),
# curl (crates published as archives), tar and unzip (unpacking them; GNU tar finds the
# compression by itself), uname.
#
# License: GPL-3.0-only. LICENSE.txt is the text of version 3; no source file has a
# license header and the manifest (alire.toml) names no license, so nothing says
# "or any later version".
# The libraries linked into alr (the 23 repositories
# under deps/, pinned by the release) are LGPL-3.0, MIT, MIT or Apache-2.0 with the LLVM
# exception, GPL-3.0-or-later with the GCC Runtime Library Exception (GNATCOLL, part of
# CLIC), GPL-2.0-or-later with a linking exception (XML EZ Out), BSD-3-Clause (ada-toml)
# and WTFPL (si_units); their license files are installed in share/doc/alire/deps.
# Three of them carry a license file that is not the license their manifest names:
# diskflags (file: AGPL-3.0, manifest: MIT), semantic_versioning (file: GPL-3.0, manifest:
# LGPL-3.0-only), cstrings (file: LGPL-3.0, manifest: MIT or Apache-2.0 with the LLVM
# exception). All of these can be combined into a GPL-3.0 program. den, lml, umwi, xmlezout
# and yeison have no license file; the license is in their manifest or source headers.
#
# Built with upstream's project file for a build without alr (alr_env.gpr), in release
# mode, by the GPRbuild of the build machine and the GNAT cross compiler (ada-env.sh of
# the gprbuild component).
VERSION=2.1.1; GIT=https://github.com/alire-project/alire.git; REF=v2.1.1
BUILDSYS=custom
DEPS="gnat-runtime gprbuild"
# run by name, never linked
RUNTIME_DEPS="gnat gprbuild git curl tar unzip"
. "$WS/ports/gprbuild/files/ada-env.sh"
_ALR_COMMIT=fa9a1a9971d159f8cb2b8007dbb73e9e029fc109   # v2.1.1

do_patch() {
  # the tag must still be the commit that "alr version" will report
  if [ -e "$SRCROOT/.git" ]; then
    [ "$(git -C "$SRCROOT" rev-parse HEAD)" = "$_ALR_COMMIT" ] || { echo "!! $REF is not $_ALR_COMMIT"; return 1; }
  fi
  # den's own test material has symbolic links that point to themselves and to parent
  # directories; nothing of it is built, and tools that follow links never come back
  find "$SRCROOT/deps/den" -type l -delete || return 1
  # What upstream's scripts/version-patcher.sh writes before a build (it needs git and a
  # GNAT for the build machine): the commit, and whether the tree had changes.
  sed -i -e 's/\(Commit  : constant String := \)"unknown"/\1"'$_ALR_COMMIT'"/' \
         -e 's/\(Changes : constant String := \)"unknown"/\1"QNX patches"/' "$SRCROOT/src/alire/alire-meta.ads" \
    && grep -q "\"$_ALR_COMMIT\"" "$SRCROOT/src/alire/alire-meta.ads" \
    && grep -q '"QNX patches"' "$SRCROOT/src/alire/alire-meta.ads"
}
# gprbuild writes its object directories into the source tree: build in a copy
do_configure() { rm -rf "$B" && cp -a "$S" "$B"; }
do_build() {
  ada_env || return 1; cd "$B" || return 1
  # every project alr needs is in this tree (alr_env.gpr names the directories); nothing
  # of the same name in staging (gnatcoll) may be taken instead
  unset GPR_PROJECT_PATH GPR_PROJECT_PATH_FILE
  # ALIRE_OS=qnx: patch 0001. Release mode as upstream's releases; its style checks are for
  # development (they make every warning an error). BUILD=PROD: the same for GNATCOLL.
  # GNATCOLL_MMAP=no: GNATCOLL.Mmap passes the Linux numbers of PROT_READ/PROT_WRITE to
  #   mmap and calls madvise, which QNX names posix_madvise; without mmap it reads files.
  # -gnatwn: some dependencies ask for warnings as errors in their own switches (den); a
  #   compiler of another version than theirs must not stop on a new warning.
  # -static-libgcc and no run path (-R): alr needs nothing but QNX's own libraries.
  # stack-size: the solver recurses deeply, and a QNX program gets a small main stack
  #   unless the link asks for more (8 MiB, the default on Linux). With that request the
  #   linker writes a stack header, which for x86_64 would say "executable" unless told
  #   otherwise; nothing needs that (GNAT passes nested subprograms by descriptor).
  env -u CFLAGS -u CPPFLAGS -u LDFLAGS -u ADAFLAGS \
    gprbuild -p -R -j"$(nproc)" --target="$QNX_TRIPLE" -Palr_env.gpr \
      -XALIRE_OS=qnx -XALIRE_BUILD_MODE=release -XALIRE_STYLE_CHECK_MODE=disabled \
      -XBUILD=PROD -XGNATCOLL_MMAP=no \
      -cargs $QNX_PREFIX_MAP_FLAGS -cargs:Ada -gnatwn \
      -largs -static-libgcc -Wl,-z,stack-size=8388608 -Wl,-z,noexecstack
}
do_install() {
  ada_env nogpr || return 1
  local D="$STAGE$PREFIX" T="$STAGE$PREFIX/share/alire/toolchain-index" F="$S/testsuite/fixtures/system_toolchain_ubuntu" d f
  install -Dm755 "$B/bin/alr" "$D/bin/alr" || return 1
  # no debug sections, as every other package
  "$QNX_TRIPLE-strip" "$D/bin/alr" || return 1
  # no path of the build machine in the program
  if grep -qF -e "$WS" -e "$ADA_CROSS" "$D/bin/alr"; then echo "!! build paths in bin/alr"; return 1; fi
  # upstream's bash completion, to be sourced by who wants it: it runs alr and changes a
  # setting for a moment, which is not for a file that bash loads by itself
  install -Dm644 "$S/scripts/alr-completion.bash" "$D/share/alire/alr-completion.bash" || return 1
  # The index for use without the community index (see above): upstream's own copies of
  # the two definitions (its test suite keeps them), under the index version of this alr.
  install -Dm644 "$F/gn/gnat_external/gnat_external-external.toml" "$T/gn/gnat_external/gnat_external-external.toml" \
    && install -Dm644 "$F/gp/gprbuild/gprbuild-external.toml" "$T/gp/gprbuild/gprbuild-external.toml" || return 1
  f=$(sed -n 's/^ *Community_Branch : constant String := "stable-\([0-9.]*\)";.*/\1/p' "$S/src/alire/alire-index.ads")
  [ -n "$f" ] || { echo "!! no index version in alire-index.ads"; return 1; }
  echo "version = \"$f\"" > "$T/index.toml"
  install -Dm644 "$S/LICENSE.txt" "$D/share/doc/alire/LICENSE.txt" || return 1
  # the licenses of the libraries linked into alr
  for d in "$S"/deps/*/; do
    for f in "$d"LICENSE "$d"COPYING3 "$d"COPYING.RUNTIME; do
      [ -f "$f" ] && { install -Dm644 "$f" "$D/share/doc/alire/deps/$(basename "$d")/$(basename "$f")" || return 1; }
    done
  done
  return 0
}
