#!/usr/bin/env python3
"""notices.py cargo <port> <crates.txt> <cargo home> <source> <rust>
   notices.py go    <port> <modules.txt> <goroot>

Prints the license notices of what is linked into a program: one entry for
each different text, headed by the packages that carry it. Stops when a
package has neither a license file nor a license named in its manifest.
crates.txt: "name vX.Y.Z (path)<TAB>license"; modules.txt:
"module<TAB>version<TAB>directory".
"""
import glob, os, re, sys

NAMES = re.compile(r"^(licen[cs]e|copying|copyright|notice|unlicense|patents|authors|ofl)([-_. ].*)?$", re.I)
SKIP = re.compile(r"\.(rs|go|py|toml|html|tmpl|sh)$", re.I)


def texts(top, deep):
    found = []
    for root, dirs, files in os.walk(top):
        rel = os.path.relpath(root, top)
        dirs[:] = sorted(d for d in dirs if d not in ("testdata", "tests", "test", "fuzz", ".git", "node_modules", "target", "qnx-crates"))
        inlic = re.search(r"(^|/)licen[cs]es?$", rel, re.I)
        if not deep and rel != "." and not inlic:
            if rel.count("/") >= 4:
                dirs[:] = []
        for f in sorted(files):
            if (NAMES.match(f) or inlic) and not SKIP.search(f):
                p = os.path.join(root, f)
                with open(p, "rb") as h:
                    t = h.read().decode("utf-8", "replace").replace("\r\n", "\n").strip()
                if t:
                    found.append((os.path.relpath(p, top), t))
    return found


def cargo(args):
    port, listing, home, src, rust = args
    seen, out = set(), []
    for line in open(listing, encoding="utf-8"):
        line = line.rstrip("\n")
        if not line.strip():
            continue
        head, _, lic = line.partition("\t")
        lic = lic.replace(" (*)", "").strip()
        m = re.match(r"(\S+) v(\S+)(?: \((.*)\))?", head)
        name, ver, where = m.group(1), m.group(2), m.group(3)
        if (name, ver) in seen:
            continue
        seen.add((name, ver))
        if where and where.startswith("/") and "qnx-crates/" not in where:
            continue  # the program's own source: its license is installed beside this file
        d = where if where and where.startswith("/") else None
        if not d:
            c = glob.glob(f"{home}/registry/src/*/{name}-{ver}") or glob.glob(f"{home}/git/checkouts/{name}-*/*")
            d = c[0] if c else None
        if not d:
            sys.exit(f"no source of {name} {ver}")
        out.append((f"{name} {ver}", lic, texts(d, False)))
    std = []
    for f in ("COPYRIGHT", "LICENSE-MIT", "LICENSE-APACHE"):
        for p in glob.glob(f"{rust}/share/doc/*/{f}")[:1]:
            std.append((f, open(p, encoding="utf-8", errors="replace").read().strip()))
    out.append(("the Rust standard library", "MIT OR Apache-2.0", std))
    return port, "crates", out


def go(args):
    port, listing, goroot = args
    out = []
    for line in open(listing, encoding="utf-8"):
        mod, ver, d = line.rstrip("\n").split("\t")
        t = texts(d, True)
        if not t:
            sys.exit(f"no license file in {mod} {ver} ({d})")
        out.append((f"{mod} {ver}", "", t))
    out.append(("the Go standard library", "BSD-3-Clause",
                [(f, open(f"{goroot}/{f}", encoding="utf-8").read().strip()) for f in ("LICENSE", "PATENTS")]))
    return port, "modules", out


def main():
    port, what, entries = {"cargo": cargo, "go": go}[sys.argv[1]](sys.argv[2:])
    bytext, order, bad = {}, [], []
    print(f"Third-party software in {port}\n\nThe program is linked statically from the {what} below. Their license notices\nfollow, each text once.\n")
    for who, lic, found in sorted(entries):
        note = "" if found else "  (no license file in the package)"
        if not found and not lic:
            bad.append(who)
        print(f"  {who}{'  ' + lic if lic else ''}{note}")
        for name, t in found:
            key = re.sub(r"\s+", " ", t)
            if key not in bytext:
                bytext[key] = (t, [])
                order.append(key)
            bytext[key][1].append(f"{who}: {name}")
    if bad:
        sys.exit("no license information: " + ", ".join(bad))
    for key in order:
        t, who = bytext[key]
        print("\n" + "=" * 78)
        for w in who:
            print(w)
        print("-" * 78 + "\n" + t)


main()
