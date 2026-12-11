---
stage: design-candidate
target: gct-436
attempt: 1
approval_mode: autonomous
approval_status: approved
---

# Design candidate: greet-script

## Requested outcome

From target bead `gct-436`:

> Add a POSIX sh script `scripts/greet.sh` that prints "Hello, <name>!" for its
> first argument, or "Hello, world!" when no argument is given. Add a POSIX sh
> test `scripts/greet.test.sh` that covers both cases.

## Brainstorming checklist (stock Superpowers items 1-5)

| # | Item | State |
| --- | --- | --- |
| 1 | Project context inspected | Done. See "Project context" below. |
| 2 | Visual companion decision | Not offered: the work is a CLI script with no visual questions. |
| 3 | Clarifying questions (one at a time) | None asked: autonomous mode. The target decides the outcome. The one open point (empty first argument) is settled under "Decisions" from the target's wording, not invented. |
| 4 | 2-3 approaches with tradeoffs and recommendation | Done. See "Approaches". Recommended: approach A. |
| 5 | Design presented in sections scaled to the task | Done. See "Design". |

## Project context

- The repository is a test fixture for the Gas City PR flow. Before this work it
  holds only `README.md`, `.claude/` rules and skills, `.devcontainer*`, a PR
  template, `.markdownlint-cli2.jsonc` and `.github/workflows/ci.yml`.
- There is no `scripts/` directory yet. No application code and no shell test
  framework is installed. `bats` is not available.
- The environment (devcontainer image `javascript-node:1-22-bookworm` plus
  `common-utils`) provides `/bin/sh` (dash). Bash is also present, but the
  target asks for POSIX sh.
- The CI workflow currently runs only markdownlint over `**/*.md`. It has no
  `checks` aggregate job and no test job.
- The existing shell tests in `.claude/skills/plan-completion/scripts/tests/`
  use a simple `check <name> <expected> <actual>` helper that prints `ok` or
  `FAIL` and exits non-zero on any failure. They are bash, so they are a
  pattern to follow, not code to reuse.
- Project rule `.claude/rules/shared/code-comments.md`: code comments must be
  in English.
- A follow-up bead `gct-kfm` ("Add -u (upper case) option to scripts/greet.sh")
  depends on this work. It is out of scope here (see "Non-goals"), but the
  design should not get in its way.

## Constraints

- Both files are POSIX sh: `#!/bin/sh` shebang, no bashisms (no `[[ ]]`, no
  arrays, no `local`, no `${BASH_SOURCE}`). They must run under dash.
- Only tools present in the environment are used: `sh`, `printf`, `cd`,
  `dirname`, `pwd`.
- Comments are in English.
- Paths are fixed by the target: `scripts/greet.sh` and `scripts/greet.test.sh`.

## Non-goals

- The `-u` upper-case option. That belongs to the follow-up bead `gct-kfm`.
- Adding the test to CI or lefthook. The target asks only for the two scripts.
  Wiring tests into CI (a `checks` job, per the project's lefthook/CI rule) is
  a separate change and will be proposed to the mayor as out-of-scope work.
- Option parsing, `--help`, localisation, or reading names from stdin.
- A shared test-helper library or a test runner for `scripts/`.

## Approaches

### A. Minimal script plus a self-contained test (recommended)

`greet.sh` picks the name from `$1`, defaulting to `world` when `$# -eq 0`, and
prints with `printf`. `greet.test.sh` defines a small `check` function inline,
runs `greet.sh` with and without an argument, compares output, and exits
non-zero if any case failed.

- Pros: smallest change and no dependencies. Matches the existing `check`
  pattern in the repo. Easy for `gct-kfm` to add cases and an option branch.
- Cons: if more scripts appear later, the `check` helper will be duplicated
  across test files.

### B. Shared POSIX test helper (`scripts/lib/test-helpers.sh`) sourced by the test

- Pros: reusable once more scripts exist.
- Cons: speculative (YAGNI). It adds a third file and a sourcing path for one
  test file, and the target names exactly two files.

### C. Use a test framework (bats / shunit2)

- Pros: richer assertions and output.
- Cons: not installed, so the environment would need a new dependency. The
  target explicitly asks for a POSIX sh test.

Recommendation: **A**. It is the only approach that matches the target's two
named files without new dependencies or speculative structure.

## Design

### `scripts/greet.sh`

- Shebang `#!/bin/sh`. File mode 755.
- Behaviour:
  - With no arguments (`$# -eq 0`), print `Hello, world!` followed by a
    newline.
  - Otherwise print `Hello, <first argument>!` followed by a newline. Ignore
    any further arguments.
- Output goes through `printf 'Hello, %s!\n' "$name"`, never `echo`, so names
  with backslashes or names such as `-n` are printed literally.
- Exit status is always 0.
- Keep the name selection as a single variable assignment so `gct-kfm` can add
  an option branch before it without restructuring.

### `scripts/greet.test.sh`

- Shebang `#!/bin/sh`. File mode 755.
- Find the script directory with
  `dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)` and run
  `sh "$dir/greet.sh"`. The test then works from any working directory and does
  not depend on the execute bit.
- Inline helper `check <name> <expected> <actual>` prints `ok   <name>` or
  `FAIL <name>` with expected and actual values, and counts failures.
- Cases:
  1. No argument: expect `Hello, world!`.
  2. One argument `Alice`: expect `Hello, Alice!`.
- Capture output with `$(...)`. This strips the trailing newline, which is fine
  because both cases compare a single line.
- Exit 0 when every case passes and 1 otherwise. Print a final summary line
  with the failure count.
- How to run: `sh scripts/greet.test.sh` from the repo root, or
  `scripts/greet.test.sh` directly.

### Error handling

There is no error path. Any argument (including an empty string) is a valid
name, and the script has no options to reject. The test reports failures
through its exit status.

## Decisions

- **Empty first argument** (`greet.sh ""`): the target says to default to
  `world` "when no argument is given". An empty string is a given argument, so
  the script prints `Hello, !`. This follows the target's wording literally
  (`$# -eq 0`, not `${1:-world}`). The test does not cover this case, because
  the target asks only for the two cases above.
- **Extra arguments** are ignored, because the target refers only to "its
  first argument".

## Acceptance criteria

1. `scripts/greet.sh` exists, starts with `#!/bin/sh`, and is executable.
2. `sh scripts/greet.sh` prints exactly `Hello, world!` and a newline, then
   exits 0.
3. `sh scripts/greet.sh Alice` prints exactly `Hello, Alice!` and a newline,
   then exits 0.
4. `scripts/greet.test.sh` exists, starts with `#!/bin/sh`, is executable, and
   covers cases 2 and 3.
5. `sh scripts/greet.test.sh` exits 0 against the correct implementation, and
   exits non-zero if either expected string is changed.
6. Both scripts run under `dash` (`dash scripts/greet.test.sh` exits 0). They
   use no bashisms.
7. All code comments are in English.

## Unresolved questions

None. The target and the repository context fully determine the outcome.

## Approval status

- Status: **approved** by the design-approval lane (gct-onw, autonomous). See `design-approval.md`.
- Autonomous approval basis: the target bead `gct-436` names both files, both
  behaviours and the test coverage. The repository context sets the
  constraints (POSIX sh under dash, English comments, no test framework). The
  only point the target leaves open (an empty first argument) is settled above
  by its literal wording. No human answer is needed.
