---
schema: gc.build.requirements.v1
workflow:
  id: gct-18l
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
    - path: docs/design/specs/greet-upper-option/brainstorming/design.md
      hash: sha256:a93e7f3539c057398d4ee485de3d725d122db6e589cdc7e2325c9a0424f5ff3e
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: beads/gct-1c4
      hash: bead:gct-1c4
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

# Requirements: greet-upper-option

- Workflow root: `gct-18l` (`superpowers-build`), rig `gct`
- Target bead: `gct-1c4` (input convoy `gct-4l4`)
- Base branch: `feat/greet-script` (unmerged; this work stacks on it as one chain and ships as one PR, per City rule 1)
- Approved design candidate: `docs/design/specs/greet-upper-option/brainstorming/design.md` (approved autonomously by `gct-ecq`; see `brainstorming/approval-summary.md`)
- Design-doc mirror: none. The artifact root is already the repository's own spec location (`docs/design/specs/greet-upper-option/`), so this file and `brainstorming/design.md` together are the durable design doc. Nothing is copied to `docs/superpowers/specs/`, and this lane makes no commit.

## Problem Statement

On `feat/greet-script`, `scripts/greet.sh` prints `Hello, <name>!` (or `Hello, world!` when the first argument is missing or empty) and has no options. Task `gct-1c4` asks for:

> Add a -u option to scripts/greet.sh that prints the greeting in upper case,
> and add its cases to scripts/greet.test.sh.

This build adds a `-u` flag that upper-cases the whole greeting line, parsed with POSIX `getopts`, and extends the existing test file with cases for it. Both files stay POSIX sh. No new dependencies or CI changes are added.

## W6H

| Question | Answer |
| --- | --- |
| Who | Developers and agents in this repository who run `scripts/greet.sh`, and the implementation lane of this build. |
| What | A `-u` option for `scripts/greet.sh` that upper-cases the greeting, and new cases in `scripts/greet.test.sh`. |
| When | During this `superpowers-build` run (root `gct-18l`), after `gct-cav` (the greet-script build) and stacked on its unmerged branch. |
| Where | `scripts/greet.sh` and `scripts/greet.test.sh` on top of `feat/greet-script`. Both run under `/bin/sh`, which is dash in the dev container. |
| Why | To fulfil `gct-1c4`, the follow-up the greet-script design listed. |
| Which | Approach A from the design: a `getopts` loop plus a conditional `LC_ALL=C tr` pipe. Approach B (hand-rolled `case "$1"`) and approach C (character conversion in the shell) were rejected. |
| How | `while getopts u opt` sets `upper=1`. Any other option prints usage to stderr and exits 2. `shift $((OPTIND - 1))`, then `name=${1:-world}`. With `-u`, `printf 'Hello, %s!\n' "$name"` is piped through `LC_ALL=C tr '[:lower:]' '[:upper:]'`. |

## User Stories

- As a developer, I run `scripts/greet.sh -u Alice` and get `HELLO, ALICE!`.
- As a developer, I run `scripts/greet.sh -u` and get `HELLO, WORLD!`.
- As a developer, I mistype an option such as `scripts/greet.sh -x Alice` and get a usage message and a non-zero exit status instead of a greeting for `-x`.
- As a developer who needs a name that starts with `-`, I run `scripts/greet.sh -- -Bob` and get `Hello, -Bob!`.
- As a developer, I run `scripts/greet.sh Alice` exactly as before and get `Hello, Alice!`.

## Technical Stories

- As a maintainer, I can add another option later by adding a letter to the `getopts` string and a `case` branch, without restructuring the script.
- As a maintainer, I get the same `-u` output on any machine, whatever locale the caller has set, because the conversion runs under `LC_ALL=C`.
- As the implementer, I extend `scripts/greet.test.sh` by adding `check` calls in the existing style. The four existing cases stay unchanged as regression coverage.
- As a reviewer, I can run both files under dash with no bash, test framework, or tool beyond the explicitly installed coreutils.

