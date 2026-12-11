---
schema: gc.build.requirements.v1
workflow:
  id: gct-q58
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
    - path: docs/design/specs/greet-script/brainstorming/design-candidate.md
      hash: sha256:db6360d93edfdb7941177c737f85e21ff6025594028435001d2dd4281292d1bd
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009, REQ-010]
    - path: docs/design/specs/greet-script/brainstorming/design-approval.md
      hash: sha256:5b43c2fd12067bb980fd390071224757b8b2022685182e9e02c561812dc64512
    - path: beads/gct-jmv
      hash: bead:gct-jmv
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
      status: out_of_scope
      rationale: Owned by bead gct-9vy (the -u option); not part of gct-jmv.
---

# Requirements: greet-script

## Problem Statement

The repository has no `scripts/` directory. Bead `gct-jmv` ("Add
scripts/greet.sh greeting script with POSIX sh test", tracked by input convoy
`gct-k80`) asks for two things:

- a POSIX sh script `scripts/greet.sh` that prints `Hello, <name>!` for its first
  argument, or `Hello, world!` when no argument is given
- a POSIX sh test `scripts/greet.test.sh` that covers both cases

The bead text does not define behavior for an empty argument, extra arguments,
or names that contain spaces. The approved design pins each of these to a
conventional default, and the test enforces it.

Traceability:

- Approved design candidate: `docs/design/specs/greet-script/brainstorming/design-candidate.md`
- Design approval (autonomous, verdict `done`, lane `gct-smw`): `docs/design/specs/greet-script/brainstorming/design-approval.md`
- Design-doc mirror: not created. The stock Superpowers location
  `docs/superpowers/specs/` would add a docs tree parallel to the repository's
  established `docs/design/specs/` convention, which `doc-gardening` maintains.
  This artifact already lives in the repository under the workflow artifact root
  `docs/design/specs/greet-script/`, so it serves as the in-repo design spec.

## W6H

| Question | Answer |
| --- | --- |
| Who | Developers and agents working in this repository who run the script or its test. Bead `gct-9vy` will later extend the same two files. |
| What | `scripts/greet.sh` (greeting) and `scripts/greet.test.sh` (framework-free POSIX sh test with five cases). |
| When | Now, as the implementation of `gct-jmv`. `gct-9vy` (the `-u` upper-case option) starts after this work lands. |
| Where | New `scripts/` directory at the repository root. No other files change apart from the workflow artifacts under `docs/design/`. |
| Why | To deliver the greeting script requested by `gct-jmv`, with a test that pins every behavior, including the edge cases the bead text leaves undefined. |
| How | `name=${1:-world}` followed by `printf 'Hello, %s!\n' "$name"`. The test resolves its own directory, runs `sh "$dir/greet.sh" ...` for each case, and compares stdout and exit status. |
| How much | Two small files, both mode 755, about 5 and 30 lines. No new tools, dependencies, CI jobs, or documentation changes. |

## User Stories

- US-1: As a user, I run `scripts/greet.sh Alice` and see `Hello, Alice!`.
- US-2: As a user, I run `scripts/greet.sh` with no argument and see `Hello, world!`.
- US-3: As a developer, I run `sh scripts/greet.test.sh` from any directory and
  get one `ok` / `not ok` line per case and an exit status that says whether
  every case passed.

## Technical Stories

