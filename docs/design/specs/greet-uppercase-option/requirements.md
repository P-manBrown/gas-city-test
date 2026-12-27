---
schema: gc.build.requirements.v1
workflow:
  id: gct-mfn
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
    - path: docs/design/specs/greet-uppercase-option/brainstorming/design-candidate.md
      hash: sha256:5c2809bba6342efcca62a13448e3760bb8010135bf4108d0fa96349b87c57e45
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009]
    - path: docs/design/specs/greet-uppercase-option/brainstorming/design-approval.md
      hash: sha256:24ad1bd059f7f419c70f7f5010767ecd17e33f0b68a1078f76d31e4d4c73e437
    - path: docs/design/specs/greet-script/requirements.md
      hash: sha256:6f57449647949a054c68ccc9d42d767a2d43740e3c0c098a74c9d3214254e6d0
    - path: beads/gct-ljg
      hash: bead:gct-ljg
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
    - id: REQ-009
      status: covered
---

# Requirements: greet-uppercase-option

- Source request: `gct-ljg` ("Add -u upper-case option to scripts/greet.sh")
- Approved design: `docs/design/specs/greet-uppercase-option/brainstorming/design-candidate.md` (approved autonomously, gate bead `gct-nbn`, see `design-approval.md`)
- Accepted approach: approach 1 of the design. Check only an exact `-u` as the first argument and `shift` it, then pipe the unchanged `printf` line through `tr '[:lower:]' '[:upper:]'` when the option is set.
- Base branch: `feat/greet-script` (commit `cc33a36`). It holds the current `scripts/greet.sh` and `scripts/greet.test.sh`, built to the `greet-script` requirements (`docs/design/specs/greet-script/requirements.md`).
- Design-doc mirror: none. This artifact already lives in the target repository under the workflow artifact root, so no copy is made under `docs/superpowers/specs/`.

## Problem Statement

`scripts/greet.sh` prints `Hello, <name>!` for its first argument, or `Hello, world!` when no argument is given. It has no options. Today `greet.sh -u` greets a person named `-u` and prints `Hello, -u!`. The request asks for a `-u` option that prints the greeting in upper case, both with a name argument and without one. It also asks for the matching cases in `scripts/greet.test.sh`.

The requested outcome, quoted from `gct-ljg`:

> Depends on the work that adds scripts/greet.sh and scripts/greet.test.sh.
> Add a -u option to scripts/greet.sh that prints the greeting in upper case
> (with a name argument and without one), and add its cases to
> scripts/greet.test.sh. Both files stay POSIX sh.

Constraints:

- Both files stay POSIX sh: a `#!/bin/sh` shebang and no bashisms (`[[ ]]`, arrays, `local`, `echo -e`, `$'...'`, `source`, `${var^^}`).
- Only the shell and POSIX standard utilities are used (`tr` for the upper-case step). No new tools or test frameworks are added.
- Only `scripts/greet.sh` and `scripts/greet.test.sh` change. Both stay executable (git mode 100755).
- Every current behaviour that does not involve `-u` stays as it is. This means BR-2 to BR-7 of the `greet-script` requirements still hold.
- Code comments are in English (`.claude/rules/shared/code-comments.md`).
- Any Markdown that is added must pass the repository's markdownlint config. CI (`.github/workflows/ci.yml`) runs only `markdownlint-cli2`.

## W6H

- **Who**: developers and agents working in this repository who run `scripts/greet.sh` or its test.
- **What**: a `-u` option on `scripts/greet.sh` that upper-cases the whole greeting line, and two new cases in `scripts/greet.test.sh`.
- **When**: the option takes effect when `-u` is the first argument of a call. The test runs when someone calls it by hand. No CI job runs it.
- **Where**: `scripts/greet.sh` and `scripts/greet.test.sh`, on top of `feat/greet-script`. Both run under `/bin/sh`, which is dash on the dev container.
- **Why**: the request asks for an upper-case variant of the greeting. The `greet-script` design left a seam for it ("add a `-u` check before the name choice and an upper-case transform before printing").
- **Which**: approach 1 of the design (exact leading `-u` plus `shift`, and `tr` on the print step). `getopts` (approach 2) and an environment variable or a second script (approach 3) were rejected.
- **How**: a new option step sets `upper=1` and shifts when `$1` is exactly `-u`. The name step does not change. The print step pipes `printf 'Hello, %s!\n' "$name"` through `tr '[:lower:]' '[:upper:]'` when `upper=1`, and runs it unchanged otherwise.

