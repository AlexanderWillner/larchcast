---
title: "Verify iCloud sync in the fork while CloudSync stays off (PR #1255)"
labels: ["ported", "migration"]
---
## Source and credit

- Source: https://github.com/abue-ammar/tinycast/pull/1255 by @abue-ammar (closed, unmerged)
- Plan part: 8 (verification)

## Work

iCloud sync code is present in v0.22.0 but CloudSync is disabled in this fork until an own container
exists. Verify the disabled state and that no iCloud or push entitlement or provisioning profile
returns; record the result in `docs/PORTING.md`. Credit Abue Ammar.

## Done when

The fork build carries no CloudKit entitlement or schema step, the CloudSync switch stays off, and the
verification is recorded.
