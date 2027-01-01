# 2. Let projects choose which languages participate

Status: Accepted

## Context

A Go repository can contain JavaScript examples, shell helpers or a whole
website. Discovering a file tells us little about which of those the owner
wants to maintain as part of the build.

## Decision

The project opts in through one include per language. Each language
contributes to the shared commands it supports. A shared command with no
contributors succeeds, so the same CI stages work for different projects.
Language-specific commands exist only where they do useful work.

## Consequences

An omitted prerequisite can look like a successful check. A language
test must demonstrate that a failing tool fails the shared command.
Automatic discovery belongs in adbr's own test suite, where every
language directory represents a deliberate addition.

See [Let languages evolve independently](../principles.md#let-languages-evolve-independently).
