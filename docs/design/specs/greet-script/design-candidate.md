# Design candidate: greet-script

- Build target: greet-script
- Source request: `gct-7z0` — "Add scripts/greet.sh greeting script with POSIX sh test"
- Iteration: 1 (attempt 1)
- Approval mode: autonomous
- Approval status: **approved** (autonomous, iteration 1; see `design-approval.md`)

## Requested outcome

Quoted from `gct-7z0`:

> Add a POSIX sh script scripts/greet.sh that prints "Hello, &lt;name&gt;!" for its
> first argument, or "Hello, world!" when no argument is given. Add a POSIX sh
> test scripts/greet.test.sh that covers both cases.

## Superpowers checklist state (items 1-5)

| # | Item | State | Notes |
| --- | --- | --- | --- |
| 1 | Project context inspected | done | See "Project context" |
| 2 | Visual Companion decision | done — not offered | No visual questions: a CLI script and a shell test have no UI, layout or diagram to choose between |
| 3 | Clarifying questions (one at a time) | done — none need a human | Each open point is settled by the request text or repo conventions; see "Decisions taken without a human" |
| 4 | Two or three approaches with tradeoffs | done | See "Approaches" |
| 5 | Design presented in sections | done | See "Design" |

## Project context

- The repository is a test repo for Gas City's PR flow. It has no `scripts/` directory and no shell code yet. The tree holds `README.md`, `e2e/` Markdown fixtures, `.github/`, `.devcontainer/` and `.claude/`.
- CI (`.github/workflows/ci.yml`) runs only `markdownlint-cli2` on `**/*.md`. It runs no shell tests and no shellcheck.
- Dev container: `javascript-node:1-22-bookworm` plus `common-utils`, git, git-spice, gh and bun. `/bin/sh` is available (dash on Debian bookworm). Neither shellcheck nor a shell test framework (bats, shunit2) is installed.
- Project rules that apply:
  - `.claude/rules/shared/code-comments.md`: code comments are written in English.
  - `.claude/rules/shared/scripts-authoring.md` (only use tools the environment installs explicitly) is scoped to `.claude/` and lefthook paths. It does not strictly cover `scripts/`, but following its spirit means no tool beyond POSIX sh and its standard utilities.
- Related follow-up `gct-ljg` ("Add -u upper-case option to scripts/greet.sh") depends on this build. It will extend both files later.

## Constraints

- Both files are POSIX sh: `#!/bin/sh` shebang, no bashisms (`[[ ]]`, arrays, `local`, `echo -e`, `$'...'`, `source`).
- Use only the shell and POSIX utilities. No new tools or frameworks.
- Paths are fixed: `scripts/greet.sh` and `scripts/greet.test.sh`.
- Code comments are in English.
- Any Markdown that is added must pass the repo's markdownlint config.

## Non-goals

- The `-u` upper-case option, or any option parsing (`gct-ljg` owns that).
- Wiring the test into CI, or adding shellcheck or lefthook.
- Greeting more than one name, localisation, or reading names from stdin.
- A README or usage section for the script.

## Approaches

1. **Standalone script plus a plain-sh test that runs it as a subprocess (recommended).**
   `greet.sh` does its work at top level. `greet.test.sh` runs `sh "$dir/greet.sh" ...`, captures stdout with `$(...)`, and checks it with a small `assert_eq` helper.
   - Pros: tests the real CLI contract (args in, stdout out, exit status). Needs no tools. Each file is small and has one job. `gct-ljg` can add cases by adding `assert_eq` lines.
   - Cons: a process per case (negligible). The test has a hand-written helper.
2. **Script defines a `greet` function; the test sources it.**
   - Pros: calls the function directly, with no subprocess.
   - Cons: `greet.sh` needs a "sourced vs executed" guard, which POSIX sh cannot do reliably. Coupling grows. The CLI entry point itself goes untested.
3. **Use a framework (bats or shunit2).**
   - Pros: richer assertions and reporting.
   - Cons: not installed. Bats is not POSIX sh. Adding either breaks the "explicitly installed tools only" convention and grows scope.

Recommendation: approach 1.

## Design

### `scripts/greet.sh`

- `#!/bin/sh`. The file is executable (`chmod +x`, committed with mode 100755).
- Behaviour:
  - When `$#` is 0, print `Hello, world!` and a newline.
  - Otherwise print `Hello, <first argument>!` and a newline. The second and later arguments are ignored.
- Output goes through `printf 'Hello, %s!\n' "$name"`, not `echo`. Names that start with `-` or contain backslashes are then printed literally.
- No-argument detection uses `$#`, not `${1:-world}`. An explicit empty argument (`greet.sh ""`) is an argument, so it prints `Hello, !`. This follows the request text literally ("when no argument is given").
- Exits 0. The script has no error paths.
- At most one short English comment to describe its purpose.

### `scripts/greet.test.sh`

- `#!/bin/sh`. The file is executable.
- Finds the script relative to itself (`dir=$(dirname "$0")`), so it works from any working directory. It runs the script with `sh "$dir/greet.sh"`, so the test does not depend on the exec bit.
- Helper `assert_eq <description> <expected> <actual>`: prints `ok - <description>` or `not ok - <description>` (the failing case also shows expected and actual values) and counts failures.
- Cases:
  1. No argument → `Hello, world!`
  2. One argument `Alice` → `Hello, Alice!`
- Exit status: 0 when every case passes, 1 when any case fails. Each case runs whatever happens to the others, so all failures are reported.

### Data flow and error handling

argv → `greet.sh` → one line on stdout. The test captures stdout with command substitution (which strips the trailing newline) and compares strings. The script has no input-error handling because it has no invalid inputs. The test fails loudly with a non-zero exit on any mismatch.

### Forward compatibility with `gct-ljg`

The script keeps the name choice and the printing in two plain steps. `gct-ljg` can then add a `-u` check before the name choice and an upper-case transform before printing, with no restructuring. The test's `assert_eq` lets it add cases one line at a time. This design adds no option handling now (YAGNI).

## Acceptance criteria

1. `scripts/greet.sh` exists, starts with `#!/bin/sh`, and is executable.
2. `sh scripts/greet.sh` prints exactly `Hello, world!` and a newline, and exits 0.
3. `sh scripts/greet.sh Alice` prints exactly `Hello, Alice!` and a newline, and exits 0.
4. `scripts/greet.test.sh` exists, starts with `#!/bin/sh`, is executable, and covers the no-argument case and the one-argument case.
5. `sh scripts/greet.test.sh` exits 0 from the repo root and from inside another directory. It exits non-zero when the script's output is wrong (check this by changing the script temporarily).
6. Both files run under a strict POSIX shell (`dash`) with no bashisms. `sh -n` passes on both.
7. Comments in both files are in English.
8. Existing CI (markdownlint) still passes.

## Decisions taken without a human

Each item was settled from the request text or repo conventions. None needs a human answer.

- Extra arguments: ignored, because the request says "its first argument".
- Empty-string argument: prints `Hello, !`, because the request's fallback applies only "when no argument is given". This is documented here but is not a required test case.
- Test framework: none. The test is plain sh with its own helper, since no framework is installed and the request says "POSIX sh test".
- CI integration: out of scope, because it was not requested.

## Unresolved questions

None that block the design.

## Approval basis (autonomous)

The run's approval mode is `autonomous`. The request names the exact files, the shell dialect, both outputs and the test cases. The open points above follow from the request wording and repo conventions, with no invented requirements. The design is therefore determined well enough to approve without a human answer. The approval lane sets the final verdict.
