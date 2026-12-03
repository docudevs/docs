#!/usr/bin/env bash
set -euo pipefail

# docs:start
CASE_ID=42  # id of the case that holds the playbook documents

curl -s -S -f -G "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/test-suite/proposals" \
  -H "Authorization: $API_KEY" \
  --data-urlencode "status=open" | jq -r '.[] | "\(.proposalId)  \(.contractName)  \(.clauseName)  \(.expectedVerdict)"'
# docs:end
