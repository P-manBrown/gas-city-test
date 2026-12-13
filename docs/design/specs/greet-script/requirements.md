---
schema: gc.build.requirements.v1
workflow:
  id: gct-jdl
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
    - path: docs/design/specs/greet-script/brainstorming/design.md
      hash: sha256:926973fa43b15f8e8a53fe08dfdea0d377336e8b31954a99d065c425baaf2f5a
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009]
    - path: docs/design/specs/greet-script/brainstorming/approval-summary.md
      hash: sha256:be5b1195993e328e8c9031b76ba2fd35d6bdf8831d87af21b29218e442dee0aa
    - path: beads/gct-pg9
      hash: bead:gct-pg9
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

- Target bead: gct-pg9
- Workflow root: gct-jdl (`superpowers-build`)
- Approved design: `docs/design/specs/greet-script/brainstorming/design.md`
  (approved in autonomous mode by gct-m82; see `approval-summary.md`)
- Mirror: none. The approved design already lives in the repo under
  `docs/design/specs/greet-script/`, which is this project's spec location,
  so no copy is made under `docs/superpowers/specs/`.

## Problem Statement

The repository has no shell scripts and no `scripts/` directory. gct-pg9 asks
for a POSIX sh script `scripts/greet.sh` that prints `Hello, <name>!` for its
first argument, or `Hello, world!` when no argument is given, together with a
POSIX sh test `scripts/greet.test.sh` that covers both cases. A follow-on bead
(gct-6ai) will later add a `-u` upper-case option to the same script and
extend the same test, so the structure must leave room for that.

## W6H

| Question | Answer |
| --- | --- |
| Who | Developers and agents working in this repo; later, gct-6ai extends the script. |
| What | `scripts/greet.sh` (greeting script) and `scripts/greet.test.sh` (self-contained test). |
| When | Now, as the single PR for gct-pg9. |
| Where | `scripts/` at the repo root (new directory). |
| Why | gct-pg9 requests it; it is the base that gct-6ai builds on. |
| How | POSIX sh with `#!/bin/sh`, `printf` for output, `${1:-world}` for the default, and a hand-written `assert_eq` helper in the test (approach A in the design). |
| How much | Two small files, both committed executable (mode 100755). No new dependencies, no CI changes. |

## User Stories

- US-1: As a user, I run `scripts/greet.sh Alice` and see `Hello, Alice!`.
- US-2: As a user, I run `scripts/greet.sh` with no argument and see
  `Hello, world!`.
- US-3: As a developer, I run `sh scripts/greet.test.sh` from any directory
  and get a clear pass/fail result and exit status.

## Technical Stories

- TS-1: As the gct-6ai implementer, I can add option parsing between
  `set -eu` and `name=...` in `greet.sh`, and add new `assert_eq` lines in
  `greet.test.sh`, without restructuring either file.
- TS-2: As a maintainer, I need both files to use only sh builtins plus
  `dirname`, so they run on the devcontainer's `/bin/sh` (dash, Debian
  bookworm) without installing anything.

## Behavior Requirements

| ID | Requirement |
| --- | --- |
| REQ-001 | `scripts/greet.sh` exists, has shebang `#!/bin/sh`, uses no bashisms (`[[ ]]`, arrays, `local`, `$'..'`, `echo -e`), runs under `set -eu`, and is committed with mode 100755. |
| REQ-002 | `scripts/greet.sh` with no argument writes exactly `Hello, world!` plus one newline to stdout and exits 0. |
| REQ-003 | `scripts/greet.sh <name>` writes exactly `Hello, <name>!` plus one newline to stdout and exits 0. The name is printed literally through `printf 'Hello, %s!\n'`: spaces, a leading `-` and backslashes are not interpreted. |
| REQ-004 | Edge cases in `scripts/greet.sh`: an empty first argument (`""`) is treated like no argument and prints `Hello, world!`. Arguments after the first are ignored. |
| REQ-005 | `scripts/greet.test.sh` exists, has shebang `#!/bin/sh`, uses no bashisms, uses no test framework (no bats, no shunit2), and is committed with mode 100755. |
| REQ-006 | `scripts/greet.test.sh` covers three cases: no argument gives `Hello, world!`, `Alice` gives `Hello, Alice!`, and `"Ada Lovelace"` gives `Hello, Ada Lovelace!`. |
| REQ-007 | `scripts/greet.test.sh` reports results and exits correctly. For each case it prints `ok: <description>` on a match. On a mismatch it prints `FAIL: <description>: expected '<e>', got '<a>'` to stderr and counts a failure. A non-zero exit from `greet.sh` also counts as a failure for that case. It runs every case before deciding the result: it does not use `set -e` (only `set -u`) and captures each run's output and exit status explicitly. It exits 1 with a summary line if any case failed, else 0. |
| REQ-008 | `scripts/greet.test.sh` finds the script relative to itself (`script_dir=$(dirname "$0")`, `greet="$script_dir/greet.sh"`) and invokes it as `sh "$greet" ...`. It therefore works from the repo root and from any other working directory, and does not depend on the exec bit. |
| REQ-009 | Every code comment in both files is in English (rule `.claude/rules/shared/code-comments.md`). |

