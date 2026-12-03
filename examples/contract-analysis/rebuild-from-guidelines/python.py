import asyncio
import os
import time

from docudevs.docudevs_client import DocuDevsClient


async def main():
    client = DocuDevsClient(token=os.environ["API_KEY"])

    # docs:start
    case_id = 42  # id of the case that holds the playbook and its guidelines

    # A rebuild uses the draft's sides and scope; the sides given here are ignored
    started = await client.generate_contract_analysis_profile(
        case_id,
        our_party="Acme Corp",
        counterparty="Globex Ltd",
    )
    print(f"Rebuild job: {started.parsed['jobGuid']}")

    deadline = time.monotonic() + 3000
    state = "running"
    while state == "running" and time.monotonic() < deadline:
        await asyncio.sleep(15)
        profile = await client.get_contract_analysis_profile(case_id, view="draft")
        pending = profile.parsed.get("pendingRebuild") or {}
        state = pending.get("state", "none")
        print(f"Rebuild: {state}")
    # docs:end


asyncio.run(main())
