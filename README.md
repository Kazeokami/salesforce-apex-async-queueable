# Salesforce Apex — Account Rating Queueable (Async)

An asynchronous Apex job (Queueable) that defaults blank Account Ratings to "Cold", with a unit test at 100% coverage. Built as a Salesforce developer portfolio piece to demonstrate async Apex and how to test it.

Built and verified in a Trailhead Playground. Not connected to any production org.

## Problem

Some work shouldn't run synchronously while a user waits — bulk data cleanup or long-running jobs that need the higher governor limits of an async context. The challenge is doing it bulk-safe and, crucially, *testing* it — async code doesn't run during a test by default.

## Solution

**Queueable class (`AccountReviewQueueable`):** implements the `Queueable` interface. Its `execute` method queries Accounts with a blank Rating, sets them to "Cold", and updates them in one DML — bulk-safe, no SOQL/DML inside the loop. It runs in the background when enqueued with `System.enqueueJob`.

**Unit test (`AccountReviewQueueableTest`):** enqueues the job inside `Test.startTest()/Test.stopTest()`. `stopTest()` forces the queued job to finish before the assertions run, so the test can verify the records were actually updated.

## Tech stack

Apex (Queueable interface, test class), SOQL, the standard Account object, built in a Trailhead Playground via the Developer Console.

## Result

The unit test passes with zero failures and 100% coverage on the Queueable (6 of 6 lines), past the 75% deployment threshold.

![100% code coverage in the Developer Console](docs/test-coverage.png)

## Repository structure

Files live under `force-app/main/default/classes/`: `AccountReviewQueueable.cls` (the job) and `AccountReviewQueueableTest.cls` (its test), each with a `.cls-meta.xml` so it deploys via SFDX.

## What I learned

The thing that clicked hardest: async code doesn't behave like the rest of Apex. When I enqueued the job, the log showed nothing — no update, no debug — and my first thought was "it's broken." It wasn't. The work just runs later, in its own background transaction. So with async you don't *watch* it happen; you check the result afterward. I queried the accounts and saw they'd changed — that's how I knew it worked.

A few things I now actually understand, not just memorized:

- **Queueable is a promise.** Writing `implements Queueable` means I'm agreeing to provide an `execute` method, and in return Salesforce knows how to run it in the background. I never call `execute` myself — I hand the job over with `System.enqueueJob` and let the platform run it when it's ready.
- **Testing async tripped me up until it didn't.** A queued job won't even run during a test unless you wrap the enqueue in `Test.startTest()` / `Test.stopTest()`. `stopTest()` is the line that does the magic — it forces the job to finish right there, so on the next line I can actually check the result. Without it, the test ends before the job runs and the asserts fail for no obvious reason.
- **Bulk-safe isn't optional.** Query once, change the records in memory, save them in a single DML after the loop — so it doesn't matter if it's 1 record or 200, it behaves the same and never hits governor limits.

I also made sure I understood it by breaking it on purpose: I switched the rule from "Cold" to "Warm," re-ran it, and watched the data change. That's when it stopped being theory.