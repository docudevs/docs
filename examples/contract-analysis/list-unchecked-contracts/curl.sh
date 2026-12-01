#!/usr/bin/env bash
set -euo pipefail

# docs:start
curl -s -S -f -G "https://api.docudevs.ai/contract-analysis/unchecked-contracts" \
  -H "Authorization: $API_KEY" \
  --data-urlencode "knowledgeBaseId=42" | jq -r '(.contracts // [])[] | "\(.documentId)  \(.filename)  \(.processingStatus)"'
# docs:end
