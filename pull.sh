#!/usr/bin/env bash

set -euo pipefail

trigger_file="${1:-trigger.txt}"
line=0

while IFS= read -r raw || [[ -n "${raw}" ]]; do
  line=$((line + 1))
  raw="${raw#"${raw%%[![:space:]]*}"}"
  raw="${raw%"${raw##*[![:space:]]}"}"
  [[ -z "${raw}" || "${raw}" == \#* ]] && continue

  read -r src dest extra <<< "${raw}"
  if [[ -z "${src:-}" || -z "${dest:-}" || -n "${extra:-}" ]]; then
    echo "Invalid entry in ${trigger_file}:${line}: expected '<source> <destination>'" >&2
    exit 1
  fi

  echo "Syncing ${src} -> ${dest}"
  docker pull "${src}"
  docker tag "${src}" "${dest}"
  docker push "${dest}"
done < "${trigger_file}"