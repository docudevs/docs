#!/usr/bin/env bash
set -euo pipefail

# docs:start
docudevs configuration lookup-file upload invoice-config reference-codes.csv \
  --runtime-artifact-type reference-jsonl
docudevs get-configuration invoice-config > reference-configuration.json
docudevs configuration lookup-file download invoice-config \
  --output reference-codes-downloaded.csv > reference-download.json
test "$(jq -er '.lookupFile.sha256' reference-configuration.json)" = \
  "$(jq -er '.sha256' reference-download.json)"
docudevs configuration lookup-file delete invoice-config
# docs:end
