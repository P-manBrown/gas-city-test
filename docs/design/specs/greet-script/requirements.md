---
schema: gc.build.requirements.v1
workflow:
  id: gct-7so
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
    - path: _bmad-output/stories/1-1-greet-script.md
      hash: sha256:e3d17ef20bd047cb276d2babaea26a551153a58a100272e98898413819bca20c
    - path: docs/design/specs/greet-script/brainstorming/design.md
      hash: sha256:ed30a7c9069a80ce3b10d3728cd106af2b2a27529b600c5fffd89183549a7b38
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: docs/design/specs/greet-script/brainstorming/approval.md
      hash: sha256:5a3be3855c8511701c0bfa4d8d631f4560d4a265a5b2a348d4556d67eb35b665
    - path: beads/gct-70k
      hash: bead:gct-70k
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
      status: out_of_scope
      rationale: >-
        Story 1-1 says nothing else in the repository changes, so wiring the
        test into CI is excluded. It was proposed to the mayor as tech debt
        for rig gct.
---

# Requirements: greet-script (story 1-1)

- Source story: `_bmad-output/stories/1-1-greet-script.md`
- Approved design: `docs/design/specs/greet-script/brainstorming/design.md`
  (approved autonomously, bead `gct-70k`; summary in
  `docs/design/specs/greet-script/brainstorming/approval.md`)
- This artifact: `docs/design/specs/greet-script/requirements.md`. It is
  also the design doc for the run. It is not mirrored to
  `docs/superpowers/specs/`, because this repository keeps workflow specs
  under `docs/design/specs/` and the story forbids other repository changes.
- Accepted approach: approach A from the design. The script uses parameter
  expansion and `printf`. The self-contained test runs the script as an
  executable.

## Problem Statement

The repository needs a minimal POSIX `sh` script that greets a name. Users
need it so they can check the toolchain with a one-line command. The
repository has no `scripts/` directory yet. The work adds:

- `scripts/greet.sh`, which prints `Hello, <name>!` (default `world`).
- `scripts/greet.test.sh`, a POSIX `sh` test that checks both cases and
  fails loudly.

Nothing else in the repository changes.

## W6H

| Question | Answer |
| --- | --- |
| Who | Users of this repository who want a quick toolchain check, and the developers who keep the scripts working |
| What | `scripts/greet.sh` (greeting) and `scripts/greet.test.sh` (its test) |
| When | Run on demand from a shell. No CI or hook runs them (see Out Of Scope) |
| Where | The `scripts/` directory at the repository root (new directory) |
| Why | To get a one-line way to check that the shell toolchain works |
| How | POSIX `sh`, `#!/bin/sh`. The greeting uses `${1:-world}` and `printf 'Hello, %s!\n'`. The test runs the script directly and compares its stdout and exit status |
| How much | Two new executable files with no new dependencies. No other tracked file changes |

## User Stories

- **US-1:** As a user of this repository, I want to run
  `scripts/greet.sh <name>` and see `Hello, <name>!`. This lets me confirm
  with one command that the toolchain works. (Story AC 1)
- **US-2:** As a user, I want to run `scripts/greet.sh` with no argument and
  see `Hello, world!`. This lets me use it without having to think of a
  name. (Story AC 2)
- **US-3:** As a developer, I want `scripts/greet.test.sh` to check both
  cases and to exit non-zero when one of them fails. This lets me catch a
  regression from one command. (Story AC 3)

## Technical Stories

- **TS-1:** Both files start with `#!/bin/sh` and use only POSIX `sh`
  syntax and base POSIX utilities. They must not use bash-only syntax:
  `[[ ]]`, arrays, `local`, `$'..'`, `echo -e`, `pipefail`, `function`
  keyword, or `source`.
- **TS-2:** Both files are committed with git mode `100755`.
- **TS-3:** The test finds `greet.sh` relative to its own location. It uses
  `script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)`, so it works
  from any current directory.
- **TS-4:** Code comments in both files are in English
  (`.claude/rules/shared/code-comments.md`).

## Behavior Requirements

The coverage matrix below lists every requirement. Its ID/Status pairs must
match `trace.coverage` exactly.