- TS-1: As a maintainer, I want both files to be strict POSIX sh, so that they
  run unchanged under `dash` (the dev container's `/bin/sh`) and any other
  POSIX shell.
- TS-2: As the implementer of `gct-9vy`, I want `greet.sh` to have no option
  parsing yet, so that I can add a `getopts` loop in front of the `name=` line
  without restructuring the script.
- TS-3: As a maintainer, I want the test to be framework-free with a plain
  `ok` / `not ok` report and a meaningful exit status, so that CI can adopt it
  later without changes.

### Constraints

- Shebang `#!/bin/sh` in both files. No bashisms: no `[[ ]]`, arrays, `local`,
  `function`, `$'...'`, `echo -e`, or `source`.
- Only POSIX `sh` and POSIX utilities (`printf`, `dirname`, `cd`, `pwd`). No
  test framework (bats, shunit2) and no dependency on `shellcheck`, which is
  not installed in the dev container.
- Both files are committed with mode 755.
- All code comments are in English (`.claude/rules/shared/code-comments.md`).

### Accepted design

Approach A from the design candidate: a minimal script plus a self-contained
assertion test. Approaches B (building `getopts` now) and C (a table-driven
test) were rejected there, with reasons recorded.

`scripts/greet.sh`:

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when it is absent or empty.
set -eu

name=${1:-world}
printf 'Hello, %s!\n' "$name"
```

- `set -eu` here is the shell's nounset option. It is safe because
  `${1:-world}` does not trip it when `$1` is unset. It is unrelated to the
  `-u` upper-case command-line option, which is out of scope (REQ-010).
- Interface: `greet.sh [name]`. It writes exactly one line to stdout, nothing
  to stderr, and exits 0. It has no error paths.

`scripts/greet.test.sh`, as a structure (message wording is left to the
implementer, and the behavior is fixed):

```sh
#!/bin/sh
# Tests for greet.sh. Run with: sh scripts/greet.test.sh
set -u

dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
greet="$dir/greet.sh"
failures=0

# check DESC EXPECTED [ARGS...]: run greet.sh with ARGS and compare stdout and exit status.
check() {
  desc=$1
  expected=$2
  shift 2
  actual=$(sh "$greet" "$@")
  status=$?
  if [ "$status" -eq 0 ] && [ "$actual" = "$expected" ]; then
    printf 'ok - %s\n' "$desc"
  else
    printf 'not ok - %s\n' "$desc"
    printf '  expected: %s (exit 0)\n  actual:   %s (exit %s)\n' "$expected" "$actual" "$status"
    failures=$((failures + 1))
  fi
}

check 'no argument greets world' 'Hello, world!'
check 'name argument greets name' 'Hello, Alice!' Alice
check 'empty argument greets world' 'Hello, world!' ''
check 'name with spaces is kept intact' 'Hello, Jane Doe!' 'Jane Doe'
check 'extra arguments are ignored' 'Hello, Alice!' Alice Bob

[ "$failures" -eq 0 ]
```

- The test does not use `set -e`, so that one failing case does not stop the
  remaining cases.
- It runs the script through `sh`, so the result does not depend on the
  caller's login shell or on the executable bit.
- `$(...)` strips trailing newlines, so the comparison checks the line content.
  The single-line contract comes from `printf` in the script.

## Behavior Requirements

- **REQ-001**: `scripts/greet.sh` exists, is committed with mode 755, starts
  with `#!/bin/sh`, contains no bashisms, and has only English comments.
- **REQ-002**: With no argument, `greet.sh` prints exactly `Hello, world!`
  followed by one newline on stdout, writes nothing to stderr, and exits 0.
- **REQ-003**: With one argument `<name>`, `greet.sh` prints exactly
  `Hello, <name>!` followed by one newline on stdout, writes nothing to stderr,
  and exits 0. The name is printed verbatim through `printf '%s'`, so `%`,
  backslashes, and a leading `-` are not interpreted.
- **REQ-004**: With an empty-string first argument (`greet.sh ''`), `greet.sh`
  behaves as with no argument and prints `Hello, world!`.
- **REQ-005**: A first argument that contains spaces is printed intact
  (`greet.sh 'Jane Doe'` prints `Hello, Jane Doe!`).
- **REQ-006**: When more than one argument is given, only the first is used.
  The rest are ignored and the exit status is 0 (`greet.sh Alice Bob` prints
  `Hello, Alice!`).
- **REQ-007**: `scripts/greet.test.sh` exists, is committed with mode 755,
  starts with `#!/bin/sh`, is POSIX sh, and has only English comments. It
  locates `greet.sh` relative to its own path, so it works from any current
  directory. It runs exactly the five cases in Example Mapping (no argument,
  name, empty argument, name with spaces, extra arguments). For each case it
  checks both stdout and exit status 0, and it prints `ok - <desc>` or
  `not ok - <desc>`. A failing case also prints the expected and actual output
  and exit status. All cases run even if an earlier one fails. The test exits 0
  only when every case passes, and 1 otherwise.
- **REQ-008**: `sh scripts/greet.test.sh` and `dash scripts/greet.test.sh` both
  pass (five `ok` lines and exit status 0), whether run from the repository root
  or from another directory.
- **REQ-009**: The change touches no CI configuration (`.github/`), no
  lefthook configuration, and no `README.md`. Only `scripts/greet.sh`,
  `scripts/greet.test.sh`, and workflow artifacts under `docs/design/` are added
  or changed.
- **REQ-010** (out of scope): the `-u` upper-case option and any other option
  parsing. Bead `gct-9vy` owns this. Until then, an argument that starts with
  `-` is treated as a plain name (`greet.sh -u` prints `Hello, -u!`). No test
  pins this case, because `gct-9vy` will change it.

## Example Mapping

| Rule | Example (command) | Expected stdout | Exit | Test case |
| --- | --- | --- | --- | --- |
| REQ-002: no argument greets world | `sh scripts/greet.sh` | `Hello, world!` | 0 | `no argument greets world` |
| REQ-003: name argument is greeted | `sh scripts/greet.sh Alice` | `Hello, Alice!` | 0 | `name argument greets name` |
| REQ-004: empty argument greets world | `sh scripts/greet.sh ''` | `Hello, world!` | 0 | `empty argument greets world` |
| REQ-005: spaces are kept intact | `sh scripts/greet.sh 'Jane Doe'` | `Hello, Jane Doe!` | 0 | `name with spaces is kept intact` |
| REQ-006: extra arguments are ignored | `sh scripts/greet.sh Alice Bob` | `Hello, Alice!` | 0 | `extra arguments are ignored` |
| REQ-007: failure is reported | `sh scripts/greet.test.sh` against a deliberately broken `greet.sh` | at least one `not ok - ...` line with expected and actual values | 1 | the verification step under Testing expectations, not a committed case |

## Acceptance Criteria

1. AC-1 (REQ-001): `git ls-files -s scripts/greet.sh` shows mode `100755`. The
   first line is `#!/bin/sh`. Review finds none of the bashisms listed under
   Constraints. All comments are in English.
2. AC-2 (REQ-002): `sh scripts/greet.sh` prints exactly `Hello, world!` and
   exits 0, with empty stderr.
3. AC-3 (REQ-003): `sh scripts/greet.sh Alice` prints exactly `Hello, Alice!`
   and exits 0, with empty stderr.
4. AC-4 (REQ-004, REQ-005, REQ-006): `sh scripts/greet.sh ''` prints
   `Hello, world!`. `sh scripts/greet.sh 'Jane Doe'` prints `Hello, Jane Doe!`.
   `sh scripts/greet.sh Alice Bob` prints `Hello, Alice!`. Each exits 0.
5. AC-5 (REQ-007): `git ls-files -s scripts/greet.test.sh` shows mode
   `100755`, and the first line is `#!/bin/sh`. The file contains exactly the
   five cases from Example Mapping and uses no test framework.
6. AC-6 (REQ-007, REQ-008): run from the repository root and from another
   directory (for example `cd /tmp && sh <repo>/scripts/greet.test.sh`),
   `sh scripts/greet.test.sh` and `dash scripts/greet.test.sh` each print five
   `ok - ...` lines and exit 0.
7. AC-7 (REQ-007): with `greet.sh` temporarily broken (or before it exists,
   during the TDD red step), the test prints `not ok - ...` lines with expected
   and actual values, still runs every case, and exits 1.
8. AC-8 (REQ-009): the diff of the implementation PR contains no changes under
   `.github/`, no lefthook files, and no `README.md` change.

### Testing expectations

- Follow TDD: write `scripts/greet.test.sh` first and confirm that it fails
  (red), then add `scripts/greet.sh` and confirm that it passes (green).
- Run the suite under both `sh` and `dash`. On the dev container `/bin/sh` is
  `dash`, so this checks POSIX compliance directly.
- Run the suite once from a directory other than the repository root.
- Confirm both file modes with `git ls-files -s scripts/`.
- The test is not wired into CI in this change (see Out Of Scope).

### Coverage

| ID | Status | Evidence |
| --- | --- | --- |
| REQ-001 | covered | AC-1 |
| REQ-002 | covered | AC-2, test case `no argument greets world` |
| REQ-003 | covered | AC-3, test case `name argument greets name` |
| REQ-004 | covered | AC-4, test case `empty argument greets world` |
| REQ-005 | covered | AC-4, test case `name with spaces is kept intact` |
| REQ-006 | covered | AC-4, test case `extra arguments are ignored` |
| REQ-007 | covered | AC-5, AC-6, AC-7 |
| REQ-008 | covered | AC-6 |
| REQ-009 | covered | AC-8 |
| REQ-010 | out_of_scope | Owned by bead `gct-9vy` |

## Out Of Scope

- The `-u` upper-case option (REQ-010) and any option parsing (`getopts`,
  `--help`, `--`). Bead `gct-9vy` owns this.
- Greeting more than the first argument, for example by joining all arguments.
- Running `scripts/*.test.sh` in CI or lefthook, and adding a `checks`
  aggregator job. This belongs to the `gct` rig's tech debt. Per City rule 2,
  the proposal was mailed to mayor during brainstorming (design candidate,
  "Follow-ups outside this scope") to record with `tech-debt-tracker`. It is
  not part of this PR.
- README or other user documentation changes.
- Pinning behavior for names that start with `-`, names that contain `%` or
  backslashes, or names that contain newlines. The `printf '%s'` design prints
  these verbatim, but no committed test case pins them.

## Open Questions

None. The design candidate resolves every point the bead text leaves open
(empty argument, extra arguments, output mechanism, names with spaces, how the
test runs the script, and the report format), each with a recorded basis.

### Risks

- The test checks line content only. `$(...)` strips trailing newlines, so the
  test would not catch an extra trailing blank line. The script's single
  `printf 'Hello, %s!\n'` call prevents this by construction, and code review
  checks it.
- Without CI wiring, a future change could break the test unnoticed until
  someone runs it by hand. The mayor proposal tracks this.
- `gct-9vy` will change the behavior of arguments that start with `-`. This is
  why REQ-010 leaves that case unpinned.
