#!/usr/bin/env bash
# Points Formula/birdcp.rb to a birdcp release, after checking that the release
# workflow of birdcp built each archive.
# usage: scripts/update-birdcp.sh <version>
set -euo pipefail
version=$1 repo=paolomainardi/birdcp formula=$PWD/Formula/birdcp.rb
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "not a version: $version" >&2; exit 2; }
archives=$(mktemp -d)
trap 'rm -rf "$archives"' EXIT
gh release download "v$version" --repo "$repo" --pattern 'birdcp_*.tar.gz' --dir "$archives"

for platform in darwin_arm64 darwin_amd64 linux_arm64 linux_amd64; do
  archive=birdcp_${version}_$platform.tar.gz
  gh attestation verify "$archives/$archive" --repo "$repo" \
    --signer-workflow "$repo/.github/workflows/release.yml" --source-ref "refs/tags/v$version" > /dev/null
  sum=$(shasum -a 256 "$archives/$archive" | cut -d ' ' -f 1)
  # The checksum is on the line after its url.
  awk -v platform="_$platform.tar.gz" -v sum="$sum" -v version="$version" '
    index($0, platform) { gsub(/[0-9]+\.[0-9]+\.[0-9]+/, version); print; getline; sub(/"[0-9a-f]+"/, "\"" sum "\""); found++ }
    { print }
    END { exit found != 1 }
  ' "$formula" > "$archives/formula"
  cat "$archives/formula" > "$formula"
done
