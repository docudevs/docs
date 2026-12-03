---
title: Webhooks
description: Get an HTTP callback when a DocuDevs processing job reaches a terminal status.
---
<!-- Generated from docs/integration/webhooks.md. Do not edit by hand. -->

# Webhooks

DocuDevs can call a URL you configure whenever a processing job finishes, instead of you polling the job status endpoint. Configure it once at **Settings > Webhooks** (`/app/settings/webhooks`) — there is a single webhook URL per organization.

## When it fires

DocuDevs sends a `POST` request to your URL only when a job ends `COMPLETED`, `ERROR` or `FAILED`. Intermediate status transitions (queued, processing, and so on) do not trigger a call, and a job that ends `TIMEOUT` sends none; poll the job status to catch it.

### Records import, tree activation and classify jobs

The same webhook fires for `RECORD_IMPORT`, `TREE_ACTIVATION`, `CLASSIFY` and `AGENT_RUN` jobs, once per job, when the job finishes. A headless agent run fires it when it completes, fails or is cancelled ([Headless agent runs](../advanced/agent-runs.md#webhook)). The payload has the same shape; `qualityScore` and `qualityCategory` are always `null` for these job types.

| Job type | `status` | `error` |
| --- | --- | --- |
| `RECORD_IMPORT` (imports, syncs and rebuilds) | `COMPLETED` or `ERROR` | The failure reason when `ERROR`, for example when the import could not be queued or stopped reporting progress |
| `TREE_ACTIVATION` | `COMPLETED` or `ERROR` | The failure reason when `ERROR` |
| `CLASSIFY` | `COMPLETED` or `ERROR` | The failure reason when `ERROR`; a cancelled classify job reports `ERROR` with a cancellation reason |

### Contract-analysis runs

A contract-analysis run sends the webhook when its operation job finishes. The `jobGuid` is the run's operation job. The payload also carries the run's `runId` and, when you set one, its `clientReference`. When the run completes, it also carries the run's `summary`, the verdict counts described in [Read a run's summary](../core/contract-analysis.md#read-a-runs-summary). A run whose result cannot be read still sends the notification, without a `summary`.

```json
{
  "jobGuid": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
  "status": "COMPLETED",
  "runId": "c9d2a7e4-1b6f-4a3c-9e58-7f0d2b1a4c63",
  "clientReference": "deal-17",
  "summary": {
    "satisfactory": 9,
    "mixed": 1,
    "flagged": 2,
    "aiUnsure": 0,
    "notFound": 1,
    "doesNotApply": 3,
    "needsAttention": true
  }
}
```

A job that is already finished never sends a second notification, and a failed delivery never changes the job's outcome.

Delivery is best-effort: a failed delivery is logged on the DocuDevs side and is not retried, and it never affects the underlying job. Treat the webhook as a convenience notification, not a guaranteed delivery channel — poll the job or case status if you need certainty.

## Payload

```json
{
  "jobGuid": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
  "status": "COMPLETED",
  "error": null,
  "qualityScore": 0.94,
  "qualityCategory": "Very Confident"
}
```

| Field | Type | Notes |
| --- | --- | --- |
| `jobGuid` | string | The job's identifier |
| `status` | string | `COMPLETED`, `ERROR`, or `FAILED` |
| `error` | string \| null | Present when `status` is `ERROR` or `FAILED` |
| `qualityScore` | number \| null | Present when a quality score was computed for the job |
| `qualityCategory` | string \| null | Present alongside `qualityScore` |
| `runId` | string | Contract-analysis runs only: the run's identifier |
| `clientReference` | string | Contract-analysis runs only: the reference set when the run was created |
| `summary` | object | Contract-analysis runs only: the verdict counts of a completed run |

## Configuring the URL

| Method | Path | Notes |
| --- | --- | --- |
| GET | `/settings/webhook` | Returns `{url}`, `null` if unset |
| PUT | `/settings/webhook` | Sets or replaces `{url}` |

**cURL**

```bash
# Set the organization webhook URL
curl -s -S -f -X PUT "https://api.docudevs.ai/settings/webhook" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"url": "https://example.com/webhooks/docudevs"}'

# Check the current webhook settings
curl -s -S -f "https://api.docudevs.ai/settings/webhook" \
  -H "Authorization: $API_KEY"

# Disable webhooks
curl -s -S -f -X PUT "https://api.docudevs.ai/settings/webhook" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"url": null}'
```

The request body `{"url": null}` removes the URL and turns webhooks off. The Python and Java SDKs have no helper for these two routes, so the example is cURL only.

## Minimal receiver

Your endpoint just needs to accept the `POST` and return a `2xx` response. For example, in Python with Flask:

```python
from flask import Flask, request

app = Flask(__name__)

@app.post("/hooks/docudevs")
def docudevs_webhook():
    payload = request.get_json()
    job_guid = payload["jobGuid"]
    status = payload["status"]

    if status == "COMPLETED":
        # fetch the result, e.g. via the job result endpoint or SDK
        pass
    else:
        # status is ERROR or FAILED; payload.get("error") has details
        pass

    return "", 204
```

Because delivery isn't retried, treat the webhook as a signal to go fetch the job's current state rather than as the sole source of truth for the result itself.
