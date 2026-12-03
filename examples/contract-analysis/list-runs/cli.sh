#!/usr/bin/env bash
set -euo pipefail

# docs:start
docudevs knowledge-base contract-analysis run-list \
  --knowledge-base-id 42 \
  --status COMPLETED \
  --client-reference deal-17 \
  --size 10
# docs:end
