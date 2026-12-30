---
title: "What does one successful job cost?"
date: "2026-12-08"
topic: "Cloud Engineering"
summary: "A more useful way to read the cloud bill for a busy background queue."
art: orbit
---

A queue processes 100,000 jobs for $500 in a week. After a change, the same queue costs $600. The bill went up by a fifth. Did the new code get more expensive to run?

If the second week delivered 150,000 completed jobs, the cost of each one fell from half a cent to four tenths of a cent.

## Decide what counts

Count distinct completed jobs. Include the cost of failed attempts, retries, idle workers, and storage in the numerator. Dividing by attempts can make a retry storm look like a burst of productive work.

Keep a second chart for the time a job spends waiting. Running fewer workers might improve the cost number while leaving someone waiting for a report they needed an hour ago.
