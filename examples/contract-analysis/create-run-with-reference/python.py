import asyncio
import os

from docudevs.docudevs_client import DocuDevsClient


async def main():
    client = DocuDevsClient(token=os.environ["API_KEY"])

    # docs:start
    created = await client.create_contract_analysis_run(
        "<agreement-job>",
        knowledge_base_id=42,
        idempotency_key="request-2",
        mode="published",
        client_reference="deal-17",
        metadata={"region": "nordics"},
        profile_revision=4,
        stated_facts={"governingLaw": "Finland"},
    )
    print(f"Run ID: {created.parsed['runId']}")
    # docs:end


asyncio.run(main())
