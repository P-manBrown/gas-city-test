---
schema: gc.build.requirements.v1
workflow:
  id: gct-32k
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
      hash: sha256:ddd9c16d2c5d1a4bcc1aa6b1085109f7a18a8b522210ebb87bdf3d741e99c91d
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: docs/design/specs/greet-uppercase-option/brainstorming/design-approval.md
      hash: sha256:8617b9c58d344784c84f727c1ad0bb1d696b910f23374a4137837873e6a610c0
    - path: beads/gct-p3x
      hash: bead:gct-p3x
    - path: beads/gct-2hi
      hash: bead:gct-2hi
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

# Requirements: greet-uppercase-option

- Source request: bead gct-p3x
- Approved design: `docs/design/specs/greet-uppercase-option/brainstorming/design-candidate.md`
  (approach A, approved autonomously by gate gct-2hi, iteration 1; see
  `docs/design/specs/greet-uppercase-option/brainstorming/design-approval.md`)
- Base: branch `greet-script` (work from gct-490, workflow gct-7pd), which is
  not merged into `main` yet. This change stacks on it.
- Design-doc mirror: no copy was written to `docs/superpowers/specs/`. This
  repository keeps specs under `docs/design/specs/`, so this file at
  `docs/design/specs/greet-uppercase-option/requirements.md` is the only spec.

## Problem Statement

`scripts/greet.sh` on `greet-script` prints `Hello, <name>!` (or
`Hello, world!`) and has no option parsing. gct-p3x asks for a `-u` option
that prints the greeting in upper case, and for `-u` cases in the existing
POSIX sh test `scripts/greet.test.sh`. Both files must stay POSIX sh, and the
greeting without `-u` must not change.

## W6H

| Question | Answer |
|----------|--------|
| Who | Developers and agents in the `gct` repository who run `scripts/greet.sh` or extend it. |
| What | Add a `-u` option to `scripts/greet.sh` that upper-cases the whole greeting line, and add two `-u` cases to `scripts/greet.test.sh`. |
| When | Now, stacked on the unmerged `greet-script` branch (gct-490). |
| Where | `scripts/greet.sh` and `scripts/greet.test.sh`. No other files change except the workflow's own docs. |
| Why | gct-p3x asks for it. The greet-script design left room for it (its TS-1 and TS-2). |
| How | A `getopts u` loop and `shift $((OPTIND - 1))` before the name is assigned. With `-u`, the unchanged `printf` output goes through `tr '[:lower:]' '[:upper:]'`. The test gains one `assert_output` call per new case (approach A in the design). |
| How much | A few lines in each of two shell files. No new dependencies and no CI changes. |

## User Stories

- US-1: As a developer, when I run `sh scripts/greet.sh -u`, I see
  `HELLO, WORLD!`.
- US-2: As a developer, when I run `sh scripts/greet.sh -u Alice`, I see
  `HELLO, ALICE!`.
- US-3: As a developer, when I run `sh scripts/greet.sh` or
  `sh scripts/greet.sh Alice` without `-u`, I see the same output as before.
- US-4: As a developer, when I pass an option the script does not know, I get
  a usage line on stderr and a non-zero exit status instead of a greeting.
- US-5: As a developer, when I run `sh scripts/greet.test.sh`, its exit
  status and PASS/FAIL lines tell me whether both the plain and the `-u`
  greetings are correct.

## Technical Stories

- TS-1: As a maintainer, I can add another option later by adding a letter to
  the `getopts` string and one `case` branch, without restructuring the
  script.
- TS-2: As a reviewer, I can check both files with only `/bin/sh` and the
  standard POSIX utilities in the base image (`tr` included).
- TS-3: As a reviewer, I see the test file's structure unchanged: the same
  helper and existing cases, plus the new `assert_output` calls.

## Behavior Requirements

