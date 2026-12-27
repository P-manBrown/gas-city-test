---
schema: gc.build.requirements.v1
workflow:
  id: gct-lus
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
      hash: sha256:5181f1c4f18d936d8119d2ea320804b92e592cc3ec30f5be0eabdaca019e7bb7
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: docs/design/specs/greet-script/brainstorming/design-approval.md
      hash: sha256:a1904fd306dff09a9d987179912545c2ab401ccbd9f59d22111fa93b585e7a44
    - path: beads/gct-7z0
      hash: bead:gct-7z0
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

- Source request: `gct-7z0` ("Add scripts/greet.sh greeting script with POSIX sh test")
- Approved design: `docs/design/specs/greet-script/brainstorming/design-candidate.md` (approved autonomously, gate bead `gct-ntt`, see `design-approval.md`)
- Accepted approach: approach 1 of the design. A standalone script, plus a plain-sh test that runs the script as a subprocess.
- Design-doc mirror: none. This artifact already lives in the target repository under the workflow artifact root, so no copy is made under `docs/superpowers/specs/`.

## Problem Statement

The repository has no `scripts/` directory and no shell code. The request asks for a POSIX sh script, `scripts/greet.sh`. It prints `Hello, <name>!` for its first argument, or `Hello, world!` when no argument is given. The request also asks for a POSIX sh test, `scripts/greet.test.sh`, that covers both cases.

The requested outcome, quoted from `gct-7z0`:

> Add a POSIX sh script scripts/greet.sh that prints "Hello, &lt;name&gt;!" for its
> first argument, or "Hello, world!" when no argument is given. Add a POSIX sh
> test scripts/greet.test.sh that covers both cases.

Constraints:

- Both files are POSIX sh: a `#!/bin/sh` shebang and no bashisms (`[[ ]]`, arrays, `local`, `echo -e`, `$'...'`, `source`).
- Only the shell and POSIX standard utilities are used. No new tools or test frameworks are added. Neither shellcheck nor bats nor shunit2 is installed in the dev container.
- The paths are fixed: `scripts/greet.sh` and `scripts/greet.test.sh`.
- Code comments are in English (`.claude/rules/shared/code-comments.md`).
- Any Markdown that is added must pass the repository's markdownlint config. CI (`.github/workflows/ci.yml`) runs only `markdownlint-cli2`.

## W6H

- **Who**: developers and agents working in this repository, and the follow-up build `gct-ljg` ("Add -u upper-case option to scripts/greet.sh"), which will extend both files.
- **What**: an executable POSIX sh greeting script, and an executable POSIX sh test that checks its no-argument and one-argument output.
- **When**: the script runs when someone calls it from a shell. The test runs when someone calls it by hand. No CI job runs it.
- **Where**: `scripts/greet.sh` and `scripts/greet.test.sh` at the repository root. Both run under `/bin/sh`, which is dash on the Debian bookworm dev container.
- **Why**: to give the repository a small shell script with a test. `gct-ljg` will build on it.
- **Which**: approach 1 of the design (a standalone script, plus a subprocess-based plain-sh test with an `assert_eq` helper). Sourcing a function (approach 2) and test frameworks (approach 3) were rejected.
- **How**: the script picks the name with `$#` and prints it with `printf 'Hello, %s!\n' "$name"`. The test finds the script relative to its own directory, runs it with `sh`, captures stdout with `$(...)`, and compares strings.

## User Stories

- **US-1**: As a user of the shell, I want to run `scripts/greet.sh` with no argument and see `Hello, world!`, so that I get a default greeting.
- **US-2**: As a user of the shell, I want to run `scripts/greet.sh <name>` and see `Hello, <name>!`, so that I can greet a given name.
- **US-3**: As a developer, I want to run `scripts/greet.test.sh` from any directory and get a clear pass or fail result with a matching exit status, so that I can check the script's behaviour.

## Technical Stories

