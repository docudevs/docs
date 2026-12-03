#!/usr/bin/env bash
set -euo pipefail

# docs:start
RUN_ID="<run-id>"  # runId returned when the check was created
RESULT_FINGERPRINT="<result-fingerprint>"  # resultFingerprint of that check

curl -s -S -f -X POST "https://api.docudevs.ai/contract-analysis/runs/$RUN_ID/proposals" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "resultFingerprint": "'"$RESULT_FINGERPRINT"'",
    "clauseId": "notice",
    "expectedVerdict": "flagged",
    "expectedRedFlags": {"short-notice": "triggered"},
    "reason": "Two days of notice is too short for this supplier.",
    "idempotencyKey": "notice-proposal-1"
  }' | jq '{proposalId, status}'
# docs:end
