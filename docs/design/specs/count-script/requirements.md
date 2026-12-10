---
schema: gc.build.requirements.v1
workflow:
  id: gct-wbr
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
    - path: docs/design/specs/count-script/brainstorming/design.md
      hash: sha256:61b57885926794d7542eccd20be3d41e847e211ae92444bcdeb2b2bc7ac84b24
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006]
    - path: beads/gct-91p
      hash: bead:gct-91p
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
---

# Requirements: count-script

- Source bead: `gct-91p` ("Add scripts/count.sh")
- Approved design: `docs/design/specs/count-script/brainstorming/design.md`
  (approved in autonomous mode; see `brainstorming/approval.md`, bead `gct-535`)
- Workflow root: `gct-wbr` (`superpowers-build`)
- Mirror under `docs/superpowers/specs/`: not created. This repository keeps
  design specs under `docs/design/specs/`, and the source bead says "Nothing
  else changes", so this file is the only written spec.

## Problem Statement

The repository has no script that reports how many arguments it was given.
The source bead asks for one, verbatim:

> Add a POSIX sh script scripts/count.sh that prints the number of its
> arguments (0 without any), with a POSIX sh test scripts/count.test.sh.
> Nothing else changes.

The accepted design (approach A) implements `scripts/count.sh` as
`printf '%s\n' "$#"`, because `$#` is the POSIX definition of the number of
positional arguments. A separate POSIX sh test, `scripts/count.test.sh`,
checks the behavior and exits non-zero when any case fails.

## W6H

| Question | Answer |
| --- | --- |
| Who | Developers and agents working in this repository who run the script or its test from a shell. |
| What | Two new files: `scripts/count.sh` (prints its argument count) and `scripts/count.test.sh` (tests it). |
| When | Whenever a caller needs the argument count; the test runs by hand (`sh scripts/count.test.sh`). CI does not run it. |
| Where | `scripts/` at the repository root (a new directory). |
| Why | Requested by source bead `gct-91p`; it follows the local `scripts/<name>.sh` plus `scripts/<name>.test.sh` pattern set by `_bmad-output/stories/1-1-greet-script.md`. |
| Which | Approach A (`$#` with `printf`) from the design; approaches B (loop counter) and C (`echo $#`) were rejected. |
| How | `count.sh` is `#!/bin/sh`, one English comment line, then `printf '%s\n' "$#"`. The test finds `count.sh` relative to its own path, runs it through `sh`, and compares stdout and exit status. |

## User Stories

- US-1: As a shell user, I want `scripts/count.sh` to print how many
  arguments I passed, so that I can get the count without writing shell code.
- US-2: As a developer, I want `scripts/count.test.sh` to check the script's
  behavior and fail loudly, so that I can confirm the script works after a
  change.

## Technical Stories

- TS-1: As a maintainer, I want both scripts to be POSIX sh (`#!/bin/sh`, no
  bash-only syntax) and committed with the executable bit, so that they run
  under `dash` and other POSIX shells.
- TS-2: As a maintainer, I want the change limited to the two new files, so
  that the PR matches the source bead's "Nothing else changes".
- TS-3: As a maintainer, I want code comments in English, so that the scripts
  follow `.claude/rules/shared/code-comments.md`.

## Behavior Requirements

| ID | Requirement |
| --- | --- |
| REQ-001 | `scripts/count.sh` run with no arguments writes exactly `0` followed by a newline to stdout, writes nothing to stderr, and exits with status 0. |
| REQ-002 | `scripts/count.sh` run with N arguments (N ≥ 1) writes exactly the decimal value of N followed by a newline to stdout, writes nothing to stderr, and exits with status 0. Each argument counts as one, including an empty string, an argument containing spaces, and an argument starting with `-`. The script has no options: `-h`, `--help`, `-n`, and similar are plain arguments. It reads no stdin, no environment variables, and no files. |
| REQ-003 | `scripts/count.sh` and `scripts/count.test.sh` both start with `#!/bin/sh`, use no bash-only syntax (`[[ ]]`, arrays, `local`, `$'...'`, `function`, process substitution), and are tracked in git with mode `100755`. |
| REQ-004 | `scripts/count.test.sh` locates `count.sh` relative to its own path (via `dirname -- "$0"`), so it works from the repository root (`sh scripts/count.test.sh`) and from `scripts/` (`./count.test.sh`). It runs `count.sh` through `sh`, so the result does not depend on the executable bit. It checks both stdout and exit status for each case in Example Mapping, prints one `ok` or `FAIL` line per case, prints the expected and actual values on stderr for a failed case, runs every case even after a failure, and exits 1 if any case failed, else 0. |
| REQ-005 | No repository file other than `scripts/count.sh` and `scripts/count.test.sh` is added, changed, or deleted. Workflow artifacts under `docs/design/` written by this workflow are excepted. In particular, CI (`.github/workflows/ci.yml`), lefthook, and `README.md` do not change. No new dependency is introduced. |
| REQ-006 | All code comments in both scripts are written in English. |

