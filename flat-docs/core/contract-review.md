---
title: Contract review
description: Check contracts against a published playbook in the DocuDevs web app, follow the checks and remove them.
sidebar_position: 7
---
<!-- Generated from docs/core/contract-review.md. Do not edit by hand. -->

# Contract review

**Contract review** in the web app is where you check contracts against a published [playbook](./contract-analysis-playbooks.md) and keep track of the checks. Each check is a `published` contract-analysis run, so everything here is also available through the API, the SDKs and the CLI (see [Contract analysis](./contract-analysis.md)).

Open it from **Contract review** in the **Contracts** group of the sidebar.

## The list of checks

The list shows one row per check, newest first. Each row names the contract, the playbook and its revision, the status, how many clauses are flagged, mixed or AI unsure, who started the check (**You**, **A team member** or **API key**), when it started, and how many findings have been reviewed. Choose the contract name to open the check. Draft test runs of a playbook are not listed.

You can filter the list by playbook, status, date range, client reference, and checks you started yourself. The status filter offers **Waiting to start**, **Running**, **Completed** and **Failed**; **Failed** includes checks that ran out of time or were cancelled. The dates are days in your own time zone. The list shows 10, 25, 50 or 100 checks per page, and it refreshes by itself while a listed check is still running.

## Checking a contract

Choose **Check a contract**. The page has three parts.

1. **Contract.** Upload the files of the contract, or choose a contract already uploaded to the playbook. Up to 32 files make up one contract. With several files, choose the main document; the others are attachments.
2. **Playbook.** Choose a playbook. Only playbooks with a published revision are offered, each with its revision.
3. **Deal facts (optional).** This part appears when the playbook asks for facts.

Choose **Check contract**. The page uploads the files, waits until they have been read, starts the check and opens it. If a file cannot be read, nothing is started and the page names the file.

You can also start from elsewhere:

- On a playbook page, **Check a contract** opens the page with that playbook chosen.
- On the **Jobs** page, **Analyze contract** opens the page with that document as the contract.
- In an ordinary case, a document that has been read has a **Check contract** button that does the same.

A contract chosen from a job or an ordinary case is not copied. It stays where it is and counts only there.

## Reading a check

Opening a check shows the contract itself, with the findings beside the clauses they are about.

- **The header** names the contract (for example "msa.pdf and 1 more file"), the playbook and the revision the check used, who started it and when, and its status. If a newer revision of the playbook has been published since, the header says "This check used revision 3. Revision 5 is published." and offers **Check again with revision 5**, which starts a new check of the same files, roles and stated facts and opens it.
- **The summary bar** counts the findings by verdict and says how many of the findings that need a decision have been reviewed, for example "3 of 5 findings that need a decision are reviewed". **All** shows every finding and **Needs a decision** only those that are Flagged, Mixed or AI unsure. **Previous** and **Next**, or the keys `p` and `n`, move from finding to finding, Flagged ones first, and bring the finding and its passage into view.
- **The contract text** fills the middle, file after file under their names. The passages a finding rests on are highlighted in the colour of its verdict; choosing a passage selects its finding.
- **The chapter list** on the left follows the contract's headings and marks the chapters that hold a finding that needs a decision.
- **A finding card** sits beside the first passage of its finding. It gives the clause, the verdict, the explanation, the red flags that were triggered with their severity, and the playbook's own wording. When the passage could not be found exactly in the text, the card says "Exact passage not found" and shows the quote. Findings with no passage in the contract are listed after the last file under **Not found in the contract**.

The clause names and red flag wording come from the playbook revision the check used, not from today's playbook.

When the contract text of a check is no longer kept, for example because its contract was removed, the page says "The contract text of this check is no longer available. Findings are listed with their quotes." and lists the findings by clause.

Draft test runs of a playbook open in the same view, marked as a draft-trial result that does not change the published playbook.

## Judging findings

