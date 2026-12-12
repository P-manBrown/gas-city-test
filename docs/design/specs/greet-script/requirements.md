---
schema: gc.build.requirements.v1
workflow:
  id: gct-4vc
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
      hash: sha256:d4bc9b0c2b1b0e6b595d7156860a2dffac777a4c8f8f6bf9ffdedaab148ed1b1
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: beads/gct-lkq
      hash: bead:gct-lkq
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

# Requirements: greet-script

- Target bead: `gct-lkq`
- Approved design: `docs/design/specs/greet-script/brainstorming/design-candidate.md`
  (approved autonomously by gate bead `gct-fa9`; see
  `docs/design/specs/greet-script/brainstorming/approval-summary.md`)
- Spec mirror: none. This file already lives in the repository under the
  project's design-spec directory, so no copy is made under
  `docs/superpowers/specs/`.

## Problem Statement

The `gct` repository has no `scripts/` directory and no shell scripts. Bead
`gct-lkq` asks for a small POSIX sh command, `scripts/greet.sh`, that prints
`Hello, <name>!` for its first argument, or `Hello, world!` when no name is
given. It also asks for a POSIX sh test, `scripts/greet.test.sh`, that checks
this behavior. The follow-up bead `gct-969` will add a `-u` option to the same
two files, so both must stay simple and easy to extend.

## W6H

| Question | Answer |
|----------|--------|
| Who | Developers and Gas City agents who run or extend the script. The follow-up bead `gct-969` is the first known extender |
| What | `scripts/greet.sh` prints one greeting line. `scripts/greet.test.sh` checks six cases and reports the result |
| When | Whenever someone runs either script by hand (`sh scripts/greet.sh`, `sh scripts/greet.test.sh`). CI does not run the test in this change |
| Where | New directory `scripts/` at the repository root. Both files run under the system `/bin/sh` (`dash` in the devcontainer) |
| Why | Bead `gct-lkq` requests it, and it is the base that `gct-969` builds on |
| Which | Approach A from the design: a single `printf` script plus a self-contained assertion test with no dependencies. bats/shunit2 and golden files were rejected |
| How | `printf 'Hello, %s!\n' "${1:-world}"`. The test runs the script with `sh "$dir/greet.sh" ...` through a `check` helper, compares stdout and exit status, counts failures, and exits 1 if any case fails |

## User Stories

- US-1: As a user, I run `scripts/greet.sh Alice` and see `Hello, Alice!`.
- US-2: As a user, I run `scripts/greet.sh` with no argument and see
  `Hello, world!`.
- US-3: As a developer, I run `sh scripts/greet.test.sh` from any working
  directory and learn whether the greeting behavior is intact. It prints one
  `ok`/`not ok` line per case and a summary line, and its exit status says
  whether everything passed.

## Technical Stories

- TS-1: As the implementer of `gct-969`, I can add an option to `greet.sh` and
  new cases to `greet.test.sh` without restructuring either file.
- TS-2: As a maintainer, I can rely on both files running under `dash` with no
  bashisms and no tools beyond POSIX sh and coreutils.
- TS-3: As a maintainer, I can rely on names that start with `-` or contain
  `%` or `\` being printed literally. The name is passed to `printf` as an
  argument, never as part of the format string.

## Behavior Requirements

| ID | Requirement |
|----|-------------|
| REQ-001 | `scripts/greet.sh` exists, is committed as executable (mode 100755), and its first line is `#!/bin/sh`. A short English comment describing usage follows the shebang |
| REQ-002 | With no argument, `sh scripts/greet.sh` writes exactly `Hello, world!` followed by one newline to stdout and exits 0 |
| REQ-003 | With a first argument `NAME`, `sh scripts/greet.sh NAME` writes exactly `Hello, NAME!` followed by one newline to stdout and exits 0. `NAME` is printed literally, including spaces, a leading `-`, `%`, and `\` |
| REQ-004 | An empty first argument is treated as missing: `sh scripts/greet.sh ""` prints `Hello, world!`. Any arguments after the first are ignored: `sh scripts/greet.sh Ada Bob` prints `Hello, Ada!`. The script has no failure path and always exits 0 |
| REQ-005 | `scripts/greet.test.sh` exists, is committed as executable (mode 100755), starts with `#!/bin/sh`, finds `greet.sh` relative to its own location (`dirname "$0"`), and runs it as `sh "$dir/greet.sh" ...`. It covers the six cases in Example Mapping |
| REQ-006 | `sh scripts/greet.test.sh` prints `ok - <description>` or `not ok - <description>` per case (the `not ok` line also shows the expected and actual values), then a final summary line. It exits 0 when every case passes and 1 when any case fails, where a non-zero exit from `greet.sh` also counts as a failure. Changing the greeting text in `greet.sh` makes it exit non-zero |
| REQ-007 | Neither file uses bashisms (`[[ ]]`, arrays, `local`, `echo -e`, `$'...'`, and similar). Both run correctly under `dash` |
| REQ-008 | Every code comment in both files is written in English (project rule `code-comments.md`) |

