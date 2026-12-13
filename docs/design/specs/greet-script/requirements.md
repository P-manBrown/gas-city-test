---
schema: gc.build.requirements.v1
workflow:
  id: gct-l0p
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
    - path: docs/design/specs/greet-script/brainstorming/design.md
      hash: sha256:5ec6f2d9772f5665d5c008b3a7cc242ceaeba8f2fb60408d39868c80af360ddd
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: beads/gct-cav
      hash: bead:gct-cav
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

- Workflow root: `gct-l0p` (`superpowers-build`), rig `gct`
- Target bead: `gct-cav` (input convoy `gct-729`)
- Approved design candidate: `docs/design/specs/greet-script/brainstorming/design.md` (approved autonomously by `gct-15x`; see `brainstorming/approval-summary.md`)
- Design-doc mirror: none. The artifact root already lives in the target repository under `docs/design/specs/greet-script/`, which is the repository's own spec location, so this file and `brainstorming/design.md` serve as the durable design doc. No copy is made under `docs/superpowers/specs/`, and this lane makes no commit.

## Problem Statement

The repository has no `scripts/` directory and no greeting script. Task `gct-cav` asks for:

> Add a POSIX sh script `scripts/greet.sh` that prints "Hello, <name>!" for its
> first argument, or "Hello, world!" when run without an argument. Add a POSIX
> sh test `scripts/greet.test.sh` that covers both cases.

This build delivers that script and its test as two new files. It adds no dependencies and changes no CI configuration. Later work, such as the `-u` upper-case option in `gct-1c4`, extends these files.

## W6H

| Question | Answer |
| --- | --- |
| Who | Developers and agents working in this repository. Follow-up bead `gct-1c4` extends the script next. |
| What | `scripts/greet.sh` prints a greeting. `scripts/greet.test.sh` verifies it. |
| When | During this `superpowers-build` run (root `gct-l0p`), before `gct-1c4`, which depends on it. |
| Where | New `scripts/` directory at the repository root. Both scripts run under `/bin/sh`, which is dash in the dev container (`javascript-node:1-22-bookworm`). |
| Why | To fulfil `gct-cav` and give `gct-1c4` a tested base to extend. |
| Which | Approach A from the design: one line of logic in the script, plus a self-contained POSIX test with a `check` helper. Approaches B (bats/shunit2) and C (table-driven heredoc) were rejected. |
| How | `name=${1:-world}` then `printf 'Hello, %s!\n' "$name"`. The test runs `sh "$script_dir/greet.sh" ...` with command substitution and compares the result to expected strings. |

## User Stories

- As a developer, I run `scripts/greet.sh Alice` and get `Hello, Alice!`.
- As a developer, I run `scripts/greet.sh` with no argument and get `Hello, world!`.
- As a developer, I run `scripts/greet.test.sh` from any directory, and I can see from per-case `ok`/`FAIL` lines and the exit status whether the script behaves correctly.

## Technical Stories

- As the implementer of `gct-1c4`, I can add new cases to `scripts/greet.test.sh` by adding more `check` calls, without restructuring the file.
- As a maintainer, I can run both files under dash (strict POSIX `sh`) without bash, any test framework, or any tool the environment does not install explicitly.
- As a reviewer, I find the test idiom familiar because it mirrors the existing `check <name> <expected> <actual>` helper in `.claude/skills/plan-completion/scripts/tests/`.

## Behavior Requirements

| ID | Requirement | Status |
| --- | --- | --- |
| REQ-001 | `scripts/greet.sh <name>` writes exactly `Hello, <name>!` and one newline to stdout and exits 0. The name is printed verbatim through `printf '%s'`, including spaces, backslashes, and a leading `-`. Only the first argument is used. Extra arguments are ignored. | covered |
| REQ-002 | `scripts/greet.sh` with no arguments writes exactly `Hello, world!` and one newline to stdout and exits 0. | covered |
| REQ-003 | `scripts/greet.sh ""` (an empty first argument) is treated as missing. It writes `Hello, world!` and one newline and exits 0. | covered |
| REQ-004 | `scripts/greet.sh` is executable, starts with `#!/bin/sh`, and uses only POSIX sh constructs and utilities: no `[[ ]]`, arrays, `local`, `BASH_SOURCE`, or `echo` for output. It writes nothing to stderr and has no failure exit path. | covered |
| REQ-005 | `scripts/greet.test.sh` is executable, starts with `#!/bin/sh`, uses `set -u`, and contains only POSIX sh. It defines a `check <name> <expected> <actual>` helper that prints `ok   <name>` on a match. On a mismatch it prints `FAIL <name>` followed by `expected:` and `actual:` lines and counts the failure. It runs at least these cases: with name (`Alice`), without argument, empty argument, and name with spaces (`Ada Lovelace`). | covered |
| REQ-006 | `scripts/greet.test.sh` exits 0 when every case passes, and exits non-zero (1) when any case fails. A missing or broken `greet.sh` produces FAIL lines and a non-zero exit, not a silent pass. | covered |
| REQ-007 | `scripts/greet.test.sh` finds `greet.sh` relative to its own location, using `CDPATH= cd -- "$(dirname -- "$0")" && pwd`. It runs the script as `sh "$script_dir/greet.sh" ...`, so it passes from any working directory, whether invoked as `./scripts/greet.test.sh` or as `sh scripts/greet.test.sh`, and does not depend on `greet.sh`'s exec bit. | covered |
| REQ-008 | All code comments in both files are in English (`.claude/rules/shared/code-comments.md`). | covered |

