# Design candidate: greet-uppercase-option

- Build target: greet-uppercase-option
- Source request: `gct-ljg` — "Add -u upper-case option to scripts/greet.sh"
- Workflow root: `gct-mfn` (formula `superpowers-build`), lane bead `gct-anm`
- Base branch: `feat/greet-script` (holds `scripts/greet.sh` and `scripts/greet.test.sh` from `gct-7z0`)
- Iteration: 1 (attempt 1)
- Approval mode: autonomous
- Approval status: **approved** (autonomous, iteration 1, gate bead `gct-nbn`; see `design-approval.md`)

## Requested outcome

Quoted from `gct-ljg`:

> Depends on the work that adds scripts/greet.sh and scripts/greet.test.sh.
> Add a -u option to scripts/greet.sh that prints the greeting in upper case
> (with a name argument and without one), and add its cases to
> scripts/greet.test.sh. Both files stay POSIX sh.

## Superpowers checklist state (items 1-5)

| # | Item | State | Notes |
| --- | --- | --- | --- |
| 1 | Project context inspected | done | See "Project context" |
| 2 | Visual Companion decision | done — not offered | No visual questions: a CLI flag and a shell test have no UI, layout or diagram to choose between |
| 3 | Clarifying questions (one at a time) | done — none need a human | Each open point is settled by the request text, the existing approved `greet-script` requirements, or repo conventions; see "Decisions taken without a human" |
| 4 | Two or three approaches with tradeoffs | done | See "Approaches" |
| 5 | Design presented in sections | done | See "Design" |

## Project context

- `feat/greet-script` (commit `cc33a36`) adds the two files this build extends:
  - `scripts/greet.sh` (8 lines): picks `name` from `$1` when `$# -ge 1`, else `world`, then runs `printf 'Hello, %s!\n' "$name"`. It has one English header comment.
  - `scripts/greet.test.sh` (23 lines): `dir=$(dirname "$0")`, an `assert_eq <description> <expected> <actual>` helper that counts failures, two cases (no argument, `Alice`), and exit 1 when any case fails.
- The approved `greet-script` requirements (`docs/design/specs/greet-script/requirements.md`) fix the current contract, including:
  - BR-4: output goes through `printf`, so names that start with `-` or hold backslashes print literally.
  - BR-6: the script always exits 0 and has no error paths.
  - BR-7: at most one short English comment.
  - BR-11: the test runs exactly the two current cases. This build widens that set on purpose.
- The `greet-script` design said it was shaped for this follow-up: "`gct-ljg` can then add a `-u` check before the name choice and an upper-case transform before printing, with no restructuring."
- CI (`.github/workflows/ci.yml`) runs only `markdownlint-cli2` on `**/*.md`. No shell tests or shellcheck run in CI.
- Dev container: `/bin/sh` is dash. No shellcheck, bats or shunit2. `tr` is a POSIX utility and is in the base image.
- Project rules that apply: `.claude/rules/shared/code-comments.md` (code comments in English). `.claude/rules/shared/scripts-authoring.md` is scoped to `.claude/` and lefthook paths. In its spirit, use only POSIX sh and its standard utilities.

## Constraints

- Both files stay POSIX sh: `#!/bin/sh`, no bashisms (`[[ ]]`, arrays, `local`, `echo -e`, `$'...'`, `source`, `${var^^}`).
- Use only the shell and POSIX utilities. No new tools or frameworks.
- Change only `scripts/greet.sh` and `scripts/greet.test.sh`. Both stay executable (mode 100755).
- Keep every current behaviour that does not involve `-u` (BR-2 to BR-6 of the `greet-script` requirements).
- Code comments are in English.

## Non-goals

- Any other option (`-h`, `--upper`, `--help`, combined flags such as `-uv`), or a usage message.
- The `--` end-of-options marker, and greeting a person literally named `-u`.
- Locale-aware upper-casing of non-ASCII names.
- Wiring the test into CI, or adding shellcheck or lefthook.
- README or usage documentation.

## Approaches

1. **Check only an exact `-u` as the first argument, then shift (recommended).**
   `if [ "$#" -ge 1 ] && [ "$1" = "-u" ]; then upper=1; shift; fi` runs before the existing name choice. When `upper=1`, the existing `printf` line is piped through `tr '[:lower:]' '[:upper:]'`.
   - Pros: the smallest change, and it matches the seam the `greet-script` design left. Every input other than a leading `-u` behaves exactly as today, so BR-4 (names that start with `-` print literally) and BR-6 (always exit 0) still hold. There are no new error paths.
   - Cons: no `--`, so nobody can greet a person named `-u`. `greet.sh Alice -u` greets `Alice` and ignores `-u`, because extra arguments are already ignored. Both are acceptable, documented edge cases.
2. **Parse options with `getopts u`.**
   - Pros: the standard POSIX idiom. It handles `--` for free and would scale to more options.
   - Cons: it changes the current contract. `greet.sh -bob` becomes an "illegal option" error with a non-zero exit, which breaks BR-4 and BR-6 for names that start with `-`. Keeping the old behaviour would need extra code to handle unknown options. That is more than the request asks for (YAGNI).