## User Stories

- **US-1**: As a user of the shell, I want to run `scripts/greet.sh -u` and see `HELLO, WORLD!`, so that I get the default greeting in upper case.
- **US-2**: As a user of the shell, I want to run `scripts/greet.sh -u <name>` and see the greeting for that name in upper case (for example `HELLO, ALICE!`), so that I can greet a given name in upper case.
- **US-3**: As a user of the shell, I want every call without a leading `-u` to behave exactly as before, so that existing uses do not change.
- **US-4**: As a developer, I want `scripts/greet.test.sh` to check both `-u` cases next to the two existing cases, so that one test run checks the whole script.

## Technical Stories

- **TS-1**: As a maintainer, I want the option handled in its own step before the unchanged name step, so that the name logic and its `$#` check stay as they are.
- **TS-2**: As a maintainer, I want the upper-case step to wrap the unchanged `printf` line, so that the `printf` format string and its literal handling of names (`greet-script` BR-4) do not change.
- **TS-3**: As a maintainer, I want the new cases to use the existing `assert_eq` helper, one line each, so that the test keeps its structure.
- **TS-4**: As a maintainer, I want both files to use only POSIX sh and standard utilities, so that they run under dash without any extra tool installed.

## Behavior Requirements

This build keeps the `greet-script` requirements BR-1 to BR-10 and BR-12 to BR-16. It changes the following on purpose:

- `greet-script` BR-3 ("when `$#` is 1 or more ... greets the first argument") now applies to the arguments left after the option step. Without a leading `-u`, nothing changes.
- `greet-script` BR-7 (one short English comment) still holds. The comment text is updated to mention `-u`.
- `greet-script` BR-11 ("exactly these two cases") is widened to exactly four cases (BR-11 below).

### `scripts/greet.sh`

- **BR-1** (REQ-001): **Option step.** Before the name step, the script sets `upper=0`. If `$#` is 1 or more and `$1` is exactly the string `-u`, it sets `upper=1` and runs `shift`. Only the first argument is checked, and only for the exact string `-u`. No other argument is treated as an option.
- **BR-2** (REQ-001, REQ-002): **Name step (unchanged).** After the option step, if `$#` is 1 or more, `name=$1`, otherwise `name=world`. Arguments after the first remaining one are ignored.
- **BR-3** (REQ-001, REQ-002): **Print step with `-u`.** When `upper=1`, the script runs `printf 'Hello, %s!\n' "$name" | tr '[:lower:]' '[:upper:]'`. The whole greeting line is upper-cased, including `Hello` and the name, not only the name.
- **BR-4** (REQ-003, REQ-004): **Print step without `-u`.** When `upper=0`, the script runs `printf 'Hello, %s!\n' "$name"` exactly as today. Any input whose first argument is not exactly `-u` gives the same output as on the base branch.
- **BR-5** (REQ-001, REQ-002): The `printf` format string `'Hello, %s!\n'` does not change in either branch. A name that starts with `-` or holds a backslash is still printed literally (`greet-script` BR-4). With `-u`, its lower-case ASCII letters are then upper-cased.
- **BR-6** (REQ-001, REQ-002): `tr` uses the POSIX character classes `[:lower:]` and `[:upper:]`, not the ranges `a-z` and `A-Z`. Upper-casing is required for ASCII letters only. The result for non-ASCII letters depends on the locale and the `tr` implementation. It is not specified and not tested.
- **BR-7** (REQ-001 to REQ-004): The script exits 0 in every case and writes nothing to stderr. With `-u`, the exit status is that of `tr`, which is 0 for this input. There are no error paths and no usage message.
- **BR-8** (REQ-008): The script keeps exactly one short English comment, its header comment, and that comment mentions the `-u` option.

### `scripts/greet.test.sh`

