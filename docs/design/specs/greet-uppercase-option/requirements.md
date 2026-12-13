---
schema: gc.build.requirements.v1
workflow:
  id: gct-j4l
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
      hash: sha256:d8a9c701b0c1eaca3911758a94132adec1e9c42305e6da47645415df50b7524a
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009, REQ-010]
    - path: docs/design/specs/greet-uppercase-option/brainstorming/design-approval.md
      hash: sha256:1ed3869f924a38d0a52880573ce4e4135be0ee6898782c01eaf77c51b8f57a12
    - path: beads/gct-6ai
      hash: bead:gct-6ai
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
    - id: REQ-010
      status: covered
---

# Requirements: greet-uppercase-option

- Target bead: gct-6ai
- Workflow root: gct-j4l (`superpowers-build`)
- Base branch: `feat/greet-script`
- Approved design:
  `docs/design/specs/greet-uppercase-option/brainstorming/design-candidate.md`
  (approved in autonomous mode by gct-68b; see `design-approval.md`)
- Mirror: none. The approved design already lives in the repo under
  `docs/design/specs/greet-uppercase-option/`, which is this project's spec
  location, so no copy is made under `docs/superpowers/specs/`.

## Problem Statement

On `feat/greet-script`, `scripts/greet.sh` prints `Hello, <name>!` (or
`Hello, world!`) and takes no options. gct-6ai asks for a `-u` option that
prints the greeting in upper case, and for the matching cases in
`scripts/greet.test.sh`. Today any leading `-` argument is greeted as a name,
so adding an option also means defining how options, `--` and unknown
options behave.

## W6H

| Question | Answer |
| --- | --- |
| Who | Developers and agents who run `scripts/greet.sh` and its test. |
| What | A `-u` option in `scripts/greet.sh`, plus new cases and a `check_status` helper in `scripts/greet.test.sh`. |
| When | Now, as the single PR for gct-6ai, stacked on `feat/greet-script`. |
| Where | `scripts/greet.sh` and `scripts/greet.test.sh` (existing files). |
| Why | gct-6ai requests it. |
| How | POSIX `getopts u` for parsing, then `shift $((OPTIND - 1))`. With `-u`, the whole greeting line is piped through `tr '[:lower:]' '[:upper:]'` (approach A in the design). |
| How much | Two existing files change. No new files, no new dependencies, no CI changes. |

## User Stories

- US-1: As a user, I run `scripts/greet.sh -u Alice` and see `HELLO, ALICE!`.
- US-2: As a user, I run `scripts/greet.sh -u` and see `HELLO, WORLD!`.
- US-3: As a user, I run `scripts/greet.sh Alice` and still see
  `Hello, Alice!`.
- US-4: As a user, I get a usage line and exit status 2 when I pass an option
  the script does not know, and I can greet a name that starts with `-` by
  putting `--` before it.
- US-5: As a developer, I run `sh scripts/greet.test.sh` and it checks the
  new option as well as the existing behavior.

## Technical Stories

- TS-1: As a maintainer, I need option parsing done with the POSIX
  `getopts` builtin, so that `--`, grouped flags (`-uu`) and unknown
  options are handled in the standard way and more flags can be added later.
- TS-2: As a maintainer, I need both files to use only sh builtins plus
  coreutils already in the base image (`tr`, `dirname`), so they still run
  on the devcontainer's `/bin/sh` (dash, Debian bookworm).
- TS-3: As a test author, I need a `check_status` helper for the error
  path, because `check_greet` counts any non-zero exit as a failure.

## Behavior Requirements

