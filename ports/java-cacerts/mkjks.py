#!/usr/bin/env python3
"""mkjks.py <bundle.pem> <out> [<epoch>]: a Java "cacerts" keystore (JKS) of
every certificate in a PEM bundle, as trusted-certificate entries.

What p11-kit's `trust extract --format=java-cacerts` writes on QNX's own
package; written here because this tree's p11-kit has no trust tool. The
format is the JDK's sun.security.provider.JavaKeyStore: magic 0xFEEDFEED,
version 2, the entry count, per entry tag 2 (trusted certificate), alias
(Java modified UTF-8, which equals UTF-8 for these names), creation time in
milliseconds, "X.509" and the DER certificate; then the integrity check
SHA-1(password as UTF-16BE + "Mighty Aphrodite" + everything before it), with
the JDK's default cacerts password "changeit".

Aliases are the certificates' titles in the curl/Mozilla bundle, lowercased as
keytool stores JKS aliases ("isrg root x1"); a repeated title gets " 2", " 3".
The creation time is <epoch> (seconds), so the same bundle gives the same file.
"""
import base64
import hashlib
import re
import struct
import sys


def certs(text):
    # A title line, a line of '=', optional '#' lines, then the PEM block.
    pat = re.compile(r"^([^\n#=][^\n]*)\n=+\n(?:#[^\n]*\n)*"
                     r"-----BEGIN CERTIFICATE-----\n(.*?)-----END CERTIFICATE-----",
                     re.M | re.S)
    for m in pat.finditer(text):
        yield m.group(1).strip(), base64.b64decode("".join(m.group(2).split()))


def utf(s):
    b = s.encode("utf-8")
    return struct.pack(">H", len(b)) + b


def main():
    src, out = sys.argv[1], sys.argv[2]
    when = int(sys.argv[3]) * 1000 if len(sys.argv) > 3 else 0
    text = open(src, encoding="utf-8").read()
    entries, seen = [], {}
    for title, der in certs(text):
        alias = title.lower()
        seen[alias] = seen.get(alias, 0) + 1
        if seen[alias] > 1:
            alias = "%s %d" % (alias, seen[alias])
        entries.append((alias, der))
    total = text.count("-----BEGIN CERTIFICATE-----")
    if not entries or len(entries) != total:
        sys.exit("mkjks: %d of %d certificates parsed from %s" % (len(entries), total, src))
    body = struct.pack(">III", 0xFEEDFEED, 2, len(entries))
    for alias, der in entries:
        body += struct.pack(">I", 2) + utf(alias) + struct.pack(">Q", when)
        body += utf("X.509") + struct.pack(">I", len(der)) + der
    digest = hashlib.sha1("changeit".encode("utf-16-be") + b"Mighty Aphrodite" + body).digest()
    with open(out, "wb") as f:
        f.write(body + digest)
    print("mkjks: %d certificates -> %s" % (len(entries), out))


if __name__ == "__main__":
    main()
