#!/usr/bin/env bash
set -euo pipefail

# docs:start
RUN_ID="<run-id>"  # runId returned when the check was created

curl -s -S -f "https://api.docudevs.ai/contract-analysis/runs/$RUN_ID/contract" \
  -H "Authorization: $API_KEY" > contract.json
jq -r '(.documents // [])[] | "\(.filename)  \(.role)  text: \(.textAvailable)"' contract.json

MAIN_JOB_GUID=$(jq -r '.documents[0].jobGuid' contract.json)
curl -s -S -f "https://api.docudevs.ai/contract-analysis/runs/$RUN_ID/contract/$MAIN_JOB_GUID/text" \
  -H "Authorization: $API_KEY" > contract.txt
# docs:end