Each finding card offers **Agree**, **Correct** and **Dismiss**. **Correct** asks for the verdict that is right and, for each red flag of the clause, whether it should be triggered. **Correct** and **Dismiss** need a reason. **Save review** records your judgement. Your review is kept beside the finding; the finding itself is never changed.

You may review the findings of a check when you may read it. If you can read a check but not review it, the page says "You can read this check but not review it." once.

## Proposing a test case

A judgement on a check does not change the playbook. To ask the playbook's authors to test for it, tick **Propose as a test case for the playbook** under **Agree** or **Correct** before you save. The help text says: "The playbook's authors decide whether to add it. Nothing changes in the playbook until they do." With the box ticked, **Agree** needs a reason too.

Saving records your review and then sends the proposal: the contract, the clause, the verdict and red flag outcomes you chose, and your reason. If the proposal cannot be sent, your review is still saved and the page says why, for example "This finding already has an open proposal."

The card then shows what happened to the proposal:

| On the card | Meaning |
| --- | --- |
| Proposed as a test case · waiting for the playbook's authors | Open. **Withdraw** takes it back; only you can withdraw your own proposal. |
| Accepted as a test case | An author added it to the playbook's test suite. |
| Declined: *reason* | An author declined it, with the reason shown. |
| Withdrawn | You withdrew it. |

A finding has at most one open proposal. If you change your review while one is open, the card says "Your earlier proposal still stands. Withdraw it to propose the new verdict." After a proposal is withdrawn, declined or accepted, you can propose again.

The playbook's authors find the proposals on the playbook's Test step (see [Proposed test cases on the Test step](./contract-analysis-playbooks.md#proposed-test-cases-on-the-test-step)).

## What accepting does to the contract

When an author accepts a proposal, the expectation is added to the playbook's test suite, not yet approved, and the files of the contract that sit in the playbook's case stop being checked contracts and become test contracts that are kept. Files held in an ordinary case stay there and are only referenced.

From then on the contract belongs to the test suite: removing the check, also with its contract, keeps these files, and they are no longer counted among the contracts with no check. Remove them from the playbook's case when the test suite no longer needs them.

## Stated deal facts

A playbook can ask for facts about the deal, such as the governing law. A fact you state on the **Check a contract** page is used instead of what is read from the contract. Facts you leave empty are read from the contract as usual. Choosing another playbook clears the facts you stated.

## Removing checks

Select one or more rows and choose **Remove**. When every row on the page is selected, you can also select all checks that match the filters. You are asked to confirm before anything is removed.

Removing a check removes its findings and its reviews, and withdraws its open proposals; accepted and declined proposals keep their outcome. Contracts uploaded for the check are removed too, unless another check uses them or they became test contracts through an accepted proposal. Contracts held in other cases are kept. A check that is still running is kept, and the result says how many checks were removed and how many were kept. Removal cannot be undone.

A contract that a check uses cannot be deleted on its own from the playbook's case. The case page says "This contract is used by a contract check. Remove the check first." Remove the check here instead; its contract goes with it.

## Contracts with no check

Files uploaded on the **Check a contract** page stay in the playbook's case even when the check is never started, for example when you leave the page or choose another playbook before the check starts. When the list is filtered to one playbook, it says how many of that playbook's uploaded contracts no check uses, and **Remove them** removes them after you confirm. Contracts uploaded in the last 15 minutes are not counted, because a check may be about to use them. A contract that is still being read is counted only after 24 hours. Draft test runs on the playbook count as checks here, so a contract used by one is not offered for removal.

Just before removing, the page asks again which contracts have no check and removes only those. If a check started using one of them in the meantime, it is kept and counted among those that could not be removed.

## The 200-file limit

A playbook's case holds at most 200 files, counting its guidelines, test contracts and checked contracts together (see [Limits and quotas](../reference/limits-quotas.md)). When the case is full, the upload is refused, no check is started, and the message links to the list filtered to that playbook, where you can remove checks or contracts with no check to make room.
