---
schema: gc.build.requirements.v1
workflow:
  id: gct-3xb
  formula: superpowers-build
methodology:
  pack: superpowers
  name: superpowers-brainstorming
producer:
  formula: superpowers-brainstorming
  stage: write-requirements-spec
  attempt: 1
status: approved
trace:
  upstream:
    - path: beads/gct-436
      hash: bead:gct-436
    - path: docs/design/specs/greet-script/design-candidate.md
      hash: sha256:14fd2204cfdaa4d10998aff39e360e4d119155a9eed744fdf3e0883ed26f57e0
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007]
    - path: docs/design/specs/greet-script/design-approval.md
      hash: sha256:01a27e0a7dcde324a769c4749a5cee4da227f94d0cced3bc562632d5e0b95d77
  coverage:
    - id: REQ-001
      status: covered
    - id: REQ-002
      status: covered
    - id: REQ-003
      status: covered
    - id: REQ-004
      status: covered
    - id: REQ-005
      status: covered
    - id: REQ-006
      status: covered
    - id: REQ-007
      status: covered
---

# Requirements: greet-script

- Target bead: `gct-436`
- Workflow root: `gct-3xb` (`superpowers-build`)
- Approved design: `docs/design/specs/greet-script/design-candidate.md`
  (approach A, approved autonomously by `gct-onw`)
- Requirements artifact (this file): `docs/design/specs/greet-script/requirements.md`
- Spec mirror: none. The project keeps design documents under `docs/design/`,
  so this file is the single written spec. It is not mirrored to
  `docs/superpowers/specs/`.

## Problem Statement

The repository has no `scripts/` directory and no greeting script. The target
bead `gct-436` asks for:

> Add a POSIX sh script `scripts/greet.sh` that prints "Hello, <name>!" for its
> first argument, or "Hello, world!" when no argument is given. Add a POSIX sh
> test `scripts/greet.test.sh` that covers both cases.

The outcome is two POSIX sh files. `scripts/greet.sh` prints the greeting.
`scripts/greet.test.sh` checks both cases and reports the result through its
exit status. Both use only tools already in the environment.

## W6H

| Question | Answer |
| --- | --- |
| Who | Developers and agents working in this repository. The follow-up bead `gct-kfm` (`-u` option) builds on this script. |
| What | `scripts/greet.sh` (greeting) and `scripts/greet.test.sh` (self-contained test). |
| When | Run by hand: `sh scripts/greet.sh [name]` and `sh scripts/greet.test.sh`. |
| Where | The `scripts/` directory at the repository root. Both files are new. |
| Why | The target bead `gct-436` asks for them. They also form the base for `gct-kfm`. |
| How | POSIX sh under dash. Output goes through `printf 'Hello, %s!\n'`. The test uses an inline `check` helper (approach A). |
| How much | Two files. No new dependencies, no shared helper library, no CI changes. |

## User Stories

- US-1: As a developer, I run `scripts/greet.sh` with no argument and see
  `Hello, world!`.
- US-2: As a developer, I run `scripts/greet.sh Alice` and see `Hello, Alice!`.
- US-3: As a developer, I run `sh scripts/greet.test.sh` from any working
  directory and learn from its output and exit status whether both cases pass.

## Technical Stories

- TS-1: `scripts/greet.sh` is POSIX sh (`#!/bin/sh`, mode 755) with no
  bashisms (no `[[ ]]`, arrays, `local` or `${BASH_SOURCE}`). It runs under
  dash.
- TS-2: `scripts/greet.sh` chooses the name in one variable assignment, then
  prints it with `printf 'Hello, %s!\n' "$name"`. `gct-kfm` can then add an
  option branch before that assignment without restructuring the script.
- TS-3: `scripts/greet.test.sh` is POSIX sh (`#!/bin/sh`, mode 755). It finds
  its own directory with `dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)`
  and runs `sh "$dir/greet.sh"`. It therefore works from any working directory
  and does not need the execute bit on `greet.sh`.
- TS-4: `scripts/greet.test.sh` defines an inline helper
  `check <name> <expected> <actual>`. The helper prints `ok   <name>`, or prints
  `FAIL <name>` with the expected and actual values. It counts failures.
- TS-5: Both scripts use only `sh`, `printf`, `cd`, `dirname` and `pwd`. All
  code comments are in English (`.claude/rules/shared/code-comments.md`).

## Behavior Requirements

- BR-1: When `scripts/greet.sh` gets no arguments (`$# -eq 0`), it writes
  exactly `Hello, world!` and a newline to stdout.
- BR-2: When `scripts/greet.sh` gets one or more arguments, it writes exactly
  `Hello, <first argument>!` and a newline to stdout. It ignores the other
  arguments.
- BR-3: `scripts/greet.sh` prints the first argument literally, including
  backslashes and values such as `-n`, because it uses `printf` with a `%s`
  format and never `echo`.
- BR-4: An empty first argument (`greet.sh ""`) is a given argument. The script
  prints `Hello, !`, not `Hello, world!`. The default applies only when
  `$# -eq 0` (not `${1:-world}`).
- BR-5: `scripts/greet.sh` always exits 0. It has no options and no error path.
- BR-6: `scripts/greet.test.sh` runs the no-argument case and the `Alice` case.
  It prints one result line per case and a final summary line with the failure
  count.
- BR-7: `scripts/greet.test.sh` exits 0 when every case passes and 1 when any
  case fails.

