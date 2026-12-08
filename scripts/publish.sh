#!/bin/sh
set -eu

: "${NEXUS_HOST:?}" "${NEXUS_USER:?}" "${NEXUS_PASSWORD:?}" "${PACKAGE_FILE:?}"
test -f "dist/$PACKAGE_FILE"
curl --fail --silent --show-error --user "$NEXUS_USER:$NEXUS_PASSWORD" \
  -H 'Content-Type: multipart/form-data' --data-binary "@dist/$PACKAGE_FILE" \
  "http://$NEXUS_HOST/repository/syspulse/"
printf '\nPublished %s to hosted APT repository syspulse.\n' "$PACKAGE_FILE"
