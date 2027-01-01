---
title: Hugo
weight: 13
group: Language guides
---

The Hugo Makefile provides targets for serving a site locally,
checking templates and stylesheets, and building the site for publication.

[Add .adbr](installation.md#adding-adbr) and create a `Makefile`
in the repository root. For a site in `website/`, use the
following configuration.

```makefile
include .adbr/languages/hugo/hugo.mk

HUGO_ROOT := website
```

`HUGO_ROOT` specifies the directory containing `hugo.toml`.
Omit the assignment if the configuration sits alongside the
Makefile (the default is `.`).

## Your first page

After [running setup](installation.md#setting-up-the-project),
create `website/layouts/` for the home page template.

Save this configuration in `website/hugo.toml`, replacing
`https://example.org/` with the public address of the site (including
the path for a site in a subdirectory).

```toml
baseURL = "https://example.org/"
title = "Field notes"
disableKinds = ["taxonomy", "term", "rss"]
```

Create `website/layouts/home.html`.

```html
<!doctype html>
<html lang="en">
  <title>{{ .Site.Title }}</title>
  <h1>{{ .Site.Title }}</h1>
  <p>Our first walk along the river.</p>
</html>
```

Start the development server from the repository root.

```sh
make hugo/run
```

Open <http://localhost:1313/> to view the home page. Since the
template uses `{{ .Site.Title }}` in both the title and the heading,
saving a new title in `hugo.toml` updates both when Hugo reloads
the page.

The development server includes drafts and uses Hugo's development
environment. To [change the port](configuration.md) from 1313 to
1414, run `make HUGO_PORT=1414 hugo/run`.

To preview this guide in a [checkout of .adbr](installation.md#joining-a-project),
run `make hugo/run` from the repository root and select **Hugo**
under **Language guides** at <http://localhost:1313/>. Editing
`website/content/hugo.md` reloads the guide at `/hugo/`.

## Publishing

> Hugo removes obsolete files from `public/` when publishing.
> Keep source files outside this directory and use a real directory
> inside the project for the published site.

Stop the development server with Ctrl+C and run the build from
the repository root.

```sh
make depend
make hugo/fmt
make lint
make build
```

The build writes the minified home page to `website/public/index.html`.
To check the templates without replacing the published files, run
the lint target separately.

```sh
make hugo/lint
```

The lint target renders and minifies the site in memory, leaving
the previous build intact. Any Hugo warning fails the check,
including a warning about conflicting output paths or an unused
template such as `website/layouts/unused.html`.

### Selecting an environment

Both targets use the `production` environment by default. For sites
with a separate `staging` configuration, pass `HUGO_ENVIRONMENT`
to the appropriate target.

```sh
make HUGO_ENVIRONMENT=staging hugo/build
```

Build with the environment intended for the destination and
upload the contents of `website/public/` to the web server.

## Testing a theme

If a theme's demo site uses only some of the available templates,
disable the unused template check for the demo. For a site in
`example/`, add the following settings after the Hugo include.

```makefile
HUGO_ROOT := example
HUGO_CHECK_UNUSED_TEMPLATES := false
```

`make hugo/lint` still fails on template errors, conflicting output
paths and other Hugo warnings. Run `make HUGO_CHECK_UNUSED_TEMPLATES=true hugo/lint`
to check for unused templates again.

## Formatting templates

The `hugo/fmt` target uses [gotmplfmt](https://github.com/gohugoio/gotmplfmt)
to format the templates in the following directories.

| Project | Template directory |
| --- | --- |
| Site | `layouts/` under `HUGO_ROOT` |
| Theme with a root `theme.toml` | `layouts/` in the repository root |

For themes, Hugo renders the demo site during lint and build even
though the formatter reads templates from the theme directory.

- `make hugo/lint` lists templates that need formatting and fails
  without rewriting them.
- `make hugo/fmt` formats templates and stylesheets. To include all
  selected languages, run `make fmt`.

The formatter uses tabs for indentation and replaces expressions
such as `{{  .Site.Title  }}` with `{{ .Site.Title }}`. Check the
rendered page for changes to whitespace around inline tags and
template expressions.

## Checking stylesheets

Before rendering the site, `make hugo/lint` runs
[Biome](https://biomejs.dev/guides/manual-installation/#standalone-executable)
on CSS and SCSS files in `assets/` directories throughout the
repository. This includes the assets of a theme and its demo site
but excludes files under `static/` and `public/`.

- Unknown properties and units, duplicate declarations and syntax
  errors fail the check.
- Warnings, such as [descending selector specificity](https://biomejs.dev/linter/rules/no-descending-specificity/),
  appear in the report without failing the build.
- Biome supports SCSS but cannot parse the
  [indented syntax](https://sass-lang.com/documentation/syntax/#the-indented-syntax)
  of `.sass` files.

To compile SCSS with Hugo's [`css.Sass`](https://gohugo.io/functions/css/sass/),
install [Dart Sass](https://sass-lang.com/install/) locally and in CI.
Formatting and linting SCSS require only Biome.

### Declaration order

The lint target also checks [declaration order](https://biomejs.dev/assist/actions/use-sorted-properties/css/).
In the following rule from `assets/hub.css`, `position` belongs
before `color`.

```css
.hub {
  color: red;
  position: relative;
}
```

To sort the declarations and check the resulting stylesheet,
run the following commands from the project root.

```sh
make hugo/fmt
make hugo/lint
```

The formatter moves `position` above `color`. If reordering a
shorthand and a related property could change the resulting style,
Biome reports the conflict and leaves the declarations in place.

## Modules and caches

Hugo looks for `go.mod` alongside `hugo.toml`. Without a
`website/go.mod`, `make depend` has no Hugo modules to fetch, even if
there's a Go application with its own `go.mod` at the repository root.

For a site that uses Hugo Modules, keep `go.mod` and `go.sum` in the
site directory.

- Run `make hugo/depend` to resolve the module graph for the selected
  environment.
- Run `make hugo/upgrade` to update the modules with `hugo mod get -u`.

To rebuild from scratch, choose which files to remove.

| Target | Paths removed in this example |
| --- | --- |
| `hugo/clean` | `website/public/` |
| `hugo/clean-cache` | `.hugo_cache/`, `website/resources/_gen/` and `website/.hugo_build.lock` |
| `hugo/clean-all` | Both the published site and the caches |
