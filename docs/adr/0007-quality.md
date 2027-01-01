# 7. Require trustworthy checks without inventing a test runner

Status: Accepted

## Context

Mixed projects share test directories. Counting files can mistake a
different language's tests for a runnable suite. A count also says
nothing about whether the tests exercised the intended source.

## Decision

Require the language's unit command and propagate the runner's result.
Let it discover tests. Include integration tests in the normal test run.
Use an 80% threshold across unit and integration coverage where maintained
tools can measure it. Count untested production source.

## Consequences

Runners differ on empty suites. Projects that supply a coverage command
own its enforcement. A new gate needs a failing fixture that demonstrates
what it measures. A cached pass cannot establish the current behaviour
of an external service, so integration and functional runs must be fresh.

See [Prove observable behaviour](../principles.md#prove-observable-behaviour).
