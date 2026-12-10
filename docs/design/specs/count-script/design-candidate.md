---
kind: design-candidate
target: count-script
root_bead: gct-wbr
source_bead: gct-91p
brainstorm_bead: gct-7jd
iteration: 1
approval_mode: autonomous
approval_status: approved (autonomous; see approval.md, bead gct-535)
---

# Design candidate: count-script

## Requested outcome

From input bead `gct-91p` ("Add scripts/count.sh"):

> Add a POSIX sh script scripts/count.sh that prints the number of its
> arguments (0 without any), with a POSIX sh test scripts/count.test.sh.
> Nothing else changes.

## Brainstorming checklist state

| # | Item | State | Notes |
| --- | --- | --- | --- |
| 1 | Project context inspected | done | See "Project context" below |
| 2 | Visual Companion decision | done: not offered | No visual questions; the work is a CLI script and its test |
| 3 | Clarifying questions | done: none required | The bead text and repo conventions decide every point; see "Autonomous approval basis" |
| 4 | Two or three approaches with tradeoffs | done | See "Approaches" |
| 5 | Recommended design in sections | done | See "Design" |

## Project context

- The repository is a test fixture for the Gas City PR flow (`README.md`). It
  has no `scripts/` directory and no existing shell code outside
  `.claude/skills/plan-completion/scripts/` (a synced shared file, not to be
  edited).
- A sibling story, `_bmad-output/stories/1-1-greet-script.md`, sets the local
  pattern for this kind of task: `scripts/<name>.sh` plus
  `scripts/<name>.test.sh`, POSIX sh only (`#!/bin/sh`, no bash features), the
  test exits non-zero when a case fails, and nothing else in the repository
  changes.
- CI (`.github/workflows/ci.yml`) runs only markdownlint on `**/*.md`. It does
  not run shell tests. The bead says "Nothing else changes", so CI stays as is.
- `.claude/rules/shared/code-comments.md`: code comments are written in
  English.
- `.claude/rules/shared/scripts-authoring.md` covers hook and skill scripts,
  not `scripts/`; still, its spirit applies: use only tools that are surely
  present. `/bin/sh` (dash in the devcontainer image) is present. `shellcheck`
  is not installed in the environment, so it cannot be a required check.

## Constraints

- POSIX sh only: `#!/bin/sh`, no bash-only syntax (`[[ ]]`, arrays, `local`,
  `$'...'`, `function`, process substitution).
- Exactly two new files: `scripts/count.sh` and `scripts/count.test.sh`. Both
  are committed with the executable bit set.
- No new dependencies, no CI or lefthook changes, no README changes.
- Comments in English.

## Non-goals

- Counting anything other than positional arguments (lines, words, files,
  stdin).
- Options or flags (`-h`, `--help`, `--version`). Any argument, including one
  that starts with `-`, is just an argument to count.
- Wiring the test into CI or lefthook (see "Follow-up outside scope").
- A test framework or shared test helpers.

## Approaches

### A. `$#` with `printf` (recommended)

`count.sh` is a single statement: `printf '%s\n' "$#"`.

- Pros: smallest possible code; `$#` is the POSIX definition of "number of
  positional arguments", so empty-string arguments and arguments with spaces
  or glob characters are counted correctly with no extra logic; `printf` gives
  portable output (unlike `echo`).
- Cons: none relevant to the requested outcome.

### B. Loop over `"$@"` with a counter

`n=0; for _ in "$@"; do n=$((n + 1)); done; printf '%s\n' "$n"`.

- Pros: makes the counting explicit.
- Cons: more code for the same result as `$#`; more room for mistakes (for
  example, writing `$@` unquoted would split arguments with spaces).

### C. `echo $#`

- Pros: shortest to type.
- Cons: the repository prefers predictable output; `printf` is the portable
  choice in POSIX sh and costs nothing extra. Behavior is equal for a plain
  integer, so this is only a style point, but it would set a weaker pattern.

