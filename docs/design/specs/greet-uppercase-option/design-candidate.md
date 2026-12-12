---
stage: brainstorming-design-candidate
target: gct-969
root_bead: gct-42a
lane_bead: gct-8le
attempt: 1
iteration: 1
approval_mode: autonomous
approval_status: approved
---
# Design candidate: greet-uppercase-option

## Requested outcome

Bead `gct-969`: "Add a -u option to scripts/greet.sh that prints the greeting
in upper case, with its cases added to scripts/greet.test.sh".

Base branch: `feat/greet-script` (commit `0bd8d39`). That branch adds
`scripts/greet.sh` and `scripts/greet.test.sh` and is not merged yet, so this
work is stacked on it.

## Checklist state (Superpowers items 1-5)

| # | Item | State | Notes |
|---|------|-------|-------|
| 1 | Project context inspected | done | See "Project context" |
| 2 | Visual companion decision | done: not offered | CLI option with text output; no visual questions are ahead |
| 3 | Clarifying questions | done: none required | The target text and the approved greet-script design decide the behavior. The remaining edge cases are decided below, each with an autonomous basis |
| 4 | Approaches with tradeoffs | done | See "Approaches"; recommendation A |
| 5 | Design presented in sections | done | See "Design" |

## Project context

- `scripts/greet.sh` on `feat/greet-script` is one line:
  `printf 'Hello, %s!\n' "${1:-world}"`. It has no option parsing. Its
  approved design (`docs/design/specs/greet-script/`) lists the `-u` option as
  a non-goal reserved for `gct-969`. It also says the script stays simple so
  `gct-969` can extend it.
- `scripts/greet.test.sh` has a `check DESCRIPTION EXPECTED [ARGS...]` helper
  and six cases. It runs `sh "$dir/greet.sh" "$@"`. A case fails if stdout
  differs or the exit status is not 0. New cases are added as `check` calls.
- Existing behavior this change must keep (approved requirements REQ-003 and
  REQ-004 of greet-script, test cases 1-6):
  - The first argument is the name. An empty first argument means `world`.
    Arguments after the first are ignored.
  - A name that starts with `-` prints literally. Test case 6 runs
    `greet.sh '-n%s\t'` and expects `Hello, -n%s\t!`.
- Environment: `/bin/sh` is `dash`. `tr` comes from coreutils, which is part
  of the devcontainer base image. `shellcheck` is not installed.
- CI runs only markdownlint. The shell test is not run by CI. That gap was
  already proposed to the mayor as tech debt by the greet-script workflow,
  so this design does not raise it again.
- Project rule `code-comments.md`: code comments are in English.

## Constraints

- Both files stay POSIX sh and run under `dash`. No bashisms.
- All six existing test cases keep passing unchanged. In particular, a first
  argument that starts with `-` but is not `-u` is still a name.
- The name still goes to `printf` as an argument, never as the format string.
- Only tools the environment provides: POSIX sh and coreutils (`tr`).
- Code comments are in English.

## Non-goals

- General option parsing (`getopts`), combined flags, `--`, `--help`, or a
  usage/error message for unknown options.
- A long form such as `--upper`, or a `-U` alias.
- Correct upper-casing of non-ASCII letters (see "Edge-case decisions").
- Adding a CI job for the shell test (already proposed as tech debt).
- Changing the greeting text, or any behavior without `-u`.

## Approaches

### A. Recognize `-u` only as the first argument and pipe through `tr` (recommended)

If `$1` is exactly `-u`, shift it off and send the normal greeting line
through `tr '[:lower:]' '[:upper:]'`. Any other first argument, including other
`-`-prefixed strings, is the name, as it is today.

- Pros: the six existing cases pass unchanged. It is a few lines in a
  `case` statement. `tr` with POSIX character classes is portable.
