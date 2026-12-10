import asyncio
import hashlib
import json
import os
from pathlib import Path

from docudevs.docudevs_client import DocuDevsClient


async def main():
    client = DocuDevsClient(token=os.environ["API_KEY"])

    # docs:start
    original = Path("reference-codes.csv").read_bytes()
    expected_hash = hashlib.sha256(original).hexdigest()
    uploaded = await client.upload_configuration_lookup_file(
        "invoice-config", original, file_name="reference-codes.csv",
        runtime_artifact_type="reference-jsonl",
    )
    if uploaded.status_code not in (200, 201):
        raise RuntimeError(f"Dictionary upload failed: {uploaded.status_code}")

    configuration = await client.get_configuration("invoice-config")
    if configuration.status_code != 200:
        raise RuntimeError(f"Configuration read failed: {configuration.status_code}")
    metadata = json.loads(configuration.content).get("lookupFile") or {}
    assert metadata.get("runtimeArtifactType") == "reference-jsonl"
    assert metadata.get("sha256") == expected_hash

    downloaded = await client.get_configuration_lookup_file("invoice-config")
    assert hashlib.sha256(downloaded).hexdigest() == expected_hash
    Path("reference-codes-downloaded.csv").write_bytes(downloaded)
    print(json.dumps({"sha256": expected_hash, "sizeBytes": len(downloaded)}))

    deleted = await client.delete_configuration_lookup_file("invoice-config")
    if deleted.status_code not in (200, 204):
        raise RuntimeError(f"Dictionary delete failed: {deleted.status_code}")
    # docs:end


asyncio.run(main())
