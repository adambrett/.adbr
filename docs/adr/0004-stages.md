# 4. Keep local preparation separate from release checks

Status: Accepted

## Context

Starting development should establish a usable environment quickly.
CI must show which promises were checked. An expensive operation or a
deployment should never be a surprise side effect of getting started.

## Decision

Install dependencies before local lint and tests. Let the developer
request parallel execution after that point. CI calls the same public
targets as separate stages. Keep functional tests, upgrades, image
creation and infrastructure changes explicit.

## Consequences

Some stages exercise the same code twice. A Node project reported full
coverage while its integration test failed. Combine stages only when the
replacement demonstrably catches every failure the separate stages catch.
Keep adbr's own suite selection out of consumer workflows.

See [Keep commands consistent](../principles.md#keep-commands-consistent).