| ID | Requirement |
| --- | --- |
| REQ-001 | `scripts/greet.sh` parses options with `getopts u` before reading the name, then runs `shift $((OPTIND - 1))`. Options are recognized only before the first non-option argument. `--` ends the options. A repeated `-u` (`-uu`, `-u -u`) acts like one `-u`. |
| REQ-002 | `scripts/greet.sh -u [name]` writes the whole greeting line in upper case plus one newline to stdout and exits 0. The fixed text and the name are both upper-cased (`HELLO, ALICE!`). The name default rules are unchanged: no name or an empty name (`''`) gives `HELLO, WORLD!`. The upper-casing uses `tr '[:lower:]' '[:upper:]'`. |
| REQ-003 | Without `-u`, the output for no argument, `Alice` and `Ada Lovelace` is unchanged (`Hello, world!`, `Hello, Alice!`, `Hello, Ada Lovelace!`). The name is still printed literally through `printf`. |
| REQ-004 | An unknown option (for example `-x`) writes nothing to stdout, writes the line `usage: greet.sh [-u] [name]` to stderr, and exits 2. The shell's own `getopts` diagnostic (in dash, `Illegal option -x`) may also appear on stderr before the usage line. |
| REQ-005 | `greet.sh -- <name>` greets `<name>` literally even if it starts with `-`. For example, `greet.sh -- -u` prints `Hello, -u!`. This replaces the old behavior where a leading `-name` argument was greeted directly (see Out Of Scope for the accepted compatibility change). |
| REQ-006 | `scripts/greet.test.sh` keeps `assert_eq`, `check_greet` and its three existing cases unchanged, and adds four `check_greet` cases: `-u` gives `HELLO, WORLD!`, `-u Alice` gives `HELLO, ALICE!`, `-u 'Ada Lovelace'` gives `HELLO, ADA LOVELACE!`, and `-- -u` gives `Hello, -u!`. |
| REQ-007 | `scripts/greet.test.sh` adds a helper `check_status <description> <expected-status> [greet.sh arguments...]`. It runs `sh "$greet" "$@"` with stdout and stderr discarded, then compares the exit status with `assert_eq`. One case uses it: `-x` exits with status 2. The test checks only the exit status for this case, not the stderr text. |
| REQ-008 | `sh scripts/greet.test.sh` prints an `ok:` line for each of the 8 cases and exits 0 on the correct implementation. It exits non-zero when the `-u` handling is broken (for example, the `tr` pipe is removed) or the unknown-option handling is broken (for example, the `*)` branch is removed). It still locates `greet.sh` relative to itself, so it works from any working directory. |
| REQ-009 | Both files stay POSIX sh with shebang `#!/bin/sh`, no bashisms, and mode 100755. `greet.sh` keeps `set -eu`. They use only sh builtins plus `tr` and `dirname`. |
| REQ-010 | Every code comment in both files is in English (rule `.claude/rules/shared/code-comments.md`). The header comment of `greet.sh` mentions the `-u` option. |

## Example Mapping

| Rule | Example | Expected |
| --- | --- | --- |
| REQ-003 | `sh scripts/greet.sh` | stdout `Hello, world!\n`, exit 0 |
| REQ-003 | `sh scripts/greet.sh Alice` | stdout `Hello, Alice!\n`, exit 0 |
| REQ-002 | `sh scripts/greet.sh -u` | stdout `HELLO, WORLD!\n`, exit 0 |
| REQ-002 | `sh scripts/greet.sh -u Alice` | stdout `HELLO, ALICE!\n`, exit 0 |
| REQ-002 | `sh scripts/greet.sh -u 'Ada Lovelace'` | stdout `HELLO, ADA LOVELACE!\n`, exit 0 |
| REQ-002 | `sh scripts/greet.sh -u ''` | stdout `HELLO, WORLD!\n`, exit 0 |
| REQ-001 | `sh scripts/greet.sh -uu Alice` | stdout `HELLO, ALICE!\n`, exit 0 |
| REQ-001 | `sh scripts/greet.sh Alice -u` | stdout `Hello, Alice!\n`, exit 0 (`-u` after the name is an ignored extra argument) |
| REQ-005 | `sh scripts/greet.sh -- -u` | stdout `Hello, -u!\n`, exit 0 |
| REQ-004 | `sh scripts/greet.sh -x` | stdout empty; stderr ends with `usage: greet.sh [-u] [name]`; exit 2 |
| REQ-008 | `sh scripts/greet.test.sh` on the correct script | 8 `ok:` lines, exit 0 |
| REQ-008 | `sh scripts/greet.test.sh` with the `tr` pipe removed | `FAIL:` lines for the `-u` cases, exit non-zero |
| REQ-008 | `sh scripts/greet.test.sh` with the `*)` branch removed | `FAIL:` line for the `-x` case, exit non-zero |
| REQ-008 | `cd /tmp && sh <repo>/scripts/greet.test.sh` | same result as running from the repo root |

