---
kind: design-candidate
target: greet-script
source_bead: gct-490
workflow_root: gct-7pd
brainstorm_bead: gct-iwh
iteration: 1
approval_mode: autonomous
approval_status: approved (autonomous, gate gct-doy, iteration 1)
---

# Design candidate: greet-script

## Requested outcome

From bead gct-490:

> Add a POSIX sh script `scripts/greet.sh` that prints "Hello, <name>!" for its
> first argument, or "Hello, world!" when no argument is given. Add a POSIX sh
> test `scripts/greet.test.sh` that covers both cases. Fully autonomous: no
> design approval step.

## Brainstorming checklist (Superpowers items 1-5)

| # | Item | State |
|---|------|-------|
| 1 | Project context inspected | Done. See "Project context" below. |
| 2 | Visual questions ahead / Visual Companion | Not offered. The work is a CLI script with text output; no question benefits from visuals. |
| 3 | Clarifying questions, one at a time | None asked. Approval mode is autonomous and the request plus repo context determine the outcome; open points were settled with recorded defaults (see "Decisions made autonomously"). |
| 4 | Two or three approaches with tradeoffs and a recommendation | Done. See "Approaches". |
| 5 | Recommended design presented in sections | Done. See "Design". |

## Project context

- Repo `gct` is a small test repository for the Gas City PR flow. It has no
  `scripts/` directory yet; this work creates it.
- Environment (`.devcontainer.json`): Debian bookworm Node image with
  `common-utils`, `git`, `git-spice`, `github-cli`, `bun` and others. `/bin/sh`
  is available; no shell test framework (bats, shunit2) is installed.
- CI (`.github/workflows/ci.yml`) only runs `markdownlint-cli2` on `**/*.md`
  for pull requests. There is no shell test job.
- Project rules: code comments in English (`.claude/rules/shared/code-comments.md`);
  scripts use only tools the environment explicitly installs
  (`.claude/rules/shared/scripts-authoring.md`, path-scoped to hooks/skills but
  applied here in spirit).
- Follow-up work already queued: gct-p3x adds a `-u` (upper case) option to
  `scripts/greet.sh` with cases in `scripts/greet.test.sh`. This design must
  leave room for that without implementing it.

## Constraints

- Both files are POSIX sh (`#!/bin/sh`), no bashisms, no external test
  framework.
- Only standard POSIX utilities that ship with the base image.
- Comments in English.
- Markdown files added must pass the repo's markdownlint config.

## Non-goals

- Option parsing (`-u` and any other flag). That is gct-p3x.
- Adding a CI job that runs the shell test. CI stays markdownlint-only for this
  change.
- Handling more than one name (extra arguments are ignored).
- Localization or configurable greeting text.

## Approaches

### A. Plain POSIX sh script plus a self-contained sh test with a tiny assert helper (recommended)

- `greet.sh` uses `printf 'Hello, %s!\n' "$name"`.
- `greet.test.sh` defines one `assert_output` helper, runs `greet.sh` through
  `sh`, compares stdout with the expected string, and exits non-zero if any
  case fails.
- Tradeoffs: no dependencies, runs anywhere `/bin/sh` exists, trivial to
  extend with the `-u` cases in gct-p3x. Assertion output is minimal compared
  with a framework.

### B. Use a shell test framework (bats-core or shunit2)

- Richer reporting and structure.
- Tradeoffs: neither is installed in the dev container; adding one means a new
  dependency, violates "POSIX sh test" in the request (bats is bash), and
  conflicts with the project rule to use only explicitly installed tools.
  Rejected.

### C. Test as inline one-liners (`[ "$(sh greet.sh)" = "Hello, world!" ] || exit 1`)

- Smallest possible test.
- Tradeoffs: stops at the first failure, gives no message about which case
  failed or what was printed, and gets awkward as gct-p3x adds cases.
  Rejected in favour of A's small helper.

Recommendation: **A**.

## Design

### Section 1: `scripts/greet.sh`

- Shebang `#!/bin/sh`; file mode 755.
- Behaviour:
  - Name is the first positional argument. If no argument is given, or the
    first argument is the empty string, the name is `world`
    (`name=${1:-world}`).
  - Prints exactly `Hello, <name>!` followed by a newline to stdout, using
    `printf 'Hello, %s!\n' "$name"` so names containing `%` or `\` are printed
    literally.
  - Arguments after the first are ignored.
  - Exit status 0. Nothing is written to stderr.
- Structure is a short linear script (assign name, print). gct-p3x can add a
  `getopts` loop before the name assignment without restructuring.

### Section 2: `scripts/greet.test.sh`

- Shebang `#!/bin/sh`; file mode 755.
- Locates the script under test relative to itself:
  `script_dir=$(cd "$(dirname "$0")" && pwd)` and runs
  `sh "$script_dir/greet.sh" ...`, so the test works from any working
  directory.
- Helper `assert_output <expected> [args...]`: runs the script with the args,
  captures stdout, compares with `<expected>`; on mismatch prints
  `FAIL: <description>: expected '<expected>', got '<actual>'` to stderr and
  increments a failure counter; on match prints `PASS: <description>`.
- Cases (required by gct-490):
  1. No argument: expects `Hello, world!`.
  2. One argument `Alice`: expects `Hello, Alice!`.
- Ends with a summary and `exit 1` if any case failed, else `exit 0`.
- Run with `sh scripts/greet.test.sh` (or `./scripts/greet.test.sh`).

### Section 3: Verification

- `sh scripts/greet.test.sh` exits 0 and prints PASS for both cases.
- Manual sanity: `sh scripts/greet.sh` → `Hello, world!`;
  `sh scripts/greet.sh Bob` → `Hello, Bob!`.
- Optional, if available locally: `shellcheck -s sh` on both files reports no
  issues (shellcheck is not a declared dependency, so it is not required).

## Decisions made autonomously

These points were not specified by gct-490. Each was settled with a
conventional default rather than a human question, because approval mode is
autonomous and none changes the two required cases:

1. Empty-string first argument is treated like no argument (`${1:-world}`),
   printing `Hello, world!` instead of `Hello, !`.
2. Extra arguments are ignored rather than rejected.
3. `printf` is used instead of `echo` for portable, literal output.
4. Test cases are limited to the two the request requires; gct-p3x will add
   the `-u` cases.

## Acceptance criteria

- `scripts/greet.sh` exists, is executable, starts with `#!/bin/sh`, and uses
  only POSIX sh features.
- `sh scripts/greet.sh` prints `Hello, world!` and exits 0.
- `sh scripts/greet.sh Alice` prints `Hello, Alice!` and exits 0.
- `scripts/greet.test.sh` exists, is executable, starts with `#!/bin/sh`, uses
  only POSIX sh features, and covers the no-argument and one-argument cases.
- `sh scripts/greet.test.sh` exits 0 when the script is correct and exits
  non-zero when either case's output is wrong.
- The test runs correctly from any working directory.
- Comments in both files are in English.
- No new dependencies or CI jobs are added.

## Unresolved questions

None that block the design. No human answer is required.

## Approval status

- Status: approved (autonomous) by gate gct-doy, iteration 1. See
  `docs/design/specs/greet-script/brainstorming/design-approval.md`.
- Autonomous approval basis: workflow root gct-7pd sets
  `brainstorming_approval_mode=autonomous` and `interaction_mode=autonomous`,
  and gct-490 says "Fully autonomous: no design approval step". The request and
  repository context fully determine the required behaviour; the only open
  points are minor and recorded above with conventional defaults.
