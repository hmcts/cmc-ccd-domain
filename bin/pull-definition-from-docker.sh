#!/bin/bash
set -e

ENV="${1:-local}"

root_dir=$(cd "$(dirname "$0")/../definition" && pwd)
config_dir=${root_dir}/data/sheets
definition_output_file=${root_dir}/xlsx/cmc-ccd-${ENV}.xlsx

if [[ -n "${2:-}" ]]; then
  processor_image="hmctsprod.azurecr.io/ccd/definition-processor:$2"
else
  processor_image=$(awk '$1 == "FROM" && $2 ~ /\/ccd\/definition-processor:.*@sha256:/ {print $2; exit}' "$root_dir/Dockerfile")
  if [[ -z "$processor_image" ]]; then
    echo "Missing pinned definition-processor image in $root_dir/Dockerfile" >&2
    exit 1
  fi
fi

az acr login --name hmctsprod

work_dir=$(mktemp -d "${root_dir}/xlsx/.generate-XXXXXXXX")
trap 'rm -rf "$work_dir"' EXIT
touch "$work_dir/definition.xlsx"

echo "Generating definition file..."
docker run --rm \
  -v "${config_dir}:/tmp/definition" \
  -v "$work_dir/definition.xlsx:/tmp/definition.xlsx" \
  -e "CCD_DEF_CLAIM_STORE_BASE_URL=${CCD_DEF_CLAIM_STORE_BASE_URL:-http://claim-store-api:4400}" \
  "$processor_image" \
  json2xlsx -D /tmp/definition -o /tmp/definition.xlsx
test -s "$work_dir/definition.xlsx"
mv "$work_dir/definition.xlsx" "$definition_output_file"
