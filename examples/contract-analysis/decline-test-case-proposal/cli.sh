#!/usr/bin/env bash
set -euo pipefail

# docs:start
CASE_ID=42  # id of the case that holds the playbook documents
PROPOSAL_ID="<proposal-id>"  # proposalId from the list of proposals

docudevs knowledge-base contract-analysis proposal-decline "$CASE_ID" "$PROPOSAL_ID" \
  --reason "The notice period is a commercial choice, not a playbook rule."
# docs:end
