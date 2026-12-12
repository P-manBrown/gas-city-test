---
stage: brainstorming-design-candidate
target: gct-lkq
root_bead: gct-4vc
attempt: 1
iteration: 1
approval_mode: autonomous
approval_status: approved
---
# Design candidate: greet-script

## Requested outcome

Bead `gct-lkq`: "Add scripts/greet.sh (POSIX sh): prints 'Hello, <name>!' for
its first argument, or 'Hello, world!' without one, with a POSIX sh test
scripts/greet.test.sh".

## Checklist state (Superpowers items 1-5)

| # | Item | State | Notes |
|---|------|-------|-------|
| 1 | Project context inspected | done | See "Project context" |
| 2 | Visual companion decision | done: not offered | CLI script with text output; no visual questions are ahead |
| 3 | Clarifying questions | done: none required | Target text fixes the behavior; remaining edge cases decided below with an autonomous basis |
| 4 | Approaches with tradeoffs | done | See "Approaches"; recommendation A |
| 5 | Design presented in sections | done | See "Design" |

## Project context

- Repo `gct` (gas-city-test) is a fixture repo for testing the Gas City PR
  flow. It holds `README.md`, `e2e/`, `docs/`, and `.claude/` rules. There is
  no `scripts/` directory yet, so this change creates it.
- Toolchain: devcontainer image `javascript-node:1-22-bookworm`. `/bin/sh` is
  `dash`, which is a good strict POSIX sh to test against.
- CI (`.github/workflows/ci.yml`) runs only markdownlint on `**/*.md`. No
  shell test job exists. `lefthook.yml` does not exist.
- Project rule `code-comments.md`: comments in code are written in English.
- Project rule `scripts-authoring.md` covers hooks and lefthook scripts, not
  `scripts/`. Its spirit still applies: use only tools the environment
  provides. POSIX sh plus coreutils meets that.
- Follow-up bead `gct-969` (blocked on this workflow) adds a `-u` upper-case
  option to the same script and test. This design keeps the script simple
  enough to extend, but does not build anything for `-u` now.

## Constraints

- Both files are POSIX sh: `#!/bin/sh` shebang, no bashisms (`[[ ]]`, arrays,
  `local`, `echo -e`, `$'..'`). They must run under `dash`.
- Output goes through `printf`, not `echo`, so a name that starts with `-` or
  contains `\` prints unchanged.
- Both files are committed as executable (mode 100755).
- Code comments are in English.

## Non-goals

- The `-u` upper-case option (separate bead `gct-969`).
- General option parsing, `--help`, or a usage message.
- Joining several arguments into one name. Only the first argument is used.
- Adding a CI job or lefthook hook to run the test (see "Unresolved
  questions / follow-ups").
- A test framework dependency (bats, shunit2).

## Approaches

### A. Minimal script plus a self-contained assertion test (recommended)

`greet.sh` is a single `printf` using `${1:-world}`. `greet.test.sh` defines a
small `check` helper that runs the script and compares its stdout and exit
status with the expected values. It counts failures and exits non-zero when
any check fails.

- Pros: no dependencies, runs anywhere `sh` exists, and is trivial to extend
  with `-u` cases in `gct-969`.
- Cons: a hand-rolled helper, though only about 15 lines.

### B. Use a shell test framework (bats-core or shunit2)

- Pros: standard assertion vocabulary and TAP output.
- Cons: neither is installed in the devcontainer, which goes against the
  project's "use only tools the environment provides" rule. bats is also not
  POSIX sh, so the target's "POSIX sh test" wording rules it out.

### C. Golden-file test (expected outputs in fixture files, diffed)

- Pros: scales to many cases.
- Cons: more files for three to five cases, and the cases are harder to read.
  YAGNI.

**Recommendation: A.** It meets the target wording exactly, adds no
dependencies, and keeps the follow-up `-u` change small.

## Design

### Component 1: `scripts/greet.sh`

- Shebang `#!/bin/sh`, then a short English comment describing usage.
- Behavior: `printf 'Hello, %s!\n' "${1:-world}"`, then exit 0.
- Inputs: positional arguments only. `$1` is the name. Any further
  arguments are ignored.