## Behavior Requirements

| ID | Requirement | Status |
| --- | --- | --- |
| REQ-001 | `scripts/greet.sh -u <name>` writes the whole greeting line in upper case, `HELLO, <NAME>!`, followed by one newline, to stdout, and exits 0. "The greeting" means the whole line, not only the name (design Decision 1). The name is formatted through `printf '%s'` before conversion, so spaces and other characters stay intact. For example, `-u 'Ada Lovelace'` → `HELLO, ADA LOVELACE!`. | covered |
| REQ-002 | `scripts/greet.sh -u` with no operand, or with an empty operand (`-u ""`), writes exactly `HELLO, WORLD!` and one newline and exits 0. The empty-name-means-missing rule from greet-script carries over. | covered |
| REQ-003 | Without `-u`, output is byte-for-byte unchanged for every operand that does not begin with `-`, and for the operand `-` alone: `Alice` → `Hello, Alice!`, no argument or `""` → `Hello, world!`, `'Ada Lovelace'` → `Hello, Ada Lovelace!`, `-` → `Hello, -!`. Exit status is 0. The only behavior change for argument lists without `-u` is the one in REQ-005. | covered |
| REQ-004 | Options are parsed with the POSIX `getopts` built-in and follow the Utility Syntax Guidelines. Options must come before the name. `--` ends option parsing, so `-- -u` → `Hello, -u!`. Parsing stops at the first operand, so in `Alice -u` the `-u` is an extra argument and is ignored (→ `Hello, Alice!`). A repeated flag is harmless (`-uu bob` → `HELLO, BOB!`). `-u` takes no argument. | covered |
| REQ-005 | An unknown option, such as `-x`, `-U`, or `-Bob`, is a usage error. stdout gets nothing. stderr gets the shell's `getopts` diagnostic followed by the line `usage: greet.sh [-u] [name]`. The exit status is 2. This also applies when the unknown letter follows `-u` in the same word (`-ux`). Accepted behavior change: an operand that starts with `-` (other than `-` alone and `--`) used to be greeted verbatim. It is now parsed as options, so the caller must write `-- -Bob` (design Decision 5). This supersedes greet-script REQ-004's "writes nothing to stderr and has no failure exit path". | covered |
| REQ-006 | Upper-casing is done by `LC_ALL=C tr '[:lower:]' '[:upper:]'` on the formatted line. Only ASCII `a`–`z` change. Every other byte passes through unchanged, including UTF-8 multibyte characters (`-u café` → `HELLO, CAFé!`). The result does not depend on the caller's `LANG`/`LC_*` settings (design Decision 3). With `-u`, the script's exit status is `tr`'s, which is 0 in normal use. | covered |
| REQ-007 | `scripts/greet.test.sh` keeps its four existing cases (with name, without argument, empty argument, name with spaces) unchanged and adds exactly these seven cases through the existing `check <name> <expected> <actual>` helper: (1) `upper with name`: `-u Alice` → `HELLO, ALICE!`; (2) `upper without name`: `-u` → `HELLO, WORLD!`; (3) `upper empty name`: `-u ''` → `HELLO, WORLD!`; (4) `upper name with spaces`: `-u 'Ada Lovelace'` → `HELLO, ADA LOVELACE!`; (5) `double dash ends options`: `-- -u` → `Hello, -u!`; (6) `unknown option status`: exit status of `-x` → `2`; (7) `unknown option stdout`: stdout of `-x` with stderr discarded → empty. Cases 6 and 7 capture stdout and status from one call: `out=$(sh "$script_dir/greet.sh" -x 2>/dev/null); status=$?`. The file keeps `set -u` and does not use `set -e`. It exits 0 when all eleven cases pass and 1 when any case fails. | covered |
| REQ-008 | Both files stay executable, start with `#!/bin/sh`, contain only POSIX sh (no bashisms; `dash -n` is clean), and use only POSIX utilities (`getopts`, `printf`, `tr`, `dirname`). The test still finds `greet.sh` relative to its own location and passes from any working directory. All code comments are in English (`.claude/rules/shared/code-comments.md`). | covered |

