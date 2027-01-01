# 5. Update shared policy as one reviewable change

Status: Partially superseded by [Use the submodule for CI](0011-submodule-ci.md)

## Context

A developer can otherwise run one set of checks locally while CI runs
another. Copying settings once lets them drift. Following the latest
upstream version makes results change without a project change.

## Decision

Pin the framework checkout and the workflow to the same revision.
Link settings that tools can read directly. Generate files that belong
in the consuming repository. An update advances the checkout and runs
setup again using the new definitions.

## Consequences

Adoption gives adbr ownership of the generated workflow and Renovate
configuration. Conflicting local settings require a deliberate choice.
An interrupted update can leave a newer checkout beside older files.
Resolve the conflict and repeat setup before committing them together.

See [Define ownership before writing files](../principles.md#define-ownership-before-writing-files).
