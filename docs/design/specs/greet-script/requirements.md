---
schema: gc.build.requirements.v1
workflow:
  id: gct-7pd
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
    - path: docs/design/specs/greet-script/brainstorming/design-candidate.md
      hash: sha256:464bf4afde07a5f985ce290e6d43a6ce3f906fdaf8958a04f5cd04e668c4b581
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009]
    - path: beads/gct-490
      hash: bead:gct-490
    - path: beads/gct-doy
      hash: bead:gct-doy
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

# Requirements: greet-script

- Source request: bead gct-490
- Approved design: `docs/design/specs/greet-script/brainstorming/design-candidate.md`
  (approved autonomously by gate gct-doy, iteration 1; see
  `docs/design/specs/greet-script/brainstorming/design-approval.md`)
- Design-doc mirror: no copy was written to `docs/superpowers/specs/`. This
  repository keeps specs under `docs/design/specs/`, so this file at
  `docs/design/specs/greet-script/requirements.md` is the only spec.

## Problem Statement

The repository has no `scripts/` directory and no greeting command. gct-490
asks for a POSIX sh script, `scripts/greet.sh`. It prints `Hello, <name>!` for
its first argument, or `Hello, world!` when no argument is given. A POSIX sh
test, `scripts/greet.test.sh`, must cover both cases. Both files must run on
the dev container's `/bin/sh` with no new dependencies. They must also leave
room for the queued follow-up gct-p3x, which will add a `-u` (upper case)
option.

## W6H

| Question | Answer |
|----------|--------|
| Who | Developers and agents working in the `gct` repository, and the follow-up work gct-p3x that extends the script. |
| What | Add `scripts/greet.sh` (prints a greeting) and `scripts/greet.test.sh` (checks its output). |
| When | Now, as the first piece of work in `scripts/`. It comes before gct-p3x. |
| Where | The new `scripts/` directory at the repository root. |
| Why | gct-490 asks for it. It also gives gct-p3x a script and a test to extend. |
| How | Plain POSIX sh. Output is written with `printf`. The test has a small `assert_output` helper and needs no test framework (approach A in the design). |
| How much | Two small shell files. No new dependencies and no CI changes. |

## User Stories

- US-1: As a developer, when I run `sh scripts/greet.sh` with no argument, I
  see `Hello, world!`.
- US-2: As a developer, when I run `sh scripts/greet.sh Alice`, I see
  `Hello, Alice!`.
- US-3: As a developer, when I run `sh scripts/greet.test.sh` from any
  directory, I learn from its exit status and its PASS/FAIL lines whether
  the greeting behaviour is correct.

## Technical Stories

- TS-1: As the maintainer of gct-p3x, I can add a `getopts` loop before the
  name is assigned in `scripts/greet.sh` without restructuring the script.
- TS-2: As the maintainer of gct-p3x, I can add test cases to
  `scripts/greet.test.sh` with one more `assert_output` call per case.
- TS-3: As a reviewer, I can check both files with only `/bin/sh` and the
  standard POSIX utilities in the base image.

## Behavior Requirements

| ID | Requirement |
|----|-------------|
| REQ-001 | `scripts/greet.sh` exists, has file mode 755, starts with `#!/bin/sh`, and uses only POSIX sh features (no bashisms). |
| REQ-002 | With no argument, or with an empty first argument, `scripts/greet.sh` writes exactly `Hello, world!` and a newline to stdout. The name is taken as `${1:-world}`. |
| REQ-003 | With a non-empty first argument `<name>`, `scripts/greet.sh` writes exactly `Hello, <name>!` and a newline to stdout. The output uses `printf 'Hello, %s!\n' "$name"`, so `%` and `\` in the name are printed as they are. |
| REQ-004 | `scripts/greet.sh` ignores all arguments after the first. It exits with status 0 and writes nothing to stderr. |
| REQ-005 | `scripts/greet.test.sh` exists, has file mode 755, starts with `#!/bin/sh`, uses only POSIX sh features, and needs no external test framework. |
| REQ-006 | `scripts/greet.test.sh` finds the script under test relative to its own path, with `script_dir=$(cd "$(dirname "$0")" && pwd)`. It runs the script as `sh "$script_dir/greet.sh" ...`, so the test gives the same result from any working directory. |
| REQ-007 | `scripts/greet.test.sh` defines a helper `assert_output <expected> [args...]`. The helper runs the script with the given args and compares its stdout with `<expected>`. On a match it prints `PASS: <description>` to stdout. On a mismatch it prints `FAIL: <description>: expected '<expected>', got '<actual>'` to stderr and adds one to a failure counter. |
| REQ-008 | `scripts/greet.test.sh` checks at least two cases: no argument gives `Hello, world!`, and `Alice` gives `Hello, Alice!`. It ends with a summary line. It exits 1 if any case failed and 0 otherwise. |
| REQ-009 | Comments in both files are in English. The change adds no new dependencies, no CI jobs and no option parsing. Any Markdown it adds passes the repository's markdownlint configuration. |

## Example Mapping

