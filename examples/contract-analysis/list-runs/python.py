import asyncio
import os

from docudevs.docudevs_client import DocuDevsClient


async def main():
    client = DocuDevsClient(token=os.environ["API_KEY"])

    # docs:start
    response = await client.list_contract_analysis_runs(
        knowledge_base_id=42,
        status="COMPLETED",
        client_reference="deal-17",
        size=10,
    )
    page = response.parsed or {}

    print(f"Runs found: {page.get('total', 0)}")
    for run in page.get("runs", []):
        summary = run.get("summary") or {}
        print(run["runId"], run.get("clientReference"), summary.get("needsAttention"))
    # docs:end


asyncio.run(main())
