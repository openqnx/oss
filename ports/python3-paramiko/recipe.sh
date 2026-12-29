# paramiko: the SSH2 protocol in Python -- SSHClient (connect, exec_command,
# invoke_shell, host key policies, known_hosts), the Transport underneath
# (key exchange, ciphers, channels, port forwarding), SFTP client and
# server, server mode (ServerInterface), keys (RSA, ECDSA, Ed25519; OpenSSH
# and PEM private key files, certificates), the SSH agent and ssh_config
# parsing. Fabric is built on it. The cryptography is python3-cryptography
# (OpenSSL), python3-pynacl (Ed25519) and python3-bcrypt (encrypted OpenSSH
# keys).
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=5.1.0
TARBALL=https://files.pythonhosted.org/packages/13/45/fa0e8d70cb25d2dae06bc238e580a84834f6ca53a4e2408cccc19a78db7b/paramiko-5.1.0-py3-none-any.whl
SHA256=d9fe6d67a9d0bbf3eb85b051d26ab850b678c02d060f32915b944e5ca6d0d9e1
DEPS="python3 python3-bcrypt python3-cryptography python3-invoke python3-pynacl"
# Python modules are imported, not linked: what they need is named here
# (Requires-Dist: bcrypt >= 3.2, cryptography >= 3.3, invoke >= 2.0,
# pynacl >= 1.5). The optional GSS-API support (gssapi, pyasn1) is not
# ported.
RUNTIME_DEPS="python3 python3-bcrypt python3-cryptography python3-invoke python3-pynacl"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
