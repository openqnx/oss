#!/bin/sh
# apk trigger of java-common (APK_TRIGGERS in recipe.sh): a package added,
# changed or removed a Java under /usr/local/lib/jvm -- choose default-jvm
# again and relink its programs in /usr/local/bin (java-common-update).
#
# apk runs this in the install root (/data/oss under apk-setup) with only PATH
# set, which lacks /proc/boot where a QNX image keeps ln, ls and the like.
r=$(pwd)
PATH=$PATH:/proc/boot:/system/bin:$r/usr/local/bin
exec /bin/sh ./usr/local/sbin/java-common-update "$r"
