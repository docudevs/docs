---
title: Lookup Files and Excel Templates
description: Attach reference lookup data and Excel export templates to a named configuration, or override the lookup data for a single batch.
---

A **lookup file** is a reference dataset — a spreadsheet, delimited file, or short document — attached to a named configuration and used by a lookup tool during extraction, to resolve schema values that are not present in the source document itself. A **batch lookup file** is the same mechanism scoped to a single batch run. An **Excel template** is a separate, unrelated attachment used only when exporting a result to `.xlsx` — it has no effect on extraction.

## Configuration lookup files

### Upload, fetch, and delete

<Example name="lookup-files/manage-configuration-lookup-file" />

Deleting the file at the end removes the configuration's lookup data. Downloads retain the original uploaded bytes.

### Accepted file types

The uploaded file is preprocessed into a runtime search artifact at upload time:

| Extension | Runtime form | Tool result shape |
| --- | --- | --- |
| `.csv`, `.tsv`, `.xlsx`, `.xls` | Rows converted to JSONL, one JSON object per row | `{"score": ..., "row": {...}}` |
| `.txt`, `.md` | Left as text, split into passages on blank lines | `{"score": ..., "passage": "..."}` |
| `.docx` | Text extracted from the document, split into passages | `{"score": ..., "passage": "..."}` |

Any other extension is rejected with a 400. There is no separate endpoint or parameter to set a search result limit: it defaults to 8 and is not exposed as a caller-adjustable option on the upload call.

### Reference dictionaries

The optional upload query parameter `runtimeArtifactType=reference-jsonl` selects a reference dictionary instead of the default search context. Supported dictionary inputs are CSV, TSV, delimited TXT, XLSX, XLS and JSONL. Use `runtimeArtifactType=text` for search context. Omitting the parameter retains the attachment's existing type, or uses search context for a new attachment. An unknown explicit type is rejected. Successful uploads acknowledge the stored `runtimeArtifactType`, `sha256` and `runtimeSha256` alongside `status`. When a type is explicitly requested, the SDK verifies this acknowledgment; an older server that ignores the option is reported as incompatible. Such a failed compatibility check may follow an accepted upload, so inspect the attachment before retrying.

Dictionary rows contain `key` and `canonical` values. `aliases` and `previous` provide alternate keys; other columns are retained as payload. JSONL can provide a nested `payload` object. Either `key` or `canonical` can supply the other when only one is present. For a business-code translation, supply both explicitly, preserving identifiers such as leading zeros as text. Rows without a usable reference key are rejected rather than silently discarded.

For example, `reference-codes.csv` can contain:

```csv
key,canonical,label
OLD-A,NEW-A,Example category A
OLD-B,NEW-B,Example category B
```

This example replaces the lookup file on an existing SIMPLE configuration, verifies the uploaded bytes, then removes the file:

<Example name="lookup-files/import-reference-dictionary" />

A dictionary provides `REFERENCE_DICTIONARY_LOOKUP` during extraction. Its normalized exact, alias, previous-key and fuzzy matches are reference suggestions; they do not automatically transform each output row. Inspect ambiguity and missing matches. Where an import requires exact business codes, apply a deterministic conversion with explicit column bindings and normalization to the extracted results, and retain unresolved rows in an exception report. Do not select a guessed code or treat the dictionary validator's deduplicated accepted values as a row-preserving export.

### Integrity and batch snapshots

Lookup metadata includes `sha256` for the original uploaded bytes, `sizeBytes` and `runtimeSha256` for the compiled lookup content. Hashes are 64-character lowercase hexadecimal strings. Original-file downloads include a quoted SHA-256 `ETag` when hash metadata is available; older attachments may omit these fields until captured in a batch snapshot. Downloads and batch admission reject integrity mismatches with `409`. If a replacement upload was interrupted, upload the known-good file again before using the attachment.

Starting a batch captures a batch-owned lookup copy and its hashes with the processing configuration. Later configuration edits do not change that admitted batch. Batch lookup uploads and deletions are allowed only before processing starts; later mutations return a conflict. If a source changes during snapshot creation, admission can return a conflict rather than use mismatched content; retry after the upload completes.

### Using the tool during extraction

`LOOKUP_FILE_SEARCH` cannot be attached by hand in a request's `tools` array — the API rejects it with a 400 (`"LOOKUP_FILE_SEARCH is only supported via named configurations"`) unless the job is processed through a named configuration. When you process a document **through the configuration**, the server automatically copies the configuration's lookup file into the job and appends a fully-resolved `LOOKUP_FILE_SEARCH` tool descriptor for you — you never construct that descriptor yourself.

<Example name="configuration/process-with-configuration" />

The configuration's own saved extraction mode must be `SIMPLE` — lookup files are only supported with `extractionMode=simple`.

## Batch lookup file override

A batch can carry its own lookup file that overrides the configuration's lookup file for that one batch run — or supply a lookup file to a plain (non-configuration) batch. It must be uploaded before the batch is processed. The batch endpoints are `GET`, `POST` and `DELETE` on `/document/batch/{guid}/lookup-file`:

<Example name="lookup-files/manage-batch-lookup-file" />

The batch-scoped file is used whenever present, and otherwise the configuration's own lookup file (if any) applies. The same file-type and `extractionMode=simple` rules as the configuration lookup file apply. The CLI uploads the batch lookup file as part of `batch process` with `--lookup-file`, with or without `--configuration`. The full flow, from creating the batch to reading the results, looks like this:

<Example name="lookup-files/process-batch-with-lookup-file" />

## Excel export templates

An Excel template only affects the `.xlsx` export of a completed job's result — it plays no part in extraction. Setting it up takes two independent steps, both required:

1. **Save the write-position config** on the named configuration itself, as part of its `UploadCommand` request body (`excelTemplate`):

   <Example name="lookup-files/save-excel-template-config" />

   `startRow` and `startCol` are 0-based cell coordinates, so `0` and `0` target cell A1. `sheets` (optional) can instead list several `{sheetName, startRow, startCol, includeHeaders}` targets to write the same result into multiple sheets of the template in one export.

2. **Upload the template file itself:**

   <Example name="lookup-files/upload-excel-template" />

If the configuration has no `excelTemplate` config saved (step 1), the Excel result silently falls back to a plain generated spreadsheet even if a template file was uploaded — both steps are required for the template to take effect.

### Fetching the result

Pass the configuration name when you fetch the Excel result of a completed job:

<Example name="lookup-files/download-excel-result" />

There is no working `DocuDevsClient` helper to download the template file you uploaded back out — the generated low-level client's response model for `GET /configuration/{name}/excel-template` does not match the raw binary response the server actually returns; call that endpoint directly if you need to retrieve it. There is no CLI command for uploading or downloading an Excel template.

## Schemas

- `ExcelTemplateConfig`: `startRow` (int, required), `startCol` (int, required), `includeHeaders` (bool, required), `sheetName` (string, optional), `sheets` (array of `SheetWriteTarget`, optional).
- `LookupFileConfig`: `topK` (int, required), `fileName`, `contentType`, `uploadedAt`, `runtimeArtifactType`, `sha256`, `runtimeSha256` and `sizeBytes` (all optional, reported back after upload).

Both are nested fields (`excelTemplate`, `lookupFile`) on the named configuration's stored request body.