| ID | Requirement | Source | Status |
| --- | --- | --- | --- |
| REQ-001 | `scripts/greet.sh <name>` writes exactly `Hello, <name>!` and one newline to stdout and exits 0 | Story AC 1; design AC 1 | covered |
| REQ-002 | `scripts/greet.sh` with no argument writes exactly `Hello, world!` and one newline to stdout and exits 0 | Story AC 2; design AC 2 | covered |
| REQ-003 | `scripts/greet.test.sh` checks the named case and the no-argument case. It exits 0 when both pass and exits 1 when either fails. All cases run even if an earlier one fails | Story AC 3; design AC 3 | covered |
| REQ-004 | Both files use `#!/bin/sh`, contain no bash-only syntax (TS-1), and are committed as executable (`100755`) | Story Dev Notes; design AC 4 | covered |
| REQ-005 | No other tracked repository file changes. Workflow artifacts under `docs/design/` do not count | Story Dev Notes; design AC 5 | covered |
| REQ-006 | An empty first argument (`greet.sh ""`) is treated like a missing one and prints `Hello, world!`. Arguments after the first are ignored | Design decisions (accepted in approval) | covered |
| REQ-007 | The name is passed to `printf` as data (`printf 'Hello, %s!\n' "$name"`), never as the format string. A name with `%`, `\`, or a leading `-n` is printed literally | Design Section 1 | covered |
| REQ-008 | Run `scripts/greet.test.sh` from the required CI workflow | `.claude/rules/shared/lefthook-ci-placement.md`; design follow-ups | out_of_scope |

### `scripts/greet.sh` details

- Starts with `#!/bin/sh` then `set -eu`. With `${1:-world}`, `set -u` is
  safe when `$1` is unset. `set -e` does not change behavior, because no
  command is expected to fail. (This settles the open `set -eu` choice in
  the design approval notes.)
- Body: `name=${1:-world}` then `printf 'Hello, %s!\n' "$name"`.
- It writes nothing to stderr. It has no error paths of its own. If `printf`
  fails (for example, stdout is closed), its non-zero status propagates.

### `scripts/greet.test.sh` details

- Starts with `#!/bin/sh` then `set -u`. It must **not** use `set -e`,
  because it has to capture non-zero statuses from the script under test
  and keep running the remaining cases.
- Runs `"$script_dir/greet.sh"` directly as an executable, not via `sh`. A
  missing executable bit or a missing file therefore fails the cases
  (status 126/127, no matching output).
- A `check` shell function handles each case. It takes a case name, the
  expected stdout, and the arguments to pass. It does the following:
  - Runs the script and records its stdout and exit status.
  - Fails the case when the stdout differs from the expected text or the
    status is not 0. On failure it prints a message to stderr with the case
    name, the expected and actual stdout, and the actual status, and it
    increments a failure counter.
- Stdout comparison: the test compares the stdout captured by command
  substitution `$(...)`, which strips trailing newlines. The test therefore
  checks the greeting text and exit status. The single trailing newline
  required by REQ-001/REQ-002 is verified during implementation by the
  byte-level check in "Testing expectations" below. The test does not need
  to assert it.
- Required cases (minimum):
  1. `named`: argument `Alice`, expected stdout `Hello, Alice!`, status 0.
  2. `default`: no argument, expected stdout `Hello, world!`, status 0.
- Optional extra cases are allowed but not required: an empty argument
  gives `Hello, world!` (REQ-006), and a name with `%s` is printed
  literally (REQ-007).
- End of run: if the failure counter is 0, print a short summary to stdout
  (for example `ok: 2 cases passed`) and exit 0. Otherwise print a failure
  summary to stderr and exit 1.

## Example Mapping