- Cons: `-u` is only recognized in the first position (`greet.sh Alice -u`
  greets `Alice` and ignores `-u`, following the existing "extra arguments
  are ignored" rule). Nobody can be greeted by the bare name `-u` without the
  option (`greet.sh -u` means the option).

### B. Parse options with `getopts`

- Pros: standard option handling, ready for more flags.
- Cons: `getopts` treats `-n%s\t` as unknown options, which breaks existing
  test case 6 and the approved REQ-003 ("a leading `-` prints literally").
  Users would need `--` for such names. It also needs an error path for
  unknown options, which the script does not have today. That is too much
  for one flag (YAGNI).

### C. Upper-case with shell-only code (no `tr`)

- Pros: no external command.
- Cons: POSIX sh has no case-conversion expansion. A character loop is long
  and slow, and it is easy to get wrong. `tr` is in the base image anyway.

**Recommendation: A.** It is the smallest change that meets the target and
keeps every approved greet-script behavior.

## Design

### Component 1: `scripts/greet.sh`

- Usage becomes `greet.sh [-u] [NAME]`. The header comment says that `-u`
  prints the greeting in upper case and must be the first argument.
- Logic:
  1. If the first argument is exactly `-u` (matched with
     `case ${1-} in -u)`, which is safe when there are no arguments), remember
     the upper-case mode and `shift`.
  2. Build the greeting the same way as today:
     `printf 'Hello, %s!\n' "${1:-world}"`.
  3. In upper-case mode, pipe that output through
     `tr '[:lower:]' '[:upper:]'`. Otherwise print it unchanged.
- The whole line is upper-cased, the fixed text and the name:
  `greet.sh -u Alice` prints `HELLO, ALICE!`. The target says "prints the
  greeting in upper case", and the greeting is the whole line.
- Edge-case decisions (autonomous; each follows the target text or keeps an
  approved greet-script rule):
  - `greet.sh -u`: `HELLO, WORLD!` (no name means `world`, then upper-cased).
  - `greet.sh -u ""`: `HELLO, WORLD!` (empty name still means `world`).
  - `greet.sh -u Ada Bob`: `HELLO, ADA!` (extra arguments ignored).
  - `greet.sh Alice -u`: `Hello, Alice!`. `-u` is only an option in the first
    position. Later arguments are ignored, as they are today.
  - `greet.sh -U`: `Hello, -U!`. Only lower-case `-u` is the option. Other
    `-`-prefixed first arguments are names, as test case 6 requires.
  - `greet.sh -u -u`: `HELLO, -U!` (the second `-u` is the name).
  - `greet.sh -u '-n%s\t'`: `HELLO, -N%S\T!`. Characters are kept literally
    and only letters change case.
  - Non-ASCII letters: `tr` changes single-byte characters only, so
    `greet.sh -u émile` prints `HELLO, éMILE!` (checked under `dash` with
    GNU `tr`). This is accepted and documented. The tests use ASCII names
    only.
- Error handling: still no failure path. In upper-case mode the exit status
  is the pipeline's, that is, `tr`'s, which is 0.

### Component 2: `scripts/greet.test.sh`

- The `check` helper and the six existing cases do not change.
- Add these cases after the existing ones, in this order:
  7. `-u` → `HELLO, WORLD!`
  8. `-u Alice` → `HELLO, ALICE!`
  9. `-u "Ada Lovelace"` → `HELLO, ADA LOVELACE!`
  10. `-u ""` → `HELLO, WORLD!`
  11. `-u Ada Bob` → `HELLO, ADA!`
  12. `Alice -u` → `Hello, Alice!` (`-u` is not an option after the name)
  13. `-U` → `Hello, -U!` (only lower-case `-u` is the option)
  14. `-u '-n%s\t'` (single-quoted) → `HELLO, -N%S\T!`
- The summary line then reports 14 cases.

### Data flow

`argv` → if `$1` is `-u`: set upper mode, `shift` → `${1:-world}` → `printf`
format `Hello, %s!\n` → in upper mode, `tr '[:lower:]' '[:upper:]'` → stdout.

### Testing and verification

- Test first: add cases 7-14, then run `sh scripts/greet.test.sh` and see
  cases 7-11 and 14 fail on the current script. Cases 12 and 13 already pass,
  because they pin down behavior that must not change. Then implement and
  see all 14 cases pass under `dash`.
- `sh scripts/greet.sh -u | od -c` shows exactly one trailing newline.
- `shellcheck -s sh` on both files if available. It is optional, not a gate.

## Acceptance criteria

1. `sh scripts/greet.sh -u` prints exactly `HELLO, WORLD!` and a newline, and
   exits 0.
2. `sh scripts/greet.sh -u Alice` prints exactly `HELLO, ALICE!` and a
   newline, and exits 0.
3. Cases 9-14 above produce the listed output and exit 0.
4. Without `-u` as the first argument, output is unchanged. The six existing
   cases pass with no edits to their `check` lines.
5. `scripts/greet.test.sh` contains cases 7-14, and `sh scripts/greet.test.sh`
   exits 0 and reports 14 passing cases. It exits non-zero if the upper-casing
   is removed.
6. The usage comment in `greet.sh` documents `-u` and says it must be the
   first argument.
7. Both files are POSIX sh, run under `dash`, keep mode 100755, and use only
   `sh` and `tr`.
8. Code comments are in English.

## Unresolved questions / follow-ups

- No blocking questions. These decisions were made autonomously, and a
  reviewer may reverse them:
  - `-u` is recognized only as the first argument (approach A), so existing
    `-`-prefixed names keep working. Reversing this means moving to
    `getopts` (approach B) and changing existing test case 6.
  - The whole greeting is upper-cased, not only the name.
  - Non-ASCII letters are not upper-cased.
- No new follow-up outside this scope. The CI gap for shell tests was already
  proposed as tech debt by the greet-script workflow.

## Approval status

- Status: **approved** (autonomous) by approval lane `gct-1di`, verdict
  `done`. See `approval-summary.md`.
- Autonomous approval basis: the target bead fixes the flag name (`-u`), the
  effect (the greeting in upper case), and the files (`scripts/greet.sh`,
  `scripts/greet.test.sh`). The approved greet-script requirements fix
  everything else: the name rules, literal printing, and the exit status. Each
  remaining edge case is decided above in a way that conflicts with neither
  source, so no human answer is required.