**Recommendation:** A. It meets the requirement exactly, it is portable, and it
leaves nothing to get wrong.

## Design

### Section 1: `scripts/count.sh`

- Shebang `#!/bin/sh`, then a one-line English comment stating the purpose,
  then `printf '%s\n' "$#"`.
- Output contract: exactly one line on stdout containing the decimal argument
  count, followed by a newline. Nothing on stderr. Exit status 0.
- Reads no stdin, no environment variables, no files.
- `set -eu` is not needed (there is nothing that can fail or be unset), but
  adding it is harmless; the implementer may add it for consistency with
  other scripts.

### Section 2: `scripts/count.test.sh`

- Shebang `#!/bin/sh`, POSIX sh only.
- Locates `count.sh` relative to its own path (`dirname -- "$0"`), so it works
  from any working directory: `sh scripts/count.test.sh` from the repo root
  and `./count.test.sh` from `scripts/` both work.
- Runs `count.sh` through `sh` (so the test does not depend on the executable
  bit) and compares captured stdout with the expected value. It also checks
  the exit status is 0.
- Cases (each one is a separate check with its own failure message on stderr):
  1. No arguments → `0`.
  2. One argument `a` → `1`.
  3. Three arguments `a b c` → `3`.
  4. One argument containing a space, `'a b'` → `1`.
  5. One empty-string argument `''` → `1`.
  6. An argument that looks like an option, `-n` → `1`.
- Runs every case even after a failure, prints `ok`/`FAIL` lines per case, and
  exits 1 if any case failed, else 0.
- Note: command substitution strips the trailing newline, so the test checks
  the value, not the newline; the newline is part of the documented contract
  of `count.sh` but is not tested separately (YAGNI).

### Section 3: Data flow and error handling

- Data flow: arguments → `$#` → stdout. There is no error path in
  `count.sh`; any input is valid.
- In the test, a mismatch or non-zero exit status from `count.sh` is reported
  as a failed case with expected and actual values on stderr.

### Section 4: Verification

- `sh scripts/count.test.sh` exits 0 and reports all cases as `ok`.
- `dash scripts/count.test.sh` also passes (checks POSIX conformance in
  practice, since `sh` is dash in the devcontainer image).
- `git diff --stat` against the base shows only the two new files (design
  artifacts under `docs/design/` written by this workflow are excluded from
  this check).
- `npx markdownlint-cli2 "**/*.md"` still passes (CI's only check).

## Acceptance criteria

1. `scripts/count.sh` with no arguments prints `0` and exits 0.
2. `scripts/count.sh` with N arguments prints `N` and exits 0, counting
   empty-string arguments, arguments with spaces, and option-like arguments
   each as one.
3. Both scripts use `#!/bin/sh`, contain no bash-only syntax, and have the
   executable bit set in git.
4. `scripts/count.test.sh` checks the cases in Section 2, exits 0 when all
   pass, and exits non-zero when any fails.
5. No other repository files change (workflow design artifacts excepted).
6. Code comments are in English.

## Unresolved questions

None. No human answer is required.

## Autonomous approval basis

Approval mode is `autonomous` (`gc.var.brainstorming_approval_mode`). The
outcome is fully determined by the target and context, so no answers were
invented:

- "Number of its arguments" is, by definition in POSIX sh, `$#`; the bead
  fixes the zero case (`0`).
- File names, language (POSIX sh), and scope ("Nothing else changes") come
  directly from the bead.
- Test style (separate `*.test.sh`, non-zero exit on failure) follows the
  sibling story `1-1-greet-script.md`.
- Choices the bead leaves open (`printf` over `echo`, path-relative lookup in
  the test, the exact edge cases) are conventional defaults that do not change
  the requested behavior.

## Follow-up outside scope

- CI does not run shell tests, so `scripts/count.test.sh` will not be checked
  on PRs. Changing CI is outside this bead ("Nothing else changes"). Proposed
  to the mayor as a tech-debt item for the `gct` rig.
