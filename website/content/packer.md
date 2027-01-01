---
title: Packer
weight: 15
group: Language guides
---

Use `make lint` and `make validate` to check Packer templates
before building an image. The following template uses Packer's
`null` builder, which requires neither a machine nor a cloud account.

## A first template

[Add .adbr](installation.md#adding-adbr) and save the following in
`Makefile` at the root of the project.

```makefile
include .adbr/languages/packer/packer.mk

PACKER_ROOT := images
```

[Run setup](installation.md#setting-up-the-project) and create
`images/`. Since Packer runs in `PACKER_ROOT`, paths to scripts in the
template are relative to `images/`. For templates alongside the
Makefile, omit `PACKER_ROOT` to use the default (`.`).

Save the following in `images/main.pkr.hcl`. The manifest records
the result of the build even when there's no image to inspect.

```hcl
source "null" "example" {
  communicator = "none"
}

build {
  sources = ["source.null.example"]

  post-processor "manifest" {
    output = "manifest.json"
  }
}
```

Run these commands from the directory containing the Makefile.

```sh
make depend
make lint
make validate
```

The `packer/init` step of `make packer/depend` installs plugins
listed in `required_plugins`. Since the `null` builder uses no
plugins, Packer reports `No plugins requirement found`.

### Formatting and validation

Packer accepts the following assignment as valid HCL, although
the formatting check requires spaces around `=`.

```hcl
communicator="none"
```

Run the two checks separately, starting with validation.

```sh
make packer/validate
make packer/lint
```

For this assignment, `make packer/validate` succeeds and
`make packer/lint` reports the filename.

> Move third-party HCL outside `images/` before formatting.
> The formatter rewrites files in subdirectories, including files
> ignored by Git.

To restore the spaces, run `make packer/fmt` from the project root.

## Building an image

Image creation requires an explicit `make packer/build-image`, so the
[pull request workflow](ci.md) can run `make build` without creating a
machine image.

> Before using a builder that creates a machine, check the account,
> region, variables and credentials to avoid unexpected charges.
> Neither `make clean` nor `make clean-all` removes images or other
> files the template produces.

```sh
make packer/build-image
```

Look for `images/manifest.json` alongside `main.pkr.hcl`. With the
`null` builder, that's the entire output of the build.

- When switching builders, declare any plugins in `required_plugins`
  and repeat `make packer/init`.
- To update those plugins later, run `make packer/upgrade`
  (`packer init -upgrade .`).
