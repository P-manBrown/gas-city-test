---
schema: gc.build.requirements.v1
workflow:
  id: gct-42a
  formula: superpowers-build
methodology:
  pack: superpowers
  name: superpowers-brainstorming
producer:
  formula: superpowers-brainstorming
  stage: write-requirements-spec
  attempt: 2
status: approved
trace:
  upstream:
    - path: docs/design/specs/greet-uppercase-option/brainstorming/design.md
      hash: sha256:2b1fa8ab76650a5607acdb82d1bce723df9be157a064789fc79923f93afc6513
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007]
    - path: beads/gct-969
      hash: bead:gct-969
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

# Requirements: greet-uppercase-option

- Target bead: `gct-969`
- Approved design: `docs/design/specs/greet-uppercase-option/brainstorming/design.md`
  (approved autonomously by gate bead `gct-1di`; see
  `docs/design/specs/greet-uppercase-option/brainstorming/approval-summary.md`)
- Base branch: `feat/greet-script` (commit `0bd8d39`), which is not merged
  yet. This work is stacked on it.
- Attempt 2 (iteration 2): keeps the REQ-006 and TS-2 fix from the attempt-1
  feedback pass (`brainstorming/spec-apply-attempt-1.md`), and states in
  REQ-005 that the new cases go before the summary `if` block.
- Spec mirror: none. This file already lives in the repository under the
  project's design-spec directory, so no copy is made under
  `docs/superpowers/specs/`.

## Problem Statement

`scripts/greet.sh` (added on `feat/greet-script`) prints `Hello, <name>!` for
its first argument, or `Hello, world!` when no name is given. Bead `gct-969`
asks for a `-u` option that prints the greeting in upper case, with matching
cases added to `scripts/greet.test.sh`. The change must keep every approved
greet-script behavior (greet-script REQ-003 and REQ-004, test cases 1-6) for
all invocations where the first argument is not exactly `-u`.

## W6H

| Question | Answer |
|----------|--------|
| Who | Developers and Gas City agents who run or test `scripts/greet.sh` |
| What | `greet.sh` accepts an optional `-u` as its first argument and then prints the whole greeting line in upper case. `greet.test.sh` gains cases 7-14 |
| When | Whenever someone runs either script by hand. CI does not run the shell test (already tracked as tech debt by the greet-script workflow) |
| Where | `scripts/greet.sh` and `scripts/greet.test.sh` at the repository root, run under `/bin/sh` (`dash` in the devcontainer) |
| Why | Bead `gct-969` requests it |
| Which | Approach A from the design: recognize `-u` only as the exact first argument with `case`, `shift` it off, and pipe the unchanged `printf` output through `tr '[:lower:]' '[:upper:]'`. `getopts` (approach B) and shell-only case conversion (approach C) were rejected |
| How | `case ${1-} in -u) upper=1; shift ;; esac`, then `printf 'Hello, %s!\n' "${1:-world}"`, piped through `tr '[:lower:]' '[:upper:]'` in upper-case mode. Tests are added first and must fail before the implementation |

## User Stories

- US-1: As a user, I run `scripts/greet.sh -u Alice` and see `HELLO, ALICE!`.
- US-2: As a user, I run `scripts/greet.sh -u` and see `HELLO, WORLD!`.
- US-3: As a user who never passes `-u`, I see exactly the same output as
  before this change, including for names that start with `-`.

## Technical Stories

- TS-1: As a maintainer, I can rely on `-u` being recognized only when it is
  exactly the first argument, so the greet-script rule "a leading `-` in a
  name prints literally" still holds for every other first argument.
- TS-2: As a maintainer, I can rely on both files still running under `dash`
  with no bashisms, and on the change adding no external command other than
  `tr`.
- TS-3: As a maintainer, I can run `sh scripts/greet.test.sh` and have it
  fail if the upper-casing is removed or if any pre-existing behavior changes.

## Behavior Requirements

