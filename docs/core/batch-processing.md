---
title: Batch Processing
description: Process multiple documents in a single batch with configurable concurrency, shared prompts, and aggregated results.
sidebar_position: 5
---

# Batch Processing

Coordinate the processing of multiple homogeneous documents under a single parent job.

Batches let you upload several files, run one configuration across all of them, and retrieve an ordered list of per-document results.

## When To Use

Choose batches when:

- You have dozens or hundreds of similar documents that share the same prompt, schema, or template.
- You want consolidated progress tracking and a single job identifier.
- You want to reprocess a collection without re-uploading each file.

## Lifecycle Overview

1. **Create** an empty batch job to reserve a GUID.
2. **Upload** documents one at a time (each upload receives an index).
3. **Process** the batch by providing the extraction configuration.
4. **Monitor** progress and completion.
5. **Fetch** results as a list aligned with the upload order.

## Step-by-Step Guide

The example creates a batch with a concurrency limit of three, uploads three invoices, starts processing with a prompt and a schema, waits for the batch to finish and prints the result for each document. The results list follows the upload order; a document that failed or has no stored result is `null` in the list (see [Best Practices](#best-practices) and [Result Formats](/docs/core/result-formats#batch-results)).

<Example name="quick-start/batch-process" />

## Core Concepts

| Concept | Description |
|---------|-------------|
| `isBatch` | Flag on the parent job that identifies batch processing. |
| `totalDocuments` | Count of documents currently attached to the batch. |
| `completedDocuments` | Number of documents that finished successfully. |
| `failedDocuments` | Number of documents that completed with errors. |
| `maxConcurrency` | Requested upper bound on unfinished document dispatches; the installation can impose a lower limit. |

## Listing batches

Use `GET /job/list?isBatch=true` to list batches for the authenticated organization. Set `isBatch=false` to list non-batch jobs, or omit the parameter to include both. The filter applies before pagination. Use `page` and `size` to request subsequent pages.

## Admission and progress

Starting a batch accepts durable work before queue publication. If publication is temporarily unavailable, accepted inputs and pending dispatches remain available for retry. Poll the existing job ID for progress instead of submitting another batch. Repeating a start for an admitted batch returns `409`.

Every document uses the batch's captured processing configuration and mapping artifacts. Editing the source configuration after admission does not alter that batch. Each completed or failed document frees a dispatch slot; duplicate completion events do not increase the counts again. A failed document does not prevent later documents from being scheduled.

Queue delivery is at least once. Unfinished processing may repeat after a worker interruption or an uncertain publication, so do not assume exactly-once calls to external systems. Interrupting a conversation does not cancel a submitted batch.

When a batch document is redelivered, the worker checks its persisted dispatch status and skips processing if that document is already terminal. If the status service is unavailable, processing waits for a queue retry. This check does not prevent simultaneous in-flight deliveries, so it does not provide an exactly-once or lease guarantee.

## Downloading large CSV results

The batch CSV route builds a disk-backed snapshot before streaming the response. Server memory usage is bounded by one document result and the discovered columns. The CSV retains the existing column order and values, with empty cells for null or missing results. Fields containing commas, quotes, carriage returns or newlines are quoted.

The Python `result_csv` convenience method and CLI buffer the response. For large downloads, use the authenticated `GET /job/result/{guid}/csv` route with an HTTP client that streams the response directly to disk. Check the HTTP status before saving the body. See [Result Formats](/docs/core/result-formats#batch-results) for the result formats.

## Best Practices

- **Concurrency**: Use `maxConcurrency` to bound the batch's dispatch window. Worker capacity and provider limits also affect throughput; a larger value does not guarantee faster processing.
- **Validation**: Ensure all documents in a batch are of the same type (e.g., all invoices) so they share the same schema.
- **Error Handling**: Batch jobs continue even if individual documents fail. A failed or missing document is `null` in the results list, and an empty row in CSV or Excel. Check each entry for `null`; the `status` and `error` of each document are in `documents` of `GET /job/result/{guid}`. See [Result Formats](/docs/core/result-formats#batch-results).

