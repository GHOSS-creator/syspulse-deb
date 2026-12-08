#!/usr/bin/env bash
set -euo pipefail

: "${NEXUS_HOST:?}" "${EXPECT_VERSION:?}"
: "${NEXUS_USER:?}" "${NEXUS_PASSWORD:?}"
install -d -m755 /etc/apt/auth.conf.d
(
    umask 077
    printf 'machine http://%s/repository/syspulse/ login %s password %s\n' "$NEXUS_HOST" "$NEXUS_USER" "$NEXUS_PASSWORD" > /etc/apt/auth.conf.d/syspulse.conf
)
install -Dm644 syspulse-archive.asc /usr/share/keyrings/syspulse-archive.asc
printf 'deb [signed-by=/usr/share/keyrings/syspulse-archive.asc] http://%s/repository/syspulse/ stable main\n' "$NEXUS_HOST" > /etc/apt/sources.list.d/syspulse.list
apt-get update
apt-cache policy syspulse
apt-get install -y --no-install-recommends "syspulse=$EXPECT_VERSION"
dpkg-query -W -f='${Package} ${Version} ${Architecture}\n' syspulse
actual=$(syspulse --version)
printf '%s\n' "$actual"
test "$actual" = "syspulse $EXPECT_VERSION"
syspulse
