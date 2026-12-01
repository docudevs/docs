import asyncio
import os

from docudevs.docudevs_client import DocuDevsClient


async def main():
    client = DocuDevsClient(token=os.environ["API_KEY"])

    # docs:start
    case_id = 42  # id of the case that holds the playbook documents
    proposal_id = "<proposal-id>"  # proposalId from the list of proposals

    suite = (await client.get_contract_analysis_test_suite(case_id)).parsed

    accepted = await client.accept_contract_analysis_test_case_proposal(
        case_id, proposal_id, expected_suite_revision=suite["revision"]
    )
    print(accepted.parsed["proposal"]["status"], accepted.parsed["suite"]["revision"])
    # docs:end


asyncio.run(main())
