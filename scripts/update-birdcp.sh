#!/usr/bin/env bash
# Points Formula/birdcp.rb to a birdcp release, after checking that the release
# workflow of birdcp built each archive. It never runs what it downloads.
# usage: scripts/update-birdcp.sh <version>
set -euo pipefail
version=$1 repo=paolomainardi/birdcp formula=${PWD}/Formula/birdcp.rb
[[ ${version} =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || {
  echo "not a version: ${version}" >&2; exit 2
}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
gh release download "v${version}" --repo "${repo}" --pattern 'birdcp_*.tar.gz' --dir "${work}"
sed -E "s|/v[0-9.]+/birdcp_[0-9.]+_|/v${version}/birdcp_${version}_|" "${formula}" >"${work}/formula"

for platform in darwin_arm64 darwin_amd64 linux_arm64 linux_amd64
do
  archive=${work}/birdcp_${version}_${platform}.tar.gz
  gh attestation verify "${archive}" --repo "${repo}" \
    --signer-workflow "${repo}/.github/workflows/release.yml" --source-ref "refs/tags/v${version}" >/dev/null
  sum=$(shasum -a 256 "${archive}" | cut -d ' ' -f 1)
  # The checksum is on the line after its url.
  sed -E "/_${platform}\.tar\.gz\"/{n;s/\"[0-9a-f]{64}\"/\"${sum}\"/;}" "${work}/formula" >"${work}/next"
  grep -A 1 -F "/v${version}/birdcp_${version}_${platform}.tar.gz\"" "${work}/next" | grep -F "sha256 \"${sum}\"" >/dev/null ||
    {
      echo "no url and checksum for ${platform} in the formula" >&2; exit 1
    }
  mv "${work}/next" "${work}/formula"
done
cat "${work}/formula" >"${formula}"