## Acceptance Criteria

| ID | Status | Acceptance criterion | Verification |
| --- | --- | --- | --- |
| REQ-001 | covered | Options are parsed with `getopts u` before the name; `--` ends options; `-uu` acts like `-u`. | Read `greet.sh`; manual runs of `-uu Alice` and `Alice -u`; `-- -u` is covered by the test. |
| REQ-002 | covered | `-u` prints the whole greeting in upper case and exits 0, with the default name rules unchanged. | `-u`, `-u Alice` and `-u 'Ada Lovelace'` are covered by the test; `-u ''` is checked manually. |
| REQ-003 | covered | Output without `-u` is unchanged. | The three existing test cases still pass. |
| REQ-004 | covered | `-x` prints nothing on stdout, prints the usage line on stderr, and exits 2. | The exit status is covered by the `check_status` case; stdout and stderr are checked manually with `sh scripts/greet.sh -x >out 2>err; echo $?`. |
| REQ-005 | covered | `-- -u` prints `Hello, -u!`. | Covered by the test. |
| REQ-006 | covered | The existing cases and helpers are unchanged and the four new `check_greet` cases are present. | Read the diff of `greet.test.sh`; the test output shows the matching `ok:` lines. |
| REQ-007 | covered | `check_status` exists, discards output, compares the exit status with `assert_eq`, and is used for `-x` with expected status 2. | Read `greet.test.sh`; the test output shows the `ok:` line for the `-x` case. |
| REQ-008 | covered | The test passes on the correct script and fails on each of the two mutations, from any working directory. | `sh scripts/greet.test.sh; echo $?` gives 0 with 8 `ok:` lines; the two temporary mutations give a non-zero exit (reverted before commit); run from the repo root and from `/tmp`. |
| REQ-009 | covered | Both files are POSIX sh, executable, keep their shebang, and use only builtins plus `tr` and `dirname`. | `git ls-files -s scripts/` shows `100755`; `dash -n` passes on both files; review for bashisms and new tools. |
| REQ-010 | covered | All code comments are in English and the header comment mentions `-u`. | Review both files. |

Testing expectations:

- `sh scripts/greet.test.sh` is the automated test and must exit 0 before the
  PR is opened.
- The two mutation checks in REQ-008, the stdout/stderr check in REQ-004 and
  the manual runs in REQ-001/REQ-002 are done during implementation. Record
  their results in the implementation summary.
- `npx markdownlint-cli2` (the existing CI check) must still pass for any
  Markdown added or changed.
- shellcheck is optional: run it if available, but it is not a gate.

Risks:

- Compatibility change: a leading `-name` argument is now parsed as an
  option, so `greet.sh -x`, which used to print `Hello, -x!`, now fails with
  exit 2. No existing test covers that case, and `--` keeps such names
  greetable. Accepted by the approved design.
- `tr '[:lower:]' '[:upper:]'` follows the current locale. Only ASCII
  letters are required to change. The tests use only ASCII names.
- Stderr text differs between shells (`getopts` diagnostics), which is why
  REQ-007 checks only the exit status.

## Out Of Scope

- Long options (`--upper`) and other new flags (`-h`, `-l`, and so on).
- Options after the name (`greet.sh Alice -u`). `getopts` stops at the first
  non-option argument, so `-u` there is an ignored extra argument.
- Keeping the old behavior of greeting a leading `-name` without `--`. This
  compatibility change is accepted (see Risks).
- Upper-casing beyond ASCII in every locale.
- Running `scripts/greet.test.sh` in CI or lefthook. That follow-up is
  already recorded by the earlier greet-script design and is not repeated
  here.

## Open Questions

None. In autonomous mode the approved design settled the gaps in gct-6ai
with conventional defaults: the whole greeting line is upper-cased, options
are parsed with `getopts` and come before the name, `--` ends options, an
unknown option gives a usage line on stderr and exit 2, and `tr` does the
upper-casing.
