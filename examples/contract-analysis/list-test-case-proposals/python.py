import asyncio
import os

from docudevs.docudevs_client import DocuDevsClient


async def main():
    client = DocuDevsClient(token=os.environ["API_KEY"])

    # docs:start
    case_id = 42  # id of the case that holds the playbook documents

    response = await client.list_contract_analysis_test_case_proposals(case_id, status="open")
    for proposal in response.parsed or []:
        print(proposal["proposalId"], proposal["contractName"], proposal["clauseName"], proposal["expectedVerdict"])
    # docs:end


asyncio.run(main())
