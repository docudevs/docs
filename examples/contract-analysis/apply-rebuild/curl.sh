#!/usr/bin/env bash
set -euo pipefail

# docs:start
CASE_ID=42  # id of the case that holds the playbook
REBUILD_JOB="<rebuild-job>"  # pendingRebuild.generationJobGuid from the profile

COMPARISON=$(curl -s -S -f "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/generations/$REBUILD_JOB/comparison" \
  -H "Authorization: $API_KEY")
echo "$COMPARISON" | jq -r '(.elements // [])[] | "\(.clauseId): \(.kind), default \(.defaultAction)"'

# Keep the current version of one clause; every other listed clause takes its default
REQUEST=$(echo "$COMPARISON" | jq --arg job "$REBUILD_JOB" '{
  generationJobGuid: $job,
  expectedDraftRevision: .currentDraftRevision,
  expectedDraftFingerprint: .currentDraftFingerprint,
  decisions: {"liability_cap": {"action": "keep_current"}}
}')

curl -s -S -f -X POST "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/generations/$REBUILD_JOB/apply" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d "$REQUEST" | jq '{draftRevision, changed, staleExpectations}'
# docs:end
