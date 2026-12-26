#!/usr/bin/env bash
# Prints the formulae of this tap as JSON, with the version to update them to.
# The formula says everything: a url of a GitHub release has the project and the
# version. Formulae without one are left alone.
# usage: scripts/outdated.sh [--all]    --all also prints the ones up to date
set -euo pipefail
all=${1-} list='[]' failed=0
for formula in Formula/*.rb
do
  name=$(basename "${formula}" .rb)
  url=$(sed -nE 's|^ *url "https://github.com/([A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+)/releases/download/v([0-9]+(\.[0-9]+)+)/[A-Za-z0-9_.+-]+"$|\1 \2|p' "${formula}" | sort -u)
  [[ -n ${url} ]] || continue
  read -r repo current <<<"${url}"
  if ! latest=$(gh release view --repo "${repo}" --json tagName --jq .tagName) || ! [[ ${latest} =~ ^v[0-9]+(\.[0-9]+)+$ ]]
  then
    echo "::error::${name}: no usable release in ${repo}" >&2
    failed=1
    continue
  fi
  newest=$(printf '%s\n' "${current}" "${latest#v}" | sort -V | tail -n 1)
  echo "${name}: here ${current}, released ${latest#v}" >&2
  if [[ ${newest} != "${current}" || ${all} == --all ]]
  then
    list=$(jq -c --arg name "${name}" --arg version "${newest}" '. + [{name: $name, version: $version}]' <<<"${list}")
  fi
done
echo "${list}"
# The list is good also when one project failed.
exit "${failed}"