## Example Mapping

| Rule | Example invocation | Expected stdout | Expected stderr | Expected exit |
| --- | --- | --- | --- | --- |
| `-u` upper-cases the whole line (REQ-001) | `scripts/greet.sh -u Alice` | `HELLO, ALICE!` | empty | 0 |
| Spaces survive `-u` (REQ-001) | `scripts/greet.sh -u 'Ada Lovelace'` | `HELLO, ADA LOVELACE!` | empty | 0 |
| `-u` with no name greets the world (REQ-002) | `scripts/greet.sh -u` | `HELLO, WORLD!` | empty | 0 |
| `-u` with an empty name greets the world (REQ-002) | `scripts/greet.sh -u ""` | `HELLO, WORLD!` | empty | 0 |
| No `-u` means unchanged output (REQ-003) | `scripts/greet.sh Alice` | `Hello, Alice!` | empty | 0 |
| A lone `-` is still a name (REQ-003) | `scripts/greet.sh -` | `Hello, -!` | empty | 0 |
| `--` ends options (REQ-004) | `scripts/greet.sh -- -u` | `Hello, -u!` | empty | 0 |
| An option after the name is an ignored extra argument (REQ-004) | `scripts/greet.sh Alice -u` | `Hello, Alice!` | empty | 0 |
| A repeated flag is harmless (REQ-004) | `scripts/greet.sh -uu bob` | `HELLO, BOB!` | empty | 0 |
| An unknown option is a usage error (REQ-005) | `scripts/greet.sh -x` | empty | getopts diagnostic + `usage: greet.sh [-u] [name]` | 2 |
| An unknown letter after `-u` is still an error (REQ-005) | `scripts/greet.sh -ux` | empty | getopts diagnostic + `usage: greet.sh [-u] [name]` | 2 |
| A dash-leading name now needs `--` (REQ-005) | `scripts/greet.sh -Bob` / `scripts/greet.sh -- -Bob` | empty / `Hello, -Bob!` | usage / empty | 2 / 0 |
| Only ASCII is upper-cased (REQ-006) | `scripts/greet.sh -u café` | `HELLO, CAFé!` | empty | 0 |
| The test passes against the new script (REQ-007) | `sh scripts/greet.test.sh` | eleven `ok   ...` lines | empty | 0 |
| The test fails against the pre-change script (REQ-007) | `sh scripts/greet.test.sh` with the `feat/greet-script` version of `greet.sh` | `FAIL ...` lines for the `-u` and unknown-option cases | empty | 1 |

During this lane, every `scripts/greet.sh` row above was run under dash against the design's illustrative script, and each gave the stdout and exit status shown. The two `greet.test.sh` rows describe the target state for the implementation lane. Six rows document required behavior that the test suite does not have to include as cases (see REQ-007 and Out Of Scope): the lone `-`, `Alice -u`, `-uu bob`, `-ux`, `-Bob`, and `-u café`.

## Acceptance Criteria

