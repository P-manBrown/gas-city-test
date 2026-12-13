---
stage: brainstorming-design-candidate
root_bead: gct-bbr
brainstorm_bead: gct-1q1
iteration: 1
approval_mode: autonomous
approval_status: approved (gct-nfe, autonomous)
---

# Design candidate: greet-script

## Requested outcome

From the input convoy `gct-acq`, target bead `gct-aly`:

> Add a POSIX sh script `scripts/greet.sh` that prints "Hello, <name>!" for its
> first argument, or "Hello, world!" when run without an argument. Add a POSIX
> sh test `scripts/greet.test.sh` that covers both cases.

## Brainstorming checklist state

| # | Item | State |
| --- | --- | --- |
| 1 | Project context inspected | Done. See "Project context". |
| 2 | Visual companion decision | Not offered. The work is a command-line script with text output, so no question benefits from visuals. |
| 3 | Clarifying questions (one at a time) | None needed. The bead fixes the exact output strings, the two cases, the file paths and the shell dialect. The remaining small choices are recorded under "Design decisions" with the text they follow from. |
| 4 | 2-3 approaches with tradeoffs | Done. See "Approaches". |
| 5 | Design presented in sections | Done. See "Design". |

## Project context

- The repository `gas-city-test` is a test repository for Gas City PR flows. On
  `main` it has only `README.md`, `e2e/` fixtures and `docs/`. There is no
  `scripts/` directory and no existing shell code to follow.
- Toolchain (`.devcontainer.json`): Debian bookworm Node 22 image with
  `common-utils`, git, git-spice, gh and bun. `/bin/sh` is available (dash on
  Debian). shellcheck appears only as a VS Code extension, not as an installed
  command.
- CI (`.github/workflows/ci.yml`) runs only markdownlint on `**/*.md` for pull
  requests. There is no test job and no aggregating `checks` job. There is no
  lefthook configuration.
- Project rules: code comments in English (`.claude/rules/shared/code-comments.md`).
  `scripts-authoring.md` is scoped to `.claude/**` and lefthook paths, so it does
  not cover `scripts/`, but its intent (use only tools the environment explicitly
  installs) is respected: POSIX `sh` and shell builtins only.
- Related follow-up bead `gct-cvp` (adds a `-u` upper-case option) depends on
  this build and is not part of this design. The design must leave room for it.

## Constraints

- POSIX sh only: `#!/bin/sh`, no bash-isms (`[[ ]]`, arrays, `local`,
  `echo -e`, etc.). The scripts must run under dash.
- Exact output: `Hello, <name>!` or `Hello, world!` followed by one newline on
  standard output. Nothing on standard error on success.
- Only shell builtins plus standard POSIX utilities already in the image.
- Code comments in English.
- Any new Markdown must pass the repository markdownlint config.

## Non-goals

- The `-u` upper-case option (bead `gct-cvp`, a separate follow-up).
- Any other option parsing, `--help`, localization or name validation.
- Wiring the test into CI or lefthook. The repository has no test job yet. This
  is recorded as a follow-up proposal to the mayor (City rule 2), not done here.
- A shell test framework (bats, shunit2) or shellcheck installation.

## Approaches

### A. Plain script + self-contained POSIX sh test with a tiny assert helper (recommended)

`greet.sh` decides the name and prints with `printf`. `greet.test.sh` runs the
script as a child process for each case, compares captured stdout with the
expected string through a small `assert_output` function, prints one
`ok`/`not ok` line per case, and exits non-zero if any case failed.

- Pros: no dependencies; matches "POSIX sh test" literally; each case is
  isolated in its own process; adding the `gct-cvp` cases later is one line
  each.
- Cons: hand-rolled helper (about ten lines) rather than a known framework.

### B. Test via a framework (bats-core or shunit2)

- Pros: familiar assertions and TAP output.
- Cons: bats is bash, not POSIX sh, so it contradicts the bead. Both are absent
  from the image, and adding one breaks the "explicitly installed tools only"
  intent. Rejected.

### C. Source `greet.sh` as a library and unit-test a `greet` function

- Pros: no process spawn per case.
- Cons: `greet.sh` would need a "sourced vs executed" guard, which POSIX sh
  cannot detect reliably. More code than the feature itself. It also tests
  less of the real interface (argv to stdout). Rejected.

Recommendation: **A**.

## Design

