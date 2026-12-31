# net-snmp: the Simple Network Management Protocol: snmpget, snmpwalk, snmpset
# and others to query devices, snmpd, an agent that answers such queries,
# snmptrapd, a receiver of traps, and the libraries; versions 1, 2c and 3.
VERSION=5.9.5.2
TARBALL=https://downloads.sourceforge.net/project/net-snmp/net-snmp/5.9.5.2/net-snmp-5.9.5.2.tar.gz
SHA256=16707719f833184a4b72835dac359ae188123b06b5e42817c00790d7dc1384bf
DEPS="openssl zlib ncurses libpcap"
BUILDSYS=autotools
# parse.c uses regcomp(), a library of its own on QNX.
LDFLAGS_APPEND="-lregex"
# "configure" prints its own arguments into the agent (UCD-SNMP-MIB,
# versionConfigureOptions): none of them names a directory of the build.
CONF_ENV=( LIBS=-lregex )
CONF_ARGS_EXTRA=( --with-defaults --disable-static --with-endianness=little --with-openssl
  --sysconfdir=/usr/local/etc
  --with-default-snmp-version=3 --with-sys-contact=root --with-sys-location=Unknown
  --with-logfile=/usr/local/var/log/snmpd.log
  --with-persistent-directory=/usr/local/var/net-snmp
  # PCRE 1, for the process table, which is not part of this build.
  --without-pcre
  # Perl scripts and modules, which need Net-SNMP's Perl binding.
  --disable-embedded-perl --without-perl-modules --disable-scripts --without-rpm
  # The agent's tables of interfaces, routes, sockets, processes, disks and
  # memory read the kernel of other systems. QNX's agent has the system group,
  # SNMPv3 users and access control, traps, events and schedules, and what an
  # administrator adds: "extend" and "pass" scripts, watched files and logs,
  # proxies and AgentX subagents.
  --enable-mini-agent
  "--with-mib-modules=agentx notification notification-log-mib target agent_mibs disman/event disman/schedule utilities agent/extend ucd-snmp/versioninfo ucd-snmp/pass ucd-snmp/pass_persist ucd-snmp/errormib ucd-snmp/file ucd-snmp/logmatch ucd-snmp/proxy ucd-snmp/dlmod" )
do_install() {
  make -C "$B" DESTDIR="$STAGE" install
  install -Dm644 "$S/COPYING" "$STAGE$PREFIX/share/licenses/net-snmp/COPYING"
  install -Dm644 "$S/EXAMPLE.conf.def" "$STAGE$PREFIX/share/doc/net-snmp/snmpd.conf.example"
}
