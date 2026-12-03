import asyncio
import os

from docudevs.docudevs_client import DocuDevsClient


async def main():
    client = DocuDevsClient(token=os.environ["API_KEY"])

    # docs:start
    run_id = "<run-id>"  # runId returned when the run was created
    await client.delete_contract_analysis_run(run_id, remove_contract=True)
    print("Run removed")
    # docs:end


asyncio.run(main())
