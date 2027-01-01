# 9. Test the outcome a consumer can observe

Status: Accepted

## Context

A test can assert the exact command line while the tool checks the
wrong directory. Running every language combination would grow the
suite faster than the set of behaviours we need to verify.

## Decision

Use invented languages to test coordination in isolation. Give each
real language small, disposable projects that exercise the public targets
with real tools. Use the shared build for adbr itself. Exercise installation
and updates in a real submodule because self-use cannot prove that boundary.

## Consequences

Some tests need installed toolchains or live services. Reserve stand-ins
for operations that would change real infrastructure or have similar side
effects. When two languages interact, reproduce the specific conflict with
the smallest fixture that can reveal it.

See [Use adbr to develop adbr](../principles.md#use-adbr-to-develop-adbr).