| ID | Requirement |
|----|-------------|
| REQ-001 | `scripts/greet.sh` keeps `#!/bin/sh` as its first line and mode 100755. Its English header comment documents the usage `greet.sh [-u] [NAME]`, says that `-u` prints the greeting in upper case, and says that `-u` must be the first argument |
| REQ-002 | When the first argument is exactly `-u`, it is removed and the greeting is built from the remaining arguments by the existing rules (greet-script REQ-003/REQ-004: the next argument is the name, an empty or missing name means `world`, further arguments are ignored, the name goes to `printf` as an argument and never as the format string). The whole line, fixed text and name, is then upper-cased with `tr '[:lower:]' '[:upper:]'` and written to stdout followed by exactly one newline. Examples 7-11 and 14 |
| REQ-003 | In upper-case mode, only letters change case. All other characters, including `-`, `%`, `\`, and spaces, are printed literally. Only ASCII letters are guaranteed to be upper-cased: `tr` works on single bytes, so `greet.sh -u émile` prints `HELLO, éMILE!`. This limitation is accepted. It is recorded in this spec and not required in the script comment. The exit status in upper-case mode is the pipeline's (`tr`'s), which is 0. The script has no failure path |
| REQ-004 | `-u` is an option only when it is exactly the first argument (lower case, no other characters). In every other case the output is unchanged from the base branch: `greet.sh Alice -u` prints `Hello, Alice!`, `greet.sh -U` prints `Hello, -U!`, and any other `-`-prefixed first argument is a name. Examples 1-6, 12, and 13 |
| REQ-005 | `scripts/greet.test.sh` keeps its `check` helper and its six existing `check` lines unchanged, and adds one `check` call for each of Examples 7-14, in that order, after the six existing `check` lines and before the blank line and the summary `if` block. Case 14's argument and expected output are written in single quotes so `%` and `\` stay literal. `sh scripts/greet.test.sh` reports 14 passing cases and exits 0, and it exits non-zero if the upper-casing is removed from `greet.sh` |
| REQ-006 | Both files stay POSIX sh with no bashisms (`[[ ]]`, arrays, `local`, `echo -e`, `$'...'`, `${var^^}`, and similar), run correctly under `dash`, and keep mode 100755. `greet.sh` uses no external command other than `tr`. The change adds no external command to either file (`greet.test.sh` keeps its existing `dirname` call and its `sh` calls to run `greet.sh`) |
| REQ-007 | Every code comment in both files is written in English (project rule `code-comments.md`) |

## Example Mapping

Rule A: without `-u` as the exact first argument, behavior is unchanged
(cases 1-6 are the existing greet-script cases).

Rule B: with `-u` as the first argument, the remaining arguments follow the
existing name rules and the whole line is upper-cased.

| # | Invocation (as written in a shell) | Expected stdout | Exit | Rule |
|---|------------------------------------|-----------------|------|------|
| 1 | `sh scripts/greet.sh` | `Hello, world!` | 0 | A |
| 2 | `sh scripts/greet.sh Alice` | `Hello, Alice!` | 0 | A |
| 3 | `sh scripts/greet.sh "Ada Lovelace"` | `Hello, Ada Lovelace!` | 0 | A |
| 4 | `sh scripts/greet.sh Ada Bob` | `Hello, Ada!` | 0 | A |
| 5 | `sh scripts/greet.sh ""` | `Hello, world!` | 0 | A |
| 6 | `sh scripts/greet.sh '-n%s\t'` | `Hello, -n%s\t!` | 0 | A |
| 7 | `sh scripts/greet.sh -u` | `HELLO, WORLD!` | 0 | B |
| 8 | `sh scripts/greet.sh -u Alice` | `HELLO, ALICE!` | 0 | B |
| 9 | `sh scripts/greet.sh -u "Ada Lovelace"` | `HELLO, ADA LOVELACE!` | 0 | B |
| 10 | `sh scripts/greet.sh -u ""` | `HELLO, WORLD!` | 0 | B |
| 11 | `sh scripts/greet.sh -u Ada Bob` | `HELLO, ADA!` | 0 | B |
| 12 | `sh scripts/greet.sh Alice -u` | `Hello, Alice!` | 0 | A |
| 13 | `sh scripts/greet.sh -U` | `Hello, -U!` | 0 | A |
| 14 | `sh scripts/greet.sh -u '-n%s\t'` | `HELLO, -N%S\T!` | 0 | B |

In rows 6 and 14, `\t` is a backslash and a letter as two literal characters,
not a tab. Every row is followed by exactly one newline on stdout. The test
compares output captured by command substitution, which strips that newline;
this is acceptable because the output is always one line.

Further decided cases that are not test cases: `greet.sh -u -u` prints
`HELLO, -U!` (the second `-u` is the name), and `greet.sh -u émile` prints
`HELLO, éMILE!` (REQ-003).

## Acceptance Criteria

| ID | Status | Acceptance check |
|----|--------|------------------|
| REQ-001 | covered | `head -n 1 scripts/greet.sh` prints `#!/bin/sh`, `git ls-files -s scripts/greet.sh` shows mode `100755`, and the header comment shows `greet.sh [-u] [NAME]` and states that `-u` upper-cases the greeting and must be the first argument |
| REQ-002 | covered | Examples 7-11 and 14 pass. `sh scripts/greet.sh -u \| od -c` shows `HELLO, WORLD!\n` with exactly one trailing newline |
| REQ-003 | covered | Example 14 passes (only letters change). `sh scripts/greet.sh -u Alice; echo $?` prints `0` |
| REQ-004 | covered | Examples 1-6, 12, and 13 pass, and the six existing `check` lines are unedited (see REQ-005) |
| REQ-005 | covered | `git diff feat/greet-script -- scripts/greet.test.sh` shows only added lines, placed after the six existing `check` lines and before the summary `if` block; nothing is removed or edited (the summary line already counts cases with `$total`). The file has exactly one `check` call for each of Examples 1-14, with 7-14 after 1-6 in order. `sh scripts/greet.test.sh` exits 0 and prints 14 `ok -` lines plus a summary. Temporarily removing the `tr` pipe from `greet.sh` makes it print `not ok -` lines and exit non-zero (revert afterwards) |
| REQ-006 | covered | Both files pass the checks above under `dash` (`/bin/sh`). `git ls-files -s scripts/` shows mode `100755` for both. Review shows no bashisms, no external command in `greet.sh` other than `tr`, and no new external command in `greet.test.sh` (its existing `dirname` line stays unedited, see REQ-005). `shellcheck -s sh` reports nothing if it is available; it is optional, not a gate, because it is not installed here |
| REQ-007 | covered | Review both files: every comment is in English |