- **TS-1**: As the implementer of `gct-ljg`, I want the script to choose the name and print it in two separate, plain steps. I can then add a `-u` check before the name choice and an upper-case transform before printing, without restructuring the script.
- **TS-2**: As the implementer of `gct-ljg`, I want the test to provide an `assert_eq <description> <expected> <actual>` helper, so that I can add a case with one line.
- **TS-3**: As a maintainer, I want both files to use only POSIX sh and standard utilities, so that they run under dash without any extra tool installed.

## Behavior Requirements

### `scripts/greet.sh`

- **BR-1** (REQ-001): The file starts with `#!/bin/sh` and is executable. It is committed with git mode 100755.
- **BR-2** (REQ-002): When `$#` is 0, the script writes exactly `Hello, world!` and a newline to stdout.
- **BR-3** (REQ-003): When `$#` is 1 or more, the script writes exactly `Hello, <first argument>!` and a newline to stdout. The second and later arguments are ignored.
- **BR-4** (REQ-003): Output goes through `printf 'Hello, %s!\n' "$name"`, not `echo`. A name that starts with `-` or contains a backslash is printed literally.
- **BR-5** (REQ-003): No-argument detection uses `$#`, not `${1:-world}`. An explicit empty argument (`greet.sh ""`) counts as an argument, so the script prints `Hello, !`. This is documented behaviour. It is not a required test case.
- **BR-6** (REQ-002, REQ-003): The script always exits 0. It has no error paths and writes nothing to stderr.
- **BR-7** (REQ-007): The script has at most one short English comment, which describes its purpose.

### `scripts/greet.test.sh`

- **BR-8** (REQ-004): The file starts with `#!/bin/sh` and is executable. It is committed with git mode 100755.
- **BR-9** (REQ-005): The test finds the script with `dir=$(dirname "$0")` and runs it as `sh "$dir/greet.sh" ...`. It therefore works from any working directory and does not depend on the script's exec bit.
- **BR-10** (REQ-004): The test defines `assert_eq <description> <expected> <actual>`. On a match, it prints `ok - <description>`. On a mismatch, it prints `not ok - <description>` with the expected and actual values, and adds one to a failure count.
- **BR-11** (REQ-004): The test runs exactly these two cases: no argument (expects `Hello, world!`) and the single argument `Alice` (expects `Hello, Alice!`).
- **BR-12** (REQ-005): Every case runs, whether or not an earlier case failed, so that all failures are reported. The test exits 0 when the failure count is 0, and 1 otherwise.
- **BR-13** (REQ-005): Command substitution strips the trailing newline from the captured output. The expected values in the test therefore have no trailing newline. The trailing newline itself is checked by REQ-002 and REQ-003 (see Acceptance Criteria).

### Both files

- **BR-14** (REQ-006): Both files run under dash with no bashisms. `sh -n` passes on each file.
- **BR-15** (REQ-007): Every code comment in both files is in English.
- **BR-16** (REQ-008): The change adds no Markdown that fails markdownlint. The existing CI job (markdownlint) still passes.

## Example Mapping

### Rule: no argument prints the default greeting (BR-2)

- Example: `sh scripts/greet.sh` writes `Hello, world!\n` and exits 0.

### Rule: the first argument is greeted, and later arguments are ignored (BR-3, BR-4)

- Example: `sh scripts/greet.sh Alice` writes `Hello, Alice!\n` and exits 0.
- Example: `sh scripts/greet.sh Alice Bob` writes `Hello, Alice!\n` and exits 0.
- Example: `sh scripts/greet.sh -n` writes `Hello, -n!\n`, because printf treats the name as data, not as an option.
- Example: `sh scripts/greet.sh 'a\tb'` writes `Hello, a\tb!\n` with a literal backslash and `t`, because the name goes through `%s`.

### Rule: an explicit empty argument is still an argument (BR-5)

- Example: `sh scripts/greet.sh ""` writes `Hello, !\n` and exits 0. This is documented behaviour and is not a required test case.

### Rule: the test reports every case and exits by the overall result (BR-9 to BR-12)

