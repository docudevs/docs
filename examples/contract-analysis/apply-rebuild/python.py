import asyncio
import os

from docudevs.docudevs_client import DocuDevsClient


async def main():
    client = DocuDevsClient(token=os.environ["API_KEY"])

    # docs:start
    case_id = 42  # id of the case that holds the playbook
    rebuild_job = "<rebuild-job>"  # pendingRebuild.generationJobGuid from the profile

    comparison = await client.get_contract_analysis_generation_comparison(case_id, rebuild_job)
    if comparison.status_code != 200:
        raise SystemExit(f"The rebuild cannot be reviewed: {comparison.status_code}")
    for element in comparison.parsed.get("elements", []):
        print(f"{element['clauseId']}: {element['kind']}, default {element['defaultAction']}")

    # Keep the current version of one clause; every other listed clause takes its default
    applied = await client.apply_contract_analysis_generation(
        case_id,
        rebuild_job,
        expected_draft_revision=comparison.parsed["currentDraftRevision"],
        expected_draft_fingerprint=comparison.parsed["currentDraftFingerprint"],
        decisions={"liability_cap": {"action": "keep_current"}},
    )
    if applied.status_code != 200:
        raise SystemExit(f"The rebuild was not applied: {applied.status_code}")
    print(f"Draft revision {applied.parsed['draftRevision']}, changed: {applied.parsed['changed']}")
    # docs:end


asyncio.run(main())
