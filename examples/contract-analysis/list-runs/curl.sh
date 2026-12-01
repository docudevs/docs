#!/usr/bin/env bash
set -euo pipefail

# docs:start
curl -s -S -f -G "https://api.docudevs.ai/contract-analysis/runs" \
  -H "Authorization: $API_KEY" \
  --data-urlencode "knowledgeBaseId=42" \
  --data-urlencode "status=COMPLETED" \
  --data-urlencode "clientReference=deal-17" \
  --data-urlencode "size=10" | jq -r '(.runs // [])[] | "\(.runId)  \(.clientReference // "-")  needs attention: \(.summary.needsAttention // "n/a")"'
# docs:end
