#!/usr/bin/env bash
set -euo pipefail

# docs:start
curl -s -S -f -X POST "https://api.docudevs.ai/contract-analysis/runs" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "anchorJobGuid": "<agreement-job>",
    "knowledgeBaseId": 42,
    "mode": "published",
    "idempotencyKey": "request-2",
    "clientReference": "deal-17",
    "metadata": {"region": "nordics"},
    "profileRevision": 4,
    "statedFacts": {"governingLaw": "Finland"}
  }' | jq .
# docs:end