Implementer choice (either meets the contract): `count.sh` may or may not
include `set -eu`. It has nothing that can fail or be unset, so the output
contract is the same both ways.

## Example Mapping

Rule: the output is the number of positional arguments (REQ-001, REQ-002).
Each example below is one case that `scripts/count.test.sh` must check
(REQ-004).

| Case | Invocation | Expected stdout | Expected exit status | Rule shown |
| --- | --- | --- | --- | --- |
| 1 | `sh scripts/count.sh` | `0` | 0 | No arguments prints `0` |
| 2 | `sh scripts/count.sh a` | `1` | 0 | One argument |
| 3 | `sh scripts/count.sh a b c` | `3` | 0 | Several arguments |
| 4 | `sh scripts/count.sh 'a b'` | `1` | 0 | Spaces do not split an argument |
| 5 | `sh scripts/count.sh ''` | `1` | 0 | An empty string is an argument |
| 6 | `sh scripts/count.sh -n` | `1` | 0 | An option-like argument is just an argument |

Note: command substitution strips the trailing newline, so the test compares
the value only. The trailing newline is part of the output contract
(REQ-001, REQ-002) and is checked once during verification (see Acceptance
Criteria AC-2), not in the test script.

## Acceptance Criteria

| AC | Criterion | Verification | Covers |
| --- | --- | --- | --- |
| AC-1 | `sh scripts/count.test.sh` from the repository root exits 0 and prints `ok` for all six cases. `cd scripts && ./count.test.sh` gives the same result. | Run both commands. | REQ-001, REQ-002, REQ-004 |
| AC-2 | `sh scripts/count.sh a b \| od -c` shows `2` followed by `\n` and nothing else; `sh scripts/count.sh a 2>&1 >/dev/null` prints nothing (no stderr). | Run both commands. | REQ-001, REQ-002 |
| AC-3 | `dash scripts/count.test.sh` exits 0 (POSIX conformance in practice). | Run the command. | REQ-003, REQ-004 |
| AC-4 | `git ls-files -s scripts/` lists both files with mode `100755`; the first line of each file is `#!/bin/sh`; neither file uses the bash-only syntax listed in REQ-003. | Run the command and read both files. | REQ-003 |
| AC-5 | When a case is broken on purpose (for example, by temporarily changing an expected value in the test), `sh scripts/count.test.sh` prints `FAIL` for that case, still runs the remaining cases, and exits 1. The temporary change is reverted afterward. | Manual check during implementation. | REQ-004 |
| AC-6 | `git diff --stat <base>` shows only `scripts/count.sh` and `scripts/count.test.sh`, apart from workflow artifacts under `docs/design/`. | Run the command. | REQ-005 |
| AC-7 | `npx markdownlint-cli2 "**/*.md"` still passes (CI's only check). | Run the command. | REQ-005 |
| AC-8 | Every comment in both scripts is in English. | Read both files. | REQ-006 |

Coverage:

| ID | Status | Acceptance criteria |
| --- | --- | --- |
| REQ-001 | covered | AC-1, AC-2 |
| REQ-002 | covered | AC-1, AC-2 |
| REQ-003 | covered | AC-3, AC-4 |
| REQ-004 | covered | AC-1, AC-3, AC-5 |
| REQ-005 | covered | AC-6, AC-7 |
| REQ-006 | covered | AC-8 |

Testing expectations: follow test-driven development. Write
`scripts/count.test.sh` first, see it fail (no `count.sh` yet), then add
`scripts/count.sh` and see all six cases pass. `shellcheck` is not installed
in this environment, so it is not a required check.

## Out Of Scope

- Counting anything other than positional arguments (lines, words, files,
  stdin).
- Options or flags (`-h`, `--help`, `--version`) and usage text.
- Running the test in CI or lefthook. CI runs only markdownlint today; adding
  shell tests to CI changes files outside this bead. This was proposed to the
  mayor as a tech-debt item for the `gct` rig during brainstorming.
- A test framework or shared test helpers.
- Changes to `README.md`, `.github/`, lefthook, or any existing file.

## Open Questions

None. The source bead and repository conventions decide every point, and the
approved design has no unresolved questions.

Risks (accepted, no action needed in this plan):

- The test is not run by CI, so a later change could break `count.sh`
  without a failing check. Mitigation is the out-of-scope tech-debt proposal
  above.
- The executable bit is checked only by AC-4 during verification, not by the
  test script, because the test runs `count.sh` through `sh` on purpose.
