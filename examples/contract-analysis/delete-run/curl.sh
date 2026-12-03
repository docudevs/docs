#!/usr/bin/env bash
set -euo pipefail

# docs:start
RUN_ID="<run-id>"  # runId returned when the run was created

curl -s -S -f -X DELETE "https://api.docudevs.ai/contract-analysis/runs/$RUN_ID?removeContract=true" \
  -H "Authorization: $API_KEY"
echo "Run removed"
# docs:end
