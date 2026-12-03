import asyncio
import os

from docudevs.docudevs_client import DocuDevsClient


async def main():
    client = DocuDevsClient(token=os.environ["API_KEY"])

    # docs:start
    run_id = "<run-id>"  # runId returned when the check was created
    result_fingerprint = "<result-fingerprint>"  # resultFingerprint of that check

    proposal = await client.propose_contract_analysis_run_test_case(
        run_id,
        result_fingerprint=result_fingerprint,
        clause_id="notice",
        expected_verdict="flagged",
        expected_red_flags={"short-notice": "triggered"},
        reason="Two days of notice is too short for this supplier.",
        idempotency_key="notice-proposal-1",
    )
    print(proposal.parsed["proposalId"], proposal.parsed["status"])
    # docs:end


asyncio.run(main())
