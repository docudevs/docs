import asyncio
import os

from docudevs.docudevs_client import DocuDevsClient


async def main():
    client = DocuDevsClient(token=os.environ["API_KEY"])

    # docs:start
    case_id = 42  # id of the case that holds the playbook documents
    proposal_id = "<proposal-id>"  # proposalId from the list of proposals

    declined = await client.decline_contract_analysis_test_case_proposal(
        case_id, proposal_id, reason="The notice period is a commercial choice, not a playbook rule."
    )
    print(declined.parsed["status"])
    # docs:end


asyncio.run(main())