## Example Mapping

| Rule | Example | Expected stdout | Exit |
| --- | --- | --- | --- |
| BR-1 | `sh scripts/greet.sh` | `Hello, world!` | 0 |
| BR-2 | `sh scripts/greet.sh Alice` | `Hello, Alice!` | 0 |
| BR-2 | `sh scripts/greet.sh Alice Bob` | `Hello, Alice!` | 0 |
| BR-3 | `sh scripts/greet.sh -n` | `Hello, -n!` | 0 |
| BR-3 | `sh scripts/greet.sh 'a\tb'` | `Hello, a\tb!` (backslash kept) | 0 |
| BR-4 | `sh scripts/greet.sh ""` | `Hello, !` | 0 |
| BR-6, BR-7 | `sh scripts/greet.test.sh` with the correct `greet.sh` | two `ok` lines and a summary with 0 failures | 0 |
| BR-7 | `sh scripts/greet.test.sh` after an expected string in the test is changed | a `FAIL` line with expected and actual values, and a summary with 1 failure | 1 |

Only the BR-1 and BR-2 (`Alice`) rows must be automated in
`scripts/greet.test.sh`. The other rows describe required behaviour that the
implementer checks by hand. The target asks for tests of the two cases only.

## Acceptance Criteria

| ID | Criterion | Check | Status |
| --- | --- | --- | --- |
| REQ-001 | `scripts/greet.sh` exists, its first line is `#!/bin/sh`, and it is executable. | `head -n 1 scripts/greet.sh` and `test -x scripts/greet.sh` | covered |
| REQ-002 | `sh scripts/greet.sh` prints exactly `Hello, world!` and a newline, then exits 0. | Compare stdout byte for byte and check `$?` | covered |
| REQ-003 | `sh scripts/greet.sh Alice` prints exactly `Hello, Alice!` and a newline, then exits 0. | Compare stdout byte for byte and check `$?` | covered |
| REQ-004 | `scripts/greet.test.sh` exists, its first line is `#!/bin/sh`, it is executable, and it covers the REQ-002 and REQ-003 cases. | `head -n 1`, `test -x`, and read the cases | covered |
| REQ-005 | `sh scripts/greet.test.sh` exits 0 with the correct implementation, and exits non-zero when either expected string in the test is changed. | Run it, then change one expected string and run it again | covered |
| REQ-006 | Both scripts run under dash and contain no bashisms. | `dash scripts/greet.test.sh` exits 0, and `dash scripts/greet.sh Alice` prints `Hello, Alice!` | covered |
| REQ-007 | All code comments in both scripts are in English. | Read the comments | covered |

Testing expectations:

- Follow TDD. Write `scripts/greet.test.sh` first and watch it fail because
  `greet.sh` is missing. Then add `scripts/greet.sh` and watch the test pass.
- Run the test with both `sh` and `dash`, from the repository root and from
  another directory (for example `cd /tmp && sh <repo>/scripts/greet.test.sh`).
- Check the BR-3 and BR-4 examples by hand, once.
- The existing markdownlint CI must stay green. This change adds no Markdown
  outside `docs/design/`.

## Out Of Scope

- The `-u` (upper case) option. It belongs to the follow-up bead `gct-kfm`.
- Running the test in CI or lefthook. The project rule asks for a `checks`
  aggregate job, but adding one is a separate change. It goes to the mayor as an
  out-of-scope proposal, as the approved design says.
- Option parsing, `--help`, localisation, and reading names from stdin.
- A shared test-helper library (approach B) or a test framework such as bats or
  shunit2 (approach C).
- A test case for the empty-argument or extra-argument behaviour (BR-2, BR-4).
  The behaviour is required, but the target asks for tests of the two cases
  only.

## Open Questions

None. The target bead and the repository context settle every point. The two
points the target leaves open are settled by its wording: an empty first
argument prints `Hello, !` (BR-4), and extra arguments are ignored (BR-2).

## Risks

- Duplicated test helper: if more scripts are added under `scripts/`, the inline
  `check` helper will be copied. Accepted under approach A. A shared helper can
  be extracted when a second test file appears.
- Untested in CI: until the CI proposal lands, only a local run catches a
  regression in `greet.sh`.
- Trailing newline: `$(...)` strips the trailing newline, so the test does not
  check it. REQ-002 and REQ-003 still require the newline. The implementer
  checks it by hand (for example `sh scripts/greet.sh | od -c`).

## Coverage

| ID | Status |
| --- | --- |
| REQ-001 | covered |
| REQ-002 | covered |
| REQ-003 | covered |
| REQ-004 | covered |
| REQ-005 | covered |
| REQ-006 | covered |
| REQ-007 | covered |

## Spec Self-Review

| Check | Result |
| --- | --- |
| Placeholder scan | No placeholder markers and no empty sections. |
| Internal consistency | BR-4 (empty argument prints `Hello, !`) matches the design's "Decisions" section. The Out Of Scope section limits only the automated test cases, not the behaviour. The test cases in BR-6 match REQ-004. |
| Scope check | Two files and one plan. The `-u` option and CI wiring are excluded. |
| Ambiguity check | "No argument" means `$# -eq 0` (BR-1, BR-4). "Covers both cases" means the no-argument case and the `Alice` case (BR-6). "Exits non-zero" in REQ-005 means exit 1 (BR-7). |
