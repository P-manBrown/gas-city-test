---
schema: gc.build.requirements.v1
workflow:
  id: gct-5bv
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
      hash: sha256:6aacb46d0d49ad1cc179111b00b46d7b9a8f09a58458deb708241f8bfff78085
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009, REQ-010, REQ-011, REQ-012]
    - path: docs/design/specs/greet-uppercase-option/brainstorming/design-approval.md
      hash: sha256:5d4a95a328a2afe4af5586acbb7b34b779a19fbb608dc04aa62f5c626182644c
    - path: beads/gct-9vy
      hash: bead:gct-9vy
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
    - id: REQ-011
      status: covered
    - id: REQ-012
      status: covered
---

# Requirements: greet-uppercase-option

## Problem Statement

`scripts/greet.sh` (on base branch `feat/greet-script`) prints
`Hello, <name>!` for its first argument, or `Hello, world!` when the argument
is absent or empty. It has no option parsing. Every argument, including one
that starts with `-`, is treated as a name.

Bead `gct-9vy` ("Add -u upper-case option to scripts/greet.sh", tracked by
input convoy `gct-7uv`) asks for:

- a `-u` option to `scripts/greet.sh` that prints the greeting in upper case,
  both with and without a name argument
- `-u` cases added to the existing POSIX sh test `scripts/greet.test.sh`
- both files staying POSIX sh

The bead text does not say which part of the line is upper-cased, how options
are parsed, or what happens with unknown options or an option after the name.
The approved design settles each point with a standard POSIX convention, and
this spec pins each one with a requirement and a test case.

Traceability:

- Approved design candidate:
  `docs/design/specs/greet-uppercase-option/brainstorming/design-candidate.md`
- Design approval (autonomous, verdict `done`, lane `gct-igv`):
  `docs/design/specs/greet-uppercase-option/brainstorming/design-approval.md`
- Earlier greet-script spec, which reserved a `getopts` loop for `gct-9vy`:
  `docs/design/specs/greet-script/requirements.md` on `feat/greet-script`
  (REQ-010 there)
- Design-doc mirror: not created. The stock Superpowers location
  `docs/superpowers/specs/` would add a docs tree parallel to the repository's
  `docs/design/specs/` convention, which `doc-gardening` maintains. The
  greet-script run made the same choice. This artifact lives in the repository
  under the workflow artifact root `docs/design/specs/greet-uppercase-option/`,
  so it serves as the in-repo design spec.

## W6H

| Question | Answer |
| --- | --- |
| Who | Users who run `scripts/greet.sh`, and developers and agents who run or extend `scripts/greet.test.sh`. |
| What | A `-u` option on `scripts/greet.sh` that upper-cases the whole greeting line, POSIX option handling (`getopts`, `--`, usage error for unknown options), and seven new test cases plus one new helper in `scripts/greet.test.sh`. |
| When | Now, as the implementation of `gct-9vy`. The greet-script work (`feat/greet-script`) is the base and is not merged yet. |
| Where | `scripts/greet.sh` and `scripts/greet.test.sh` only, plus workflow artifacts under `docs/design/`. Published as one PR stacked on `feat/greet-script`. |
| Why | To deliver the option requested by `gct-9vy`, with real option parsing at the extension point that the greet-script design reserved, and with tests that pin every new behavior. |
| How | A `getopts u` loop sets a flag, `shift $((OPTIND - 1))` drops the parsed options, the greeting is built from `${1:-world}`, and it is piped through `tr '[:lower:]' '[:upper:]'` only when the flag is set. |
| How much | About 15 lines of logic in `greet.sh` and about 20 added lines in `greet.test.sh`. No new tools, dependencies, CI jobs, or documentation changes. |

## User Stories

- US-1: As a user, I run `scripts/greet.sh -u` and see `HELLO, WORLD!`.
- US-2: As a user, I run `scripts/greet.sh -u Alice` and see `HELLO, ALICE!`.
- US-3: As a user, I run `scripts/greet.sh` without `-u` and see the same
  output as before this change.
