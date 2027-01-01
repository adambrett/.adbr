# 3. Keep one entry point for projects with nested builds

Status: Accepted

## Context

A root-only convention made a service and its website compete for the
same Go module. Infrastructure validation could succeed in an empty
parent. An image formatter could find files that the image builder missed.

## Decision

Keep one project Makefile. Let the owner select one directory for each
of Hugo, Terraform and Packer. The whole lifecycle uses that directory.
Separate Makefiles would make every project coordinate setup, tool
selection and propagation of failures back to the root.

## Consequences

Recipes repeat some directory handling. In exchange, one command still
covers the project. An additional root option needs evidence of a similar
conflict. Building several independent instances of one language would
require a separate decision about ordering and output ownership.

See [Choose a convention before adding an option](../principles.md#choose-a-convention-before-adding-an-option).
