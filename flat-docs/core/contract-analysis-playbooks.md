---
sidebar_position: 6
title: Contract-analysis playbooks
description: Review long contracts clause by clause against a playbook you import, with findings that cite the contract.
---
<!-- Generated from docs/core/contract-analysis-playbooks.md. Do not edit by hand. -->

# Contract-analysis playbooks

A **playbook** states, clause by clause, what your side wants from a kind of
contract: the wording you prefer, the wording you accept instead, the red flags
that make a clause unacceptable, and how to recognise the clause in a contract.
A contract-analysis run reads a contract against the playbook and reports one
finding per clause. The playbook is a case whose knowledge base has a
`contract-analysis` profile, so the API, SDKs and CLI keep the names case,
knowledge base and profile. To create a playbook through the API, call
`POST /knowledge-bases` with `"profileType": "contract-analysis"`; it starts
with an empty draft. In the app, playbooks are under **Playbooks**.

Contract analysis is an information-extraction and review aid. It does not
provide legal advice, legal opinions, underwriting decisions, or a substitute
for qualified counsel. Your organization remains responsible for reviewing the
contracts and every finding before relying on them.

## What is available

Playbooks come from import: you write or edit the playbook as JSON and import
it. The format is described in [Playbook format](../reference/playbook-format.md),
which also carries the JSON Schema. You can also build the first set of clauses
from uploaded guideline documents (see [Build clauses from guidelines](#build-clauses-from-guidelines)),
and rebuild them when the guidelines change (see [Rebuilding from guidelines](#rebuilding-from-guidelines)).
You can edit clauses, test a draft against contracts with known answers and
publish it through the API or CLI (see [Edit a playbook](#edit-a-playbook) and
[Test and publish a playbook](#test-and-publish-a-playbook)), and in the app. Runs
use the draft playbook (`mode` set to `draft_trial`) until a revision is
published.

A playbook in the app (**Playbooks**, then the playbook) has four steps:

- **Upload**: upload the guideline documents, choose a role for each
  (**Confirm roles**) and build the clauses.
- **Clauses**: lists the draft revision and the number of clauses, with
  **Import playbook (JSON)** and **Export**. The editor has the sections Sides,
  Scope, Facts and Clauses (**Add clause**), an optional **Reason for this
  change** and **Save playbook**. A **Changes** list shows the change log.
- **Test**: **Try the playbook on a contract**, **Proposed test cases**, the
  **Test suite** editor (**Save test suite**), the **Scored trial** (**Run scored
  trial**, then **Sign off on this trial** for a passing trial) and the
  **Evaluation** panel.
- **Publish**: **Publish playbook**. The panel lists what stops publishing
  until everything needed is in place.

The app shows a run as its contract with the findings beside it and records
reviews (see [Contract review](./contract-review.md#reading-a-check) and [Review a
finding](#review-a-finding)).

### Proposed test cases on the Test step

Readers of contract checks can propose a finding as a test case (see
[Proposing a test case](./contract-review.md#proposing-a-test-case)). The Test
step lists the open proposals under **Proposed test cases**, with their count,
above the test suite. When there are none, the section is not shown. Each one
names the contract and the clause, says what the verdict should be (for example
**Should be Flagged**) and which red flags should or should not be triggered,
gives the proposer's reason, who proposed it and when, and links to the check
with **Open the check**.

- **Accept** adds the expectation to the test suite, not approved, and the page
  says "Added to the test suite, not yet approved." The test suite reloads to
  show it. A new test case is named after the contract and says
  **From a contract check:** with the reason; an expectation that joins an
  existing test case for the same contract shows the reason under it. Check the
  expectation and approve it before it counts.
- Accepting also keeps the contract in the playbook's case as a test contract
  (see [What accepting does to the contract](./contract-review.md#what-accepting-does-to-the-contract)).
- **Decline…** asks for a reason, which the proposer sees on the check.
- While the test suite has unsaved changes, **Accept** is not available and the
  page says "Save or reload the test suite first."
- If the test suite changed since the page loaded, the page says "The test
  suite changed. Try again." If the contract was removed, or the clause is no
  longer in the draft, the page says so and the proposal stays in the list;
  decline it.

Accepting, declining and listing proposals need the right to change the
playbook. Through the API they are described in
[Proposed test cases](./contract-analysis.md#proposed-test-cases).

Runs use the clause format (`profileVersion` `2026-11`). A run started against a
playbook in any other format is refused with `400` and the message "unsupported
contract analysis profile version", and the run page for an old result says "This
run uses a format that is no longer supported." To use such a playbook, create it
again in the clause format. On the Clauses step the app says "This playbook uses a
format that is no longer supported. Import a playbook file to replace it.";
importing a playbook file replaces the draft.

## Import and export a playbook

1. Read the current draft revision with
   `GET /knowledge-bases/{caseId}/profiles/contract-analysis?view=draft`
   (`draftRevision`; a new playbook is at revision 0).
2. Import the playbook with
   `POST /knowledge-bases/{caseId}/profiles/contract-analysis/import`:

   ```json
   {"draftRevision": 0, "playbook": { "...": "see Playbook format" }}
   ```

   Import replaces the whole draft and saves it as the next draft revision.
   A stale `draftRevision` returns `409 Conflict`. The optional `reason` is
   recorded in the draft's change log (see [Say why you changed the
   draft](#say-why-you-changed-the-draft)).
3. A file with mistakes returns `422` with every problem and its JSON path, not
   only the first: a duplicate id, a `relatedClauses` entry that names no
   clause, a condition on a fact the playbook does not declare, an unknown
   enum value. The problems are in `validation.errors`, each with a `code`, a
   `path` and a `message`. Fix the file and import again.
4. Export the draft or the published revision with
   `GET /knowledge-bases/{caseId}/profiles/contract-analysis/export?view=draft`
   (or `published`). The export is the canonical form and can be edited and
   imported again.

**cURL**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

REVISION=$(curl -s -S -f "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis?view=draft" \
  -H "Authorization: $API_KEY" | jq -r '.draftRevision')  # a new playbook is at revision 0

# playbook.json holds a playbook in the playbook format
jq --argjson revision "$REVISION" '{draftRevision: $revision, playbook: .}' playbook.json > import.json

STATUS=$(curl -s -S -o import-response.json -w '%{http_code}' -X POST "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/import" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d @import.json)

if [ "$STATUS" = "422" ]; then
  # A playbook with mistakes is refused with every problem and its JSON path
  jq -r '(.validation.errors // [])[] | "\(.path) \(.code) \(.message)"' import-response.json
elif [ "$STATUS" = "200" ]; then
  jq -r '"Draft revision: \(.draftRevision)"' import-response.json
else
  echo "Import failed with status $STATUS" >&2
  exit 1
fi
```

**Python**

```python
import asyncio
import json
import os

from docudevs.docudevs_client import DocuDevsClient


async def main():
    client = DocuDevsClient(token=os.environ["API_KEY"])

    case_id = 42  # id of the case that holds the playbook documents

    with open("playbook.json") as source:  # a playbook in the playbook format
        playbook = json.load(source)

    draft = await client.get_contract_analysis_profile(case_id, view="draft")
    revision = draft.parsed["draftRevision"]  # a new playbook is at revision 0

    imported = await client.import_playbook(case_id, playbook, draft_revision=revision)
    if imported.status_code == 422:
        # A playbook with mistakes is refused with every problem and its JSON path
        for issue in imported.parsed["validation"].get("errors", []):
            print(issue["path"], issue["code"], issue["message"])
    elif imported.status_code == 200:
        print(f"Draft revision: {imported.parsed['draftRevision']}")
    else:
        raise RuntimeError(f"Import failed with status {imported.status_code}")


asyncio.run(main())
```

**Java**

```java
package examples.contract_analysis.import_playbook;

import ai.docudevs.client.DocuDevsClient;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.nio.file.Path;

public class Example {
    public static void main(String[] args) throws Exception {
        DocuDevsClient client = DocuDevsClient.builder()
                .apiKey(System.getenv("API_KEY"))
                .baseUrl("https://api.docudevs.ai")
                .build();

        long caseId = 42L; // id of the case that holds the playbook documents

        // playbook.json holds a playbook in the playbook format
        JsonNode playbook = new ObjectMapper().readTree(Path.of("playbook.json").toFile());

        // The draftRevision you read; a new playbook is at revision 0. The other variants
        // read the current draft revision first, this one uses the revision you supply.
        long revision = 0L;

        JsonNode imported = client.importPlaybook(caseId, revision, playbook);
        System.out.println("Draft revision: " + imported.path("draftRevision").asLong());
    }
}
```

**CLI**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

# playbook.json holds a playbook in the playbook format; without --draft-revision
# the import replaces the current draft
docudevs playbook import "$CASE_ID" playbook.json
```

The Python and cURL variants read the current draft revision first and print the
`422` problem list. The Java variant passes the revision you supply and does not
read the problem list. The CLI import without `--draft-revision` replaces the
current draft.

**cURL**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

curl -s -S -f "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/export?view=draft" \
  -H "Authorization: $API_KEY" > playbook.json

jq '.clauses | length' playbook.json
```

**Python**

```python
case_id = 42  # id of the case that holds the playbook documents

# Raises an exception when the export is refused
playbook = await client.export_playbook(case_id, view="draft")

with open("playbook.json", "w") as target:
    json.dump(playbook, target, indent=2)
print(f"Clauses: {len(playbook.get('clauses', []))}")
```

**Java**

```java
import com.fasterxml.jackson.databind.JsonNode;

long caseId = 42L; // id of the case that holds the playbook documents

JsonNode playbook = client.exportPlaybook(caseId, "draft");

Files.writeString(Path.of("playbook.json"), playbook.toPrettyString());
System.out.println("Clauses: " + playbook.path("clauses").size());
```

**CLI**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

docudevs playbook export "$CASE_ID" --view draft > playbook.json

jq '.clauses | length' playbook.json
```

The Java client returns JSON trees; `DocuDevsAsyncClient` returns
`CompletableFuture<JsonNode>` with the same method names.

## Edit a playbook

An organization API key can read and change every playbook in its organization,
including playbooks that a user created. Editing is a loop of read, change,
save:

1. Read the draft with `GET .../profiles/contract-analysis?view=draft`: the
   response carries `draftRevision` and the playbook as `profile`. The export
   (`GET .../export?view=draft`) returns the same playbook in canonical form.
2. Change the JSON: add, edit or remove clauses, red flags, risk factors,
   alternatives and identification hints.
3. Save it with `PUT /knowledge-bases/{caseId}/profiles/contract-analysis/draft`,
   sending the `draftRevision` you read and the changed playbook as `profile`.
   The response carries the next `draftRevision`.

```json
{"draftRevision": 3, "profile": { "...": "the edited playbook" }}
```

**cURL**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

curl -s -S -f "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis?view=draft" \
  -H "Authorization: $API_KEY" > draft.json

jq '{draftRevision: .draftRevision, profile: .profile, reason: "Reviewed clause wording"}' draft.json > update.json
# edit the profile in update.json, then send it back at the revision you read

curl -s -S -f -X PUT "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/draft" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d @update.json | jq .
```

**Python**

```python
case_id = 42  # id of the case that holds the playbook documents
response = await client.get_contract_analysis_profile(case_id, view="draft")
draft = response.parsed

profile = draft["profile"]  # edit the profile here

updated = await client.update_contract_analysis_draft(
    case_id,
    draft_revision=draft["draftRevision"],
    profile=profile,
    reason="Reviewed clause wording",
)
print(f"Draft revision: {updated.parsed['draftRevision']}")
```

**Java**

```java
import com.fasterxml.jackson.databind.JsonNode;

long caseId = 42L; // id of the case that holds the playbook documents
JsonNode draft = client.getContractAnalysisProfile(caseId, "draft");

JsonNode profile = draft.path("profile"); // edit the profile here

JsonNode updated = client.updateContractAnalysisDraft(
        caseId,
        draft.path("draftRevision").asLong(),
        profile,
        "Reviewed clause wording");
System.out.println("Draft revision: " + updated.path("draftRevision").asLong());
```

**CLI**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

docudevs knowledge-base contract-analysis get "$CASE_ID" --view draft > draft.json
jq '.profile' draft.json > profile.json
# edit profile.json, then save it back at the revision you read

docudevs knowledge-base contract-analysis update "$CASE_ID" \
  --draft-revision "$(jq '.draftRevision' draft.json)" \
  --profile-file profile.json \
  --reason "Reviewed clause wording"
```

The example saves with a `reason`, which is optional (see [Say why you changed
the draft](#say-why-you-changed-the-draft)).

Two editors can save from the same `draftRevision`. The first save wins; the
second gets `409 Conflict` and nothing is overwritten. Read the draft again, apply your
change to the new draft and save with the new revision. A playbook with mistakes
returns `422` with every problem and its JSON path.

Authorship is set by the server, so any `authorship` value you send is ignored.
A new fact, clause or line item (alternative, red flag, risk factor,
identification hint) is stored as `human_authored`. An item that was `generated`
and that you change becomes `human_edited`; other items keep their stored value.
An item counts as changed when anything but its `authorship` differs, so editing
a red flag never changes the authorship of its clause.

Deleting a clause or red flag that test expectations name is allowed. The save
succeeds, and the readiness check then reports `STALE_EXPECTATION` until you
update the expectations.

### Say why you changed the draft

The draft save takes an optional `reason`: a note of why the draft changed, at
most 500 characters (emoji count as one character each). Every successful save
is recorded in the draft's change log with the reason and who saved it: a user's
id, or `api-key:<id>` for an organization API key. Imports, generated builds and
applied generation proposals are recorded too; an import records the reason you
send with it, if any, and a build records `Built from guidelines`.

```json
{"draftRevision": 3, "profile": { "...": "the edited playbook" }, "reason": "Tightened the notice period"}
```

A reason longer than 500 characters returns `400` with the code
`REASON_TOO_LONG`, and nothing is saved. A `409` writes no change-log row.

Read the change log, newest first, with `GET .../profiles/contract-analysis/draft/revisions`.
Each entry has `draftRevision`, `actorId`, `reason` and `createdAt`. To read the
playbook saved at one revision, call `GET .../profiles/contract-analysis/draft/revisions/{revision}`;
its `profile` field holds that playbook, and an unknown revision returns `404`.
A case from another organization returns `404` on both routes.

**cURL**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

curl -s -S -f "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/draft/revisions" \
  -H "Authorization: $API_KEY" | jq -r '(.revisions // [])[] | "\(.draftRevision) \(.actorId // "-") \(.reason // "-")"'

curl -s -S -f "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/draft/revisions/2" \
  -H "Authorization: $API_KEY" | jq -r '"Revision \(.draftRevision): \(.reason // "-")"'
```

**Python**

```python
case_id = 42  # id of the case that holds the playbook documents

log = await client.list_draft_revisions(case_id)
for entry in log.parsed.get("revisions", []):
    print(entry["draftRevision"], entry.get("actorId"), entry.get("reason"))

earlier = await client.get_draft_revision(case_id, 2)
print(f"Revision {earlier.parsed['draftRevision']}: {earlier.parsed.get('reason')}")
```

**Java**

```java
import com.fasterxml.jackson.databind.JsonNode;

long caseId = 42L; // id of the case that holds the playbook documents

JsonNode log = client.listDraftRevisions(caseId);
for (JsonNode entry : log.path("revisions")) {
    System.out.println(entry.path("draftRevision").asLong() + " "
            + entry.path("actorId").asText("-") + " " + entry.path("reason").asText("-"));
}

JsonNode earlier = client.getDraftRevision(caseId, 2L);
System.out.println("Revision " + earlier.path("draftRevision").asLong() + ": " + earlier.path("reason").asText("-"));
```

## Clauses, red flags and verdicts

Each clause carries a requirement level, optional conditions on facts, wording
and alternatives, red flags and identification hints. See
[Playbook format](../reference/playbook-format.md) for every field. A clause
in the example below is a generic "Limitation of liability" clause with the
perspective "the customer" and counterparty "the supplier":

```json
{
  "id": "limitation_of_liability",
  "name": "Limitation of liability",
  "requirementLevel": "mandatory",
  "redFlags": [
    {"id": "cap_one_sided", "flag": "Only the supplier's liability is capped", "severity": "high", "triggeredBy": "wording"}
  ]
}
```

A run reads the contract from your side's point of view. Facts that clause
conditions depend on are read from the contract. A clause whose condition is
false is **Does not apply**. If a fact cannot be read, the clause is **AI
unsure** with the reason `applicability_unknown`, never **Does not apply**.
Each clause is judged as a whole across every passage found for it, in package
order when the contract is a package (main document, schedules, amendments),
with later amendments changing earlier wording. The judge reads the whole
outline section around each quote, and it also receives the contract facts.

The verdict is computed from the assessment, not chosen by the model:

| Verdict | When |
| --- | --- |
| `satisfactory` | No red flag is triggered and the wording matches the preferred wording, the market standard, an acceptable alternative, or no red flag applies. |
| `mixed` | A `medium` or `low` red flag is triggered, or the wording matches an alternative that is acceptable with modifications. |
| `flagged` | A `critical` or `high` red flag is triggered, the wording matches a problematic alternative, or a `mandatory` or `expected` clause is missing (reason `required_clause_missing`; such a clause is never `not_found`). |
| `not_found` | The clause is absent, the absence was checked, and its requirement level is `preferred`, `optional` or `none` (reason `clause_absent`). |
| `ai_unsure` | Applicability cannot be decided (`applicability_unknown`), an absence check was inconclusive (`absence_unresolved`), the assessment of a found clause failed (`assessment_unavailable`), a red flag is unsure and nothing makes the clause `flagged` (`red_flag_unsure`), or the analysis stopped for budget before finishing the clause (`budget_exhausted`). |
| `does_not_apply` | The clause's condition is false. |

When several rows apply, the first of these wins: the analysis stopped for
budget (`ai_unsure`), the condition is false (`does_not_apply`), applicability is
unknown (`ai_unsure`), the clause was not found (`ai_unsure`, `flagged` or
`not_found` as above), the assessment failed (`ai_unsure`), a blocking red flag or
problematic wording (`flagged`), an unsure red flag (`ai_unsure`), a medium or low
red flag or wording that needs changes (`mixed`), and otherwise `satisfactory`.

Risk factors that hold raise or lower a red flag's severity by one level, and
the finding says why. A red flag the model reports as triggered but whose
quoted text is not in the contract becomes `unsure`, and the rejection is
recorded in the run diagnostics.

## Analyze a contract

Create an immutable run for a completed OCR/document-processing job and the
playbook's knowledge base:

`POST /contract-analysis/runs` takes the `anchorJobGuid`, the `knowledgeBaseId`,
a `mode` and an `idempotencyKey`. The mode is `draft_trial`, which runs the draft
at the `draftRevision` you send, or `published`.

**cURL**

```bash
ANCHOR_JOB_GUID="<completed-contract-job>"  # jobGuid of a completed contract job
DRAFT_REVISION=4  # draftRevision returned by the last import or draft save

curl -s -S -f -X POST "https://api.docudevs.ai/contract-analysis/runs" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "anchorJobGuid": "'"$ANCHOR_JOB_GUID"'",
    "knowledgeBaseId": 42,
    "mode": "draft_trial",
    "draftRevision": '"$DRAFT_REVISION"',
    "idempotencyKey": "draft-run-1"
  }' | jq -r '"Run ID: \(.runId)"'
```

**Python**

```python
anchor_job_guid = "<completed-contract-job>"  # jobGuid of a completed contract job
draft_revision = 4  # draftRevision returned by the last import or draft save

run = await client.create_contract_analysis_run(
    anchor_job_guid,
    knowledge_base_id=42,
    idempotency_key="draft-run-1",
    mode="draft_trial",
    draft_revision=draft_revision,
)
print(f"Run ID: {run.parsed['runId']}")
```

**Java**

```java
import com.fasterxml.jackson.databind.JsonNode;

String anchorJobGuid = "<completed-contract-job>"; // jobGuid of a completed contract job
long draftRevision = 4L; // draftRevision returned by the last import or draft save

JsonNode run = client.createContractAnalysisRun(
        anchorJobGuid, 42L, "draft_trial", draftRevision, "draft-run-1");
System.out.println("Run ID: " + run.path("runId").asText());
```

**CLI**

```bash
ANCHOR_JOB_GUID="<completed-contract-job>"  # jobGuid of a completed contract job
DRAFT_REVISION=4  # draftRevision returned by the last import or draft save

docudevs knowledge-base contract-analysis run-create 42 \
  --anchor-job-guid "$ANCHOR_JOB_GUID" \
  --idempotency-key draft-run-1 \
  --mode draft_trial \
  --draft-revision "$DRAFT_REVISION"
```

To analyze a package of several documents against the published playbook, see
[Analyze a package of documents](./contract-analysis.md#analyze-a-package-of-documents).

To tag a run with your own reference, pin a published revision, state deal facts, list runs or remove one, see
[Describe a run](./contract-analysis.md#describe-a-run), [List runs](./contract-analysis.md#list-runs) and
[Remove a run](./contract-analysis.md#remove-a-run).

The response includes a `runId`. Use `GET /contract-analysis/runs/{runId}` for
status and `GET /contract-analysis/runs/{runId}/result` for the result.

**cURL**

```bash
RUN_ID="<run-id>"  # runId returned when the run was created

curl -s -S -f "https://api.docudevs.ai/contract-analysis/runs/$RUN_ID" \
  -H "Authorization: $API_KEY" | jq .
```

**Python**

```python
run_id = "<run-id>"  # runId returned when the run was created
response = await client.get_contract_analysis_run(run_id)
run = response.parsed

print(f"Status: {run['status']}")
print(f"Result available: {run['resultAvailable']}")
```

**Java**

```java
import com.fasterxml.jackson.databind.JsonNode;

String runId = "<run-id>"; // runId returned when the run was created
JsonNode run = client.getContractAnalysisRun(runId);

System.out.println("Status: " + run.path("status").asText());
System.out.println("Result available: " + run.path("resultAvailable").asBoolean());
```

**CLI**

```bash
RUN_ID="<run-id>"  # runId returned when the run was created

docudevs knowledge-base contract-analysis run-get "$RUN_ID"
```

**cURL**

```bash
RUN_ID="<run-id>"  # runId returned when the run was created

curl -s -S -f "https://api.docudevs.ai/contract-analysis/runs/$RUN_ID/result" \
  -H "Authorization: $API_KEY" | jq .
```

**Python**

```python
run_id = "<run-id>"  # runId returned when the run was created
response = await client.get_contract_analysis_run_result(run_id)
result = response.parsed

print(f"Result fingerprint: {result.get('resultFingerprint')}")
```

**Java**

```java
import com.fasterxml.jackson.databind.JsonNode;

String runId = "<run-id>"; // runId returned when the run was created
JsonNode result = client.getContractAnalysisRunResult(runId);

System.out.println("Result fingerprint: " + result.path("resultFingerprint").asText());
```

**CLI**

```bash
RUN_ID="<run-id>"  # runId returned when the run was created

docudevs knowledge-base contract-analysis run-result "$RUN_ID"
```

The run captures the selected package, the playbook revision and the execution
configuration, so later edits cannot change it. Keep the run ID with its result
and any review record.

Run creation returns HTTP 409 for a run identity or execution-configuration
conflict and HTTP 503 when admitting the run timed out. A `draft_trial` run whose
`draftRevision` is not the current draft revision returns `400` ("draft profile is
unavailable"). Retry a 503 with the same
idempotency key to recover the recorded run
identity and status; replay does not schedule another attempt. To start a new
attempt after an `ERROR`, use a new idempotency key.

A run can capture a package of up to 32 explicitly selected documents
(including the anchor) and 32 MiB of source material. Pass `packageMembers`,
`expectedMissingDocuments` and `excludedDocuments` to describe it; member order
is the order passages reach the assessment. Duplicate ids, inaccessible members
and a missing anchor are rejected.

### Findings

The result has one entry per clause:

- `clauseId`, `verdict`, a short `reason` code (for example `meets_playbook`,
  `red_flag`, `required_clause_missing` or `clause_absent`), and an
  `explanation` in plain language from your side's point of view;
- `redFlags`: each with `redFlagId`, `outcome` (`triggered`, `not_triggered`
  or `unsure`), `effectiveSeverity` and source references;
- `matchedWording`: `preferred`, `marketStandard`, an alternative id, or `none`;
- `satisfactoryAspects`: one line per aspect that is fine, whatever the verdict;
- `passages`: every contract passage the finding rests on, each resolved to a
  document, page, character span and outline node (clause number and heading),
  with the filename of the document it comes from;

The result also carries `facts`, the facts used with their values and sources.
Coverage and diagnostics are reported alongside the clauses.

The result also identifies what produced it: `resultVersion` (`2026-11`), `runId`,
`mode`, the `publishedRevision` of a published run or the `draftRevision` of a
`draft_trial` run, `profileFingerprint`, `packageFingerprint` and `execution`
(the execution configuration that answered). Use them to tie a result to the
playbook revision and the package it was run on.

### Review a finding

Finding dispositions are stored separately from the machine result.
`GET /contract-analysis/runs/{runId}/reviews` returns the current review for
each reviewed clause.
`PUT /contract-analysis/runs/{runId}/reviews/{clauseId}` records one. Send:

- `resultFingerprint`, `disposition` (`accepted`, `corrected`, `dismissed` or
  `unresolved`), `expectedReviewRevision` and `idempotencyKey`;
- for `corrected`: `correctedVerdict` (`satisfactory`, `mixed`, `flagged`,
  `ai_unsure`, `not_found` or `does_not_apply`), required, and optionally
  `correctedRedFlags`, a map of red flag id to `triggered` or `not_triggered`;
- optional `evidence` and `reason`. Corrected and dismissed decisions require a
  reason.

`correctedVerdict` and `correctedRedFlags` are rejected with any other
disposition (`400 INVALID_CORRECTION`), and a red flag the clause does not have
in the run's playbook returns `400 UNKNOWN_RED_FLAG`. A red flag outcome other
than `triggered` or `not_triggered` returns `400 INVALID_RED_FLAG_OUTCOME`. A
stale revision returns
`409`. The response carries `clauseId`, `correctedVerdict`,
`correctedRedFlags`, `actor` and the new `reviewRevision`.

A finding of a contract check (mode `published`) may be reviewed by anyone who
may read the check: the playbook's case and, for a contract kept in another
case, that case too. A finding of a draft test run needs the right to change the
playbook.

The actor is the authenticated user id, or `api-key:<keyId>` for an
organization API key. Reviewing never rewrites the captured result, and a rerun
starts without a disposition.

**cURL**

```bash
RUN_ID="<run-id>"  # runId returned when the run was created
RESULT_FINGERPRINT="<result-fingerprint>"  # resultFingerprint of that run's result

curl -s -S -f -X PUT "https://api.docudevs.ai/contract-analysis/runs/$RUN_ID/reviews/hours" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "resultFingerprint": "'"$RESULT_FINGERPRINT"'",
    "disposition": "corrected",
    "correctedVerdict": "flagged",
    "expectedReviewRevision": 0,
    "idempotencyKey": "review-1",
    "reason": "Confirmed the omission against the source clause"
  }' | jq .
```

**Python**

```python
run_id = "<run-id>"  # runId returned when the run was created
result_fingerprint = "<result-fingerprint>"  # resultFingerprint of that run's result

review = await client.put_contract_analysis_run_review(
    run_id,
    "hours",
    result_fingerprint=result_fingerprint,
    disposition="corrected",
    corrected_verdict="flagged",
    expected_review_revision=0,
    idempotency_key="review-1",
    reason="Confirmed the omission against the source clause",
)
print(f"Review revision: {review.parsed['reviewRevision']}")
```

**Java**

```java
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ObjectNode;

String runId = "<run-id>"; // runId returned when the run was created
String resultFingerprint = "<result-fingerprint>"; // resultFingerprint of that run's result

ObjectNode reviewRequest = new ObjectMapper().createObjectNode()
        .put("resultFingerprint", resultFingerprint)
        .put("disposition", "corrected")
        .put("correctedVerdict", "flagged")
        .put("expectedReviewRevision", 0)
        .put("idempotencyKey", "review-1")
        .put("reason", "Confirmed the omission against the source clause");
JsonNode review = client.putContractAnalysisRunReview(runId, "hours", reviewRequest);
System.out.println("Review revision: " + review.path("reviewRevision").asLong());
```

**CLI**

```bash
RUN_ID="<run-id>"  # runId returned when the run was created
RESULT_FINGERPRINT="<result-fingerprint>"  # resultFingerprint of that run's result

docudevs knowledge-base contract-analysis review "$RUN_ID" hours \
  --result-fingerprint "$RESULT_FINGERPRINT" \
  --disposition corrected \
  --corrected-verdict flagged \
  --expected-review-revision 0 \
  --idempotency-key review-1 \
  --reason "Confirmed the omission against the source clause"
```

The example corrects the verdict of one clause. A correction can also carry
`correctedRedFlags`, a map of red flag id to `triggered` or `not_triggered`.

**cURL**

```bash
RUN_ID="<run-id>"  # runId returned when the run was created

curl -s -S -f "https://api.docudevs.ai/contract-analysis/runs/$RUN_ID/reviews" \
  -H "Authorization: $API_KEY" | jq .
```

**Python**

```python
run_id = "<run-id>"  # runId returned when the run was created
response = await client.get_contract_analysis_run_reviews(run_id)

print(json.dumps(response.parsed, indent=2))
```

**Java**

```java
import com.fasterxml.jackson.databind.JsonNode;

String runId = "<run-id>"; // runId returned when the run was created
JsonNode reviews = client.getContractAnalysisRunReviews(runId);

System.out.println(reviews.toPrettyString());
```

**CLI**

```bash
RUN_ID="<run-id>"  # runId returned when the run was created

docudevs knowledge-base contract-analysis run-reviews "$RUN_ID"
```

## Review findings into test cases

A reviewed run can feed the test suite directly. Both routes work from a run
and its `resultFingerprint`, and both are keyed by clause: a test case holds one
expectation per clause, and a new one for the same clause replaces the old one.
Both fail with a clause error when the clause or red flag is gone from the run's
playbook.

Both routes take only draft test runs (mode `draft_trial`). A contract check
(mode `published`) is refused with `400` and the body
`{"code": "USE_RUN_PROPOSAL", "message": "Feedback on a contract check is sent as a proposed test case."}`,
and the suite is unchanged. This is a breaking change for clients that sent
findings of contract checks to these routes: propose a test case from the check
instead, and let the playbook's authors accept it (see
[Proposed test cases](./contract-analysis.md#proposed-test-cases)).

**Confirm** records several expectations at once as approved. Send to
`POST /knowledge-bases/{caseId}/profiles/contract-analysis/test-suite/confirmations`:

**cURL**

```bash
CASE_ID=42  # id of the case that holds the playbook documents
RUN_ID="<run-id>"  # runId returned when the run was created
RESULT_FINGERPRINT="<result-fingerprint>"  # resultFingerprint of that run's result
SUITE_REVISION=4  # revision returned by the test-suite read

curl -s -S -f -X POST "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/test-suite/confirmations" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "runId": "'"$RUN_ID"'",
    "resultFingerprint": "'"$RESULT_FINGERPRINT"'",
    "expectedSuiteRevision": '"$SUITE_REVISION"',
    "confirmations": [
      {
        "clauseId": "term",
        "expectedVerdict": "flagged",
        "expectedRedFlags": {"auto-renewal": "triggered"},
        "importance": "mandatory",
        "notes": "Confirmed by review."
      }
    ]
  }' | jq -r '"Suite case: \(.suiteCaseId)"'
```

**Python**

```python
case_id = 42  # id of the case that holds the playbook documents
run_id = "<run-id>"  # runId returned when the run was created
result_fingerprint = "<result-fingerprint>"  # resultFingerprint of that run's result
suite_revision = 4  # revision returned by the test-suite read

confirmed = await client.confirm_contract_analysis_findings(
    case_id,
    run_id=run_id,
    result_fingerprint=result_fingerprint,
    expected_suite_revision=suite_revision,
    confirmations=[
        {
            "clause_id": "term",
            "expected_verdict": "flagged",
            "expected_red_flags": {"auto-renewal": "triggered"},
            "importance": "mandatory",
            "notes": "Confirmed by review.",
        },
    ],
)
print(f"Suite case: {confirmed.parsed['suiteCaseId']}")
```

**Java**

```java
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ObjectNode;

long caseId = 42L; // id of the case that holds the playbook documents
String runId = "<run-id>"; // runId returned when the run was created
String resultFingerprint = "<result-fingerprint>"; // resultFingerprint of that run's result
long suiteRevision = 4L; // revision returned by the test-suite read

ObjectMapper mapper = new ObjectMapper();
ObjectNode confirmation = mapper.createObjectNode()
        .put("runId", runId)
        .put("resultFingerprint", resultFingerprint)
        .put("expectedSuiteRevision", suiteRevision);
ObjectNode clause = confirmation.putArray("confirmations").addObject()
        .put("clauseId", "term")
        .put("expectedVerdict", "flagged")
        .put("importance", "mandatory")
        .put("notes", "Confirmed by review.");
clause.putObject("expectedRedFlags").put("auto-renewal", "triggered");

JsonNode confirmed = client.confirmContractAnalysisFindings(caseId, confirmation);
System.out.println("Suite case: " + confirmed.path("suiteCaseId").asText());
```

`expectedRedFlags` defaults to empty and `importance` to `mandatory`. A clause
the run does not have returns `400 UNKNOWN_CLAUSE`; the same clause twice in one
request returns `400 DUPLICATE_EXPECTATION`. The suite is unchanged on error.

**Propose** adds one unapproved expectation to a new suite revision, for
someone to approve later. Send to `.../test-suite/proposals` the `runId`,
`resultFingerprint`, `clauseId`, `name`, `expectedVerdict`, optional
`expectedRedFlags` and `notes`, a `reason`, `expectedSuiteRevision` and an
`idempotencyKey`.

**cURL**

```bash
CASE_ID=42  # id of the case that holds the playbook documents
RUN_ID="<run-id>"  # runId returned when the run was created
RESULT_FINGERPRINT="<result-fingerprint>"  # resultFingerprint of that run's result

SUITE_REVISION=$(curl -s -S -f "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/test-suite" \
  -H "Authorization: $API_KEY" | jq '.revision')

curl -s -S -f -X POST "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/test-suite/proposals" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "runId": "'"$RUN_ID"'",
    "resultFingerprint": "'"$RESULT_FINGERPRINT"'",
    "clauseId": "hours",
    "name": "Hours-clause omission",
    "expectedVerdict": "flagged",
    "reason": "Reviewer correction",
    "expectedSuiteRevision": '"$SUITE_REVISION"',
    "idempotencyKey": "proposal-1"
  }' | jq .
```

**Python**

```python
case_id = 42  # id of the case that holds the playbook documents
run_id = "<run-id>"  # runId returned when the run was created
result_fingerprint = "<result-fingerprint>"  # resultFingerprint of that run's result

suite = (await client.get_contract_analysis_test_suite(case_id)).parsed

proposal = await client.propose_contract_analysis_finding_test_case(
    case_id,
    run_id=run_id,
    result_fingerprint=result_fingerprint,
    clause_id="hours",
    name="Hours-clause omission",
    expected_verdict="flagged",
    reason="Reviewer correction",
    expected_suite_revision=suite["revision"],
    idempotency_key="proposal-1",
)
print(f"Proposed case: {proposal.parsed['proposedCaseId']}")
```

**Java**

```java
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ObjectNode;

long caseId = 42L; // id of the case that holds the playbook documents
String runId = "<run-id>"; // runId returned when the run was created
String resultFingerprint = "<result-fingerprint>"; // resultFingerprint of that run's result

JsonNode suite = client.getContractAnalysisTestSuite(caseId);

ObjectNode proposalRequest = new ObjectMapper().createObjectNode()
        .put("runId", runId)
        .put("resultFingerprint", resultFingerprint)
        .put("clauseId", "hours")
        .put("name", "Hours-clause omission")
        .put("expectedVerdict", "flagged")
        .put("reason", "Reviewer correction")
        .put("expectedSuiteRevision", suite.path("revision").asLong())
        .put("idempotencyKey", "proposal-1");
JsonNode proposal = client.proposeContractAnalysisFindingTestCase(caseId, proposalRequest);
System.out.println("Proposed case: " + proposal.path("proposedCaseId").asText());
```

**CLI**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

RUN_ID="<run-id>"  # runId returned when the run was created
RESULT_FINGERPRINT="<result-fingerprint>"  # resultFingerprint of that run's result

docudevs knowledge-base contract-analysis suite-get "$CASE_ID" > suite.json

docudevs knowledge-base contract-analysis propose-test-case "$CASE_ID" \
  --run-id "$RUN_ID" \
  --result-fingerprint "$RESULT_FINGERPRINT" \
  --clause-id hours \
  --name "Hours-clause omission" \
  --expected-verdict flagged \
  --reason "Reviewer correction" \
  --expected-suite-revision "$(jq '.revision' suite.json)" \
  --idempotency-key proposal-1
```

A stale `expectedSuiteRevision` returns `409`; read the suite again and retry. Every
expectation stores `recordedBy`, set by the server: the user id, or
`api-key:<keyId>` for an organization API key. It changes only when the
expectation is added or edited.

## Test contracts

A test contract is a contract you use to see what a draft's clauses do to a real
document, without making it a guideline source. Upload it with
`datasetType=test_contract` (and optionally `testContractRetention`):

**cURL**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

curl -s -S -f -o /dev/null -w "Upload status: %{http_code}\n" -X POST "https://api.docudevs.ai/cases/$CASE_ID/documents" \
  -H "Authorization: $API_KEY" \
  -F "document=@supplier-agreement.pdf" \
  -F "datasetType=test_contract" \
  -F "testContractRetention=kept"
```

**Python**

```python
import asyncio
import os

from docudevs.docudevs_client import DocuDevsClient
from docudevs.models import UploadCaseDocumentBody
from docudevs.types import File


async def main():
    client = DocuDevsClient(token=os.environ["API_KEY"])

    case_id = 42  # id of the case that holds the playbook documents

    with open("supplier-agreement.pdf", "rb") as source:
        file_data = source.read()

    body = UploadCaseDocumentBody(
        document=File(payload=file_data, file_name="supplier-agreement.pdf", mime_type="application/pdf")
    )
    response = await client.upload_case_document(
        case_id,
        body,
        dataset_type="test_contract",
        test_contract_retention="kept",
    )
    print(f"Upload status: {response.status_code}")


asyncio.run(main())
```

**Java**

```java
import ai.docudevs.client.UploadRequest;

long caseId = 42L; // id of the case that holds the playbook documents

byte[] fileBytes = Files.readAllBytes(Path.of("supplier-agreement.pdf"));
UploadRequest upload = new UploadRequest("supplier-agreement.pdf", "application/pdf", fileBytes);

// Returns nothing: the call throws DocuDevsApiException unless the API answers 2xx
client.uploadCaseDocument(caseId, upload, "test_contract", "kept");
System.out.println("Upload status: OK");
```

Or mark a document that is already in the case. The document must have finished
processing:

**cURL**

```bash
CASE_ID=42  # id of the case that holds the playbook documents
DOCUMENT_ID="<document-id>"  # id of a completed document in the case

curl -s -S -f -o /dev/null -w "Update status: %{http_code}\n" -X PATCH "https://api.docudevs.ai/cases/$CASE_ID/documents/$DOCUMENT_ID" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"datasetType": "test_contract", "testContractRetention": "kept"}'
```

**Python**

```python
case_id = 42  # id of the case that holds the playbook documents
document_id = "<document-id>"  # id of a completed document in the case

response = await client.update_case_document(
    case_id,
    document_id,
    dataset_type="test_contract",
    test_contract_retention="kept",
)
print(f"Update status: {response.status_code}")
```

**Java**

```java
import com.fasterxml.jackson.databind.JsonNode;

long caseId = 42L; // id of the case that holds the playbook documents
String documentId = "<document-id>"; // id of a completed document in the case

JsonNode updated = client.updateCaseDocument(caseId, documentId, "test_contract", "kept");
// The other variants print the HTTP status; this one prints the id of the updated document
System.out.println("Updated document: " + updated.path("documentId").asText());
```

- `datasetType` accepts only `test_contract`. Marking is one-way: no request
  removes the marker. To use a test contract as a guideline source, upload it
  again without the marker.
- `testContractRetention` is `kept` or `temporary` (default `temporary`). It
  records whether the contract should stay in the case for future tests. It
  is accepted only for a test contract, and changing it on an existing test
  contract does not re-index or otherwise change the document.
- Marking a document that is an active guideline source of the current draft
  fails with `409 Conflict`. A document is active when the draft's source set
  lists it and neither the current source authority nor the draft excludes it.
  Exclude the document from the guideline sources first, then mark it.
- A document can be marked only after its processing completes; until then
  the request fails with `409 Conflict`. Calendar documents cannot be marked
  (`400 Bad Request`).
- Marking removes the document's existing search-index chunks. The document,
  its stored file and its processing results are kept.
- A test contract is never a guideline source and is never indexed for case
  search. It does not take part in building clauses, so a test contract that is
  still processing does not block a build.
- A temporary test contract is deleted 24 hours after it was uploaded, unless
  a test-suite example still uses it. The cleanup runs about hourly. A kept
  test contract is never deleted by the cleanup; delete it with
  `DELETE /cases/{caseId}/documents/{documentId}` when you no longer need it.
- The app hides temporary test contracts from the case document list and the
  Test step picker. `GET /cases/{caseId}/documents` still returns them, and
  they count toward the case's document limit.

## Test and publish a playbook

Publishing is gated by a test. You describe what the draft should conclude for
contracts you already know, a scored trial runs the draft over them, a user or an API
key attests the result, and the draft can then be published. Every step works with
an organization API key alone. All paths are under
`/knowledge-bases/{caseId}/profiles/contract-analysis`.

To build these expectations from a spreadsheet of gold answers, and to tune the
playbook against them, see [Playbook evaluation](./playbook-evaluation.md).

### 1. Prepare a test package

Pick a completed contract job and capture it with `POST /test-packages`. Send
`anchorJobGuid`, an `idempotencyKey`, optional `packageMembers` (`jobGuid` and
`role`) and an optional `context` with `asOfDate`. The answer carries
`packageId` and `fingerprint`. Preparing a package analyzes nothing and is not
charged.

**cURL**

```bash
CASE_ID=42  # id of the case that holds the playbook documents
ANCHOR_JOB_GUID="<completed-contract-job>"  # jobGuid of a completed contract job

curl -s -S -f -X POST "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/test-packages" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "anchorJobGuid": "'"$ANCHOR_JOB_GUID"'",
    "idempotencyKey": "package-1",
    "packageMembers": [{"jobGuid": "'"$ANCHOR_JOB_GUID"'", "role": "agreement"}],
    "context": {"asOfDate": "2026-09-22"}
  }' | jq -r '"Package \(.packageId), fingerprint \(.fingerprint)"'
```

**Python**

```python
case_id = 42  # id of the case that holds the playbook documents
anchor_job_guid = "<completed-contract-job>"  # jobGuid of a completed contract job

package = await client.prepare_contract_analysis_test_package(
    case_id,
    anchor_job_guid=anchor_job_guid,
    idempotency_key="package-1",
    context={"asOfDate": "2026-09-22"},
)
print(f"Package {package.parsed['packageId']}, fingerprint {package.parsed['fingerprint']}")
```

**Java**

```java
import ai.docudevs.client.ContractTestPackageOptions;
import com.fasterxml.jackson.databind.JsonNode;

long caseId = 42L; // id of the case that holds the playbook documents
String anchorJobGuid = "<completed-contract-job>"; // jobGuid of a completed contract job

JsonNode pkg = client.prepareContractAnalysisTestPackage(
        caseId,
        anchorJobGuid,
        "package-1",
        ContractTestPackageOptions.builder().asOfDate("2026-09-22").build());
System.out.println("Package " + pkg.path("packageId").asText()
        + ", fingerprint " + pkg.path("fingerprint").asText());
```

**CLI**

```bash
CASE_ID=42  # id of the case that holds the playbook documents
ANCHOR_JOB_GUID="<completed-contract-job>"  # jobGuid of a completed contract job

docudevs knowledge-base contract-analysis package-prepare "$CASE_ID" \
  --anchor-job-guid "$ANCHOR_JOB_GUID" \
  --idempotency-key package-1 \
  --as-of-date 2026-09-22
```

### 2. Write the expectations

Replace the test suite with `PUT /test-suite`, sending the `revision` you last
read and the `cases`. Each case names the package (`anchorJobGuid`, `packageId`,
`packageFingerprint`, `packageMembers`, `context`) and lists `expectations`:

```json
{
  "id": "renewal-deviation",
  "clauseId": "term",
  "expectedVerdict": "flagged",
  "expectedRedFlags": {"auto-renewal": "triggered"},
  "importance": "mandatory",
  "approved": false,
  "notes": "The contract renews without notice."
}
```

`expectedVerdict` is one of `satisfactory`, `mixed`, `flagged`, `not_found`,
`does_not_apply` or `ai_unsure`. `expectedRedFlags` maps red flag ids of that
clause to `triggered` or `not_triggered`; it may be empty and names only the
red flags you care about. `importance` is `mandatory` (the default) or
`advisory`. The request is refused with `UNKNOWN_CLAUSE`, `UNKNOWN_RED_FLAG`
or `INVALID_VERDICT` when an id or verdict does not exist.

Read the suite and its revision with `GET /test-suite`, edit the `cases`, and
save them again:

**cURL**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

curl -s -S -f "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/test-suite" \
  -H "Authorization: $API_KEY" | jq .
```

**Python**

```python
case_id = 42  # id of the case that holds the playbook documents
response = await client.get_contract_analysis_test_suite(case_id)
suite = response.parsed

print(f"Suite revision: {suite['revision']}")
print(f"Cases: {len(suite.get('cases', []))}")
```

**Java**

```java
import com.fasterxml.jackson.databind.JsonNode;

long caseId = 42L; // id of the case that holds the playbook documents
JsonNode suite = client.getContractAnalysisTestSuite(caseId);

System.out.println("Suite revision: " + suite.path("revision").asLong());
System.out.println("Cases: " + suite.path("cases").size());
```

**CLI**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

docudevs knowledge-base contract-analysis suite-get "$CASE_ID"
```

**cURL**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

curl -s -S -f "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/test-suite" \
  -H "Authorization: $API_KEY" > suite.json

jq '{revision: .revision, cases: (.cases // [])}' suite.json > suite-update.json
# add or edit cases in suite-update.json, then save the next revision

curl -s -S -f -X PUT "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/test-suite" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d @suite-update.json | jq .
```

**Python**

```python
case_id = 42  # id of the case that holds the playbook documents
response = await client.get_contract_analysis_test_suite(case_id)
suite = response.parsed

cases = suite.get("cases", [])  # add or edit suite cases here

updated = await client.update_contract_analysis_test_suite(
    case_id,
    revision=suite["revision"],
    cases=cases,
)
print(f"Suite revision: {updated.parsed['revision']}")
```

**Java**

```java
import com.fasterxml.jackson.databind.JsonNode;

long caseId = 42L; // id of the case that holds the playbook documents
JsonNode suite = client.getContractAnalysisTestSuite(caseId);

JsonNode cases = suite.path("cases"); // add or edit suite cases here

JsonNode updated = client.updateContractAnalysisTestSuite(
        caseId, suite.path("revision").asLong(), cases);
System.out.println("Suite revision: " + updated.path("revision").asLong());
```

**CLI**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

docudevs knowledge-base contract-analysis suite-get "$CASE_ID" > suite.json
jq '.cases' suite.json > cases.json
# add or edit cases in cases.json, then save the next revision

docudevs knowledge-base contract-analysis suite-update "$CASE_ID" \
  --revision "$(jq '.revision' suite.json)" \
  --cases cases.json
```

Saving test cases that are the same as the current revision's writes no new
revision: the response carries the current revision and fingerprint, and
existing sign-offs stay current. Any real change writes the next revision.

### 3. Approve

A person who has checked an expectation saves the suite again with `approved`
set to `true`. Only approved expectations count toward coverage.

### 4. Estimate and run a scored trial

`POST /trials/estimate` with `anchorJobGuid`, `suiteRevision` and `trialKind`
set to `scored` returns an `estimateFingerprint` and an `executionFingerprint`.
The estimate counts clauses. An optional `suiteCaseId` narrows the trial to one
case of the suite.

`POST /trials` with the same fields, an `idempotencyKey`, the
`estimateFingerprint` and the `configurationFingerprint` (the
`executionFingerprint` from the estimate) starts the trial.

**cURL**

```bash
CASE_ID=42  # id of the case that holds the playbook documents
ANCHOR_JOB_GUID="<completed-contract-job>"  # jobGuid of a completed contract job
SUITE_REVISION=3  # revision returned by the test-suite read

ESTIMATE=$(curl -s -S -f -X POST "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/trials/estimate" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "anchorJobGuid": "'"$ANCHOR_JOB_GUID"'",
    "trialKind": "scored",
    "suiteRevision": '"$SUITE_REVISION"'
  }')

jq '{
  anchorJobGuid: "'"$ANCHOR_JOB_GUID"'",
  idempotencyKey: "trial-key",
  trialKind: "scored",
  suiteRevision: .suiteRevision,
  estimateFingerprint: .estimateFingerprint,
  configurationFingerprint: .executionFingerprint
}' <<< "$ESTIMATE" > trial.json

curl -s -S -f -X POST "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/trials" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d @trial.json | jq .
```

**Python**

```python
case_id = 42  # id of the case that holds the playbook documents
anchor_job_guid = "<completed-contract-job>"  # jobGuid of a completed contract job
suite_revision = 3  # revision returned by the test-suite read

estimate = await client.estimate_contract_analysis_trial(
    case_id,
    anchor_job_guid=anchor_job_guid,
    suite_revision=suite_revision,
    trial_kind="scored",
)

trial = await client.create_contract_analysis_trial(
    case_id,
    anchor_job_guid=anchor_job_guid,
    idempotency_key="trial-key",
    suite_revision=suite_revision,
    trial_kind="scored",
    estimate_fingerprint=estimate.parsed["estimateFingerprint"],
    configuration_fingerprint=estimate.parsed["executionFingerprint"],
)
print(f"Trial ID: {trial.parsed['trialId']}")
```

**Java**

```java
import com.fasterxml.jackson.databind.JsonNode;

long caseId = 42L; // id of the case that holds the playbook documents
String anchorJobGuid = "<completed-contract-job>"; // jobGuid of a completed contract job
long suiteRevision = 3L; // revision returned by the test-suite read

JsonNode estimate = client.estimateContractAnalysisTrial(
        caseId, anchorJobGuid, suiteRevision, "scored", null, null);

JsonNode trial = client.createContractAnalysisTrial(
        caseId,
        anchorJobGuid,
        "trial-key",
        suiteRevision,
        "scored",
        null,
        estimate.path("estimateFingerprint").asText(),
        estimate.path("executionFingerprint").asText());
System.out.println("Trial ID: " + trial.path("trialId").asText());
```

**CLI**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

ANCHOR_JOB_GUID="<completed-contract-job>"  # jobGuid of a completed contract job
SUITE_REVISION=3  # revision returned by the test-suite read

docudevs knowledge-base contract-analysis trial-estimate "$CASE_ID" \
  --anchor-job-guid "$ANCHOR_JOB_GUID" \
  --suite-revision "$SUITE_REVISION" \
  --kind scored > estimate.json

docudevs knowledge-base contract-analysis trial "$CASE_ID" \
  --anchor-job-guid "$ANCHOR_JOB_GUID" \
  --idempotency-key trial-key \
  --suite-revision "$SUITE_REVISION" \
  --kind scored \
  --estimate-fingerprint "$(jq -r '.estimateFingerprint' estimate.json)" \
  --configuration-fingerprint "$(jq -r '.executionFingerprint' estimate.json)"
```

Read it with `GET /trials/{trialId}` and repeat until its status is final. An expectation
passes when the finding's verdict equals the expected verdict and every named
red flag has the expected outcome; otherwise the assertion carries one reason:
`clause_not_found`, `verdict_mismatch`, `red_flag_not_found` or
`red_flag_mismatch`. A trial compares verdicts exactly, unless the expectation
lists `acceptedVerdicts` (the expected verdict first). If the run for any one
contract fails, the whole trial fails with a reason and cannot be attested.

**cURL**

```bash
CASE_ID=42  # id of the case that holds the playbook documents
TRIAL_ID="<trial-id>"  # trialId returned when the trial was launched

curl -s -S -f "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/trials/$TRIAL_ID" \
  -H "Authorization: $API_KEY" | jq .
```

**Python**

```python
case_id = 42  # id of the case that holds the playbook documents
trial_id = "<trial-id>"  # trialId returned when the trial was launched

response = await client.get_contract_analysis_trial(case_id, trial_id)
trial = response.parsed

print(f"Status: {trial['status']}")
```

**Java**

```java
import com.fasterxml.jackson.databind.JsonNode;

long caseId = 42L; // id of the case that holds the playbook documents
String trialId = "<trial-id>"; // trialId returned when the trial was launched

JsonNode trial = client.getContractAnalysisTrial(caseId, trialId);

System.out.println("Status: " + trial.path("status").asText());
```

**CLI**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

TRIAL_ID="<trial-id>"  # trialId returned when the trial was launched

docudevs knowledge-base contract-analysis trial-get "$CASE_ID" "$TRIAL_ID"
```

### 5. Attest

`POST /trials/{trialId}/attest` with the report's `reportId` and an optional
`reason` records that a user or an API key accepts the report. The attestation
stores who attested: the user id, or `api-key:<keyId>` for an API key.
A trial started by an evaluation cannot be attested; the request is refused
with 409 and code `EVALUATION_TRIAL`. Run a scored trial of the case instead.
You can attest a passing trial that was started before a later change to the
test suite; it counts toward readiness when its test case is unchanged.

**cURL**

```bash
CASE_ID=42  # id of the case that holds the playbook documents
TRIAL_ID="<trial-id>"  # trialId returned when the trial was launched

REPORT_ID=$(curl -s -S -f "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/trials/$TRIAL_ID" \
  -H "Authorization: $API_KEY" | jq -er '.report.reportId')  # fails while the trial has no report

curl -s -S -f -X POST "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/trials/$TRIAL_ID/attest" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"reportId": "'"$REPORT_ID"'", "reason": "Reviewed and correct"}' | jq .
```

**Python**

```python
case_id = 42  # id of the case that holds the playbook documents
trial_id = "<trial-id>"  # trialId returned when the trial was launched

trial = (await client.get_contract_analysis_trial(case_id, trial_id)).parsed

if not trial.get("report"):
    raise SystemExit("The trial has no report yet")

attested = await client.attest_contract_analysis_trial(
    case_id,
    trial_id,
    report_id=trial["report"]["reportId"],
    reason="Reviewed and correct",
)
print(f"Attestation ID: {attested.parsed['attestationId']}")
```

**Java**

```java
import com.fasterxml.jackson.databind.JsonNode;

long caseId = 42L; // id of the case that holds the playbook documents
String trialId = "<trial-id>"; // trialId returned when the trial was launched

JsonNode trial = client.getContractAnalysisTrial(caseId, trialId);

JsonNode attested = client.attestContractAnalysisTrial(
        caseId,
        trialId,
        trial.path("report").path("reportId").asText(),
        "Reviewed and correct");
System.out.println("Attestation ID: " + attested.path("attestationId").asText());
```

**CLI**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

TRIAL_ID="<trial-id>"  # trialId returned when the trial was launched

docudevs knowledge-base contract-analysis trial-get "$CASE_ID" "$TRIAL_ID" > trial.json

docudevs knowledge-base contract-analysis trial-attest "$CASE_ID" "$TRIAL_ID" \
  --report-id "$(jq -r '.report.reportId' trial.json)" \
  --reason "Reviewed and correct"
```

### 6. Check readiness

`GET /readiness` lists everything that stops publishing as blocker codes, such
as `ATTESTATION_STALE`, `NO_CONFIRMED_EXAMPLES` and `SCENARIO_COVERAGE_MISSING`.
Publishing is possible only when the list is empty. A blocker appears when the
draft changed after the trial, when an expectation names a clause or red flag
that was removed from the draft (a stale expectation), when a scenario is not
covered, or when source authority is required and not confirmed.

A sign-off belongs to its test case. It stays current while the trial it
signed off ran that test case as it is now, against the current draft and
execution configuration. These changes make a test case's sign-off stale:

- a change to its package: the anchor contract, the package members, the
  expected-missing or excluded documents, or the as-of date;
- a change to any of its expectations: adding or removing one, or changing its
  clause, expected verdict, accepted verdicts, expected red flags, importance,
  approval, or the fact and expected value of a fact expectation.

These changes keep it: editing, adding or removing another test case
(including accepting a proposed test case), splitting the suite into tuning
and holdout, renaming the test case, and editing an expectation's notes.
Saving the draft makes every sign-off stale, and so does a change of execution
configuration. A test case removed from the suite no longer counts.

Readiness also lists `cases`: each test case that has at least one
expectation, with the state of its latest scored trial of the test case as it
is now, against the current draft. That trial may have been started before
changes to other test cases. Use it to show where each case stands, for
example after a page reload. Each entry has:

- `suiteCaseId` and `name`;
- `trialId` and `status` of that trial (`PENDING`, `PASSED`, `FAILED` or
  `ERROR`), or null when the case has no trial yet;
- `passed`: whether that trial passed, null while it runs or when there is no
  trial;
- `attested`: whether that trial has been signed off;
- `current`: whether the case counts toward readiness now;
- `runnable`: whether every expectation of the case is approved, which a
  scored trial needs before it can start;
- `mandatory`: whether the case has a mandatory expectation, so publishing
  needs it signed off.

Trials run by an evaluation are not listed and never count toward readiness.
The list is omitted when the suite has no expectations.

**cURL**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

curl -s -S -f "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/readiness" \
  -H "Authorization: $API_KEY" | jq -r '"Ready: \(.ready)", "Blockers: \(.blockers // [])", "Scenarios still missing: \(.outstandingScenarios // [])"'
```

**Python**

```python
case_id = 42  # id of the case that holds the playbook documents

response = await client.get_contract_analysis_trial_readiness(case_id)
readiness = response.parsed

print(f"Ready: {readiness['ready']}")
print(f"Blockers: {readiness.get('blockers', [])}")
print(f"Scenarios still missing: {readiness.get('outstandingScenarios', [])}")
```

**Java**

```java
import com.fasterxml.jackson.databind.JsonNode;

long caseId = 42L; // id of the case that holds the playbook documents

JsonNode readiness = client.getContractAnalysisTrialReadiness(caseId);

System.out.println("Ready: " + readiness.path("ready").asBoolean());
System.out.println("Blockers: " + readiness.path("blockers"));
System.out.println("Scenarios still missing: " + readiness.path("outstandingScenarios"));
```

**CLI**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

docudevs knowledge-base contract-analysis readiness "$CASE_ID"
```

### 7. Publish

`POST /publish` with the observed `draftRevision` and the `trialAttestationId`.
The published revision records who published it.

**cURL**

```bash
CASE_ID=42  # id of the case that holds the playbook documents
DRAFT_REVISION=2  # draftRevision of the draft the trial ran against
ATTESTATION_ID="<attestation-id>"  # attestationId returned by the attest request

curl -s -S -f -X POST "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/publish" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"draftRevision": '"$DRAFT_REVISION"', "acknowledgedWarningCodes": [], "trialAttestationId": "'"$ATTESTATION_ID"'"}' | jq .
```

**Python**

```python
case_id = 42  # id of the case that holds the playbook documents
draft_revision = 2  # draftRevision of the draft the trial ran against
attestation_id = "<attestation-id>"  # attestationId returned by the attest request

published = await client.publish_contract_analysis_profile(
    case_id,
    draft_revision=draft_revision,
    trial_attestation_id=attestation_id,
)
print(f"Published revision: {published.parsed['publishedRevision']}")
```

**Java**

```java
import com.fasterxml.jackson.databind.JsonNode;

long caseId = 42L; // id of the case that holds the playbook documents
long draftRevision = 2L; // draftRevision of the draft the trial ran against
String attestationId = "<attestation-id>"; // attestationId returned by the attest request

JsonNode published = client.publishContractAnalysisProfile(
        caseId, draftRevision, Set.of(), attestationId);
System.out.println("Published revision: " + published.path("publishedRevision").asLong());
```

**CLI**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

ATTESTATION_ID="<attestation-id>"  # attestationId returned by the attest request

docudevs knowledge-base contract-analysis publish "$CASE_ID" \
  --draft-revision 2 \
  --trial-attestation-id "$ATTESTATION_ID"
```

### The three required scenarios

Scenarios are worked out from your expectations, not typed in. A playbook needs
all three, and each needs at least one expectation that is approved, mandatory
and passed in the attested trial. Otherwise readiness reports
`SCENARIO_COVERAGE_MISSING` with the names of the missing scenarios.

- `meets_playbook`: the expected verdict is `satisfactory`.
- `deviation`: the expected verdict is `mixed` or `flagged`, and at least one
  named red flag is expected `triggered`.
- `missing_required_clause`: the expected verdict is `flagged` or `not_found`
  for a clause whose requirement level is `mandatory` or `expected`, with no
  expected red flags. The analysis returns `flagged` for such a missing clause,
  so expect `flagged`; an expectation of `not_found` passes only when it lists
  `acceptedVerdicts` with `flagged` as well.

### When source authority is required

Source authority is needed only when at least one item of the playbook cites a
source passage, as in a playbook built from guidelines. A playbook you wrote or
imported without source references publishes without it. When it is needed, a
policy section counts as covered if any item cites it, and only the sections
that no item cites need an explicit coverage disposition. Confirm authority
before running trials, because changing it changes the draft and makes earlier
attestations stale.

## Build clauses from guidelines

A playbook with no clauses can be built from the guideline documents in its
knowledge base. The build needs to know which side the playbook is written for,
so every build request names two sides:

- `ourParty`: the side the playbook protects and is written for.
- `counterparty`: the other side of the agreements.

Both are required, must not be empty and are at most 8192 characters. Send them as
the `perspective` of `POST /knowledge-bases/{caseId}/profiles/contract-analysis/generate`:

**cURL**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

curl -s -S -f -X POST "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/generate" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"perspective": {"ourParty": "Acme Corp", "counterparty": "Globex Ltd"}}' | jq .
```

**Python**

```python
import asyncio
import os

from docudevs.docudevs_client import DocuDevsClient


async def main():
    client = DocuDevsClient(token=os.environ["API_KEY"])

    case_id = 42  # id of the case that holds the playbook documents
    generation = await client.generate_contract_analysis_profile(
        case_id,
        our_party="Acme Corp",
        counterparty="Globex Ltd",
    )
    print(f"Profile generation job: {generation.parsed['jobGuid']}")


asyncio.run(main())
```

**Java**

```java
import ai.docudevs.client.DocuDevsClient;
import com.fasterxml.jackson.databind.JsonNode;

public class Example {
    public static void main(String[] args) throws Exception {
        DocuDevsClient client = DocuDevsClient.builder()
                .apiKey(System.getenv("API_KEY"))
                .baseUrl("https://api.docudevs.ai")
                .build();

        long caseId = 42L; // id of the case that holds the playbook documents
        JsonNode generation = client.generateContractAnalysisProfile(caseId, "Acme Corp", "Globex Ltd");
        System.out.println("Profile generation job: " + generation.path("jobGuid").asText());
    }
}
```

**CLI**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

docudevs knowledge-base contract-analysis generate "$CASE_ID" \
  --our-party "Acme Corp" \
  --counterparty "Globex Ltd"
```

A build needs the role of each guideline document confirmed first: policy,
guidance, example or superseded, or excluded, with at least one policy document that is not excluded.
A signed-in user confirms the roles on the playbook page. An organization API
key can confirm them too, with `POST .../source-authority/decisions` (see [Source authority](./contract-analysis.md#source-authority)), and can then build;
the decision is recorded as that key. A build without a confirmation fails with
`400` and the message "Source authority is incomplete: SOURCE_AUTHORITY_UNCONFIRMED".
Changing the documents makes the confirmation stale.

The request starts a background job and returns its job ID. When the job
finishes, the draft holds the generated clauses.

On a playbook that already has clauses the same request starts a rebuild; see
[Rebuilding from guidelines](#rebuilding-from-guidelines). A first build without
both sides fails with `400`, status `REJECTED` and the message "A first build
needs both parties: ourParty and counterparty."

### Suggested roles and sides

Choosing a role for each document is easier with a suggestion. The role describes the
weight of the whole document:

| Role | Meaning |
| --- | --- |
| `policy` | Our rules: what we accept and what needs approval |
| `guidance` | Advice or background, not binding |
| `example` | A sample contract or clause wording |
| `superseded` | An older version we no longer follow |

`POST /knowledge-bases/{caseId}/profiles/contract-analysis/source-authority/suggestions`
starts a background read of the first pages of each guideline document and returns
`202` with a job ID. An organization API key can call it. When the job finishes, `GET .../source-authority` lists for each unclassified source a
`suggestedRole` and a one-sentence `suggestionReason`, and one `suggestedPerspective`
with `ourParty`, `counterparty` and a `reason` read from the policy and guidance
documents. A document that is clearly two documents, such as rules with a sample
contract appended, gets a reason that says so; splitting it stays manual. Each source
also carries `suggestedFacts`, described under [Suggested versions and scope](#suggested-versions-and-scope).

A suggestion never counts as a role. Confirmation, readiness, authority, the build and
analysis use only the roles you record and the sides you send with the build request.
Record a suggestion by accepting it on the playbook page, or with a source-authority
decision.

**cURL**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

curl -s -S -f -X POST "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/source-authority/suggestions" \
  -H "Authorization: $API_KEY" | jq -r '"Suggestion job: \(.jobGuid)"'
```

**Python**

```python
case_id = 42  # id of the case that holds the playbook documents

suggestion = await client.suggest_source_roles(case_id)
print(f"Suggestion job: {suggestion.parsed['jobGuid']}")
```

**Java**

```java
import com.fasterxml.jackson.databind.JsonNode;

long caseId = 42L; // id of the case that holds the playbook documents

JsonNode suggestion = client.suggestContractAnalysisSourceRoles(caseId);
System.out.println("Suggestion job: " + suggestion.path("jobGuid").asText());
```

**cURL**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

curl -s -S -f "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/source-authority" \
  -H "Authorization: $API_KEY" | jq .
```

**Python**

```python
case_id = 42  # id of the case that holds the playbook documents
response = await client.get_contract_analysis_source_authority(case_id)
authority = response.parsed

print(f"Revision: {authority['revision']}")
print(f"Decisions recorded: {len(authority.get('decisions', []))}")
```

**Java**

```java
import com.fasterxml.jackson.databind.JsonNode;

long caseId = 42L; // id of the case that holds the playbook documents
JsonNode authority = client.getContractAnalysisSourceAuthority(caseId);

System.out.println("Revision: " + authority.path("revision").asLong());
System.out.println("Decisions recorded: " + authority.path("decisions").size());
```

### Suggested versions and scope

For each guideline document, `suggestedFacts` holds what the document says about itself,
in its own words and with absent fields omitted: `title`, `version`, `effectiveFrom`,
`replaces` (the `title` and `version` of an older document it names) and `scope` (the
`contractTypes`, `businessLines` and `jurisdictions` it applies to, and `from`, the date
from which it applies). They are read from the document and never used until you accept
them.

**Version and lineage.** When two guideline documents share a title, or one says it
replaces the other, the older one (lower version, else earlier `effectiveFrom`) is
suggested as `superseded` with the reason "Replaced by \<newer title> \<version>", but only
while it is unclassified. The source-authority response also lists
`suggestedPrecedence` entries with `winnerDocumentId`, `loserDocumentId`, `scope` and a
`summary` such as "4.2 wins over 4.1". Accept one by sending it in the `precedence` list
of an ordinary source-authority decision as `{"winner": ..., "loser": ..., "scope": ...}`,
together with the rules already recorded; the playbook page does this when you press
Accept and then confirm the roles.

**Scope.** The build request accepts an optional `scope` with `contractTypes`,
`businessLines`, `jurisdictions` and `from`, which is stored on the playbook as `scope`.
It can also be set on a draft through the draft save. When a playbook has a scope, each
analysis first checks once whether the contract is within it, reading the contract's
opening pages. Only the contract type can put a contract outside the scope: a contract
that clearly matches none of the `contractTypes` phrases gets "does not apply" for every
clause, with the explanation "outside the playbook's scope: \<phrase>". A contract type
phrase such as "all X agreements" matches any X agreement, and a phrase that names an
organisation, department or team is ignored. `businessLines`, `jurisdictions` and `from`
never exclude a contract: when one clearly does not match, the analysis runs normally and
the run result carries a warning naming the phrase, shown as "This contract may be outside
the playbook's scope: \<phrase>. The clauses were still checked." An older contract than
`from` is still reviewed. The run result carries `scopeCheck` with `inScope`, the `phrase`
and `warnings`; an unclear answer leaves the analysis unchanged. The Test step shows
"This contract is outside the playbook's scope: \<phrase>" next to a test contract judged
outside the scope, and the scope warning next to one that is only flagged.

**cURL**

```bash
CASE_ID=42  # id of the case that holds the playbook documents

curl -s -S -f -X POST "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/generate" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "perspective": {"ourParty": "Acme Corp", "counterparty": "Globex Ltd"},
    "scope": {"jurisdictions": ["Finland"], "from": "1 January 2026"}
  }' | jq -r '"Profile generation job: \(.jobGuid)"'
```

**Python**

```python
case_id = 42  # id of the case that holds the playbook documents

generation = await client.generate_contract_analysis_profile(
    case_id,
    our_party="Acme Corp",
    counterparty="Globex Ltd",
    scope={"jurisdictions": ["Finland"], "from": "1 January 2026"},
)
print(f"Profile generation job: {generation.parsed['jobGuid']}")
```

**Java**

```java
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ObjectNode;

long caseId = 42L; // id of the case that holds the playbook documents

ObjectNode scope = new ObjectMapper().createObjectNode().put("from", "1 January 2026");
scope.putArray("jurisdictions").add("Finland");

JsonNode generation = client.generateContractAnalysisProfile(caseId, "Acme Corp", "Globex Ltd", scope);
System.out.println("Profile generation job: " + generation.path("jobGuid").asText());
```

The CLI `generate` command takes the two sides only; send a scope through the API or a client that takes one.

### Suggested test expectations from sample contracts

The same suggestion call reads sample contracts and test contracts. A source whose role is
`example` (confirmed, or suggested in the same run) gets `suggestedFacts` describing the
contract: `contractType`, `parties` (names as written), `governingLaw` and `date`. Every
test contract of the playbook, meaning a document marked as a test contract, gets the
same facts in `suggestedContractFacts` of the source-authority response, as entries with
`documentId`, `filename` and `suggestedFacts`.

When a draft playbook exists the facts also list `clausesPresent` and `clausesMissing`, as
clause ids of the draft. The whole contract is read in page-aligned windows (fixed-size
windows when the document has no page layout), each window by one model call that names
the draft clauses it contains. `clausesMissing` is the draft minus everything found, and
only when every window was read; each candidate is then re-checked against the whole
document with the absence check used by analysis runs, and only confirmed absences are
kept. Ids that are not in the draft are dropped. A change to the draft clauses or to a
contract starts a new suggestion run on the next request, and clause facts from an earlier
draft are not returned. The suggestion request is also accepted for a playbook with no
guideline documents (for example an imported one) as long as it has test contracts.

On the Test step, a test case whose contract lists a clause in `clausesMissing` with
requirement level `mandatory` or `expected` shows the suggestion "This contract seems to
lack \<clause name>". Add puts the expectation `{clauseId, expectedVerdict: "not_found",
importance: "mandatory"}` into the suite form, unapproved. The analysis returns
`flagged` for a missing mandatory or expected clause, so change the expected verdict
to `flagged` before you approve it; Dismiss hides the suggestion. Nothing is
written until you save the suite, which sets `recordedBy` as for any expectation, and a
clause that already has an expectation in that test case gets no suggestion. The Upload
step shows the facts of an example source under its suggestion as "Sample contract:
\<type>, \<parties>, governed by \<law>, \<date>".

## Rebuilding from guidelines

The clauses of a playbook come from the guidelines it was built from. When you
add, replace, remove or exclude a guideline, the clauses do not follow on their
own: rebuild them from the guidelines, review what would change, and apply it to
the draft.

### What triggers a rebuild

Changing the guidelines makes their roles unconfirmed. The profile reports the
difference: `guidelinesChangedSinceBuild` is `true` and `guidelineChanges` lists
the file names `added` and `removed` since the clauses were built. Excluded
guidelines are left out of that comparison. The draft can still be saved, edited
and tested; it cannot be published until its guidelines are the current ones.
Publishing such a draft fails with `422`, validation error code
`SOURCE_SET_MISMATCH` and the message "The clauses were built from other
guidelines than the playbook has now. Rebuild from guidelines, or remove or
exclude the guidelines that changed."

In the app, the playbook page says which guidelines changed on every step and
offers **Rebuild from guidelines** on the Upload step once the roles are
confirmed again. A guideline the published revision uses can be excluded but not
deleted while that revision is live.

Through the API, confirm the roles (see [Source authority](./contract-analysis.md#source-authority))
and send `POST /knowledge-bases/{caseId}/profiles/contract-analysis/generate`
again. On a playbook with clauses this starts a rebuild: it reads all current
guidelines that are not excluded and uses the draft's sides and scope, so sides
and scope in the request are ignored. A rebuild uses credits like a build. It
fails with `409` and validation error code `SOURCE_AUTHORITY_UNCONFIRMED` while
the roles are not confirmed for the current guidelines.

**cURL**

```bash
CASE_ID=42  # id of the case that holds the playbook and its guidelines

# A rebuild uses the draft's sides and scope, so the body can be empty
curl -s -S -f -X POST "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/generate" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{}' | jq .

deadline=$((SECONDS + 3000))
while [ "$SECONDS" -lt "$deadline" ]; do
  STATE=$(curl -s -S -f "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis?view=draft" \
    -H "Authorization: $API_KEY" | jq -r '.pendingRebuild.state // "none"')
  echo "Rebuild: $STATE"
  case "$STATE" in
    ready|failed|none) break ;;
  esac
  sleep 15
done
```

**Python**

```python
case_id = 42  # id of the case that holds the playbook and its guidelines

# A rebuild uses the draft's sides and scope; the sides given here are ignored
started = await client.generate_contract_analysis_profile(
    case_id,
    our_party="Acme Corp",
    counterparty="Globex Ltd",
)
print(f"Rebuild job: {started.parsed['jobGuid']}")

deadline = time.monotonic() + 3000
state = "running"
while state == "running" and time.monotonic() < deadline:
    await asyncio.sleep(15)
    profile = await client.get_contract_analysis_profile(case_id, view="draft")
    pending = profile.parsed.get("pendingRebuild") or {}
    state = pending.get("state", "none")
    print(f"Rebuild: {state}")
```

**Java**

```java
import com.fasterxml.jackson.databind.JsonNode;

long caseId = 42L; // id of the case that holds the playbook and its guidelines

// A rebuild uses the draft's sides and scope; the sides given here are ignored
JsonNode started = client.generateContractAnalysisProfile(caseId, "Acme Corp", "Globex Ltd");
System.out.println("Rebuild job: " + started.path("jobGuid").asText());

long deadline = System.currentTimeMillis() + 3_000_000L;
String state = "running";
while (state.equals("running") && System.currentTimeMillis() < deadline) {
    Thread.sleep(15_000L);
    JsonNode profile = client.getContractAnalysisProfile(caseId, "draft");
    state = profile.path("pendingRebuild").path("state").asText("none");
    System.out.println("Rebuild: " + state);
}
```

**CLI**

```bash
CASE_ID=42  # id of the case that holds the playbook and its guidelines

# A rebuild uses the draft's sides and scope; the sides given here are ignored
docudevs knowledge-base contract-analysis generate "$CASE_ID" \
  --our-party "Acme Corp" \
  --counterparty "Globex Ltd"
```

While the rebuild runs, the draft stays editable and testable and the published
revision stays live. The profile reports the rebuild as `pendingRebuild` with its
`generationJobGuid`, `startedAt`, `baseDraftRevision` and a `state`: `running`,
`ready`, or `failed` with the reason in `failure`. A failed rebuild leaves the
draft as it was. Starting a rebuild while one is running returns the running one;
starting one while a ready rebuild is waiting replaces it. Nothing in the draft
changes until a rebuild is applied.

### The review

`GET .../generations/{generationJobGuid}/comparison` compares a ready rebuild
with the draft as it is now, clause by clause. Each entry of `elements` is a
clause with its `clauseId`, the `current` and the `proposed` clause, and a
`kind`:

| Kind | Meaning | Default action |
| --- | --- | --- |
| `added` | The guidelines describe a provision the playbook lacks | `accept_proposed` (add it) |
| `changed` | A clause built from the guidelines would read differently | `accept_proposed` |
| `removed` | No current guideline supports a clause built from guidelines | `accept_proposed` (remove it) |
| `edited_by_person` | The clause, or a red flag, alternative, risk factor or identification hint in it, was written or changed by hand, and the rebuild would change or remove it | `keep_current` |

Unchanged clauses are not listed. A clause and its rebuilt version that differ
only in how they are written (spacing, the order of fields or passages, an empty
list against a missing one) count as unchanged. Old and new clauses are matched
by id first and then by the guideline passages they cite, so a clause the
rebuild names differently keeps its id, and with it its test expectations and
finding reviews.

Each entry also says what applying it costs: `lostEdits` names the hand-made
parts that using the rebuilt clause would replace (for example `the clause text`
or `red flag "…"`), `expectationCount` the test expectations that name the
clause, and `droppedPassages` the passages of the current clause that cite a
guideline the rebuild did not read. `facts` lists the deal facts the rebuild
adds, changes or removes, and `guidelines` the file names the rebuild read that
the draft was not built from (`added`) and the reverse (`removed`).
`draftChangedSinceRebuild` is `true` when the draft was edited after the rebuild
started; the comparison is then against the draft as it is now.

A rebuild that is not ready is refused with `409` and its `state` (`running`,
`failed`, `superseded`, `applied` or `rejected`).

In the app, **Review rebuild** lists the clauses grouped as edited by a person,
removed, changed and added, says in words what would change, and offers **Use
the rebuilt clause** or **Keep the current clause** for each one.

### Applying a rebuild

`POST .../generations/{generationJobGuid}/apply` takes the
`expectedDraftRevision` and `expectedDraftFingerprint` from the comparison and
`decisions` keyed by clause id, each `{"action": "accept_proposed"}` or
`{"action": "keep_current"}`. A listed clause without a decision takes its
default action. To leave an added clause out, keep the current state with
`keep_current`; to keep a clause the rebuild removed, also use `keep_current`.

**cURL**

```bash
CASE_ID=42  # id of the case that holds the playbook
REBUILD_JOB="<rebuild-job>"  # pendingRebuild.generationJobGuid from the profile

COMPARISON=$(curl -s -S -f "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/generations/$REBUILD_JOB/comparison" \
  -H "Authorization: $API_KEY")
echo "$COMPARISON" | jq -r '(.elements // [])[] | "\(.clauseId): \(.kind), default \(.defaultAction)"'

# Keep the current version of one clause; every other listed clause takes its default
REQUEST=$(echo "$COMPARISON" | jq --arg job "$REBUILD_JOB" '{
  generationJobGuid: $job,
  expectedDraftRevision: .currentDraftRevision,
  expectedDraftFingerprint: .currentDraftFingerprint,
  decisions: {"liability_cap": {"action": "keep_current"}}
}')

curl -s -S -f -X POST "https://api.docudevs.ai/knowledge-bases/$CASE_ID/profiles/contract-analysis/generations/$REBUILD_JOB/apply" \
  -H "Authorization: $API_KEY" \
  -H "Content-Type: application/json" \
  -d "$REQUEST" | jq '{draftRevision, changed, staleExpectations}'
```

**Python**

```python
case_id = 42  # id of the case that holds the playbook
rebuild_job = "<rebuild-job>"  # pendingRebuild.generationJobGuid from the profile

comparison = await client.get_contract_analysis_generation_comparison(case_id, rebuild_job)
if comparison.status_code != 200:
    raise SystemExit(f"The rebuild cannot be reviewed: {comparison.status_code}")
for element in comparison.parsed.get("elements", []):
    print(f"{element['clauseId']}: {element['kind']}, default {element['defaultAction']}")

# Keep the current version of one clause; every other listed clause takes its default
applied = await client.apply_contract_analysis_generation(
    case_id,
    rebuild_job,
    expected_draft_revision=comparison.parsed["currentDraftRevision"],
    expected_draft_fingerprint=comparison.parsed["currentDraftFingerprint"],
    decisions={"liability_cap": {"action": "keep_current"}},
)
if applied.status_code != 200:
    raise SystemExit(f"The rebuild was not applied: {applied.status_code}")
print(f"Draft revision {applied.parsed['draftRevision']}, changed: {applied.parsed['changed']}")
```

**Java**

```java
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

long caseId = 42L; // id of the case that holds the playbook
String rebuildJob = "<rebuild-job>"; // pendingRebuild.generationJobGuid from the profile

JsonNode comparison = client.getContractAnalysisGenerationComparison(caseId, rebuildJob);
for (JsonNode element : comparison.path("elements")) {
    System.out.println(element.path("clauseId").asText() + ": " + element.path("kind").asText()
            + ", default " + element.path("defaultAction").asText());
}

// Keep the current version of one clause; every other listed clause takes its default
JsonNode decisions = new ObjectMapper().readTree("{\"liability_cap\": {\"action\": \"keep_current\"}}");
JsonNode applied = client.applyContractAnalysisGeneration(caseId, rebuildJob,
        comparison.path("currentDraftRevision").asLong(),
        comparison.path("currentDraftFingerprint").asText(),
        decisions);
System.out.println("Draft revision " + applied.path("draftRevision").asLong()
        + ", changed: " + applied.path("changed").asBoolean());
```

**CLI**

```bash
CASE_ID=42  # id of the case that holds the playbook
REBUILD_JOB="<rebuild-job>"  # pendingRebuild.generationJobGuid from the profile

docudevs knowledge-base contract-analysis generation-compare "$CASE_ID" "$REBUILD_JOB"

# Keep the current version of one clause; every other listed clause takes its default
cat > decisions.json <<'JSON'
{"liability_cap": {"action": "keep_current"}}
JSON

docudevs knowledge-base contract-analysis generation-apply "$CASE_ID" "$REBUILD_JOB" \
  --decisions decisions.json
```

Applying writes one new draft revision:

- An accepted clause is the rebuilt clause, under the current clause's id; it
  and its line items count as built from guidelines again.
- A kept clause keeps its text and its authorship. Its passages that cite a
  guideline the rebuild did not read are dropped; a clause or line item left
  without passages counts as written by hand.
- A clause written entirely by hand, with no guideline passages, is never
  proposed for removal and stays.
- Deal facts follow the clauses. A fact is kept while any remaining clause or
  risk factor refers to it, added when an accepted clause needs it, and removed
  only when nothing refers to it and it was built from guidelines, not written by
  hand. A removed fact appears in the comparison's `facts`; a system that states
  facts by id when it checks a contract must stop sending a removed one.
- The draft's guidelines become the ones the rebuild read. The name, description,
  sides, scope and settings of the playbook do not change.

The answer has the new `draftRevision` and `draftFingerprint`, the
`appliedClauseIds`, `keptClauseIds` and `removedClauseIds`, `staleExpectations`
(test expectations whose clause, red flag or deal fact is gone),
`droppedPassages`, and `changed`. When the result is the draft as it is,
nothing is written and `changed` is `false`.

`rejectProposal: true` discards the rebuild without changing the draft. A
decision for a clause the comparison does not list, or an action other than the
two above, fails with `400` and code `invalid_rebuild_decision`, and nothing is
written. When the draft changed after the comparison was read, the request fails
with `409`: code `draft_revision_conflict` when the revision moved, or code
`generation_apply_conflict` with `currentDraftRevision` when the content
differs; read the comparison again. A rebuild that is not ready answers `409`
with its `state`, so of two applies of the same rebuild the second is refused.

### Tests and sign-off afterwards

Applying a rebuild changes the draft like any other edit. Expectations follow a
clause, red flag or fact that kept its id. An expectation whose clause, red flag
or fact is gone is stale and blocks publishing until you edit or remove it. Run
the scored trials again and sign them off before you publish. An open proposed
test case whose clause is gone can only be declined.

## Model level

Contract analysis runs on the DocuDevs model level that the playbook chooses:
`mini`, `default` or `high`. A new playbook uses `default`. Organizations that
bring their own model (BYOM) get the model they configured for each level. Each
run result records the model that answered.
