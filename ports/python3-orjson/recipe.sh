# orjson: a fast JSON library for Python -- dumps() to bytes and loads(),
# with native support for dataclasses, datetime, UUID, enum and numpy
# arrays, strict about RFC 8259. FastAPI and many others use it when it is
# installed.
# A Rust extension module (pyo3-ffi, with the yyjson parser in C compiled by
# the cc crate) built with maturin for the QNX target (scripts/lib/pyrust.sh);
# Cargo.lock in the source distribution pins the crates. Default features
# only: the "nightly" and "unwind" features are not used, and the AVX-512
# string routines the build script enables on x86_64 are chosen at run time.
VERSION=3.13.0
TARBALL=https://files.pythonhosted.org/packages/f2/72/380b97dc45bd162d23afe5194721ef678d9eac7cfaa549fe2873f7f0a518/orjson-3.13.0.tar.gz
SHA256=d1de5eb04485110c5da4c657e49168995d55e076b1ce60f1a042e254f4186c4f
DEPS="python3 python3-maturin rust"
RUNTIME_DEPS="python3"
BUILDSYS=custom
source "$WS/scripts/lib/pyrust.sh"
# libc held at 0.2.191 (the lock has 0.2.190), target-lexicon at 0.13.6
# with crate-patches/ (the lock has 0.13.5; see scripts/lib/pyrust.sh).
# orjson 3.13 declares rust-version 1.95 (ports/rust is 1.100).
# orjson's source archive carries the crates it is built from
# (include/cargo, selected by .cargo/config.toml: no download), among them
# libc 0.2.190, which knows QNX 8 as target_os = "qnx", and target-lexicon
# 0.13.5, which does not: crate-patches/target-lexicon-0.13.5-qnx.patch is
# applied to that copy. cargo checks every file of such a crate against its
# .cargo-checksum.json, so the entries of the changed files are rewritten.
do_fetch() { qnx_py_fetch_sdist; }
do_patch() {
  local d="$SRCROOT/include/cargo/target-lexicon-0.13.5" p
  [ -d "$d" ] || { echo "include/cargo/target-lexicon-0.13.5 missing"; return 1; }
  for p in "$RECIPE_DIR/$NAME/crate-patches"/target-lexicon-0.13.5-*.patch; do
    echo "-- crate patch $(basename "$p")"; patch -p1 --no-backup-if-mismatch -d "$d" < "$p" || return 1
  done
  python3 - "$d" <<'PY'
import hashlib, json, os, sys
d = sys.argv[1]; f = os.path.join(d, ".cargo-checksum.json")
c = json.load(open(f)); n = 0
for name, old in c["files"].items():
    new = hashlib.sha256(open(os.path.join(d, name), "rb").read()).hexdigest()
    if new != old: c["files"][name] = new; n += 1
json.dump(c, open(f, "w"), separators=(",", ":"))
print("-- .cargo-checksum.json: %d entries rewritten" % n)
PY
}
do_configure() { qnx_py_venv; }
do_build() { qnx_maturin_wheel; }
do_install() { qnx_py_install; }
