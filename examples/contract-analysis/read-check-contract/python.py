import asyncio
import os

from docudevs.docudevs_client import DocuDevsClient


async def main():
    client = DocuDevsClient(token=os.environ["API_KEY"])

    # docs:start
    run_id = "<run-id>"  # runId returned when the check was created

    contract = (await client.get_contract_analysis_run_contract(run_id)).parsed
    documents = contract.get("documents", [])
    for document in documents:
        print(document["filename"], document["role"], "text:", document["textAvailable"])

    text = await client.get_contract_analysis_run_contract_text(run_id, documents[0]["jobGuid"])
    with open("contract.txt", "w", encoding="utf-8") as handle:
        handle.write(text)
    # docs:end


asyncio.run(main())
