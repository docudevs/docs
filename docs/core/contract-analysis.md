---
title: Contract Analysis
description: Review contracts clause by clause against a playbook, with a map of where each step is documented.
sidebar_position: 11
---

Contract analysis reads a contract against a **playbook** and reports one finding per clause: a verdict, the red flags that were triggered, and the passages of the contract the finding rests on. A playbook states what your side wants from a kind of contract. A run is immutable: it captures the contract, the playbook revision and the execution configuration, so later edits never change its result.

Contract analysis is an information-extraction and review aid. It does not provide legal advice, legal opinions, underwriting decisions, or a substitute for qualified counsel. Your organization remains responsible for reviewing the contracts and every finding before relying on them.

## Where to find what

| To do this | Read |
| --- | --- |
| Write or import a playbook, edit it, or build its first clauses from guideline documents | [Import and export a playbook](./contract-analysis-playbooks.md#import-and-export-a-playbook), [Edit a playbook](./contract-analysis-playbooks.md#edit-a-playbook), [Build clauses from guidelines](./contract-analysis-playbooks.md#build-clauses-from-guidelines) |
| Test a draft, attest the result and publish it | [Test and publish a playbook](./contract-analysis-playbooks.md#test-and-publish-a-playbook) |
| Score a playbook against gold answers and improve it | [Playbook evaluation](./playbook-evaluation.md) |
| Look up a field of the playbook JSON | [Playbook format](../reference/playbook-format.md) |
| Create a run, read its findings and review them | [Analyze a contract](./contract-analysis-playbooks.md#analyze-a-contract) |
| Analyze one document with the published playbook in a single call | [Analyze one document](#analyze-one-document) |
| Analyze a package of several documents | [Analyze a package of documents](#analyze-a-package-of-documents) |
| Tag a run, pin a playbook revision or state deal facts | [Describe a run](#describe-a-run) |
| Read a run's verdict counts, list runs or remove one | [Read a run's summary](#read-a-runs-summary), [List runs](#list-runs), [Remove a run](#remove-a-run) |
| Find checked contracts that no run uses | [Contracts with no run](#contracts-with-no-run) |
| Read the contract text and playbook revision a check used | [Read what a check captured](#read-what-a-check-captured) |
| Send feedback on a check to the playbook's authors, and accept or decline it | [Proposed test cases](#proposed-test-cases) |
| Record which guideline documents are policy, and read that record | [Source authority](#source-authority) |

A run needs a playbook in the current format (`profileVersion` `2026-11`). A run against a playbook in any other format is refused with `400` and the message "unsupported contract analysis profile version".

## Analyze one document

Use the operation endpoint when you want to analyze one completed document against the published playbook and only need the result. Submit a `contract-analysis` operation for the completed contract job, naming the playbook's case as `knowledgeBaseId`. The operation starts a run in `published` mode, the same run that `POST /contract-analysis/runs` creates for a single-document package, so the playbook must have a published revision; otherwise the request is refused with `400` ("published profile is unavailable").

<Example name="contract-analysis/analyze-contract" />

The response carries the `jobGuid` of the analysis job, not of the contract job. The cURL and Python examples wait on that job and read its result from `GET /job/result/{jobGuid}`, so they return the analysis they just started even when the contract has been analyzed before. The CLI example waits with `--wait`. The Java `submitAndWaitForContractAnalysis` submits and then polls `GET /operation/{jobGuid}/contract-analysis` for the contract job, with a default timeout of 180 seconds. That route answers with one `contract-analysis` operation of the contract job, picked from all of them without regard to which was submitted last, so after several analyses of the same contract it may return one other than the one just submitted. To read the analysis you just started, call `submitContractAnalysis` and wait on the returned job yourself.

Things to know about this route:

- The response has no run ID, and the review routes work on a run ID. To review findings, create the run with `POST /contract-analysis/runs` instead (see [Analyze a contract](./contract-analysis-playbooks.md#analyze-a-contract)).
- The only parameters it takes are `knowledgeBaseId` and an optional `idempotencyKey`. Without an `idempotencyKey` every submission starts a new run. Sending any other custom parameter, or an LLM type, returns `400` with the message "Runs do not accept custom model settings"; the model level comes from the playbook (see [Model level](./contract-analysis-playbooks.md#model-level)).
- To analyze several documents together, or to run a draft revision, create the run directly.

## Analyze a package of documents

A run can capture a package: the anchor document plus further completed contract jobs, such as schedules and amendments. Pass `packageMembers` (each with a `jobGuid` and a `role`), and optionally `expectedMissingDocuments` and `excludedDocuments`, when you create the run. Include the anchor in `packageMembers`. A package is limited to:

- 32 members, including the anchor, and 32 MiB of captured source material;
- 32 entries in `expectedMissingDocuments`;
- 256 entries in `excludedDocuments`.

`expectedMissingDocuments` and `excludedDocuments` describe documents that are not in the package; neither list uses up member slots. Duplicate or blank member ids, a missing anchor, a member that has not completed and a member you cannot access are rejected. The order of the members is the order in which passages reach the assessment (see [Clauses, red flags and verdicts](./contract-analysis-playbooks.md#clauses-red-flags-and-verdicts)).

<Example name="contract-analysis/create-run" />

The run is created in `published` mode here. Read its status and result, and review its findings, as described in [Analyze a contract](./contract-analysis-playbooks.md#analyze-a-contract).

## Describe a run

A run can carry a description that you set when you create it. All four fields are optional, and a request that sends none of them behaves as before.

- `clientReference`: your own reference for the check, up to 200 characters. Use it to find the run again, for example a deal or ticket number.
- `metadata`: a map of string values, up to 20 entries; a key is at most 64 characters and a value at most 500.
- `profileRevision`: the published playbook revision to run against. Without it the latest published revision is used. A revision that was never published is refused with `400`, and the field applies only to `published` runs.
- `statedFacts`: deal facts you already know, as a map from the playbook's fact id to a value, at most 100 entries. A stated fact wins over the value read from the contract. A fact id the playbook does not have is refused with `400` and the code `UNKNOWN_FACT`; a value that is null or does not fit the fact's value type or choices is refused with `400` and the code `INVALID_FACT_VALUE`. In the result, each fact carries a `source` of `extracted` or `stated`.

Replaying a create with the same idempotency key but a different `clientReference`, `metadata`, `profileRevision` or `statedFacts` returns `409` instead of replaying the earlier run.

<Example name="contract-analysis/create-run-with-reference" />

## Read a run's summary

`GET /contract-analysis/runs/{runId}` returns the status of one run. Besides `runId`, `status`, `mode` and `knowledgeBaseId`, it carries:

- `profileRevision`, `clientReference` and `metadata`: the playbook revision the run used and the description you set;
- `contractDocuments`: the `jobGuid` and `filename` of each contract document the run checked, the anchor first;
- `actorId`: who created the run;
- `createdAt`: when the run was created;
- `reviewedFindings`: the number of findings with a recorded review;
- `summary`, once the run has completed.

The summary counts the findings by verdict and says whether the contract needs a person's attention:

```json
{
  "satisfactory": 9,
  "mixed": 1,
  "flagged": 2,
  "aiUnsure": 0,
  "notFound": 1,
  "doesNotApply": 3,
  "needsAttention": true
}
```

`needsAttention` is `true` when at least one finding is `flagged`, `mixed` or `ai_unsure`. A run that is not completed, or whose result cannot be read, has no `summary`.

## List runs

`GET /contract-analysis/runs` lists the runs you may read, newest first, as `{runs, page, size, total}`. Each entry has the fields of a single run status. All filters are optional:

| Query parameter | Meaning |
| --- | --- |
| `knowledgeBaseId` | Only runs of this playbook's case. |
| `status` | Only runs in this status, for example `COMPLETED`, ignoring case. Give several statuses separated by commas, such as `ERROR,TIMEOUT`, to list runs in any of them; blank entries are ignored. More than 10 statuses are refused with `400`. |
| `mode` | `published` (the default) or `draft_trial`. |
| `from`, `to` | Only runs created at or after `from` and at or before `to`, as ISO 8601 times. `from` later than `to` is refused with `400`. |
| `clientReference` | Only runs created with this client reference. |
| `anchorJobGuid` | Only runs whose anchor document is this job. |
| `actorId` | Only runs started by this actor, matched exactly: a user id such as `42`, or `api-key:7` for an API key. |
| `page` | The zero-based page. The default is `0`. |
| `size` | The page size. The default is `25` and the largest is `100`; a larger value is reduced to `100`. |

A filter that matches nothing returns an empty page. A run that holds a contract kept in another case is listed only for callers who can read that case. An organization API key is not restricted this way.

<Example name="contract-analysis/list-runs" />

## Remove a run

`DELETE /contract-analysis/runs/{runId}` removes a run together with its result, its finding reviews and the contract text it captured, and answers `204`. A run that is still in progress cannot be removed (`409`), and neither can a `draft_trial` run, which is removed with its trial (`400`). A run that does not exist, or whose playbook or contract case you cannot access, answers `404`.

With `removeContract=true` the request also removes the checked contract documents of the run that sit in the playbook's case and that no other run uses. A document in an ordinary case, a test contract, and a document that another run uses all stay.

<Example name="contract-analysis/delete-run" />

## Checked contracts

A checked contract is a contract that you check against a playbook and keep in the playbook's case. Upload it like a test contract (see [Test contracts](./contract-analysis-playbooks.md#test-contracts)), with `datasetType=contract`. A checked contract is never a guideline source and is never indexed for case search. It stays in the case until you remove it, either with `DELETE /cases/{caseId}/documents/{documentId}` or by removing a run with `removeContract=true`.

While a run uses a checked contract, as its anchor or among its contract documents, the contract cannot be deleted on its own. This holds for runs of every mode, including draft test runs. `DELETE /cases/{caseId}/documents/{documentId}` answers `409` with the body `{"code": "DOCUMENT_USED_BY_CHECK", "message": "This contract is used by a contract check. Remove the check first."}`. Remove the run with `removeContract=true` instead. Other documents, such as guidelines and test contracts, are not affected by this rule.

A checked contract counts toward the case's limit of 200 documents, like guidelines and test contracts. When the case holds 200 documents, an upload is refused with `409` and the body `{"code": "CASE_DOCUMENT_LIMIT", "message": "This case holds the maximum of 200 documents. Remove documents to upload more."}`. An organization API key can upload to a playbook case that a user created.

## Contracts with no run

A checked contract that was uploaded for a run that was never started stays in the playbook's case. `GET /contract-analysis/unchecked-contracts?knowledgeBaseId={caseId}` lists the playbook's checked contracts that no run of your organization uses, oldest first, as `{"contracts": [{"documentId", "filename", "processingStatus", "createdAt"}]}`. An empty list may come back without the `contracts` field.

- Runs of every mode count, including draft test runs, and so do runs that you cannot read yourself.
- A contract is listed only once it can no longer be about to start a run: 15 minutes after upload when its processing has finished (`COMPLETED` or `FAILED`), and 24 hours after upload while it is still `PENDING` or `PROCESSING`.
- Test contracts, guidelines and documents of other cases are never listed.

You may call it when you may remove runs of that playbook. An organization API key follows the playbook access rule. An unknown case, a case that is not a playbook, or one you cannot change answers `404`. Remove a listed contract with `DELETE /cases/{caseId}/documents/{documentId}`; if a run started using it in the meantime, the delete is refused as described in [Checked contracts](#checked-contracts).

<Example name="contract-analysis/list-unchecked-contracts" />

## Read what a check captured

A check (a run with mode `published`) keeps the contract text and the playbook revision it read, so you can show its findings next to the words they are about, also after the playbook has changed.

- `GET /contract-analysis/runs/{runId}/contract` lists the documents of the check, the main document first: `{"documents": [{"jobGuid", "filename", "role", "textAvailable", "outlineAvailable"}], "statedFacts"}`. `role` is the document's role in the package, such as `agreement` or `attachment`. When the captured text is gone, for example after its contract was removed, the documents are still listed with `textAvailable` and `outlineAvailable` set to `false`.
- `GET /contract-analysis/runs/{runId}/contract/{jobGuid}/text` returns the text of one document as `text/plain; charset=utf-8`, exactly as the check read it. The `start` and `end` offsets of a finding's passages count characters of this text.
- `GET /contract-analysis/runs/{runId}/contract/{jobGuid}/outline` returns the document's outline: its chapters and where they start in the text.
- `GET /contract-analysis/runs/{runId}/playbook` returns the playbook revision the check used, in the shape of the playbook export, also after a newer revision is published. Use it for clause names and red flag wording.

All four follow the access rule of `GET /contract-analysis/runs/{runId}`. A run you cannot read, a `jobGuid` that is not a document of the check, and a text, outline or playbook that is no longer kept answer `404`.

<Example name="contract-analysis/read-check-contract" />

## Proposed test cases

Feedback on a check does not change the playbook. A reader of a check who thinks a finding is wrong, or right in a way the playbook's tests should keep, proposes a test case: the contract, the clause, the verdict and red flag outcomes that are right, and the reason. The playbook's authors accept or decline it.

### Propose a test case from a check

`POST /contract-analysis/runs/{runId}/proposals` takes `resultFingerprint` (the check's `resultFingerprint`), `clauseId`, `expectedVerdict` (`satisfactory`, `mixed`, `flagged`, `ai_unsure`, `not_found` or `does_not_apply`), optional `expectedRedFlags` (a map of red flag id to `triggered` or `not_triggered`), a `reason` of at most 4000 characters, and an `idempotencyKey`. It answers `201` with the proposal in status `open`. Nothing changes in the playbook or its test suite.

Anyone who may read the check may propose; you do not need the right to change the playbook. Recording your review of the finding first, with `PUT /contract-analysis/runs/{runId}/reviews/{clauseId}`, is a separate call (see [Review a finding](./contract-analysis-playbooks.md#review-a-finding)).

| Answer | When |
| --- | --- |
| `400` `NOT_A_CONTRACT_CHECK` | The run is a draft test run. Use [Review findings into test cases](./contract-analysis-playbooks.md#review-findings-into-test-cases) for those. |
| `400` `INVALID_VERDICT`, `UNKNOWN_RED_FLAG`, `INVALID_RED_FLAG_OUTCOME` | The verdict is not one of the six, a red flag is not on the clause in the check's playbook, or an outcome is not `triggered` or `not_triggered`. |
| `400` | The reason is blank or too long, or the idempotency key is missing. |
| `409` | The check has not completed, or the result fingerprint is not the check's. |
| `409` `PROPOSAL_EXISTS` | The finding already has an open proposal. Withdraw it, or wait for a decision, before proposing again. |
| `409` | The idempotency key was used before with a different request. The same request with the same key answers the first proposal again. |
| `422` | The clause is not in the check's result. |

<Example name="contract-analysis/propose-check-test-case" />

A proposal carries `proposalId`, `knowledgeBaseId`, `runId`, `clauseId`, `clauseName` (from the check's playbook), `contractName` (the main document's file name), `profileRevision`, `expectedVerdict`, `expectedRedFlags`, `reason`, `status` (`open`, `accepted`, `declined` or `withdrawn`), `proposedBy` and `createdAt`, and once decided `decidedBy`, `decidedAt` and, for a declined or withdrawn proposal, `decisionReason`.

`GET /contract-analysis/runs/{runId}/proposals` lists the proposals made from a check, newest first and in every status, so the person who proposed can see the outcome. `DELETE /contract-analysis/runs/{runId}/proposals/{proposalId}` withdraws an open proposal and answers `204`; only the person who made it can withdraw it (`404` for anyone else), and a decided proposal answers `409` `PROPOSAL_DECIDED`. Removing a check withdraws its open proposals with the reason "The check was removed."; accepted and declined ones stay as they were.

### Accept or decline a proposal

The playbook's authors work through `GET /knowledge-bases/{caseId}/profiles/contract-analysis/test-suite/proposals`, which lists the playbook's proposals oldest first. Pass `status` (`open`, `accepted`, `declined` or `withdrawn`) to list one status only.

<Example name="contract-analysis/list-test-case-proposals" />

`POST /knowledge-bases/{caseId}/profiles/contract-analysis/test-suite/proposals/{proposalId}/accept` takes `{"expectedSuiteRevision"}`, the test suite revision you read, and answers `{"proposal", "suite"}`. In one step it:

- adds the proposal's expectation to the test suite, not approved, with importance `mandatory` and the proposer's reason as its notes. When the suite already has a test case for the same contract documents, the expectation joins that case and replaces an expectation for the same clause; otherwise a new test case named after the contract is added;
- turns the contract's checked documents in the playbook's case into test contracts that are kept (see [Test contracts](./contract-analysis-playbooks.md#test-contracts)). A contract document held in another case stays where it is and is referenced from there. Removing the check later, also with `removeContract=true`, does not remove these documents;
- marks the proposal `accepted`.

Only approved expectations count toward coverage, so an author approves the new expectation in the test suite once they have checked it (see [Approve](./contract-analysis-playbooks.md#3-approve)).

<Example name="contract-analysis/accept-test-case-proposal" />

If accepting fails, the proposal stays `open` and neither the suite nor the documents change:

| Answer | When |
| --- | --- |
| `409` | The suite changed since you read it. The body carries the current revision; read the suite again and retry. |
| `409` `PROPOSAL_CONTRACT_MISSING` | A document of the proposal's contract was removed: "The contract of this proposal was removed. Decline the proposal." |
| `409` `UNKNOWN_CLAUSE` | The clause is no longer in the draft playbook. |
| `409` `PROPOSAL_DECIDED` | The proposal was already accepted, declined or withdrawn. |

`POST …/test-suite/proposals/{proposalId}/decline` takes `{"reason"}`, required, and marks the proposal `declined` with that reason as `decisionReason`. It changes neither the suite nor the documents.

<Example name="contract-analysis/decline-test-case-proposal" />

Listing, accepting and declining need the right to change the playbook; anyone else gets `404`. Proposing, withdrawing, accepting and declining are done by a signed-in user or an organization API key.

## Read a playbook

`GET /knowledge-bases/{caseId}/profiles/contract-analysis` returns the playbook's draft (`view=draft`, the default) or its published revision (`view=published`). The response carries the lifecycle `status` (`GENERATING`, `DRAFT`, `PUBLISHED` or `FAILED`), `draftRevision`, `publishedRevision` and the playbook as `profile`. A case without a playbook returns `404`. For the canonical form that can be edited and imported again, use the export route (see [Import and export a playbook](./contract-analysis-playbooks.md#import-and-export-a-playbook)).

<Example name="contract-analysis/get-draft-profile" />

<Example name="contract-analysis/get-published-profile" />

A guideline document that the active published revision was built from cannot be deleted: `DELETE /cases/{caseId}/documents/{documentId}` returns `409` with the message "Document is referenced by the active published profile and cannot be deleted".

## Source authority

Source authority records the role of each guideline document: `policy`, `guidance`, `example` or `superseded`, or that the document is excluded (see [Suggested roles and sides](./contract-analysis-playbooks.md#suggested-roles-and-sides) for what the roles mean). Building clauses from guidelines needs it confirmed, and so does publishing a playbook whose items cite guideline passages (see [When source authority is required](./contract-analysis-playbooks.md#when-source-authority-is-required)). Decisions are append-only and revisioned: each write must supply the revision you last read, and a stale revision returns `409 Conflict`.

`GET /knowledge-bases/{caseId}/profiles/contract-analysis/source-authority` returns:

- `revision` and `decisions`: the current decision revision and the full decision history;
- `sources`: one entry for each guideline document that has finished processing, with `documentId`, `filename`, `contentFingerprint`, the recorded `sourceRole` and any suggestion;
- `confirmed` and `excludedDocumentIds`.

`POST /knowledge-bases/{caseId}/profiles/contract-analysis/source-authority/decisions` records a decision and returns the same shape. Send:

- `observedRevision`: the `revision` you read.
- `decisionType`: `source_authority`.
- `reason`: required rationale text.
- `content`: an object with a `documents` array that lists every guideline document of the case, one entry each. An entry carries the `id` and the `contentFingerprint` read from `sources`, and a `sourceRole`. It can also carry `supersedesDocumentIds` (ids of documents it replaces), `authorship`, `authorId` and `rationale`. Leave `sourceRole` out only for a document that is listed in `excludedDocumentIds`, an optional array of ids in `content` that takes documents out of scope.

A decision is refused with `422` (the problem is in `validation.errors`, code `SOURCE_SET_UNAVAILABLE`) when `documents` does not match the case's current documents, a document has neither a role nor an exclusion, a `contentFingerprint` is stale because the document changed, or no `policy` document remains that is included and not superseded. Both an organization API key and a signed-in user can record decisions; the decision stores who recorded it.

<Example name="contract-analysis/get-source-authority" />

<Example name="contract-analysis/record-source-authority-decision" />

The example gives every document the role `policy`; set the role of each document to what it is. There is no CLI command for source authority; use the SDK or the endpoints directly.

## Java SDK

`DocuDevsClient` (synchronous, returns `JsonNode`) and `DocuDevsAsyncClient` (the same method names, returns `CompletableFuture<JsonNode>`) have these contract-analysis methods:

| Method | Purpose |
| --- | --- |
| `getContractAnalysisProfile(caseId[, view])` | Read the draft (default) or published playbook. |
| `getContractAnalysisWorkflow(caseId)` | Read where the playbook is in its setup. |
| `generateContractAnalysisProfile(caseId, ourParty, counterparty[, scope])` | Start building clauses from the guideline documents. |
| `suggestContractAnalysisSourceRoles(caseId)` | Start the background read that suggests source roles and sides. |
| `getContractAnalysisSourceAuthority(caseId)` | Read the source-authority revision, decisions and sources. |
| `recordContractAnalysisSourceAuthorityDecision(caseId, observedRevision, decisionType, content, reason)` | Record a source-authority decision. |
| `updateContractAnalysisDraft(caseId, draftRevision, profile[, reason])` | Replace the draft at the observed revision. |
| `publishContractAnalysisProfile(caseId, draftRevision[, acknowledgedWarningCodes[, trialAttestationId]])` | Publish the draft; pass the attestation of a scored trial. |
| `getContractAnalysisTestSuite(caseId)` | Read the current test-suite revision. |
| `updateContractAnalysisTestSuite(caseId, revision, cases)` | Create the next suite revision. |
| `confirmContractAnalysisFindings(caseId, request)` | Record several findings of a draft test run as approved expectations; a check is refused with `USE_RUN_PROPOSAL`. |
| `proposeContractAnalysisFindingTestCase(caseId, proposal)` | Turn a finding of a draft test run into an unapproved suite expectation; a check is refused with `USE_RUN_PROPOSAL`. |
| `estimateContractAnalysisTrial(caseId, anchorJobGuid, suiteRevision, trialKind, suiteCaseId, packageId)` | Estimate a trial; the result carries the fingerprints a launch needs. |
| `createContractAnalysisTrial(caseId, anchorJobGuid, idempotencyKey, suiteRevision, trialKind, suiteCaseId, estimateFingerprint, executionFingerprint)` | Launch a scored trial from an estimate. |
| `getContractAnalysisTrial(caseId, trialId)` | Read trial status and its report. |
| `attestContractAnalysisTrial(caseId, trialId, reportId, reason)` | Record the attestation of a passing report. |
| `submitContractAnalysis(jobGuid, knowledgeBaseId)` | Submit the `contract-analysis` operation. |
| `submitAndWaitForContractAnalysis(jobGuid, knowledgeBaseId[, waitOptions])` | Submit and poll the operation to completion. |
| `createContractAnalysisRun(anchorJobGuid, knowledgeBaseId, idempotencyKey)` / `createContractAnalysisRun(anchorJobGuid, knowledgeBaseId, mode, draftRevision, idempotencyKey[, model, configurationFingerprint])` / `createContractAnalysisRun(ContractAnalysisRunRequest request)` | Create a run; the last overload accepts the full generated request model, including package members, `clientReference`, `metadata`, `profileRevision` and `statedFacts`. |
| `getContractAnalysisRun(runId)` | Read run status. |
| `listContractAnalysisRuns(ContractAnalysisRunListOptions options)` | List runs with filters and paging. |
| `deleteContractAnalysisRun(runId, removeContract)` | Remove a run, and optionally the checked contracts no other run uses. |
| `listUncheckedContracts(knowledgeBaseId)` | List the playbook's checked contracts that no run uses. |
| `getContractAnalysisRunResult(runId)` | Read the immutable run result. |
| `getContractAnalysisRunReviews(runId)` | Read the current dispositions for a run. |
| `putContractAnalysisRunReview(runId, clauseId, review)` | Record a disposition for one clause. |
| `getContractAnalysisRunContract(runId)` | List the documents a check captured. |
| `getContractAnalysisRunContractText(runId, jobGuid)` | Read a document's text as the check read it (returns `String`). |
| `getContractAnalysisRunContractOutline(runId, jobGuid)` | Read a captured document's outline. |
| `getContractAnalysisRunPlaybook(runId)` | Read the playbook revision a check used. |
| `proposeContractAnalysisRunTestCase(runId, resultFingerprint, clauseId, expectedVerdict, expectedRedFlags, reason, idempotencyKey)` | Propose a test case from a finding of a check. |
| `listContractAnalysisRunProposals(runId)` | List a check's proposals with their outcomes. |
| `withdrawContractAnalysisRunProposal(runId, proposalId)` | Withdraw your open proposal. |
| `listContractAnalysisTestCaseProposals(caseId, status)` | List a playbook's proposals; `status` may be `null`. |
| `acceptContractAnalysisTestCaseProposal(caseId, proposalId, expectedSuiteRevision)` | Accept a proposal into the test suite. |
| `declineContractAnalysisTestCaseProposal(caseId, proposalId, reason)` | Decline a proposal with a reason. |

## CLI

The CLI covers the run lifecycle and most of the setup: run `docudevs knowledge-base contract-analysis --help` for every command, and see the [CLI reference](../reference/cli-reference.md#contract-analysis).

- `run-create` accepts optional JSON files through `--package-members`, `--expected-missing` and `--excluded-documents`; include the anchor in the member list. It also takes `--client-reference`, `--metadata KEY=VALUE` (repeat for several entries), `--profile-revision` and `--stated-facts`, a JSON object or `@file.json`.
- `run-list` lists runs with the filters of the list call; `--status` takes one status or several separated by commas. `run-delete RUN_ID [--remove-contract]` removes a run.
- `unchecked-contracts KNOWLEDGE_BASE_ID` lists the playbook's checked contracts that no run uses.
- `run-contract RUN_ID`, `run-contract-text RUN_ID JOB_GUID` and `run-playbook RUN_ID` read what a check captured.
- `run-propose RUN_ID`, `run-proposals RUN_ID` and `run-proposal-withdraw RUN_ID PROPOSAL_ID` propose test cases from a check and follow them; `proposals CASE_ID [--status]`, `proposal-accept CASE_ID PROPOSAL_ID --expected-suite-revision N` and `proposal-decline CASE_ID PROPOSAL_ID --reason TEXT` are for the playbook's authors.
- `propose-test-case` works for draft test runs only; a check is refused with `USE_RUN_PROPOSAL`.
- `publish` takes `--trial-attestation-id` for the attestation of a scored trial.
- Submit the one-document operation with `docudevs operations submit --type contract-analysis --parameter knowledgeBaseId=<id>`; add `--wait` to wait for completion. The `--llm-type` option is refused for this operation.
- There is no command for source authority.

## In the web app

- **Playbooks** in the sidebar; the steps are in [What is available](./contract-analysis-playbooks.md#what-is-available).
- **Contract review** in the sidebar lists the `published` runs, starts new ones and removes them; see [Contract review](./contract-review.md). On the **Jobs** page, a completed document job has an **Analyze contract** link that opens **Check a contract** with that document chosen.
- A run opens at `/app/contract-analysis/runs/{runId}`: the run ID, its status and mode, and the findings by clause. For a `draft_trial` run the page says that the result is for review and does not change the published playbook. Each finding offers **Agree**, **Correct** and **Dismiss**; **Correct** asks for a verdict, and **Correct** and **Dismiss** need a reason. **Save review** records the disposition.
