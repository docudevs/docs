#!/usr/bin/env bash
set -euo pipefail

# docs:start
RUN_ID="<run-id>"  # runId returned when the check was created
RESULT_FINGERPRINT="<result-fingerprint>"  # resultFingerprint of that check

docudevs knowledge-base contract-analysis run-propose "$RUN_ID" \
  --result-fingerprint "$RESULT_FINGERPRINT" \
  --clause-id notice \
  --expected-verdict flagged \
  --expected-red-flag short-notice=triggered \
  --reason "Two days of notice is too short for this supplier." \
  --idempotency-key notice-proposal-1
# docs:end
