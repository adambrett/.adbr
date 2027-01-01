# 6. Reserve complete output paths for generated files

Status: Accepted

## Context

A deleted page or renamed command can survive a second build. Tracking
which invocation produced each file would make cleanup depend on a
separate history that can itself go stale.

## Decision

Treat known build and coverage destinations as disposable. Refresh them
on rebuild. Compose deeper cleanup from named operations for known
dependencies, caches and plans. Preserve unrelated files and state.
Avoid a repository-wide reset because untracked work can be valuable.

## Consequences

A manually copied file inside an output directory is disposable too.
If a project links `public/assets` to another directory, a site build
may overwrite files there. The project owner accepts that risk.

Two builds that own the same directory cannot retain independent results
there. Serial execution still loses the first result. Give outputs separate
owners before promising that such builds can coexist.

See [Match safeguards to consequences](../principles.md#match-safeguards-to-consequences).