## Example Mapping

| Rule | Example | Expected |
| --- | --- | --- |
| REQ-002 | `sh scripts/greet.sh` | stdout `Hello, world!\n`, exit 0 |
| REQ-003 | `sh scripts/greet.sh Alice` | stdout `Hello, Alice!\n`, exit 0 |
| REQ-003 | `sh scripts/greet.sh "Ada Lovelace"` | stdout `Hello, Ada Lovelace!\n`, exit 0 |
| REQ-003 | `sh scripts/greet.sh -n` | stdout `Hello, -n!\n`, exit 0 |
| REQ-004 | `sh scripts/greet.sh ""` | stdout `Hello, world!\n`, exit 0 |
| REQ-004 | `sh scripts/greet.sh Alice Bob` | stdout `Hello, Alice!\n`, exit 0 |
| REQ-007 | `sh scripts/greet.test.sh` on the correct script | three `ok:` lines, exit 0 |
| REQ-007 | `sh scripts/greet.test.sh` after changing `Hello` to `Hi` in `greet.sh` | `FAIL:` lines on stderr, summary line, exit 1 |
| REQ-008 | `cd /tmp && sh <repo>/scripts/greet.test.sh` | same result as running from the repo root |

## Acceptance Criteria

| ID | Status | Acceptance criterion | Verification |
| --- | --- | --- | --- |
| REQ-001 | covered | `scripts/greet.sh` exists, is executable, has shebang `#!/bin/sh`, and is POSIX sh. | `git ls-files -s scripts/greet.sh` shows `100755`; `head -n 1` is `#!/bin/sh`; `dash -n scripts/greet.sh` passes; review for bashisms. |
| REQ-002 | covered | No argument prints exactly `Hello, world!` and a newline, exit 0. | `[ "$(sh scripts/greet.sh)" = 'Hello, world!' ]` and exit status 0; covered by the test. |
| REQ-003 | covered | One argument prints exactly `Hello, <name>!` and a newline, exit 0, with the name printed literally. | `Alice` and `Ada Lovelace` covered by the test; `-n` checked manually. |
| REQ-004 | covered | Empty argument prints `Hello, world!`; extra arguments are ignored. | Manual run of `sh scripts/greet.sh ""` and `sh scripts/greet.sh Alice Bob`. |
| REQ-005 | covered | `scripts/greet.test.sh` exists, is executable, is POSIX sh, and uses no test framework. | `git ls-files -s` shows `100755`; shebang check; `dash -n` passes; review for bashisms and framework use. |
| REQ-006 | covered | The test covers no argument, `Alice` and `Ada Lovelace`. | Read the test; its output shows three `ok:` lines. |
| REQ-007 | covered | The test exits 0 on the correct script and non-zero when the output is wrong, after running every case. | `sh scripts/greet.test.sh; echo $?` gives 0; a temporary mutation of the greeting text gives a non-zero exit with `FAIL:` lines (reverted before commit). |
| REQ-008 | covered | The test gives the same result from the repo root and from another directory. | Run it from the repo root and from `/tmp`. |
| REQ-009 | covered | All code comments are in English. | Review both files. |

Testing expectations:

- `sh scripts/greet.test.sh` is the automated test and must exit 0 before
  the PR is opened.
- The mutation check in REQ-007 and the edge-case runs in REQ-003/REQ-004
  are manual checks during implementation; record their results in the
  implementation summary.
- `npx markdownlint-cli2` (the existing CI check) must still pass for any
  Markdown added or changed.
- shellcheck is optional: run it if available, but it is not a gate.

## Out Of Scope

- The `-u` upper-case option (gct-6ai). This spec only requires that the
  structure leaves room for it (TS-1).
- Running `scripts/greet.test.sh` in CI or lefthook. Per the City rules, the
  implementer proposes this to mayor, to be recorded with the gct rig's
  `tech-debt-tracker` skill, instead of adding it to this PR.
- Greeting several names, localization, and reading names from stdin.
- Test frameworks (bats, shunit2) and golden-file tests (approaches B and C
  in the design).
- shellcheck as a required gate.

## Open Questions

None. In autonomous mode the design settled the gaps in gct-pg9 with
conservative defaults: an empty argument greets "world", extra arguments are
ignored, `printf` is used instead of `echo`, and the test locates the script
relative to itself. Risks are low: the main one is a bashism slipping in,
which `dash -n`, running under dash, and review address. The CI gap for shell
tests is tracked as an out-of-scope follow-up, not as an open question.
