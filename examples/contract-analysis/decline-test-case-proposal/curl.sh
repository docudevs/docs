#!/usr/bin/env bash
set -euo pipefail

# docs:start
CASE_ID=42  # id of the case that holds the playbook documents
PROPOSAL_ID="<proposal-id>"  # proposalId from the list of proposals

curl -s -S -f -X POST "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/test-suite/proposals/$PROPOSAL_ID/decline" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"reason": "The notice period is a commercial choice, not a playbook rule."}' | jq '{status, decisionReason}'
# docs:end
