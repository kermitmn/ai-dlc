---
slug: csv-export
title: CSV export for contacts
status: Ready
owner: example
created: 2026-11-22
---

# Spec: CSV export for contacts

## Problem

Sales users copy-paste the contacts table into Excel to work offline. It's slow, breaks
formatting, and silently drops rows beyond the visible page.

## Outcome

From the contacts page, a user downloads a CSV of the contacts they're currently viewing that
opens correctly in Excel.

## Users and scenarios

- **Sales rep** wants to **export filtered contacts** so that **they can work a call list in
  Excel**.

## Requirements

| ID | Requirement | Priority |
| --- | --- | --- |
| REQ-01 | The contacts page MUST offer an "Export CSV" action. | MUST |
| REQ-02 | The export MUST include all contacts matching the current search filter, not only the visible page. | MUST |
| REQ-03 | The export MUST contain the columns shown in the table, in the same order, with a header row. | MUST |
| REQ-04 | Values containing commas, quotes, newlines or non-ASCII characters MUST round-trip correctly in Excel. | MUST |
| REQ-05 | Exports of up to 50,000 contacts SHOULD complete within 10 seconds. | SHOULD |

## Acceptance criteria

| ID | Covers | Given / When / Then |
| --- | --- | --- |
| AC-01 | REQ-01, REQ-02 | Given a search for "acme" matching 120 contacts, when I click Export CSV, then a file downloads with 120 data rows. |
| AC-02 | REQ-04 | Given a contact named `Smith, Jr. "Bob"` and one named `José`, when exported and opened in Excel, then both names appear exactly. |

## Non-goals

- NG-01: Scheduled or emailed exports.
- NG-02: Choosing columns or formats other than CSV.

## Constraints

- Stack / repo / runtime: existing Next.js app, contacts API at `/api/contacts`.
- Must not change: the contacts API response shape used by the mobile app.

## Context sources

- context/kickoff-notes.md
