#!/bin/bash
set -e

ENV="${1:-local}"
VERSION="${2:-latest}"

root_dir=$(cd "$(dirname "$0")/../definition" && pwd)
config_dir=${root_dir}/data/sheets
definition_output_file=${root_dir}/xlsx/cmc-ccd-${ENV}.xlsx

az acr login --name hmctsprod

work_dir=$(mktemp -d "${root_dir}/xlsx/.generate-XXXXXXXX")
trap 'rm -rf "$work_dir"' EXIT
touch "$work_dir/definition.xlsx"

echo "Generating definition file..."
docker run --rm \
  -v "${config_dir}:/tmp/definition" \
  -v "$work_dir/definition.xlsx:/tmp/definition.xlsx" \
  -e "CCD_DEF_CLAIM_STORE_BASE_URL=${CCD_DEF_CLAIM_STORE_BASE_URL:-http://claim-store-api:4400}" \
  "hmctsprod.azurecr.io/ccd/definition-processor:${VERSION}" \
  json2xlsx -D /tmp/definition -o /tmp/definition.xlsx
test -s "$work_dir/definition.xlsx"
mv "$work_dir/definition.xlsx" "$definition_output_file"
