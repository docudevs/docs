#!/usr/bin/env bash
set -euo pipefail

# docs:start
curl -s -S -f -o /dev/null -X POST \
  "https://api.docudevs.ai/configuration/invoice-config/lookup-file?runtimeArtifactType=reference-jsonl" \
  -H "Authorization: $API_KEY" \
  -F "file=@reference-codes.csv"

curl -s -S -f "https://api.docudevs.ai/configuration/invoice-config" \
  -H "Authorization: $API_KEY" \
  > reference-configuration.json
expected_hash=$(jq -er '.lookupFile.sha256' reference-configuration.json)

curl -s -S -f -o reference-codes-downloaded.csv \
  "https://api.docudevs.ai/configuration/invoice-config/lookup-file" \
  -H "Authorization: $API_KEY"
actual_hash=$(sha256sum reference-codes-downloaded.csv | cut -d " " -f 1)
test "$actual_hash" = "$expected_hash"
printf 'Dictionary SHA-256: %s\n' "$actual_hash"

curl -s -S -f -o /dev/null -X DELETE \
  "https://api.docudevs.ai/configuration/invoice-config/lookup-file" \
  -H "Authorization: $API_KEY"
# docs:end
