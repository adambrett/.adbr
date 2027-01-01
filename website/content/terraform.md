---
title: Terraform
weight: 17
group: Language guides
---

.adbr runs Terraform configurations with OpenTofu. To generate a plan
without setting up a provider or a cloud account, start with a single
output.

[Add .adbr](installation.md#adding-adbr) and save the following in
`Makefile` at the root of the project.

```makefile
include .adbr/languages/terraform/terraform.mk

TF_ROOT := infrastructure
```

## Your first plan

[Run setup](installation.md#setting-up-the-project), create the
`infrastructure/` directory and save this configuration in
`infrastructure/main.tf`.

```hcl
terraform {
  required_version = ">= 1.10.0"
}

output "message" {
  value = "Hello Sam"
}
```

From the directory containing the Makefile, run the following
commands.

```sh
make depend
make lint
make validate
make terraform/plan
```

Look for the new output towards the end of the plan.

```text
Changes to Outputs:
  + message = "Hello Sam"
```

OpenTofu compares the configuration with the current state.
The `+` beside `message` indicates a new output and remains
there until the first apply, even if the value changes between
runs of `make terraform/plan`.

To produce the summary, .adbr saves the plan in a temporary directory
and passes a JSON copy from OpenTofu to tf-summarize. Both files
are removed once the summary is ready.

## Choosing a directory

By default, `TF_ROOT` is `.`, the directory in which Make runs.
With this default and a single file in `infrastructure/main.tf`,
`make validate` reports the following error.

```text
No Terraform configuration in .
```

While `make terraform/lint` checks formatting recursively, validation
requires a `.tf` or `.tofu` file directly in `TF_ROOT`. Set
`TF_ROOT := infrastructure` in the Makefile to validate the example.

> Changing `TF_ROOT` leaves the state in place. In an existing
> project, check the backend, workspace and state file in the new
> directory before applying any changes.

For projects with a directory per environment, set `TF_ROOT` to
the directory containing the configuration for that environment.
For production files in `infrastructure/production/`, use the
following assignment.

```makefile
TF_ROOT := infrastructure/production
```

The shared linters use `TF_ROOT` to exclude the right `.terraform/`
directory from spelling and other checks. Use a project-relative
path with the following restrictions.

- Separate directory names with a single slash.
- Use letters, digits, dots, underscores and hyphens in each name.
- Omit spaces, wildcards, `..` and embedded `.` components.
- A leading `./` and a trailing slash are optional.

## Checking infrastructure

| Target | Behaviour |
| --- | --- |
| `terraform/init` | Initialise the backend, providers and modules |
| `terraform/depend` | Initialise OpenTofu, then TFLint plugins |
| `terraform/upgrade` | Run `tofu init -upgrade` |
| `terraform/fmt` | Rewrite formatting recursively |
| `terraform/lint` | Check formatting and run TFLint recursively |
| `terraform/validate` | Validate the selected configuration |
| `terraform/audit` | Run `terraform/trivy` to scan for misconfiguration |

Keep third-party HCL outside the directory being formatted as both
OpenTofu and TFLint can read files Git ignores. During `make audit`,
Trivy scans the selected directory and fails the build if it finds
a misconfiguration.

## Applying changes

The plan presented by `make terraform/apply` can differ from the last
one printed by `make terraform/plan` if someone has updated the state
in the meantime. Review the new plan before approving it.

- Leave `TF_AUTO_APPROVE` at its default of `false` to keep the
  confirmation prompt.
- Setting `TF_AUTO_APPROVE` to `true` allows OpenTofu to make changes
  without asking for confirmation.

Neither `make build` nor the [supplied workflow](ci.md) applies
changes.

### State and provider versions

Commit the `.terraform.lock.hcl` file that OpenTofu generates for
the configured providers. Keep local state, credentials and saved
plans out of Git.

| Target | What gets removed from `TF_ROOT` |
| --- | --- |
| `terraform/clean-plans` | [Saved plans and JSON summaries](cleanup.md#dependencies-and-caches) |
| `terraform/clean-cache` | `.terraform/` |
| `terraform/clean-all` | Both the plans and the cache |

After removing `.terraform/`, run `make depend` to initialise
OpenTofu again and check the backend and workspace before applying
changes.