- Example: `sh scripts/greet.test.sh` run from the repository root prints `ok - ...` for both cases and exits 0.
- Example: `cd /tmp && sh /path/to/repo/scripts/greet.test.sh` prints `ok - ...` for both cases and exits 0.
- Example: if `greet.sh` is changed for a while to print `Hi, world!`, the test prints `not ok - ...` with the expected and actual values for each case that fails, still runs the other case, and exits 1.

### Questions raised during mapping

None. Each question that came up was settled by the request text or by the design's "Decisions taken without a human" section.

## Acceptance Criteria

These are the eight acceptance criteria of the approved design, unchanged. Each one has a requirement ID.

1. **REQ-001**: `scripts/greet.sh` exists, starts with `#!/bin/sh`, and is executable.
2. **REQ-002**: `sh scripts/greet.sh` prints exactly `Hello, world!` and a newline, and exits 0.
3. **REQ-003**: `sh scripts/greet.sh Alice` prints exactly `Hello, Alice!` and a newline, and exits 0.
4. **REQ-004**: `scripts/greet.test.sh` exists, starts with `#!/bin/sh`, is executable, and covers the no-argument case and the one-argument case.
5. **REQ-005**: `sh scripts/greet.test.sh` exits 0 from the repo root and from inside another directory. It exits non-zero when the script's output is wrong (check this by changing the script temporarily).
6. **REQ-006**: Both files run under a strict POSIX shell (`dash`) with no bashisms. `sh -n` passes on both.
7. **REQ-007**: Comments in both files are in English.
8. **REQ-008**: Existing CI (markdownlint) still passes.

### Testing expectations

- REQ-002 and REQ-003 are checked byte for byte, including the trailing newline. For example, compare the output of `sh scripts/greet.sh | od -c` with the expected bytes. The automated test (`greet.test.sh`) compares the output without the trailing newline, as BR-13 says.
- REQ-005's failure path is checked by hand: change `greet.sh` for a while so that its output is wrong, run the test, confirm that the exit status is 1 and that `not ok` lines appear, and then restore the script. The temporary change is not committed.
- REQ-001 and REQ-004's exec bit is checked with `test -x` and with `git ls-files -s scripts/` (mode 100755).
- REQ-006 is checked with `dash -n` (or `sh -n`, where `/bin/sh` is dash) and by running both files under dash.

### Coverage

| ID | Status | Covered by |
| --- | --- | --- |
| REQ-001 | covered | BR-1 |
| REQ-002 | covered | BR-2, BR-6 |
| REQ-003 | covered | BR-3, BR-4, BR-5, BR-6 |
| REQ-004 | covered | BR-8, BR-10, BR-11 |
| REQ-005 | covered | BR-9, BR-12, BR-13 |
| REQ-006 | covered | BR-14 |
| REQ-007 | covered | BR-7, BR-15 |
| REQ-008 | covered | BR-16 |

### Risks

- **Bashisms that bash accepts but dash rejects.** Mitigation: REQ-006 runs both files under dash explicitly.
- **Trailing-newline checks are lost through command substitution.** Mitigation: BR-13 and the testing expectations above check the newline separately.
- **The exec bit is lost on commit** (for example, files created on a filesystem without the bit, or `core.fileMode=false`). Mitigation: check the index mode with `git ls-files -s`. The test runs the script with `sh`, so it does not depend on the bit.
- **The test is not run in CI, so it can stop working without anyone noticing.** This is accepted. CI wiring is out of scope.

## Out Of Scope

- The `-u` upper-case option, or any option parsing. `gct-ljg` owns that.
- Wiring the test into CI, or adding shellcheck or lefthook.
- Greeting more than one name, localisation, or reading names from stdin.
- A README or usage section for the script.
- A test case for the empty-string argument. The behaviour is documented in BR-5, but no test is required for it.
- Test frameworks (bats, shunit2) and a function-sourcing design (design approaches 2 and 3).

## Open Questions

None. The design resolved every point the request left open (extra arguments, the empty-string argument, the test framework, CI integration). It traced each one to the request text or to repository conventions, and none needs a human answer.
