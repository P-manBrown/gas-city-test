---
schema: gc.build.requirements.v1
workflow:
  id: gct-bbr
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
    - path: docs/design/specs/greet-script/brainstorming/design-candidate.md
      hash: sha256:3446df1a3e9c14737ffb82754b7529f5f6987e3b7c99d45cedb57dfad022b1fe
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: beads/gct-aly
      hash: bead:gct-aly
    - path: beads/gct-nfe
      hash: bead:gct-nfe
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
    - id: REQ-008
      status: covered
---

# Requirements: greet-script

- Workflow root: `gct-bbr` (`superpowers-build`)
- Target bead: `gct-aly` (input convoy `gct-acq`)
- Approved design: `docs/design/specs/greet-script/brainstorming/design-candidate.md`
  (approved autonomously by `gct-nfe`; see `brainstorming/approval-summary.md`)
- Spec mirror: none. This repository keeps specs under `docs/design/specs/`, so
  this file is the only copy. No `docs/superpowers/specs/` mirror is written.

## Problem Statement

The repository has no `scripts/` directory and no shell code. Target bead
`gct-aly` asks for a POSIX `sh` script `scripts/greet.sh`. Given a first
argument, it prints `Hello, <name>!`. Without an argument, it prints
`Hello, world!`. The bead also asks for a POSIX `sh` test
`scripts/greet.test.sh` that covers both cases. The test must work with only
the tools already in the development image, because no shell test framework or
shellcheck is installed.

## W6H

| Question | Answer |
| --- | --- |
| Who | Developers and agents working in the `gct` rig. Follow-up bead `gct-cvp` builds on this work. |
| What | `scripts/greet.sh` (the greeting) and `scripts/greet.test.sh` (a self-contained test). |
| When | This build (`gct-bbr`). The `-u` option (`gct-cvp`) comes later. |
| Where | The `scripts/` directory at the repository root. |
| Why | To provide the greeting behaviour requested by `gct-aly`, with an automated check that it stays correct. |
| How | POSIX `sh` with `set -eu` and `printf`. The test runs the script as a child process and compares its stdout through an `assert_output` helper. |
| How much | Two small files. No new dependencies, CI jobs or hooks. |

## User Stories

- US-1: As a user, when I run `scripts/greet.sh Alice`, I get `Hello, Alice!`,
  so the script greets the person I name.
- US-2: As a user, when I run `scripts/greet.sh` with no argument, I get
  `Hello, world!`, so the script has a sensible default.
- US-3: As a developer, I can run `sh scripts/greet.test.sh` from any
  directory and see which cases pass or fail, so I can check the script
  without installing anything.

## Technical Stories

- TS-1: `scripts/greet.sh` is a `#!/bin/sh` executable that uses only POSIX
  `sh` syntax and shell builtins. It runs under `dash`.
- TS-2: `scripts/greet.test.sh` finds `greet.sh` relative to its own location
  with `script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)`. It runs
  `sh "$script_dir/greet.sh" ...`, so it does not depend on the current
  directory or on the executable bit of `greet.sh`.
- TS-3: The test uses a generic helper
  `assert_output <description> <expected> [args...]`. It resets the exit
  status for each case (`status=0` before
  `actual=$(sh "$script_dir/greet.sh" "$@") || status=$?`). A non-zero exit
  or wrong stdout counts as a failure. A failure in one case does not stop
  later cases under `set -e`, and it does not carry over into later cases.
- TS-4: The structure leaves room for `gct-cvp`. `greet.sh` writes its output
  with one `printf` call, and option parsing can be inserted before the name is
  chosen. `assert_output` takes arbitrary args, so new cases are single added
  lines.

## Behavior Requirements

| ID | Requirement |
| --- | --- |
| REQ-001 | `scripts/greet.sh` exists, its first line is `#!/bin/sh`, and it has the executable bit. |
| REQ-002 | When run with no arguments (`$# -eq 0`), `greet.sh` writes exactly `Hello, world!` and one newline to stdout. It writes nothing to stderr and exits 0. |
| REQ-003 | When run with at least one argument, `greet.sh` writes exactly `Hello, <$1>!` and one newline to stdout, using `printf 'Hello, %s!\n' "$name"`. It writes nothing to stderr and exits 0. Arguments after the first are ignored. An empty first argument is still an argument and prints `Hello, !`. The default applies only when `$# -eq 0`, not via `${1:-world}`. |
| REQ-004 | `scripts/greet.test.sh` exists, its first line is `#!/bin/sh`, and it has the executable bit. It covers the no-argument case (expected `Hello, world!`) and the `Alice` case (expected `Hello, Alice!`). For each case it prints `ok - <description>` or `not ok - <description>`. A `not ok` line also shows the expected and actual values. After the cases it prints a summary line. |
| REQ-005 | `sh scripts/greet.test.sh` exits 0 when every case passes, whether it is run from the repository root, from `scripts/` or from `/tmp`. |
| REQ-006 | If `greet.sh` prints the wrong output or exits non-zero for a case, `greet.test.sh` prints `not ok - <description>` naming that case, keeps running the remaining cases, and exits 1. |
| REQ-007 | Both scripts use no bash-only syntax (`[[ ]]`, arrays, `local`, `echo -e`, `function`, `$'...'`, etc.), and `dash scripts/greet.test.sh` passes. |
| REQ-008 | All code comments in both scripts are in English. Any Markdown added or changed by this work passes the repository markdownlint configuration. |

