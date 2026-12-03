#!/usr/bin/env bash
set -euo pipefail

# docs:start
RUN_ID="<run-id>"  # runId returned when the check was created

docudevs knowledge-base contract-analysis run-contract "$RUN_ID" > contract.json

docudevs knowledge-base contract-analysis run-contract-text "$RUN_ID" "$(jq -r '.documents[0].jobGuid' contract.json)" > contract.txt
# docs:end
