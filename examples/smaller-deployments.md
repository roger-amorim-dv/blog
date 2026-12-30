---
title: "The case for smaller deployments"
date: "2026-12-15"
topic: "DevOps"
summary: "A database migration shows how to give each release a clear way back."
art: cubes
---

A pull request renames a database column and updates every query that reads it. The tests pass. Halfway through the rollout, the old application instances are still looking for the old column.

The interesting unit of work here is the period when both versions are running.

## Make room for two versions

Add the new column first. Release code that writes both names and continues reading the original. Once all writers have switched, backfill older rows in small batches and compare the two columns.

Now a separate deployment can switch reads to the new column. Keep writing both during the rollback window. If the new read path causes trouble, the old application still has the data it expects.

## Leave the cleanup for later

Remove the old column only after every reader and writer has stopped using it and the team has retired versions that would need it on rollback. Check scheduled jobs and reporting queries too. A weekly export can outlive several daily deployments.
