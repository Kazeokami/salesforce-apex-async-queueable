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

## Repository structure

Files live under `force-app/main/default/classes/`: `AccountReviewQueueable.cls` (the job) and `AccountReviewQueueableTest.cls` (its test), each with a `.cls-meta.xml` so it deploys via SFDX.

## What I learned

- **Queueable + `execute`:** implementing the `Queueable` interface is a contract — I promise an `execute` method, and Salesforce runs it in the background. I never call it directly; I enqueue it with `System.enqueueJob`.
- **Async runs separately:** after enqueuing, the work runs in its own background transaction — its debug doesn't appear in the enqueue's log. I verify it worked by checking the *outcome* (querying the records), not by watching it run.
- **Testing async:** an enqueued job won't run during a test unless I enqueue it inside `Test.startTest()/Test.stopTest()` — `stopTest()` forces it to finish so I can assert the result. Without it, the test ends before the job runs.
- **Bulk-safe by default:** query once, loop in memory, one DML — so it handles 1 or 200 records the same and never hits governor limits.