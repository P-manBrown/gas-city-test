---
artifact: brainstorming-design-candidate
target: greet-script
requirements_input: _bmad-output/stories/1-1-greet-script.md
approval_mode: autonomous
approval_status: approved (autonomous; see approval.md, bead gct-70k)
iteration: 1
attempt: 1
---

# Design candidate: greet-script (story 1-1)

## Checklist state (Superpowers items 1-5)

| # | Item | State | Notes |
| - | ---- | ----- | ----- |
| 1 | Project context inspected | done | Story 1-1, README, `.devcontainer.json`, `.github/workflows/ci.yml`, `.markdownlint-cli2.jsonc`, `.claude/rules/shared/*`, git log (2 seed commits, no `scripts/` dir yet) |
| 2 | Visual companion decision | done: not offered | CLI-only shell script; no mockups, layouts, or diagrams are needed |
| 3 | Clarifying questions | done: none required | The story fixes the interface, output text, exit codes, file paths, and shell dialect. The remaining small choices are settled below as explicit design decisions |
| 4 | Approaches with tradeoffs | done | See "Approaches" (A recommended) |
| 5 | Design presented in sections | done | See "Design" |

## Requested outcome

A POSIX `sh` script `scripts/greet.sh` that prints a greeting, plus a POSIX
`sh` test `scripts/greet.test.sh` that checks it. The purpose is a one-line
check that the toolchain works.

## Constraints

- POSIX `sh` only: `#!/bin/sh` shebang, no bash features (no `[[ ]]`, arrays,
  `local`, `$'..'`, `echo -e`, `pipefail`).
- Only two files are added: `scripts/greet.sh` and `scripts/greet.test.sh`.
  Nothing else in the repository changes (story Dev Notes).
- Code comments are in English (`.claude/rules/shared/code-comments.md`).
- Use only commands that a base POSIX environment provides. `shellcheck` is
  not installed in the dev container (it is only a VS Code extension), so it
  is not a required gate.

## Non-goals

- Adding the test to CI (`.github/workflows/ci.yml`) or lefthook. The story
  says nothing else changes. Recorded as a follow-up proposal (see
  "Follow-ups").
- Handling more than one argument (names with spaces must be quoted by the
  caller as one argument; extra arguments are ignored).
- Options such as `--help`, localisation, or reading the name from stdin or
  environment variables.
- A shared test helper library or test framework.

## Approaches

### A. Parameter expansion + `printf`; self-contained test that runs the script directly (recommended)

- `greet.sh`: `name=${1:-world}` then `printf 'Hello, %s!\n' "$name"`.
- `greet.test.sh`: finds the script relative to its own location, runs
  `scripts/greet.sh` as an executable (so the executable bit that AC 1 relies
  on is checked too), compares stdout and exit status for both cases, and
  exits non-zero if any case fails.
- Tradeoffs: smallest code, fully portable (`printf` does not interpret
  backslashes or a leading `-n` in the name the way `echo` may). It needs the
  executable bit on `greet.sh` committed to git.

### B. Same script, test invokes it via `sh scripts/greet.sh`

- Tradeoffs: does not depend on the executable bit, but then the test no
  longer verifies the documented invocation `scripts/greet.sh <name>`
  (AC 1/2). A missing `chmod +x` would ship unnoticed.

### C. Test built on a separate assertion helper (e.g. `scripts/lib/assert.sh`)

- Tradeoffs: reusable for future scripts, but adds a third file, which
  breaks "nothing else changes", and is YAGNI for two assertions.

Recommendation: **A**. It meets every acceptance criterion with the fewest
moving parts and tests the real invocation path.

## Design

### Section 1: `scripts/greet.sh`