- **BR-9** (REQ-005): The structure stays as it is: `dir=$(dirname "$0")`, the `assert_eq <description> <expected> <actual>` helper, every case run as `sh "$dir/greet.sh" ...` with stdout captured by `$(...)`, the failure count, and exit 1 when any case fails, otherwise exit 0.
- **BR-10** (REQ-005, REQ-006): The two new cases call `assert_eq`, one line each, after the two existing cases. Expected values have no trailing newline, because command substitution strips it (`greet-script` BR-13).
- **BR-11** (REQ-005): The test runs exactly these four cases, in this order:
  1. No argument: expects `Hello, world!` (existing)
  2. `Alice`: expects `Hello, Alice!` (existing)
  3. `-u`: expects `HELLO, WORLD!` (new)
  4. `-u Alice`: expects `HELLO, ALICE!` (new)
- **BR-12** (REQ-008): The header comment may stay as it is. If it is edited, it stays one short English comment.

### Both files

- **BR-13** (REQ-007): Both files start with `#!/bin/sh`, keep git mode 100755, pass `sh -n`, run under dash, and use only POSIX sh and POSIX utilities.
- **BR-14** (REQ-008): Every code comment in both files is in English.
- **BR-15** (REQ-009): The change adds no Markdown that fails markdownlint. The existing CI job (markdownlint) still passes.

## Example Mapping

### Rule: a leading `-u` upper-cases the whole greeting (BR-1, BR-3)

- Example: `sh scripts/greet.sh -u` writes `HELLO, WORLD!\n` and exits 0.
- Example: `sh scripts/greet.sh -u Alice` writes `HELLO, ALICE!\n` and exits 0.
- Example: `sh scripts/greet.sh -u Alice Bob` writes `HELLO, ALICE!\n` and exits 0, because later arguments are still ignored.
- Example: `sh scripts/greet.sh -u -u` writes `HELLO, -U!\n`. Only the first `-u` is an option. The second is the name and is upper-cased like any name.

### Rule: only an exact first-argument `-u` is an option (BR-1, BR-4)

- Example: `sh scripts/greet.sh Alice -u` writes `Hello, Alice!\n`. `-u` is not first, so it is an extra argument and is ignored.
- Example: `sh scripts/greet.sh -bob` writes `Hello, -bob!\n` and exits 0, exactly as today.
- Example: `sh scripts/greet.sh -U` writes `Hello, -U!\n`, and `sh scripts/greet.sh -uv` writes `Hello, -uv!\n`. Neither is exactly `-u`.

### Rule: an explicit empty name is still a name (BR-2)

- Example: `sh scripts/greet.sh -u ""` writes `HELLO, !\n` and exits 0. This matches `greet-script` BR-5. It is documented behaviour, not a required test case.

### Rule: calls without a leading `-u` do not change (BR-4)

- Example: `sh scripts/greet.sh` writes `Hello, world!\n` and exits 0.
- Example: `sh scripts/greet.sh Alice` writes `Hello, Alice!\n` and exits 0.

### Rule: the test checks all four cases and exits by the overall result (BR-9 to BR-11)

- Example: on the base branch with only the test changed, `sh scripts/greet.test.sh` prints `ok` for cases 1 and 2 and `not ok` for cases 3 and 4 (actual `Hello, -u!` and `Hello, -u!`), and exits 1.
- Example: after the script change, `sh scripts/greet.test.sh` prints `ok - ...` for all four cases and exits 0, from the repository root and from another directory.
- Example: if the `tr` step is removed for a while, cases 3 and 4 print `not ok - ...` (actual `Hello, world!` and `Hello, Alice!`) and the test exits 1.

### Questions raised during mapping

None. Each question that came up is settled by the request text, the `greet-script` contract, or the design's "Decisions taken without a human" section.

## Acceptance Criteria

These are the nine acceptance criteria of the approved design, unchanged. Each one has a requirement ID.

1. **REQ-001**: `sh scripts/greet.sh -u` prints exactly `HELLO, WORLD!` and a newline, and exits 0.
2. **REQ-002**: `sh scripts/greet.sh -u Alice` prints exactly `HELLO, ALICE!` and a newline, and exits 0.
3. **REQ-003**: `sh scripts/greet.sh` still prints exactly `Hello, world!` and `sh scripts/greet.sh Alice` still prints exactly `Hello, Alice!`, both exit 0.
4. **REQ-004**: Input without a leading `-u` keeps its current output, for example `sh scripts/greet.sh -bob` prints `Hello, -bob!` and exits 0.
5. **REQ-005**: `scripts/greet.test.sh` has exactly the four cases listed in BR-11, and `sh scripts/greet.test.sh` exits 0 from the repo root and from another directory.
6. **REQ-006**: The test exits non-zero when the `-u` output is wrong (check by temporarily removing the `tr` step), and the new cases fail before the script change.
7. **REQ-007**: Both files start with `#!/bin/sh`, keep mode 100755, pass `sh -n`, run under dash, and use only POSIX sh and POSIX utilities (`tr`).
8. **REQ-008**: Comments in both files are English. `scripts/greet.sh` keeps at most one short comment.
9. **REQ-009**: Existing CI (markdownlint) still passes.

