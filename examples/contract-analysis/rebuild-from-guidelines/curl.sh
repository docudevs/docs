#!/usr/bin/env bash
set -euo pipefail

# docs:start
CASE_ID=42  # id of the case that holds the playbook and its guidelines

# A rebuild uses the draft's sides and scope, so the body can be empty
curl -s -S -f -X POST "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/generate" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{}' | jq .

deadline=$((SECONDS + 3000))
while [ "$SECONDS" -lt "$deadline" ]; do
  STATE=$(curl -s -S -f "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis?view=draft" \
    -H "Authorization: $API_KEY" | jq -r '.pendingRebuild.state // "none"')
  echo "Rebuild: $STATE"
  case "$STATE" in
    ready|failed|none) break ;;
  esac
  sleep 15
done
# docs:end
