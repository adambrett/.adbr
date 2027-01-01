# Engineering principles

A developer should be able to switch languages without relearning how to
build, test and check a project. Use these principles to decide what belongs
in adbr. The [decision log](adr/README.md) shows how we applied them when
two reasonable goals pulled in different directions.

## Using adbr

### Keep commands consistent

Start with what a developer expects to happen. A shared command must run
every applicable contribution and report failure if any one fails.
Keep language-specific operations available by name. A change of underlying
tool should rarely require a change to a consumer's Makefile.

### Choose a convention before adding an option

A default saves a decision in every project. An option adds combinations
that someone must explain, test and support. Ask for a concrete project
that the convention cannot serve. Solve that case with the narrowest
exception that preserves the common workflow.

### Keep the cost of adoption local

A language pays for the tools it needs. A shared dependency imposes a cost
on every project. Would a Go developer gain enough from a shared linter
to justify installing Node? A small loss of lint strictness can be a
fair price for avoiding an unrelated runtime.

## Implementation

### Delegate to established tools

Try the native command and its configuration first. Every file selector,
output parser or test collector we write commits us to tracking another
tool's behaviour. Accept a documented limitation when closing the gap
would mean maintaining a second implementation.

### Make complexity earn its place

Identify the failure that each extra step prevents. Keep a check that
stops a build silently replacing one executable with another. Remove a
check that repeats a guarantee the tool already makes. Judge simplicity
by how much a reader must understand to change the behaviour safely.

### Keep execution visible

A reader should be able to follow a shared target to the command that
runs, see its prerequisites and tell how failure propagates. Prefer plain
rules and explicit recipes. Repeating a short command is often cheaper
than making every reader expand a macro.

### Let languages evolve independently

Keep a language's rules, configuration, dependencies and tests together.
Try removing the language. Any changes required elsewhere should reflect
a genuine shared responsibility. Apply the same test when adding one.

### Share rules that change together

Ask what would force two implementations to change in the same release.
If they enforce one promise, keep that promise in one place. If their
owners could reasonably make different choices tomorrow, allow the
implementations to look alike today. Node and Expo can use the same
package manager today without sharing a release process tomorrow.

## Trust

### Define ownership before writing files

Name the paths a command owns and what may be replaced there. A formatter
must leave installed dependencies alone. A cleanup command must preserve
source, local configuration and state. Test the boundary with a file that
must survive as well as one that must disappear.

adbr must limit writes and deletions to its declared paths. Project
owners are responsible for where they deliberately redirect those paths
through symlinks. adbr need not detect or block those redirects.

### Match safeguards to consequences

Consider the cost of being wrong. A misspelled optional path, a skipped
credential check and deletion outside the project deserve different
responses. Reject ambiguous input before it can cause data loss or a
misleading pass. Leave harmless, unusual layouts to the project owner.

### Prove observable behaviour

Use a valid project and change one thing that should break it. Run the
public target. Verify the failure came from the intended check, then
verify the corresponding success case. For checks of external state,
demonstrate that a second invocation observes a change.

### Use adbr to develop adbr

Exercise the same commands and setup that consumers rely on. Keep
repository-specific exceptions in this repository's own build. When
self-use cannot exercise a consumer boundary, cover it with a small
project that can.