| ID | Requirement |
|----|-------------|
| REQ-001 | `scripts/greet.sh` keeps file mode 755, starts with `#!/bin/sh`, and uses only POSIX sh features (no `${var^^}`, `typeset -u`, `[[ ]]`, `local` or arrays). Its header comment states the usage `greet.sh [-u] [name]` and that `-u` prints the greeting in upper case. |
| REQ-002 | `scripts/greet.sh` parses options with `while getopts u opt` and then runs `shift $((OPTIND - 1))` before `name=${1:-world}`. The name is the first operand after the options. `--` ends option parsing. Operands after the first are ignored, so an option written after the name (`greet.sh Alice -u`) is an ignored operand, not an option. `-uu` behaves the same as `-u`. |
| REQ-003 | Without `-u`, the output is unchanged from `greet-script`: `printf 'Hello, %s!\n' "$name"`. No argument or an empty name gives `Hello, world!`; `Alice` gives `Hello, Alice!`; `%` and `\` in the name print literally. The script exits 0 and writes nothing to stderr. |
| REQ-004 | With `-u`, the script pipes that same `printf` output through `tr '[:lower:]' '[:upper:]'`, so the whole line is upper case: `-u` gives `HELLO, WORLD!`, `-u Alice` gives `HELLO, ALICE!`, `-u ''` gives `HELLO, WORLD!`, and `-u '100%'` gives `HELLO, 100%!`. The script exits 0 and writes nothing to stderr. Upper-casing of non-ASCII letters is not specified. |
| REQ-005 | With an unknown option (for example `-x`), the script writes nothing to stdout, writes the line `usage: greet.sh [-u] [name]` to stderr, and exits 2. The diagnostic that `getopts` itself writes to stderr before the usage line is allowed; its wording depends on the shell and is not specified. |
| REQ-006 | `scripts/greet.test.sh` keeps file mode 755, `#!/bin/sh`, POSIX sh only, no test framework, the `script_dir` lookup, the `assert_output <expected> [args...]` helper with its PASS/FAIL formats, and the summary and exit-status logic (exit 1 if any case failed, else 0). The two existing cases (no argument → `Hello, world!`; `Alice` → `Hello, Alice!`) stay as they are. |
| REQ-007 | `scripts/greet.test.sh` adds, after the existing cases, `assert_output 'HELLO, WORLD!' -u` and `assert_output 'HELLO, ALICE!' -u Alice`. With a correct script it prints four `PASS:` lines and exits 0. If any of the four outputs is wrong it prints a `FAIL:` line for that case and exits 1. |
| REQ-008 | Comments in both files are in English. The change adds no new dependencies, no new test helpers and no CI jobs, and changes no files outside `scripts/` other than this workflow's docs. Any Markdown it adds passes the repository's markdownlint configuration. |

## Example Mapping

| Rule | Example | Expected result |
|------|---------|-----------------|
| REQ-003 default unchanged | `sh scripts/greet.sh` | stdout `Hello, world!`, exit 0, stderr empty |
| REQ-003 name unchanged | `sh scripts/greet.sh Alice` | stdout `Hello, Alice!`, exit 0, stderr empty |
| REQ-004 upper default | `sh scripts/greet.sh -u` | stdout `HELLO, WORLD!`, exit 0, stderr empty |
| REQ-004 upper name | `sh scripts/greet.sh -u Alice` | stdout `HELLO, ALICE!`, exit 0, stderr empty |
| REQ-004 upper empty name | `sh scripts/greet.sh -u ''` | stdout `HELLO, WORLD!`, exit 0 |
| REQ-004 upper literal | `sh scripts/greet.sh -u '100%'` | stdout `HELLO, 100%!`, exit 0 |
| REQ-002 repeated flag | `sh scripts/greet.sh -uu` | stdout `HELLO, WORLD!`, exit 0 |
| REQ-002 end of options | `sh scripts/greet.sh -- -u` | stdout `Hello, -u!`, exit 0 |
| REQ-002 option after name | `sh scripts/greet.sh Alice -u` | stdout `Hello, Alice!`, exit 0 |
| REQ-002 extra operands | `sh scripts/greet.sh -u Bob Carol` | stdout `HELLO, BOB!`, exit 0 |
| REQ-005 unknown option | `sh scripts/greet.sh -x` | stdout empty; stderr ends with `usage: greet.sh [-u] [name]`; exit 2 |
| REQ-007 passing run | correct `greet.sh` | four `PASS:` lines and `All cases passed`; `greet.test.sh` exits 0 |
| REQ-007 failing run | current `greet-script` version of `greet.sh` (no `-u` support) | `FAIL:` lines for the `-u` and `-u Alice` cases (it prints `Hello, -u!`); `greet.test.sh` exits 1 |

## Acceptance Criteria