3. **Control upper case with an environment variable or a second script (for example `GREET_UPPER=1`).**
   - Pros: no argument parsing at all.
   - Cons: does not meet the request, which asks for a `-u` option on `scripts/greet.sh`.

Recommendation: approach 1.

## Design

### `scripts/greet.sh`

Order of steps (the current two steps keep their shape, and one step goes before and around them):

1. **Option step (new).** `upper=0`. If `$#` is 1 or more and `$1` is exactly `-u`, set `upper=1` and `shift`. Only the first argument is checked, and only for the exact string `-u`.
2. **Name step (unchanged).** If `$#` (after the shift) is 1 or more, `name=$1`, else `name=world`. The `$#` check stays, so `greet.sh -u ""` prints `HELLO, !`, matching BR-5 for an explicit empty argument.
3. **Print step.** When `upper=1`, run `printf 'Hello, %s!\n' "$name" | tr '[:lower:]' '[:upper:]'`. Otherwise run the current `printf 'Hello, %s!\n' "$name"` unchanged. The `printf` format string is not changed (BR-4).

- The whole greeting line is upper-cased (`HELLO, WORLD!`, `HELLO, ALICE!`), not only the name, because the request says "prints the greeting in upper case".
- `tr` uses the POSIX classes `[:lower:]`/`[:upper:]`, not `a-z`/`A-Z`, so ranges do not depend on collation order. The result is guaranteed for ASCII letters. Non-ASCII letters depend on the locale and the `tr` implementation, are not specified, and are not tested.
- Exit status stays 0 in every case. The pipeline's status is `tr`'s, which is 0 for this input.
- The single header comment is updated to mention `-u` (it stays one short English comment, BR-7).
- The file stays executable (100755).

### `scripts/greet.test.sh`

- The structure stays as it is (`dir=$(dirname "$0")`, `sh "$dir/greet.sh" ...`, `assert_eq`, failure count, exit status).
- Two cases are added after the existing two, so the test runs exactly four cases:
  1. No argument → `Hello, world!` (existing)
  2. `Alice` → `Hello, Alice!` (existing)
  3. `-u` → `HELLO, WORLD!` (new)
  4. `-u Alice` → `HELLO, ALICE!` (new)
- The header comment does not need to change. If it is edited, it stays English.

### Data flow and error handling

argv → option step (may consume `-u`) → name step → print step (optionally through `tr`) → one line on stdout, exit 0. There is no invalid input and no error path. The test captures stdout with command substitution and compares strings, and fails with exit 1 on any mismatch.

### Testing approach

TDD order fits: add cases 3 and 4 to the test first and watch them fail (today `-u` is taken as a name and gives `Hello, -u!`), then change the script until all four cases pass under `sh` (dash).

## Acceptance criteria

1. `sh scripts/greet.sh -u` prints exactly `HELLO, WORLD!` and a newline, and exits 0.
2. `sh scripts/greet.sh -u Alice` prints exactly `HELLO, ALICE!` and a newline, and exits 0.
3. `sh scripts/greet.sh` still prints exactly `Hello, world!` and `sh scripts/greet.sh Alice` still prints exactly `Hello, Alice!`, both exit 0.
4. Input without a leading `-u` keeps its current output, for example `sh scripts/greet.sh -bob` prints `Hello, -bob!` and exits 0.
5. `scripts/greet.test.sh` has exactly the four cases listed above, and `sh scripts/greet.test.sh` exits 0 from the repo root and from another directory.
6. The test exits non-zero when the `-u` output is wrong (check by temporarily removing the `tr` step), and the new cases fail before the script change.
7. Both files start with `#!/bin/sh`, keep mode 100755, pass `sh -n`, run under dash, and use only POSIX sh and POSIX utilities (`tr`).
8. Comments in both files are English. `scripts/greet.sh` keeps at most one short comment.
9. Existing CI (markdownlint) still passes.

## Decisions taken without a human

Each item comes from the request text, the approved `greet-script` contract, or repo conventions. None needs a human answer.

- What is upper-cased: the whole greeting line, since the request says "the greeting in upper case".
- Where `-u` may appear: only as the first argument. This is the POSIX utility convention (options before operands) and keeps all other current input unchanged.
- Unknown options and names that start with `-`: unchanged (printed literally, exit 0). This keeps BR-4 and BR-6, and the request asks for no error handling.
- `--` support: not added, since it was not requested (YAGNI).
- Upper-case tool: `tr` with POSIX character classes. It is a standard utility, so no new tool is needed.
- Non-ASCII names: not specified and not tested. The request's cases use ASCII.
- The `greet-script` BR-11 ("exactly these two cases") is widened to four cases by this build's own requirements. That is the change the request asks for.

## Unresolved questions

None that block the design.

## Approval basis (autonomous)

The run's approval mode is `autonomous`. The request names the option (`-u`), the effect (greeting in upper case), the two cases to cover (with and without a name), both files and the shell dialect. The existing approved `greet-script` contract settles the rest: argument handling, the empty-argument rule, exit status and comment rules. The edge cases above follow from those sources without new requirements, so the design is determined well enough to approve without a human answer. The design-approval lane sets the final verdict.