Testing expectations: test first. The implementation lane adds cases 7-14 to
`scripts/greet.test.sh`, runs `sh scripts/greet.test.sh` on the unchanged
`greet.sh`, and sees cases 7-11 and 14 fail while cases 12 and 13 already
pass (they pin behavior that must not change). It then implements `-u` and
sees all 14 cases pass. Markdown files touched by the change must pass the
repository's markdownlint CI check.

Risks:

- The exact first argument `-u` can no longer be used as a name. This is an
  accepted tradeoff against greet-script REQ-003, required by the target and
  pinned by Examples 7, 12, and 13.
- Non-ASCII letters are not upper-cased (REQ-003). Accepted; tests use ASCII
  names only.
- The shell test is not run by CI, so a later change could break it unnoticed.
  This is already tracked as tech debt by the greet-script workflow.
- Command substitution hides trailing-newline differences. REQ-002's `od -c`
  check covers the newline by hand.

## Out Of Scope

- General option parsing (`getopts`), combined flags, `--`, `--help`, or an
  error message for unknown options.
- A long form such as `--upper`, or a `-U` alias.
- Correct upper-casing of non-ASCII letters.
- Adding a CI job for the shell test (already proposed as tech debt).
- Changing the greeting text or any behavior without `-u` as the first
  argument.

## Open Questions

None blocking. Three decisions were made autonomously and may be reversed by
a reviewer:

- `-u` is recognized only as the exact first argument (REQ-004). Reversing
  this means switching to `getopts`, which changes Example 6 and greet-script
  REQ-003.
- The whole greeting line is upper-cased, not only the name (REQ-002).
- Non-ASCII letters are not upper-cased (REQ-003).