1. (REQ-001) `scripts/greet.sh -u Alice` prints exactly `HELLO, ALICE!\n` and exits 0. `scripts/greet.sh -u 'Ada Lovelace'` prints exactly `HELLO, ADA LOVELACE!\n`.
2. (REQ-002) `scripts/greet.sh -u` and `scripts/greet.sh -u ""` each print exactly `HELLO, WORLD!\n` and exit 0.
3. (REQ-003) Without `-u`: `Alice` → `Hello, Alice!\n`, no argument → `Hello, world!\n`, `""` → `Hello, world!\n`, `'Ada Lovelace'` → `Hello, Ada Lovelace!\n`. All exit 0. The four pre-existing test cases pass unmodified.
4. (REQ-004) `scripts/greet.sh -- -u` prints exactly `Hello, -u!\n` and exits 0. Option parsing uses the `getopts` built-in.
5. (REQ-005) `scripts/greet.sh -x` prints nothing on stdout, writes a stderr that contains the line `usage: greet.sh [-u] [name]`, and exits 2.
6. (REQ-006) The conversion is `LC_ALL=C tr '[:lower:]' '[:upper:]'`, applied only when `-u` is given. `LC_ALL=C` is set on the `tr` command itself, not exported to the whole script.
7. (REQ-007) `scripts/greet.test.sh` contains the four existing cases and the seven new cases named in REQ-007, each reported through `check`. Against the new script, `sh scripts/greet.test.sh` exits 0 with eleven `ok` lines. Against the pre-change script it exits 1 (observed during TDD, before `greet.sh` is changed).
8. (REQ-008) `dash -n scripts/greet.sh scripts/greet.test.sh` succeeds. Both files pass `test -x` and start with `#!/bin/sh`. `./scripts/greet.test.sh` from the repository root and `sh <repo>/scripts/greet.test.sh` from another directory, such as `/tmp`, both exit 0.
9. (REQ-008) Every comment in both files is in English.
10. The diff touches only `scripts/greet.sh` and `scripts/greet.test.sh`, apart from workflow artifacts under `docs/design/`. There are no CI, lefthook, devcontainer, or dependency changes.

### Testing expectations

- TDD order: add the seven new cases to `scripts/greet.test.sh` first and run `sh scripts/greet.test.sh`. The new `-u` and unknown-option cases must FAIL against the pre-change `greet.sh` (for example, `-u Alice` currently prints `Hello, -u!`, and `-x` currently exits 0), while the four old cases pass. Then change `greet.sh` and confirm all eleven pass.
- Run `dash -n` on both files.
- Run the suite from the repository root (`./scripts/greet.test.sh` and `sh scripts/greet.test.sh`) and from a different working directory.
- ShellCheck is not installed as a command, so it is not required. If a reviewer runs it, the files should be clean under `--shell=sh`.

### Risks

- **Interpretive choices could be reversed by a reviewer.** These are whole-line casing (REQ-001), ASCII-only casing (REQ-006), and dash-leading names needing `--` (REQ-005). Mitigation: each one is recorded in the design, pinned by a test case or example, and cheap to change. The narrowest question for a human is whether `-u` should upper-case only the name (`Hello, ALICE!`).
- **Behavior change for dash-leading names (REQ-005).** A caller who passed `-Bob` now gets exit 2. Mitigation: such names are unrealistic for a greeting, the error is loud with a usage line, and the `-- -u` case pins the workaround.
- **Exact getopts diagnostic varies by shell.** dash prints `Illegal option -x`, and bash and others word it differently. Mitigation: requirements and tests check only the exit status and the empty stdout, and AC 5 checks only for the script's own usage line. The diagnostic wording is not pinned.
- **No CI coverage.** CI runs only markdownlint, so a regression would not be caught automatically. This is accepted for this scope. The CI-wiring proposal from the greet-script build already covers it.

## Out Of Scope

- `--help`, long options (such as `--upper`), and any option other than `-u`.
- Locale-aware upper-casing of non-ASCII letters.
- Accepting `-u` after the name (`Alice -u` keeps printing `Hello, Alice!`).
- Test cases for `Alice -u`, `-uu`, `-ux`, `-Bob`, `-`, or non-ASCII input. These are documented consequences, not target requirements.
- Pinning the wording of the shell's `getopts` diagnostic.
- Running `scripts/greet.test.sh` in CI or lefthook. That is already proposed to mayor separately.
- Refactoring the test into a table-driven runner, or adding a shell test framework.
- Mirroring this spec under `docs/superpowers/specs/`.

## Open Questions

None. The three interpretive choices (whole-line casing, ASCII-only casing, `--` for dash-leading names) were decided in the approved design and are recorded under Risks with how to reverse them.