- Edge-case decisions:
  - No argument: `Hello, world!`.
  - Empty first argument (`greet.sh ""`): `Hello, world!`. `${1:-world}`
    treats an empty name as missing, so the script never prints
    `Hello, !`.
  - Name with spaces (`greet.sh "Ada Lovelace"`): `Hello, Ada Lovelace!`.
  - Extra arguments (`greet.sh Ada Bob`): `Hello, Ada!`.
  - Names starting with `-` or containing `%` or `\` print literally,
    because the name goes in as a `printf` argument, not as the format
    string.
- Error handling: no failure paths. The exit status is always 0.

### Component 2: `scripts/greet.test.sh`

- Shebang `#!/bin/sh`. It finds the script under test relative to its own
  location (`dir=$(dirname "$0")`), so it runs from any working directory.
- It calls the script under test as `sh "$dir/greet.sh" ...`. This tests
  POSIX behavior under the system `sh` whatever the executable bit is.
- Helper: `check <description> <expected-output> [args...]` runs the script,
  captures stdout and the exit status, and prints `ok - <description>` or
  `not ok - <description>` with the expected and actual values. It
  increments a failure counter on a mismatch, including a non-zero exit.
- Cases:
  1. No argument → `Hello, world!`
  2. One name (`Alice`) → `Hello, Alice!`
  3. Name with spaces (`Ada Lovelace`) → `Hello, Ada Lovelace!`
  4. Extra arguments (`Ada Bob`) → `Hello, Ada!`
  5. Empty argument (`""`) → `Hello, world!`
  6. Special characters (single-quoted `'-n%s\t'`) → `Hello, -n%s\t!`
     (printed literally; verified under `dash`)
- Exit status: 0 if every case passes, 1 otherwise. It prints a final summary
  line.

### Data flow

`argv[1]` → `${1:-world}` → `printf` format `Hello, %s!\n` → stdout.
The test runs the script in command substitution and compares the result.
Command substitution strips the trailing newline. That is acceptable because
the output is always exactly one line.

### Testing and verification

- `sh scripts/greet.test.sh` exits 0 under `dash`.
- If `shellcheck` is available it should report nothing on both files. It is
  not installed in this environment, so it is optional, not a gate.

## Acceptance criteria

1. `scripts/greet.sh` exists, is executable, and starts with `#!/bin/sh`.
2. `sh scripts/greet.sh` prints exactly `Hello, world!` and a newline, and
   exits 0.
3. `sh scripts/greet.sh Alice` prints exactly `Hello, Alice!` and a newline,
   and exits 0.
4. `sh scripts/greet.sh ""` prints `Hello, world!`. `sh scripts/greet.sh Ada Bob`
   prints `Hello, Ada!`.
5. `scripts/greet.test.sh` exists, is executable, is POSIX sh, and covers
   cases 1-6 above.
6. `sh scripts/greet.test.sh` exits 0 on the implementation. It exits
   non-zero if the greeting text is changed.
7. Neither file uses bashisms. Both run under `dash`.
8. Code comments are in English.

## Unresolved questions / follow-ups

- No blocking questions. The empty-argument behavior (`Hello, world!`) is an
  autonomous decision: the target says "without one", and treating an empty
  name as missing avoids the degenerate `Hello, !`. A reviewer may reverse
  it. The only change would be `${1-world}` instead of `${1:-world}`, plus
  the matching test case.
- Follow-up outside this scope: CI runs only markdownlint, so the new shell
  test is not enforced by CI. The project's lefthook/CI placement rule says
  tests belong in the required CI `checks` job. This is out of scope for
  `gct-lkq` and was proposed to the mayor as tech debt for this rig.

## Approval status

- Status: **approved** (approval mode `autonomous`; confirmed by the design
  approval lane, bead `gct-fa9`, see `approval-summary.md`).
- Basis: the target bead fixes the observable behavior (output text for the
  argument and no-argument cases), the language (POSIX sh), and the file
  paths. The remaining edge cases do not conflict with the target text. Each
  is decided explicitly above, so no human answer is required. The approval
  lane owns the final `design_review.verdict`.