- Shebang `#!/bin/sh`; mode `100755` in git.
- Behaviour:
  - With a first argument `<name>`: prints `Hello, <name>!` followed by a
    newline to stdout, exits 0.
  - Without an argument: prints `Hello, world!` followed by a newline, exits 0.
  - Decision: an empty first argument (`greet.sh ""`) is treated like a
    missing one and prints `Hello, world!` (`${1:-world}`), so the output
    never becomes `Hello, !`.
  - Extra arguments after the first are ignored.
- Output is written with `printf 'Hello, %s!\n' "$name"` (the name is passed
  as data, never as a format string).
- No `set -u` concerns: `${1:-world}` is safe when `$1` is unset. `set -eu`
  may be used; it does not change behaviour.

### Section 2: `scripts/greet.test.sh`

- Shebang `#!/bin/sh`; mode `100755` in git.
- Locates the script under test with
  `script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)` and runs
  `"$script_dir/greet.sh"`, so it works from any current directory.
- A small `check` shell function per case: runs the script with the given
  arguments, captures stdout with `$(...)` and the exit status, and compares
  them to the expected values. On mismatch it prints a message to stderr with
  the case name, the expected and actual output, and the exit status, and
  increments a failure counter.
- Cases (minimum required by AC 3):
  1. `greet.sh Alice` → `Hello, Alice!`, status 0.
  2. `greet.sh` (no arguments) → `Hello, world!`, status 0.
- Exit status: 0 when all cases pass (prints a short `ok` summary), 1 when any
  case fails. All cases run even if an earlier one fails.

### Section 3: Error handling

- `greet.sh` has no error paths: every input is valid. It exits 0 unless
  `printf` itself fails (e.g. closed stdout), in which case the shell's
  non-zero status propagates.
- `greet.test.sh` treats a missing or non-executable `greet.sh` as a failure
  of both cases (the command fails with status 126/127 and no matching output),
  so the test exits non-zero.

### Section 4: Testing and verification

- Run `scripts/greet.test.sh` and expect exit status 0.
- Negative check during implementation (TDD red step): run the test before
  `greet.sh` exists, or with a wrong greeting, and confirm it exits non-zero.
- Portability check: run the test with `dash` as `/bin/sh` if available
  (`dash scripts/greet.test.sh`); bash-only syntax would fail there.
- Confirm `git ls-files -s scripts/` shows mode `100755` for both files.
- Confirm `git status` shows only the two new files (plus workflow
  artifacts under `docs/design/`).

## Acceptance criteria (design-level)

1. `scripts/greet.sh <name>` prints exactly `Hello, <name>!` + newline and
   exits 0. (Story AC 1)
2. `scripts/greet.sh` with no argument prints exactly `Hello, world!` +
   newline and exits 0. (Story AC 2)
3. `scripts/greet.test.sh` checks both cases, exits 0 when both pass, and
   exits non-zero when either fails. (Story AC 3)
4. Both files use `#!/bin/sh`, contain no bash-only syntax, and are committed
   as executable.
5. No other tracked repository file changes.

## Unresolved questions

None blocking. Decisions taken autonomously (revisit if the reviewer
disagrees):

- Empty-string argument → `Hello, world!` (not `Hello, !`).
- Extra arguments are ignored rather than rejected.
- The test runs `greet.sh` as an executable, not via `sh`.

## Follow-ups (out of scope)

- Per `.claude/rules/shared/lefthook-ci-placement.md`, tests belong in the
  required CI workflow. The story forbids other changes, so wiring
  `scripts/greet.test.sh` into `.github/workflows/ci.yml` is proposed to the
  mayor for recording with the `tech-debt-tracker` skill in rig `gct`.

## Approval status

- Status: **approved-autonomous** (design candidate; the design-approval lane
  owns the final verdict).
- Basis: approval mode is `autonomous` (`gc.var.brainstorming_approval_mode`).
  Story 1-1 fully specifies the interface, output strings, exit codes, file
  paths, and shell dialect; no human answer is needed. The open choices are
  minor, recorded above as explicit decisions, and do not conflict with any
  acceptance criterion.