## Example Mapping

| Rule | Example invocation | Expected stdout | Expected exit |
| --- | --- | --- | --- |
| A name is greeted verbatim (REQ-001) | `scripts/greet.sh Alice` | `Hello, Alice!` | 0 |
| A name with spaces is kept intact (REQ-001) | `scripts/greet.sh "Ada Lovelace"` | `Hello, Ada Lovelace!` | 0 |
| Extra arguments are ignored (REQ-001) | `scripts/greet.sh Alice Bob` | `Hello, Alice!` | 0 |
| No argument greets the world (REQ-002) | `scripts/greet.sh` | `Hello, world!` | 0 |
| An empty argument counts as missing (REQ-003) | `scripts/greet.sh ""` | `Hello, world!` | 0 |
| The test passes against a correct script (REQ-006) | `sh scripts/greet.test.sh` | four `ok   ...` lines | 0 |
| The test fails when output is wrong (REQ-006) | `sh scripts/greet.test.sh` after temporarily changing `Hello` to `Hi` in `greet.sh` | `FAIL ...` lines with `expected:`/`actual:` | 1 |
| The test is cwd-independent (REQ-007) | `cd /tmp && sh /path/to/repo/scripts/greet.test.sh` | four `ok   ...` lines | 0 |

The "extra arguments" example documents REQ-001 behavior. The test suite does not have to include it as a case.

## Acceptance Criteria

1. (REQ-004) `scripts/greet.sh` exists, has the exec bit set (`test -x`), its first line is `#!/bin/sh`, and `sh -n scripts/greet.sh` succeeds under dash.
2. (REQ-001) `scripts/greet.sh Alice` prints exactly `Hello, Alice!\n` and exits 0. `scripts/greet.sh "Ada Lovelace"` prints exactly `Hello, Ada Lovelace!\n`.
3. (REQ-002) `scripts/greet.sh` prints exactly `Hello, world!\n` and exits 0.
4. (REQ-003) `scripts/greet.sh ""` prints exactly `Hello, world!\n` and exits 0.
5. (REQ-005) `scripts/greet.test.sh` exists, has the exec bit set, its first line is `#!/bin/sh`, `sh -n` succeeds, and it contains the four cases listed in REQ-005, each reported through `check`.
6. (REQ-006) `sh scripts/greet.test.sh` exits 0 against the correct script. During TDD, the test is observed to exit non-zero in two situations: before `greet.sh` exists, and when the script's output is deliberately wrong.
7. (REQ-007) Both `./scripts/greet.test.sh` from the repository root and `sh <repo>/scripts/greet.test.sh` from another directory, such as `/tmp`, exit 0.
8. (REQ-008) Every comment in both files is in English.
9. The diff touches only `scripts/greet.sh` and `scripts/greet.test.sh`, apart from workflow artifacts under `docs/design/`. No CI, lefthook, devcontainer, or dependency changes.

### Testing expectations

- TDD order: write `scripts/greet.test.sh` first, run it, and confirm it fails because `greet.sh` is missing. Then add `scripts/greet.sh` and confirm all cases pass.
- Run the syntax check `sh -n` (dash) on both files.
- Run the suite from the repository root and from a different working directory.
- ShellCheck is not installed as a command, so it is not required. If a reviewer runs it, the files should be clean under `--shell=sh`.

### Risks

- **Empty-argument interpretation (REQ-003)** goes beyond the literal target text. Mitigation: a test case pins it and the logic is one line (`${1:-world}`), so it is cheap to reverse if a reviewer disagrees.
- **Shell differences:** a developer whose `sh` is bash could miss a bashism. Mitigation: the dev container's `/bin/sh` is dash, and `sh -n` plus running the test there are part of verification.
- **No CI coverage:** CI runs only markdownlint, so a regression in `greet.sh` would not be caught automatically. This is accepted for this scope. Wiring the test into CI is proposed to mayor separately (see Out Of Scope).

## Out Of Scope

- The `-u` upper-case option. It is tracked as `gct-1c4`, which depends on this build.
- Option parsing, `--help`, localization, and greeting multiple names.
- Running `scripts/greet.test.sh` in CI (`.github/workflows/ci.yml`) or lefthook. Per City rule 2, this goes to mayor as a separate proposal for rig `gct`, to be recorded with `tech-debt-tracker`.
- A generic test runner like plan-completion's `run.sh`, and any shell test framework (bats-core, shunit2).
- Mirroring this spec under `docs/superpowers/specs/`.

## Open Questions

None. The only interpretive choice, empty argument → `world` (REQ-003), was decided in the approved design and is pinned by a test case.
