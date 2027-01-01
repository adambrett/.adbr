# 11. Use the submodule for CI

Status: Accepted. Replaces the separate workflow pin in [decision 5](0005-setup.md).

## Context

The generated workflow repeated the submodule commit in a call to
a reusable workflow. Every upgrade changed the workflow file. Updating
only the submodule could leave CI running old steps against new Makefiles.

## Decision

Check out the recorded submodule before running its setup and build
actions. Keep the runner, triggers and permissions in the consumer
workflow. Run the same two actions directly from adbr's own checkout
on Linux and macOS.

## Consequences

One Git reference selects the Makefiles and CI steps. Projects still
run setup when upgrading to pick up changes to links and generated
files. Introducing parallel jobs would require changing the consumer
workflow. Revisit the split if projects need to change the job structure
frequently.
