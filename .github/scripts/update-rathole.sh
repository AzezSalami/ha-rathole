#!/usr/bin/env bash
# Moves an app folder to the latest rathole release: rathole version and SHA256
# in the Dockerfile, a patch bump of the app version, and a CHANGELOG entry.
# Does nothing when the app already has the latest release (never downgrades).
# Usage: update-rathole.sh [app-folder]   (default: rathole_client)
set -euo pipefail

dir="${1:-rathole_client}"
dockerfile="$dir/Dockerfile"
config="$dir/config.yaml"
changelog="$dir/CHANGELOG.md"
asset="rathole-x86_64-unknown-linux-gnu.zip"

output() { # name value: hand a value to the next workflow step
    echo "$1=$2"
    if [ -n "${GITHUB_OUTPUT:-}" ]; then echo "$1=$2" >> "$GITHUB_OUTPUT"; fi
}

current="$(sed -n 's/^ARG RATHOLE_VERSION=//p' "$dockerfile")"
auth=()
if [ -n "${GITHUB_TOKEN:-}" ]; then auth=(-H "Authorization: Bearer $GITHUB_TOKEN"); fi
release="$(curl -fsSL "${auth[@]}" -H "Accept: application/vnd.github+json" \
    https://api.github.com/repos/rathole-org/rathole/releases/latest)"
latest="$(printf '%s\n' "$release" | grep -m1 '"tag_name"' | cut -d'"' -f4 || true)"

# The tag goes into files and sed, so accept only a plain version number.
if ! [[ "$latest" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "Unexpected rathole release tag: '$latest'" >&2
    exit 1
fi
newest="$(printf '%s\n%s\n' "$current" "$latest" | sort -V | tail -n1)"
if [ "$latest" = "$current" ] || [ "$newest" != "$latest" ]; then
    echo "rathole $current is up to date (latest release: $latest)."
    exit 0
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
curl -fsSL -o "$tmp/$asset" \
    "https://github.com/rathole-org/rathole/releases/download/$latest/$asset"
if ! unzip -l "$tmp/$asset" | grep -qE '[[:space:]]rathole$'; then
    echo "$asset from $latest has no 'rathole' binary." >&2
    exit 1
fi
sha="$(sha256sum "$tmp/$asset" | cut -d' ' -f1)"

app_version="$(sed -n 's/^version: "\([0-9]*\.[0-9]*\.[0-9]*\)"$/\1/p' "$config")"
if [ -z "$app_version" ]; then
    echo "Could not read the app version from $config." >&2
    exit 1
fi
IFS=. read -r major minor patch <<< "$app_version"
new_app_version="$major.$minor.$((patch + 1))"

sed -i "s/^ARG RATHOLE_VERSION=.*/ARG RATHOLE_VERSION=$latest/" "$dockerfile"
sed -i "s/^ARG RATHOLE_SHA256=.*/ARG RATHOLE_SHA256=$sha/" "$dockerfile"
sed -i "s/^version: \".*\"$/version: \"$new_app_version\"/" "$config"

entry="## $new_app_version

- Update rathole from $current to $latest ([release notes](https://github.com/rathole-org/rathole/releases/tag/$latest)). Update your rathole server to the same version.
"
awk -v entry="$entry" '
    !done && /^## / { print entry; done = 1 }
    { print }
    END { if (!done) print "\n" entry }
' "$changelog" > "$tmp/CHANGELOG.md"
cat "$tmp/CHANGELOG.md" > "$changelog"

echo "Updated rathole $current -> $latest, app $app_version -> $new_app_version (SHA256 $sha)."
output rathole_version "$latest"
output previous_version "$current"
output app_version "$new_app_version"
output sha256 "$sha"
