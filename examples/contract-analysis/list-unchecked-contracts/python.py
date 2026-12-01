import asyncio
import os

from docudevs.docudevs_client import DocuDevsClient


async def main():
    client = DocuDevsClient(token=os.environ["API_KEY"])

    # docs:start
    response = await client.list_unchecked_contracts(42)

    for contract in (response.parsed or {}).get("contracts", []):
        print(contract["documentId"], contract["filename"], contract["processingStatus"])
    # docs:end


asyncio.run(main())