| Rule | Example | Expected result |
|------|---------|-----------------|
| REQ-002 default name | `sh scripts/greet.sh` | stdout `Hello, world!`, exit 0 |
| REQ-002 empty argument | `sh scripts/greet.sh ""` | stdout `Hello, world!`, exit 0 |
| REQ-003 given name | `sh scripts/greet.sh Alice` | stdout `Hello, Alice!`, exit 0 |
| REQ-003 literal output | `sh scripts/greet.sh '100%'` | stdout `Hello, 100%!`, exit 0 |
| REQ-004 extra arguments | `sh scripts/greet.sh Bob Carol` | stdout `Hello, Bob!`, exit 0, stderr empty |
| REQ-006 any directory | `cd /tmp && sh /path/to/repo/scripts/greet.test.sh` | same PASS lines and exit status as when run from the repository root |
| REQ-007/REQ-008 failing case | `greet.sh` changed to print `Hi, world!` | stderr has a `FAIL: ...` line for the no-argument case; `greet.test.sh` exits 1 |
| REQ-008 passing run | correct `greet.sh` | two `PASS:` lines and a summary; `greet.test.sh` exits 0 |

## Acceptance Criteria

| ID | Status | Acceptance criterion | How to verify |
|----|--------|----------------------|---------------|
| REQ-001 | covered | `scripts/greet.sh` is executable, starts with `#!/bin/sh`, and is POSIX sh. | `test -x scripts/greet.sh`; `head -n 1 scripts/greet.sh`; read the file (optionally run `shellcheck -s sh` if it is installed locally) |
| REQ-002 | covered | Default and empty-argument output is `Hello, world!`. | `[ "$(sh scripts/greet.sh)" = 'Hello, world!' ]`; `[ "$(sh scripts/greet.sh '')" = 'Hello, world!' ]` |
| REQ-003 | covered | A given name is printed literally. | `[ "$(sh scripts/greet.sh Alice)" = 'Hello, Alice!' ]`; `[ "$(sh scripts/greet.sh '100%')" = 'Hello, 100%!' ]` |
| REQ-004 | covered | Extra arguments are ignored; exit 0; stderr empty. | `sh scripts/greet.sh Bob Carol 2>err.txt` prints `Hello, Bob!`, exits 0, and leaves `err.txt` empty |
| REQ-005 | covered | `scripts/greet.test.sh` is executable, starts with `#!/bin/sh`, is POSIX sh, and has no framework dependency. | `test -x scripts/greet.test.sh`; `head -n 1 scripts/greet.test.sh`; read the file |
| REQ-006 | covered | The test works from any working directory. | Run `sh scripts/greet.test.sh` from the repository root and from `/tmp` using an absolute path; both exit 0 |
| REQ-007 | covered | `assert_output` reports PASS/FAIL in the specified formats and counts failures. | Read the helper; temporarily break `greet.sh` and see a `FAIL: ... expected '...', got '...'` line on stderr |
| REQ-008 | covered | Both required cases are covered; exit 0 when correct, non-zero when either case is wrong. | `sh scripts/greet.test.sh; echo $?` gives 0; with `greet.sh` temporarily broken it gives 1 |
| REQ-009 | covered | English comments, no new dependencies or CI jobs, no option parsing, Markdown passes lint. | Read the diff; `.github/workflows/` unchanged; `markdownlint-cli2` passes on changed `.md` files |

## Out Of Scope

- Option parsing, including the `-u` upper-case option. gct-p3x will add it.
- A CI job that runs `scripts/greet.test.sh`. CI stays markdownlint-only.
- Greeting more than one name. Arguments after the first are ignored, not
  rejected.
- Localized or configurable greeting text.
- Adding a shell test framework (bats-core, shunit2) or making `shellcheck` a
  required dependency.

## Open Questions

None. The approved design settled all open points with recorded defaults:
an empty argument means `world`, extra arguments are ignored, output uses
`printf`, and the test covers only the two required cases. No human answer is
needed.

## Testing Expectations

- Main check: `sh scripts/greet.test.sh` exits 0 and prints PASS for both
  required cases.
- Negative check during implementation: break `scripts/greet.sh` on purpose
  and confirm the test exits non-zero with a FAIL line, then restore it
  (test-driven development: write the test first and see it fail before the
  script exists).
- Manual checks from the Example Mapping table, including the empty-argument,
  `%` and extra-argument rows.
- Optional: `shellcheck -s sh scripts/greet.sh scripts/greet.test.sh` if
  shellcheck is available locally.

## Risks

- Portability: a bashism could slip in and pass under a `/bin/sh` that is
  bash. Keep to POSIX constructs (`[ ]`, `$(...)`, no arrays, no `[[ ]]`, no
  `local`). Run `shellcheck -s sh` when it is available.
- Output portability: `echo` treats backslashes and `-n` differently between
  shells. `printf` with a fixed format string avoids this (REQ-003).
- Path handling: a test that uses a relative path to the script breaks when
  run from another directory. REQ-006 requires resolving the path from the
  test's own location.
- Follow-up conflicts: gct-p3x edits the same two files. The linear script
  (TS-1) and the helper-based test (TS-2) keep that change small.

## Spec Self-Review

| Check | Result |
|-------|--------|
| Placeholder scan | No TBD, TODO or unfinished sections. `<name>`, `<expected>` and `<description>` are deliberate parameters, as in the request. |
| Internal consistency | REQ-001 to REQ-009 match the approved design's Sections 1-2, its acceptance criteria and its recorded defaults. The coverage in the front matter matches the Acceptance Criteria table. |
| Scope check | Two small shell files. Fits one implementation plan (`docs/design/plans/active/greet-script.md`). |
| Ambiguity check | Edge cases are stated explicitly: an empty argument (REQ-002), `%`/`\` in the name (REQ-003), extra arguments (REQ-004), the working directory (REQ-006), and where PASS/FAIL lines go (REQ-007). |