## Example Mapping

Rule: the first non-empty argument is the name; otherwise the name is `world`.

| # | Invocation (as written in a shell) | Expected stdout | Exit |
|---|------------------------------------|-----------------|------|
| 1 | `sh scripts/greet.sh` | `Hello, world!` | 0 |
| 2 | `sh scripts/greet.sh Alice` | `Hello, Alice!` | 0 |
| 3 | `sh scripts/greet.sh "Ada Lovelace"` | `Hello, Ada Lovelace!` | 0 |
| 4 | `sh scripts/greet.sh Ada Bob` | `Hello, Ada!` | 0 |
| 5 | `sh scripts/greet.sh ""` | `Hello, world!` | 0 |
| 6 | `sh scripts/greet.sh '-n%s\t'` | `Hello, -n%s\t!` (backslash and `t` as two literal characters) | 0 |

Each row is followed by exactly one newline on stdout. The test compares the
output captured by command substitution, which strips that trailing newline.
This is acceptable because the output is always exactly one line. Rows 1-6
are the six cases that `scripts/greet.test.sh` must contain.

## Acceptance Criteria

| ID | Status | Acceptance check |
|----|--------|------------------|
| REQ-001 | covered | `test -x scripts/greet.sh`, `head -n 1 scripts/greet.sh` prints `#!/bin/sh`, and `git ls-files -s scripts/greet.sh` shows mode `100755` |
| REQ-002 | covered | `sh scripts/greet.sh \| od -c` shows `Hello, world!\n`, and the exit status is 0 (Example 1) |
| REQ-003 | covered | `sh scripts/greet.sh Alice` prints `Hello, Alice!` and a newline and exits 0. Examples 3 and 6 also pass |
| REQ-004 | covered | Examples 4 and 5 pass |
| REQ-005 | covered | `test -x scripts/greet.test.sh`, the first line is `#!/bin/sh`, `git ls-files -s` shows mode `100755`, and the file has one `check` call for each of Examples 1-6. `cd /tmp && sh <repo>/scripts/greet.test.sh` exits 0 |
| REQ-006 | covered | `sh scripts/greet.test.sh` exits 0 and prints six `ok -` lines plus a summary. Temporarily changing `Hello` to `Hi` in `greet.sh` makes it print `not ok -` lines and exit 1 (revert afterwards) |
| REQ-007 | covered | Both files run under `dash` (`/bin/sh` in the devcontainer) and pass the checks above. `shellcheck -s sh` reports nothing if it is available. It is optional, not a gate, because it is not installed in this environment |
| REQ-008 | covered | Review both files: every comment is in English |

Testing expectations: the implementation lane writes `scripts/greet.test.sh`
first (test-driven), sees it fail with no `greet.sh` present, then adds
`greet.sh` and sees `sh scripts/greet.test.sh` exit 0. Markdown files touched
by the change must pass the repository's markdownlint CI check.

Risks:

- Command substitution in the test hides trailing-newline differences.
  REQ-002's `od -c` check covers the newline by hand.
- The test is not run by CI, so a later change could break it without anyone
  noticing. This is accepted for this change and tracked as a follow-up (see
  Out Of Scope).

## Out Of Scope

- The `-u` upper-case option. It belongs to bead `gct-969`.
- General option parsing, `--help`, or a usage/error message.
- Joining several arguments into one name. Only the first argument is used.
- Adding a CI job or lefthook hook that runs `scripts/greet.test.sh`. This was
  proposed to the mayor as tech debt for rig `gct`.
- Any test framework dependency (bats-core, shunit2) or golden-file fixtures.

## Open Questions

None blocking. One decision was made autonomously and may be reversed by a
reviewer: an empty first argument prints `Hello, world!` (REQ-004, Example 5).
To reverse it, change `${1:-world}` to `${1-world}` and change Example 5's
expected output to `Hello, !`.
