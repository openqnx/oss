# cronie: the cron daemon (crond) with crontab(1) for per-user tables, the
# system tables (etc/crontab, etc/cron.d), cronnext (when does each job run
# next) and anacron (daily/weekly/monthly jobs on machines that are not
# always on).
VERSION=1.8.0
TARBALL=https://github.com/cronie-crond/cronie/releases/download/cronie-1.8.0/cronie-1.8.0.tar.gz
SHA256=5092c8604390df268965495198a809e7c76577156d747355cfe3ee2c6535d70b
BUILDSYS=autotools
# Tables and spool live under the prefix like every other daemon here
# (etc/crontab, etc/cron.d, etc/anacrontab, var/spool/cron, var/spool/anacron);
# the PID file is in var/run there, a directory crond does not make itself.
# --enable-syscrontab: read etc/crontab as well as etc/cron.d.
# --with-editor: QNX's vi, what "crontab -e" starts when neither VISUAL nor
# EDITOR is set (configure would otherwise record the build machine's).
# PAM, SELinux, audit and inotify are Linux facilities and stay off: crond
# then finds changed tables by their modification time, once a minute.
# anacron matches its table lines with regcomp()/regexec(), which QNX keeps
# in libregex, not in libc.
CONF_ENV=( LIBS=-lregex )
# Reading a table nests functions with 128 KiB buffers (MAX_TEMPSTR), together
# more than the 512 KiB main stack a QNX program gets by default: crontab,
# cronnext and crond crashed on the first entry. 8 MiB as on Linux.
LDFLAGS_APPEND="-Wl,-z,stack-size=8388608 -Wl,-z,noexecstack"
CONF_ARGS_EXTRA=(
  --sysconfdir="$PREFIX/etc" --localstatedir="$PREFIX/var"
  --enable-syscrontab --with-editor=/usr/bin/vi
  --without-pam --without-selinux --without-audit --without-inotify
)
# The directories crond and anacron expect, and a system table with the
# format explained and no job in it.
do_install() {
  make -C "$B" DESTDIR="$STAGE" install || return 1
  install -d "$STAGE$PREFIX/etc/cron.d" "$STAGE$PREFIX/var/spool/cron" "$STAGE$PREFIX/var/spool/anacron" "$STAGE$PREFIX/var/run" || return 1
  cat > "$STAGE$PREFIX/etc/crontab" <<'TAB' || return 1
# System crontab, read by crond (cronie). Unlike a user's table (crontab -e)
# every line names the user the command runs as:
#
#  minute(0-59) hour(0-23) day-of-month(1-31) month(1-12) day-of-week(0-7) user command
#
# Example: remove week-old files from /tmp every night at 03:15
#  15 3 * * * root find /tmp -xdev -type f -mtime +7 -delete
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
TAB
  # anacron's sample table, with the job directories under the prefix.
  install -d "$STAGE$PREFIX/etc/cron.daily" "$STAGE$PREFIX/etc/cron.weekly" "$STAGE$PREFIX/etc/cron.monthly" || return 1
  sed -e "s|run-parts /etc/cron\.|run-parts $PREFIX/etc/cron.|" \
      -e "s|^PATH=.*|PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin|" \
      -e "s|^# /etc/anacrontab|# $PREFIX/etc/anacrontab|" \
      "$S/contrib/anacrontab" > "$STAGE$PREFIX/etc/anacrontab" || return 1
  # Packages leave out empty directories: a .keep in each (cron and run-parts
  # skip names that start with a dot).
  local d
  for d in etc/cron.d etc/cron.daily etc/cron.weekly etc/cron.monthly var/spool/cron var/spool/anacron var/run; do
    : > "$STAGE$PREFIX/$d/.keep" || return 1; done
}
