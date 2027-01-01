# 10. Keep language runtimes out of shared linting

Status: Accepted

## Context

A Go service needed Node and Python tooling to check repository files.
A dictionary-based spelling checker caught a wider range of mistakes, but
every developer and CI runner paid the installation cost even when the
project contained no code in either language.

## Decision

Prefer standalone tools for shared checks. Accept narrower spelling
detection in exchange for keeping unrelated runtimes out of a project's
baseline requirements. A language can still use its own runtime for
checks specific to that language.

## Consequences

A clean spelling check can miss an unfamiliar word. Projects that need a
specialist dictionary can run an additional check. Revisit the shared
choice if a missed class of errors has a demonstrated cost across projects
or an alternative provides the stronger check at comparable cost.

See [Keep the cost of adoption local](../principles.md#keep-the-cost-of-adoption-local).