## Example Mapping

| Rule | Example | Expected result |
| --- | --- | --- |
| REQ-002: default name | `sh scripts/greet.sh` | stdout `Hello, world!\n`, exit 0 |
| REQ-003: first argument | `sh scripts/greet.sh Alice` | stdout `Hello, Alice!\n`, exit 0 |
| REQ-003: extra arguments ignored | `sh scripts/greet.sh Alice Bob` | stdout `Hello, Alice!\n`, exit 0 |
| REQ-003: empty argument | `sh scripts/greet.sh ""` | stdout `Hello, !\n`, exit 0 |
| REQ-003: no format interpretation | `sh scripts/greet.sh '%s\n'` | stdout `Hello, %s\n!\n` (the literal characters `%s\n`), exit 0 |
| REQ-005: any directory | `cd /tmp && sh <repo>/scripts/greet.test.sh` | two `ok` lines and a summary, exit 0 |
| REQ-006: regression detected | `greet.sh` changed to print `Hi, world!` | `not ok - <no-argument case>` with expected and actual values, exit 1 |

Only the first two rows are required test cases in `greet.test.sh`. The other
rows define behaviour that the implementation must follow. The implementer
may add them as test cases, but this spec does not require it.

## Acceptance Criteria

1. REQ-001: `head -n 1 scripts/greet.sh` is `#!/bin/sh`, and
   `test -x scripts/greet.sh` succeeds.
2. REQ-002: `sh scripts/greet.sh` prints exactly `Hello, world!` and a
   newline, writes nothing to stderr, and exits 0.
3. REQ-003: `sh scripts/greet.sh Alice` prints exactly `Hello, Alice!` and a
   newline, writes nothing to stderr, and exits 0.
4. REQ-004: `head -n 1 scripts/greet.test.sh` is `#!/bin/sh`,
   `test -x scripts/greet.test.sh` succeeds, and the test output has one
   `ok - ...` line for the no-argument case and one for the `Alice` case.
5. REQ-005: `sh scripts/greet.test.sh` exits 0 when run from the repository
   root, from `scripts/` and from `/tmp`. The plan must include running all
   three as verification steps.
6. REQ-006: With `greet.sh` temporarily changed to print a different greeting,
   `sh scripts/greet.test.sh` exits 1 and prints a `not ok` line naming the
   failing case. The change is reverted afterwards. The plan must include this
   check as a verification step.
7. REQ-007: `dash scripts/greet.test.sh` exits 0, and neither script contains
   bash-only syntax. The plan must include the `dash` run as a verification
   step.
8. REQ-008: Every comment in both scripts is in English, and markdownlint
   reports no errors for any Markdown added or changed by this work.

## Testing Expectations

- The main test is `scripts/greet.test.sh`. It is self-contained POSIX `sh`
  with no framework.
- Verification runs `sh` and `dash` on the test from the three directories in
  criterion 5, plus the regression check in criterion 6.
- shellcheck is not installed in the image and is not required.
- CI runs only markdownlint. Wiring the shell test into CI is out of scope.

## Risks

- Under `set -e`, a failing command substitution in the test could abort the
  run. TS-3 handles this with `|| status=$?`, and the status is reset for each
  case.
- `${1:-world}` would wrongly treat `""` as no argument. REQ-003 requires the
  `$#` check.
- `echo` handles backslashes and leading `-` differently across shells.
  REQ-003 requires `printf` with `%s`.
- No CI job runs the test, so a regression would only be caught by running it
  by hand. This is accepted for now and proposed to the mayor as follow-up
  work.

## Out Of Scope

- The `-u` upper-case option (follow-up bead `gct-cvp`).
- Any other option parsing, `--help`, localization or name validation.
- Wiring the test into CI or lefthook. This goes to the mayor as a proposal
  for the `gct` rig's `tech-debt-tracker` (City rule 2).
- Adding a shell test framework (bats, shunit2) or installing shellcheck.

## Open Questions

None. Every choice that could be read two ways (which argument is used, the
empty argument, the trailing newline, the output stream) is settled in
REQ-003 and the Example Mapping, based on the wording of target bead
`gct-aly`.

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
| REQ-008 | covered |
