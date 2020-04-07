#!/bin/bash
#
# Resolve the location of the Judo Eclipse installation.
# This includes resolving any symlinks.
PRG=$0
while [ -h "$PRG" ]; do
    ls=`ls -ld "$PRG"`
    link=`expr "$ls" : '^.*-> \(.*\)$' 2>/dev/null`
    if expr "$link" : '^/' 2> /dev/null >/dev/null; then
        PRG="$link"
    else
        PRG="`dirname "$PRG"`/$link"
    fi
done

JUDO_ECLIPSE_BIN=`dirname "$PRG"`

# absolutize dir
oldpwd=`pwd`
cd "${JUDO_ECLIPSE_BIN}"
JUDO_ECLIPSE_BIN=`pwd`
cd "${oldpwd}"

#  Pathing lombok to be on absolute path.
sed -i -e "s/\-javaagent\:lombok\.jar/\-javaagent:$(echo $JUDO_ECLIPSE_BIN | sed -e 's/\\/\\\\/g; s/\//\\\//g; s/&/\\\&/g')\/lombok.jar/g" $JUDO_ECLIPSE_BIN/judo-architect.ini
