# Architecture decisions

The [principles](../principles.md) guide new work. Each record below
explains a choice, the alternative it displaced and the cost we accepted.
For current commands and settings, see the [project reference](../usage.md).

1. [Keep the interface stable as tools change](0001-make.md)
2. [Let projects choose which languages participate](0002-languages.md)
3. [Keep one entry point for projects with nested builds](0003-roots.md)
4. [Keep local preparation separate from release checks](0004-stages.md)
5. [Update shared policy as one reviewable change](0005-setup.md)
6. [Reserve complete output paths for generated files](0006-outputs.md)
7. [Require trustworthy checks without inventing a test runner](0007-quality.md)
8. [Use delivery boundaries to distinguish Go tests](0008-go.md)
9. [Test the outcome a consumer can observe](0009-fixtures.md)
10. [Keep language runtimes out of shared linting](0010-shared-tools.md)
11. [Use the submodule for CI](0011-submodule-ci.md)
12. [Filter pushes before starting a workflow](0012-push-branch.md)

Record a new decision when a change alters a promise to consumers or
resolves a conflict between principles. Describe the concrete case, the
alternatives and what would justify revisiting the choice. If the choice
changes, link the replacement from the old record and mark it superseded.