| ID | Status | Acceptance criterion | How to verify |
|----|--------|----------------------|---------------|
| REQ-001 | covered | `scripts/greet.sh` is executable, starts with `#!/bin/sh`, is POSIX sh, and documents `greet.sh [-u] [name]` in its header comment. | `test -x scripts/greet.sh`; `head -n 1 scripts/greet.sh`; read the file (optionally `shellcheck -s sh` if installed locally) |
| REQ-002 | covered | Options are parsed with `getopts u` before the name; `--`, option-after-name, `-uu` and extra operands behave as specified. | Read the script; run the REQ-002 rows of the Example Mapping table |
| REQ-003 | covered | Output without `-u` is unchanged. | `[ "$(sh scripts/greet.sh)" = 'Hello, world!' ]`; `[ "$(sh scripts/greet.sh Alice)" = 'Hello, Alice!' ]`; `[ "$(sh scripts/greet.sh '100%')" = 'Hello, 100%!' ]` |
| REQ-004 | covered | `-u` upper-cases the whole line, exit 0, stderr empty. | `[ "$(sh scripts/greet.sh -u)" = 'HELLO, WORLD!' ]`; `[ "$(sh scripts/greet.sh -u Alice)" = 'HELLO, ALICE!' ]`; `sh scripts/greet.sh -u '' 2>err.txt` prints `HELLO, WORLD!` and leaves `err.txt` empty |
| REQ-005 | covered | An unknown option gives empty stdout, the usage line on stderr, and exit 2. | `sh scripts/greet.sh -x >out.txt 2>err.txt; echo $?` gives 2; `out.txt` is empty; `tail -n 1 err.txt` is `usage: greet.sh [-u] [name]` |
| REQ-006 | covered | The test file's helper, existing cases, summary and exit logic are unchanged. | `git diff greet-script -- scripts/greet.test.sh` shows only added `assert_output` lines (and comment updates, if any) |
| REQ-007 | covered | The two `-u` cases are added; four PASS lines and exit 0 when correct; exit 1 when any case is wrong. | `sh scripts/greet.test.sh; echo $?` gives four `PASS:` lines and 0; against the `greet-script` version of `greet.sh` it gives `FAIL:` lines and 1 |
| REQ-008 | covered | English comments, no new dependencies, helpers or CI jobs, no unrelated files changed, Markdown passes lint. | Read the diff; `.github/workflows/` unchanged; `markdownlint-cli2` passes on changed `.md` files |

## Out Of Scope

- Other options: lower case, custom greeting text, `-h`/`--help`, long
  options.
- Upper-casing non-ASCII letters. `tr` with POSIX character classes is used,
  and its multibyte behaviour depends on the platform.
- Treating options written after the name as options (`greet.sh Alice -u`).
- Automated tests for the unknown-option, `--` and empty-name-with-`-u`
  paths. `assert_output` compares stdout only, and the request does not ask
  for a new helper; these paths are checked manually.
- A CI job that runs `scripts/greet.test.sh`. CI stays markdownlint-only.
- Restructuring `scripts/greet.test.sh` or adding a shell test framework.

## Open Questions

None. The approved design settled every open point with a recorded default:
the whole line is upper-cased, options are parsed with `getopts`, an unknown
option exits 2 with a usage line, `tr` does the conversion, and only the two
`-u` cases are added to the test. No human answer is needed.

## Testing Expectations

- Test-driven order: add the two `-u` cases to `scripts/greet.test.sh` first
  and run it against the current `greet-script` version of `greet.sh`. It
  must exit 1 with `FAIL:` lines for the `-u` cases. Then implement the
  option.
- Main check: `sh scripts/greet.test.sh` exits 0 and prints four `PASS:`
  lines.
- Manual checks: every row of the Example Mapping table, in particular
  `-u ''`, `-u '100%'`, `-x` (stdout, stderr and exit status), `-- -u` and
  `Alice -u`.
- Optional: `shellcheck -s sh scripts/greet.sh scripts/greet.test.sh` if
  shellcheck is available locally.

## Risks

- Behaviour change for names that start with `-`: `greet.sh -x` used to
  print `Hello, -x!` and now exits 2. This is the accepted tradeoff of
  approach A; `greet.sh -- -x` greets such names.
- Portability: a bashism such as `${name^^}` could pass under a `/bin/sh`
  that is bash. Keep to POSIX constructs and use `tr` (REQ-001, REQ-004).
- Literal output: upper-casing must happen after `printf` with its fixed
  format string. Putting the name into the format string would break `%` and
  `\` (REQ-003, REQ-004).
- Conflicts with the base branch: this change edits the same two files as
  the unmerged `greet-script` branch, so it must be stacked on that branch,
  not on `main`.

## Spec Self-Review

| Check | Result |
|-------|--------|
| Placeholder scan | No TBD, TODO or unfinished sections. `<name>`, `<expected>` and `<description>` are deliberate parameters from the existing helper and usage. |
| Internal consistency | REQ-001 to REQ-008 match the approved design's Sections 1-3, its acceptance criteria and its recorded decisions. Every Example Mapping row was run against the design's sketch under `/bin/sh` (dash) and gave the stated result. The front matter coverage matches the Acceptance Criteria table. |
| Scope check | A few lines in two shell files. Fits one implementation plan (`docs/design/plans/active/greet-uppercase-option.md`). |
| Ambiguity check | Made explicit: the whole line is upper-cased, not only the name (REQ-004); options after the name are operands (REQ-002); the `getopts` diagnostic wording is not specified, only the usage line and exit 2 (REQ-005); test cases are added after the existing ones and nothing else in the test changes (REQ-006, REQ-007). |