| Rule | Example (command) | Expected stdout | Expected exit |
| --- | --- | --- | --- |
| Named greeting (REQ-001) | `scripts/greet.sh Alice` | `Hello, Alice!` + newline | 0 |
| Named greeting with spaces (REQ-001) | `scripts/greet.sh "Ada Lovelace"` | `Hello, Ada Lovelace!` + newline | 0 |
| Default greeting (REQ-002) | `scripts/greet.sh` | `Hello, world!` + newline | 0 |
| Empty argument falls back (REQ-006) | `scripts/greet.sh ""` | `Hello, world!` + newline | 0 |
| Extra arguments ignored (REQ-006) | `scripts/greet.sh Alice Bob` | `Hello, Alice!` + newline | 0 |
| Name is data, not format (REQ-007) | `scripts/greet.sh '100%s'` | `Hello, 100%s!` + newline | 0 |
| Test passes on a correct script (REQ-003) | `scripts/greet.test.sh` | summary line, for example `ok: 2 cases passed` | 0 |
| Test fails on a wrong greeting (REQ-003) | `scripts/greet.test.sh` with `greet.sh` changed to print `Hi, %s!` | failure details on stderr | 1 |
| Test fails when the script is missing (REQ-003, REQ-004) | `scripts/greet.test.sh` before `greet.sh` exists | failure details on stderr | 1 |
| Works from another directory (TS-3) | `cd /tmp && /path/to/repo/scripts/greet.test.sh` | summary line | 0 |

## Acceptance Criteria

1. `scripts/greet.sh Alice` prints exactly `Hello, Alice!` followed by one
   newline and exits 0 (REQ-001).
2. `scripts/greet.sh` with no argument prints exactly `Hello, world!`
   followed by one newline and exits 0 (REQ-002).
3. `scripts/greet.test.sh` exits 0 against the correct script. It exits 1
   when `greet.sh` is missing or prints a wrong greeting, and it reports
   every failing case on stderr (REQ-003).
4. Both files start with `#!/bin/sh`, contain none of the bash-only
   constructs listed in TS-1, and pass when run under `dash` if it is
   available (REQ-004).
5. `git ls-files -s scripts/` shows mode `100755` for both files (REQ-004).
6. `scripts/greet.sh ""` prints `Hello, world!`.
   `scripts/greet.sh '100%s'` prints `Hello, 100%s!`. Both exit 0
   (REQ-006, REQ-007).
7. The change set adds only `scripts/greet.sh` and `scripts/greet.test.sh`.
   Workflow artifacts under `docs/design/` are the only other changes
   allowed (REQ-005).

### Testing expectations

- TDD order: write `scripts/greet.test.sh` first and run it. It must exit 1
  while `greet.sh` is missing (red). Then add `greet.sh` and confirm the
  test exits 0 (green).
- Negative check: temporarily change the greeting text and confirm the test
  exits 1. Revert the change afterwards.
- Byte-level output check for the trailing newline:
  `scripts/greet.sh Alice | od -c` ends with `!  \n`. The same holds for
  the no-argument case.
- Portability: `dash scripts/greet.test.sh` (if `dash` is installed) exits
  0. `shellcheck` is not installed in the dev container and is not a
  required gate.
- Run the test from a directory other than the repository root and confirm
  that it exits 0.
- Confirm `git ls-files -s scripts/` and `git status` as in criteria 5 and
  7.

### Risks

- **Executable bit lost** (for example, a file created without
  `chmod +x`, or `core.fileMode=false`). Mitigation: the test runs the
  script directly, and criterion 5 checks the git mode.
- **Bash-only syntax slips in** when `/bin/sh` is bash on the dev machine.
  Mitigation: the `dash` portability check and the TS-1 list.
- **No automated regression run**: nothing runs the test in CI (REQ-008 is
  out of scope). The test runs only when a developer runs it.

## Out Of Scope

- Adding `scripts/greet.test.sh` to `.github/workflows/ci.yml` or lefthook
  (REQ-008). It was proposed to the mayor as tech debt for rig `gct`.
- Handling more than one name. Callers quote names that contain spaces as a
  single argument.
- Options such as `--help`, localisation, or reading the name from stdin or
  environment variables.
- A shared assertion or test helper library, or a test framework.
- Changes to any existing tracked file (README, CI, configs).
- Mirroring this spec to `docs/superpowers/specs/`.

## Open Questions

None. The following decisions are settled in this spec. Revisit them only
if spec review disagrees:

- Empty-string argument prints `Hello, world!` (REQ-006).
- Extra arguments are ignored rather than rejected (REQ-006).
- The test runs `greet.sh` as an executable, not via `sh` (REQ-003,
  REQ-004).
- `greet.sh` uses `set -eu`. `greet.test.sh` uses `set -u` without `set -e`.
- The test does not assert the trailing newline. A byte-level check during
  implementation verifies it instead.
