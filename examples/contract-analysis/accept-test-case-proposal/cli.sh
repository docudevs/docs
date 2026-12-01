#!/usr/bin/env bash
set -euo pipefail

# docs:start
CASE_ID=42  # id of the case that holds the playbook documents
PROPOSAL_ID="<proposal-id>"  # proposalId from the list of proposals

docudevs knowledge-base contract-analysis suite-get "$CASE_ID" > suite.json

docudevs knowledge-base contract-analysis proposal-accept "$CASE_ID" "$PROPOSAL_ID" \
  --expected-suite-revision "$(jq '.revision' suite.json)"
# docs:end
