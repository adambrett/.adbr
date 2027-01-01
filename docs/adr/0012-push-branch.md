# 12. Filter pushes before starting a workflow

Status: Accepted

## Context

Updating a pull request showed two checks for one commit.
The push workflow started on every branch and skipped its build job
after checking the repository's default branch.

## Decision

Generate a push filter for one branch, defaulting to `main`. Projects
with a different branch set `ADBR_BUILD_BRANCH` before running setup.
Leave pull requests and manual builds independent of this filter.

## Consequences

Feature pushes no longer create skipped checks. Renaming the branch
requires regenerating the workflow. Revisit this choice if GitHub lets
push filters follow the repository's default branch directly.
