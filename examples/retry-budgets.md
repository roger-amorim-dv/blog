---
title: "When retries make an outage worse"
date: "2026-12-22"
topic: "SRE"
summary: "How a small retry budget can keep a slow dependency from taking down its callers."
art: wave
---

Imagine a checkout service that asks an inventory service to reserve the last seat on a flight. The request times out. Is the seat still available?

The timeout tells us when the caller stopped waiting. It tells us nothing about whether the reservation succeeded. Before retrying, the caller needs a way to recognize the same reservation across attempts.

## Count the attempts

Suppose the gateway, checkout service, and inventory client each try three times, including the initial request. If every attempt fails and all three layers exhaust their retries, a single checkout can reach the inventory service **27 times**.

Now give one layer responsibility for retries. A three-attempt policy there caps that number at three. It also gives the team one place to check the remaining deadline.

## Put a ceiling on extra work

For every hundred initial calls, allow at most ten additional attempts across the client. When a dependency slows down, callers quickly run out of that shared allowance. Ordinary traffic gets a better chance to complete.

Watch the ratio of retry attempts to initial requests alongside the number of checkouts recovered by a retry. A rising first line and a flat second line are a good reason to stop sending the extra traffic.
