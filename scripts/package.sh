#!/usr/bin/env bash
set -euo pipefail

version=$(sed -nE 's/^const Version = "([0-9]+\.[0-9]+\.[0-9]+)"$/\1/p' main.go)
test -n "$version"
export SOURCE_DATE_EPOCH=$(git -c safe.directory=/src log -1 --format=%ct)
mkdir -p dist
CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -trimpath -buildvcs=false -o dist/syspulse .
root=$(mktemp -d)
chmod 755 "$root"
trap 'rm -rf -- "$root"' EXIT
install -Dm755 dist/syspulse "$root/usr/bin/syspulse"
install -d -m755 "$root/DEBIAN"
cat > "$root/DEBIAN/control" <<EOF
Package: syspulse
Version: $version
Architecture: amd64
Section: utils
Priority: optional
Maintainer: SysPulse Lab <syspulse@example.com>
Description: Lightweight system health snapshot
 Reports uptime, load average, and memory information from /proc.
EOF
package="dist/syspulse_${version}_amd64.deb"
dpkg-deb --build --root-owner-group "$root" "$package"
dpkg-deb --info "$package"
dpkg-deb --contents "$package"
if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
    printf 'package=%s\nversion=%s\n' "$package" "$version" >> "$GITHUB_OUTPUT"
fi
