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
source_options=(-o Dir::Etc::sourcelist=/etc/apt/sources.list.d/syspulse.list -o Dir::Etc::sourceparts=-)
expected=$(sha256sum "dist/syspulse_${EXPECT_VERSION}_amd64.deb" | cut -d ' ' -f 1)
for attempt in {1..18}; do
    if apt-get "${source_options[@]}" update &&
       apt-cache show "syspulse=$EXPECT_VERSION" | grep -Fx "SHA256: $expected"; then
        break
    fi
    if [[ "$attempt" == 18 ]]; then
        echo "Nexus did not provide the signed index for the uploaded package." >&2
        exit 1
    fi
    printf 'Waiting for Nexus to refresh the signed package index (%s/18).\n' "$attempt"
    sleep 5
done
apt-cache policy syspulse
apt-get "${source_options[@]}" install -y --no-install-recommends "syspulse=$EXPECT_VERSION"
dpkg-query -W -f='${Package} ${Version} ${Architecture}\n' syspulse
actual=$(syspulse --version)
printf '%s\n' "$actual"
test "$actual" = "syspulse $EXPECT_VERSION"
syspulse
