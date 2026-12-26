#!/usr/bin/env bash
# Points a formula to a release of its project: the version in each url, and the
# checksum on the line after it. It never runs what it downloads.
#
# A formula with the line "# provenance: <workflow>" accepts only archives that
# this workflow of the project built, for the tag of the release.
# usage: scripts/update-formula.sh <formula> <version>
set -euo pipefail
name=$1 version=$2 formula=${PWD}/Formula/$1.rb
fail()
{
  echo "${name}: $*" >&2
  exit 1
}
[[ ${version} =~ ^[0-9]+(\.[0-9]+)+$ ]] || fail "not a version: ${version}"
from=$(sed -nE 's|^ *url "https://github.com/([A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+)/releases/download/v([0-9]+(\.[0-9]+)+)/[A-Za-z0-9_.+-]+"$|\1 \2|p' "${formula}")
urls=$(grep -cE '^ *url "' "${formula}" || true)
files=$(grep -c . <<<"${from}" || true)
[[ ${files} -gt 0 && ${files} -eq ${urls} ]] || fail "a url is not a file of a GitHub release"
from=$(sort -u <<<"${from}")
[[ ${from} != *$'\n'* ]] || fail "the urls are not all of one release"
read -r repo current <<<"${from}"
workflow=$(sed -nE 's|^ *# provenance: ([A-Za-z0-9_./-]+)$|\1|p' "${formula}")
lines=$(grep -ciE '^ *# *provenance' "${formula}" || true)
valid=$(grep -c . <<<"${workflow}" || true)
[[ ${lines} -eq ${valid} ]] || fail "the provenance line is not valid"
[[ ${lines} -le 1 ]] || fail "more than one provenance line"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
# Only whole versions: 1.2.3 is not a part of 11.2.30.
sed -E "/^ *url \"/s/([^0-9.])${current//./\\.}([^0-9.]|\.[^0-9])/\1${version}\2/g; /^  revision [0-9]+$/d" "${formula}" >"${work}/formula"
sed -nE 's|^ *url "(https://github.com/.*)"$|\1|p' "${work}/formula" >"${work}/urls"

while IFS= read -r url
do
  archive=${work}/download
  gh release download "v${version}" --repo "${repo}" --pattern "${url##*/}" --output "${archive}" --clobber </dev/null
  if [[ -n ${workflow} ]]
  then
    gh attestation verify "${archive}" --repo "${repo}" --signer-workflow "${repo}/${workflow}" \
      --source-ref "refs/tags/v${version}" </dev/null >/dev/null || fail "no proof of who built ${url##*/}"
  fi
  sum=$(shasum -a 256 "${archive}" | cut -d ' ' -f 1)
  awk -v url="\"${url}\"" -v sum="${sum}" '
    after { done = sub(/"[0-9a-f]+"/, "\"" sum "\"") && /sha256/; after = 0 }
    index($0, url) { after = 1 }
    { print }
    END { exit !done }
  ' "${work}/formula" >"${work}/next" || fail "no checksum after ${url}"
  mv "${work}/next" "${work}/formula"
done <"${work}/urls"
cat "${work}/formula" >"${formula}"
