#!/usr/bin/env bash
set -euo pipefail

# docs:start
CASE_ID=42  # id of the case that holds the playbook documents
PROPOSAL_ID="<proposal-id>"  # proposalId from the list of proposals

SUITE_REVISION=$(curl -s -S -f "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/test-suite" \
  -H "Authorization: $API_KEY" | jq '.revision')

curl -s -S -f -X POST "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/test-suite/proposals/$PROPOSAL_ID/accept" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"expectedSuiteRevision": '"$SUITE_REVISION"'}' | jq '{status: .proposal.status, suiteRevision: .suite.revision}'
# docs:end
