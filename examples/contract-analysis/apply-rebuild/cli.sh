#!/usr/bin/env bash
set -euo pipefail

# docs:start
CASE_ID=42  # id of the case that holds the playbook
REBUILD_JOB="<rebuild-job>"  # pendingRebuild.generationJobGuid from the profile

docudevs knowledge-base contract-analysis generation-compare "$CASE_ID" "$REBUILD_JOB"

# Keep the current version of one clause; every other listed clause takes its default
cat > decisions.json <<'JSON'
{"liability_cap": {"action": "keep_current"}}
JSON

docudevs knowledge-base contract-analysis generation-apply "$CASE_ID" "$REBUILD_JOB" \
  --decisions decisions.json
# docs:end