### Components

| File | Purpose | Interface | Depends on |
| --- | --- | --- | --- |
| `scripts/greet.sh` | Print the greeting. | `greet.sh [name]`, writes one line to stdout, exit 0. | POSIX `sh`, `printf` builtin. |
| `scripts/greet.test.sh` | Check `greet.sh` behaviour. | `sh scripts/greet.test.sh` from any directory; exit 0 if all pass, 1 otherwise. | POSIX `sh`, `greet.sh` located next to the test. |

Both files get the executable bit and the `#!/bin/sh` shebang.

### `scripts/greet.sh` behaviour

1. `set -eu`.
2. If `$# -eq 0`, the name is `world`; otherwise the name is `$1`. Extra
   arguments after the first are ignored.
3. Output with `printf 'Hello, %s!\n' "$name"`. `printf` with `%s` avoids
   `echo` portability problems and keeps names with `%`, `\` or a leading `-`
   from being interpreted.

### `scripts/greet.test.sh` behaviour

1. `set -eu`. Find the script with
   `script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)` and run
   `sh "$script_dir/greet.sh" ...`. This lets the test work from any working
   directory and does not depend on the executable bit.
2. `assert_output <description> <expected> [args...]` runs the script with the
   args, captures stdout, compares it with `expected`, prints `ok - <description>`
   or `not ok - <description>` with expected and actual values, and counts
   failures.
3. Cases:
   - no argument: expected `Hello, world!`
   - one argument `Alice`: expected `Hello, Alice!`
4. After the cases, print a summary line and `exit 1` if any case failed,
   otherwise `exit 0`.

### Error handling

- `greet.sh` has no failure path for valid input. Any argument, including the
  empty string, is accepted.
- In the test, a non-zero exit of `greet.sh` inside the command substitution
  must be counted as a failure, not abort the whole run under `set -e`. Capture
  with `actual=$(sh "$script_dir/greet.sh" "$@") || status=$?` and treat a
  non-zero status as a failure.

### Room for `gct-cvp`

The `-u` follow-up adds option parsing before step 2 and upper-cases the final
string. Keeping the output in one `printf` call and keeping
`assert_output <desc> <expected> [args...]` generic means `gct-cvp` only adds
lines, without restructuring either file.

## Design decisions (autonomous, derived from the bead text)

| Question | Decision | Basis |
| --- | --- | --- |
| Which argument names the person? | `$1`; extra arguments are ignored. | Bead says "for its first argument". |
| Empty-string argument (`greet.sh ""`)? | Treated as an argument: prints `Hello, !`. Not a required test case. | Bead says "without an argument", which is `$# -eq 0`. An empty string is still an argument. Kept as a stated behaviour so implementers do not use `${1:-world}` by accident. |
| Trailing newline? | Exactly one `\n`. | Standard line-oriented CLI output. Command substitution in tests strips it either way. |
| Output stream? | stdout only. | Greeting is the program's result. |

## Acceptance criteria

1. `scripts/greet.sh` exists, starts with `#!/bin/sh`, and is executable.
2. `sh scripts/greet.sh` prints exactly `Hello, world!` and a newline, and exits 0.
3. `sh scripts/greet.sh Alice` prints exactly `Hello, Alice!` and a newline, and exits 0.
4. `scripts/greet.test.sh` exists, starts with `#!/bin/sh`, is executable, and
   covers both cases above.
5. `sh scripts/greet.test.sh` exits 0 when run from the repository root and
   from another directory such as `scripts/` or `/tmp`.
6. If `greet.sh` is changed to print something else, `greet.test.sh` exits non-zero
   and names the failing case.
7. Both scripts run under `dash` (`dash scripts/greet.test.sh` passes) and use
   no bash-only syntax.
8. All code comments are in English, and any added Markdown passes markdownlint.

## Unresolved questions

None blocking. The CI/lefthook wiring for shell tests is out of scope and is
raised with the mayor as a follow-up proposal for the `gct` rig's
`tech-debt-tracker`.

## Approval status

- Status: **approved** by the design-approval lane (`gct-nfe`, autonomous). See `approval-summary.md`.
- Autonomous approval basis: approval mode is `autonomous`
  (`gc.var.brainstorming_approval_mode`). The target bead fixes the output
  strings, the cases, the paths and the shell dialect. The decisions above come
  directly from its wording. No human answer is needed.