- US-4: As a user who passes an unknown option by mistake, I get a usage line
  on stderr and a non-zero exit status, not a greeting for the option text.
- US-5: As a user whose name starts with `-`, I run `scripts/greet.sh -- -x`
  and see `Hello, -x!`.
- US-6: As a developer, I run `sh scripts/greet.test.sh` and get one
  `ok` / `not ok` line for each of the twelve cases, and an exit status that
  says whether every case passed.

## Technical Stories

- TS-1: As a maintainer, I want both files to stay strict POSIX sh, so that
  they run unchanged under `dash` (the dev container's `/bin/sh`) and any other
  POSIX shell.
- TS-2: As a maintainer, I want options parsed with the `getopts` builtin, so
  that `--`, grouped flags, and unknown options follow the POSIX Utility Syntax
  Guidelines, and a future option is one more `case` branch.
- TS-3: As a maintainer, I want the usage-error test to ignore stderr text,
  so that the test does not depend on the shell's `getopts` diagnostic wording
  (for example, `dash` prints `Illegal option -x`, and `bash` prints different
  text).

### Constraints

- Shebang `#!/bin/sh` in both files. No bashisms: no `[[ ]]`, arrays, `local`,
  `function`, `$'...'`, `${var^^}`, `typeset -u`, `declare`, `echo -e`, or
  `source`.
- Only `sh` builtins and POSIX utilities. The upper-case step uses `tr`. The
  test keeps using `printf`, `dirname`, `cd`, and `pwd`. No test framework and
  no dependency on `shellcheck`, which is not installed in the dev container.
- Both files keep mode 755.
- All code comments are in English (`.claude/rules/shared/code-comments.md`).
- The existing five test cases and the existing `check` helper stay unchanged.

### Accepted design

Approach A from the design candidate: a `getopts` loop plus `tr` on the whole
line. Approach B (comparing `$1` literally with `-u`) and approach C (`awk`
`toupper` for the conversion) were rejected there, with reasons recorded.

`scripts/greet.sh` target shape. Comment and message wording is left to the
implementer. The behavior is fixed by the requirements below.

```sh
#!/bin/sh
# Print a greeting for the first operand, or for "world" when it is absent or empty.
# With -u, print the greeting in upper case.
set -eu

usage() {
  printf 'usage: greet.sh [-u] [name]\n' >&2
}

upper=0
while getopts u opt; do
  case $opt in
    u) upper=1 ;;
    *) usage; exit 2 ;;
  esac
done
shift $((OPTIND - 1))

greeting="Hello, ${1:-world}!"
if [ "$upper" -eq 1 ]; then
  printf '%s\n' "$greeting" | tr '[:lower:]' '[:upper:]'
else
  printf '%s\n' "$greeting"
fi
```

- Interface: `greet.sh [-u] [name]`.
- `set -eu` stays safe. `${1:-world}` does not trip nounset when no operand is
  left. `getopts` returning non-zero at the end of the options ends the
  `while` loop and does not trigger `-e`.
- `!` inside double quotes is literal in POSIX sh.
- The greeting is piped into `tr`, not captured with `$(...)`, so the output
  stays byte-exact.

`scripts/greet.test.sh` additions. They go after the existing five cases and
before the final `[ "$failures" -eq 0 ]`:

```sh
# check_usage_error DESC [ARGS...]: run greet.sh with ARGS and expect exit status 2 and no stdout.
check_usage_error() {
  desc=$1
  shift
  actual=$(sh "$greet" "$@" 2>/dev/null)
  status=$?
  if [ "$status" -eq 2 ] && [ -z "$actual" ]; then
    printf 'ok - %s\n' "$desc"
  else
    printf 'not ok - %s\n' "$desc"
    printf '  expected: no output (exit 2)\n  actual:   %s (exit %s)\n' "$actual" "$status"
    failures=$((failures + 1))
  fi
}

check 'upper-case option without name greets WORLD' 'HELLO, WORLD!' -u
check 'upper-case option with name' 'HELLO, ALICE!' -u Alice
check 'upper-case option with empty argument greets WORLD' 'HELLO, WORLD!' -u ''
check 'upper-case option keeps spaces' 'HELLO, JANE DOE!' -u 'Jane Doe'
check 'option after name is an ignored extra argument' 'Hello, Alice!' Alice -u
check 'double dash lets a name start with a dash' 'Hello, -u!' -- -u
check_usage_error 'unknown option is a usage error' -x
```

Data flow: `argv` → `getopts` (sets `upper`, or exits 2) → `shift` →
`${1:-world}` → `"Hello, ...!"` → `tr` (only when `upper=1`) → stdout.

## Behavior Requirements

- **REQ-001**: `scripts/greet.sh` keeps mode 755, starts with `#!/bin/sh`,
  contains none of the bashisms listed under Constraints, uses only `sh`
  builtins and `tr`, and has only English comments. It parses options with the
  `getopts` builtin and the option string `u`.
- **REQ-002**: `greet.sh -u` with no operand prints exactly `HELLO, WORLD!`
  followed by one newline on stdout, writes nothing to stderr, and exits 0.
- **REQ-003**: `greet.sh -u <name>` prints `Hello, <name>!` with the whole line
  upper-cased, followed by one newline, writes nothing to stderr, and exits 0.
  `greet.sh -u Alice` prints exactly `HELLO, ALICE!`.
- **REQ-004**: `-u` changes only the case of the output, not how the name is
  chosen. `greet.sh -u ''` prints `HELLO, WORLD!`. `greet.sh -u 'Jane Doe'`
  prints `HELLO, JANE DOE!`. Extra operands after the name stay ignored.
  Giving the option more than once (`-u -u` or `-uu`) has the same effect as
  giving it once. This last rule follows from setting a flag and has no test
  case.
- **REQ-005**: Upper-casing is done with `tr '[:lower:]' '[:upper:]'` on the
  whole greeting line. ASCII letters `a`-`z` are guaranteed to become `A`-`Z`.
  Characters outside ASCII follow the platform `tr` and the current locale,
  and are not specified or tested.
- **REQ-006**: Without `-u`, the five existing behaviors are unchanged:
  no operand prints `Hello, world!`, `Alice` prints `Hello, Alice!`, an empty
  operand prints `Hello, world!`, `'Jane Doe'` prints `Hello, Jane Doe!`, and
  `Alice Bob` prints `Hello, Alice!`. Each exits 0 with empty stderr.
- **REQ-007**: Options are recognized only before the first operand. An
  option-like argument after the first operand is an extra operand and is
  ignored. `greet.sh Alice -u` prints `Hello, Alice!` and exits 0.
- **REQ-008**: `--` ends option parsing, and the next argument is the name
  even if it starts with `-`. `greet.sh -- -u` prints `Hello, -u!` and exits 0.
- **REQ-009**: An unknown option (for example `greet.sh -x`) writes nothing to
  stdout, writes a usage line that contains `[-u]` to stderr, and exits 2. The
  usage line comes after the diagnostic that `getopts` prints itself, and the
  recommended text is `usage: greet.sh [-u] [name]`. This is an intended
  behavior change: before this work, `greet.sh -x` printed `Hello, -x!`. Such a
  name now needs `--` (REQ-008).
- **REQ-010**: `scripts/greet.test.sh` keeps mode 755, `#!/bin/sh`, POSIX sh,
  English comments, and its existing `check` helper and five cases unchanged.
  It adds one helper, `check_usage_error DESC [ARGS...]`, which runs `greet.sh`
  through `sh`, discards stderr, and passes only when the exit status is 2 and
  stdout is empty. It adds exactly the seven cases listed in Example Mapping,
  after the existing five and before the final failure-count check. All twelve
  cases run even if one fails. The test exits 0 only when every case passes,
  and 1 otherwise.
- **REQ-011**: `sh scripts/greet.test.sh` and `dash scripts/greet.test.sh` each
  print twelve `ok - ...` lines and exit 0.
- **REQ-012**: The change touches no CI configuration (`.github/`), no
  lefthook configuration, and no `README.md`. Only `scripts/greet.sh`,
  `scripts/greet.test.sh`, and workflow artifacts under `docs/design/` are
  changed. The work is published as one PR stacked on `feat/greet-script`.

## Example Mapping

| Rule | Example (command) | Expected stdout | Exit | Test case |
| --- | --- | --- | --- | --- |
| REQ-002: `-u` without name | `sh scripts/greet.sh -u` | `HELLO, WORLD!` | 0 | `upper-case option without name greets WORLD` |
| REQ-003: `-u` with name | `sh scripts/greet.sh -u Alice` | `HELLO, ALICE!` | 0 | `upper-case option with name` |
| REQ-004: `-u` with empty operand | `sh scripts/greet.sh -u ''` | `HELLO, WORLD!` | 0 | `upper-case option with empty argument greets WORLD` |
| REQ-004, REQ-005: `-u` keeps spaces | `sh scripts/greet.sh -u 'Jane Doe'` | `HELLO, JANE DOE!` | 0 | `upper-case option keeps spaces` |
| REQ-007: option after name is ignored | `sh scripts/greet.sh Alice -u` | `Hello, Alice!` | 0 | `option after name is an ignored extra argument` |
| REQ-008: `--` ends options | `sh scripts/greet.sh -- -u` | `Hello, -u!` | 0 | `double dash lets a name start with a dash` |
| REQ-009: unknown option | `sh scripts/greet.sh -x` | (empty; usage line on stderr) | 2 | `unknown option is a usage error` |
| REQ-006: existing behaviors | the five existing commands | unchanged | 0 | the five existing cases |
| REQ-004: repeated option | `sh scripts/greet.sh -uu Alice` | `HELLO, ALICE!` | 0 | none (follows from the flag; checked by review) |

## Acceptance Criteria

1. AC-1 (REQ-001): `git ls-files -s scripts/greet.sh` shows mode `100755`. The
   first line is `#!/bin/sh`. Review finds `getopts u`, no bashism from the
   Constraints list, no external command other than `tr`, and only English
   comments.
2. AC-2 (REQ-002): `sh scripts/greet.sh -u` prints exactly `HELLO, WORLD!` and
   exits 0, with empty stderr.
3. AC-3 (REQ-003): `sh scripts/greet.sh -u Alice` prints exactly
   `HELLO, ALICE!` and exits 0, with empty stderr.
4. AC-4 (REQ-004, REQ-005): `sh scripts/greet.sh -u ''` prints
   `HELLO, WORLD!`, and `sh scripts/greet.sh -u 'Jane Doe'` prints
   `HELLO, JANE DOE!`. Each exits 0. Review confirms that the conversion uses
   `tr '[:lower:]' '[:upper:]'` on the whole line, piped and not captured.
5. AC-5 (REQ-006): without `-u`, the five existing cases in
   `scripts/greet.test.sh` pass unchanged, and their lines in the test file are
   not modified.
6. AC-6 (REQ-007, REQ-008): `sh scripts/greet.sh Alice -u` prints
   `Hello, Alice!` and exits 0. `sh scripts/greet.sh -- -u` prints
   `Hello, -u!` and exits 0.
7. AC-7 (REQ-009): `sh scripts/greet.sh -x` writes nothing to stdout, writes a
   line containing `[-u]` to stderr, and exits 2.
8. AC-8 (REQ-010): `git ls-files -s scripts/greet.test.sh` shows mode
   `100755`. The file contains the existing five cases plus the
   `check_usage_error` helper and the seven new cases from Example Mapping.
9. AC-9 (REQ-010, REQ-011): `sh scripts/greet.test.sh` and
   `dash scripts/greet.test.sh` each print twelve `ok - ...` lines and exit 0.
10. AC-10 (REQ-010): in the TDD red step (new cases added, `greet.sh`
    unchanged), the test prints `not ok - ...` for the four `-u` cases, the
    `--` case, and the unknown-option case. It prints `ok - ...` for the five
    existing cases and the `Alice -u` case, runs every case, and exits 1.
11. AC-11 (REQ-012): the implementation PR diff contains no changes under
    `.github/`, no lefthook files, and no `README.md` change, and the PR's base
    is `feat/greet-script`.

### Testing expectations

- Follow TDD. Add the helper and the seven cases to `scripts/greet.test.sh`
  first, and run `sh scripts/greet.test.sh` against the unchanged script. The
  expected red result is in AC-10. The `Alice -u` case already passes, because
  it pins existing behavior.
- Then change `scripts/greet.sh`, and run `sh scripts/greet.test.sh` and
  `dash scripts/greet.test.sh`. Both must give twelve `ok` lines and exit 0.
- Check stderr by hand for AC-2, AC-3, and AC-7, because the test discards or
  ignores stderr.
- Optionally run `bash --posix scripts/greet.test.sh` if `bash` is present.
  `dash` is the required target.
- Confirm both file modes with `git ls-files -s scripts/`.
- The test is not wired into CI in this change (see Out Of Scope).

### Coverage

| ID | Status | Evidence |
| --- | --- | --- |
| REQ-001 | covered | AC-1 |
| REQ-002 | covered | AC-2, test case `upper-case option without name greets WORLD` |
| REQ-003 | covered | AC-3, test case `upper-case option with name` |
| REQ-004 | covered | AC-4, test cases `upper-case option with empty argument greets WORLD` and `upper-case option keeps spaces`; repeated option checked by review |
| REQ-005 | covered | AC-4 |
| REQ-006 | covered | AC-5, the five existing test cases |
| REQ-007 | covered | AC-6, test case `option after name is an ignored extra argument` |
| REQ-008 | covered | AC-6, test case `double dash lets a name start with a dash` |
| REQ-009 | covered | AC-7, test case `unknown option is a usage error` |
| REQ-010 | covered | AC-8, AC-9, AC-10 |
| REQ-011 | covered | AC-9 |
| REQ-012 | covered | AC-11 |

## Out Of Scope

- Long options (`--upper`), `-h` / `--help`, and any option other than `-u`.
- Locale-aware upper-casing of non-ASCII names, and tests for non-ASCII input
  (REQ-005).
- Joining several operands into one name. Extra operands stay ignored.
- Checking the exact stderr text in the test. The `getopts` diagnostic differs
  between shells (TS-3).
- README, ARCHITECTURE, CI, or lefthook changes. Running `scripts/*.test.sh` in
  CI is already proposed to mayor as `gct` tech debt (branch
  `docs/record-ci-missing-shell-tests`) and is not part of this PR.

## Open Questions

None. The design candidate resolves every point the bead text leaves open:
which part of the line is upper-cased, how options are parsed, an option after
the name, unknown options, `-u` with the existing edge cases, the conversion
tool, and how the new tests are expressed. Each has a recorded basis.

### Risks

- Behavior change: a name that starts with `-` is now parsed as an option.
  `greet.sh -x` was `Hello, -x!` and is now a usage error with exit status 2.
  REQ-008 and REQ-009 pin the new behavior, and `--` is the documented way to
  greet such a name.
- The test checks line content only. `$(...)` strips trailing newlines, so the
  test would not catch an extra trailing blank line. The single `printf '%s\n'`
  call, piped into `tr` and not captured, prevents this by construction, and
  code review checks it.
- The test does not check stderr for success cases. A stray stderr message
  would not fail the suite. The manual stderr checks in Testing expectations
  cover this.
- Without CI wiring, a later change could break the test unnoticed until
  someone runs it by hand. The existing mayor proposal tracks this.
