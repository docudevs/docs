#!/usr/bin/env bash
set -euo pipefail

# docs:start
CASE_ID=42  # id of the case that holds the playbook documents

echo '{"governingLaw": "Finland"}' > facts.json

docudevs knowledge-base contract-analysis run-create "$CASE_ID" \
  --anchor-job-guid "<agreement-job>" \
  --idempotency-key request-2 \
  --mode published \
  --client-reference deal-17 \
  --metadata region=nordics \
  --profile-revision 4 \
  --stated-facts @facts.json
# docs:end
