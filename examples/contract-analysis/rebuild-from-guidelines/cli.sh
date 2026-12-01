#!/usr/bin/env bash
set -euo pipefail

# docs:start
CASE_ID=42  # id of the case that holds the playbook and its guidelines

# A rebuild uses the draft's sides and scope; the sides given here are ignored
docudevs knowledge-base contract-analysis generate "$CASE_ID" \
  --our-party "Acme Corp" \
  --counterparty "Globex Ltd"
# docs:end