### Testing expectations

- TDD order: add cases 3 and 4 to `greet.test.sh` first, run it, and confirm that both new cases fail and the test exits 1 (REQ-006, first half). Then change `greet.sh` until all four cases pass under `sh` (dash).
- REQ-001 to REQ-004 are checked byte for byte, including the trailing newline. For example, compare the output of `sh scripts/greet.sh -u | od -c` with the expected bytes, and check the exit status with `echo $?` straight after each call. The automated test compares the output without the trailing newline (BR-10).
- REQ-004 is checked by hand with at least `-bob`, `Alice -u` and `-U`, comparing each output with the base branch.
- REQ-006's second half is checked by hand: remove the `tr` step for a while, run the test, confirm that cases 3 and 4 print `not ok` and the exit status is 1, then restore the script. The temporary change is not committed.
- REQ-005 is checked by running the test from the repository root and with `cd /tmp && sh <repo>/scripts/greet.test.sh`.
- REQ-007 is checked with `head -n 1` on each file, `git ls-files -s scripts/` (mode 100755), `sh -n` on each file, and running both under dash.
- REQ-009 is checked with `markdownlint-cli2` on the repository's Markdown files, or by the CI run on the pull request.

### Coverage

| ID | Status | Covered by |
| --- | --- | --- |
| REQ-001 | covered | BR-1, BR-2, BR-3, BR-5, BR-6, BR-7 |
| REQ-002 | covered | BR-2, BR-3, BR-5, BR-6, BR-7 |
| REQ-003 | covered | BR-4, BR-7 |
| REQ-004 | covered | BR-1, BR-4, BR-7 |
| REQ-005 | covered | BR-9, BR-10, BR-11 |
| REQ-006 | covered | BR-10, BR-11 |
| REQ-007 | covered | BR-13 |
| REQ-008 | covered | BR-8, BR-12, BR-14 |
| REQ-009 | covered | BR-15 |

### Risks

- **Bashisms that bash accepts but dash rejects** (for example `${name^^}`). Mitigation: REQ-007 runs both files under dash, and BR-3 fixes the upper-case step to `tr`.
- **`tr` ranges that depend on collation.** `a-z` can match more than ASCII letters in some locales. Mitigation: BR-6 requires the `[:lower:]`/`[:upper:]` classes.
- **The pipeline hides a `printf` failure**, because its exit status is that of `tr`. This is accepted. `printf` with a fixed format and one `%s` argument does not fail for this input, and `greet-script` BR-6 already defines no error paths.
- **Trailing-newline checks are lost through command substitution.** Mitigation: the testing expectations check REQ-001 to REQ-004 byte for byte.
- **The test is not run in CI, so it can stop working without anyone noticing.** This is accepted. CI wiring is out of scope.

## Out Of Scope

- Any other option (`-h`, `--upper`, `--help`, combined flags such as `-uv`), or a usage message.
- The `--` end-of-options marker, and greeting a person literally named `-u`.
- Accepting `-u` anywhere other than as the first argument.
- Locale-aware upper-casing of non-ASCII names.
- Test cases for the edge cases in Example Mapping (`-u ""`, `Alice -u`, `-bob`, `-u -u`). They are documented behaviour, not required test cases.
- Wiring the test into CI, or adding shellcheck or lefthook.
- README or usage documentation.
- `getopts`-based parsing and an environment-variable switch (design approaches 2 and 3).

## Open Questions

None. The design settled every point the request left open (what gets upper-cased, where `-u` may appear, unknown options, `--`, the upper-case tool, non-ASCII names, widening `greet-script` BR-11). It traced each one to the request text, the approved `greet-script` contract, or repository conventions, and none needs a human answer.
