---
stage: superpowers-brainstorming-design
root_bead: gct-l0p
lane_bead: gct-sw6
attempt: 1
iteration: 1
approval_mode: autonomous
approval_status: approved (autonomous; confirmed by gct-15x)
---

# Design candidate: greet-script

## Requested outcome

From input convoy `gct-729` → task `gct-cav`:

> Add a POSIX sh script `scripts/greet.sh` that prints "Hello, <name>!" for its
> first argument, or "Hello, world!" when run without an argument. Add a POSIX
> sh test `scripts/greet.test.sh` that covers both cases.

## Checklist state (Superpowers items 1-5)

| # | Item | State | Notes |
| --- | --- | --- | --- |
| 1 | Project context inspected | done | See "Project context" |
| 2 | Visual companion decision | done: not offered | No visual questions; CLI text output only |
| 3 | Clarifying questions | done: none needed for a human | Open points decided from the target text and repo conventions; see "Decisions" |
| 4 | Two or three approaches with tradeoffs | done | See "Approaches"; A recommended |
| 5 | Design presented in sections | done | See "Design" |

## Project context

- The repository (`gas-city-test`) is a test fixture repo for the Gas City PR flow. It holds `e2e/` Markdown files, `.claude/` rules/skills and `.github/` config. It has no `scripts/` directory and no shell code outside `.claude/skills/plan-completion/scripts/`.
- The dev container image is `mcr.microsoft.com/devcontainers/javascript-node:1-22-bookworm`, so `/bin/sh` is dash, a strict POSIX shell. ShellCheck appears only as a VS Code extension and is not installed as a command.
- CI (`.github/workflows/ci.yml`) runs only markdownlint on `**/*.md`. The repo has no lefthook config.
- Existing test convention (`.claude/skills/plan-completion/scripts/tests/`): plain shell scripts with a `check <name> <expected> <actual>` helper that prints `ok   <name>` / `FAIL <name>` plus expected and actual values, and that exits non-zero when any check fails. No test framework is used.
- Project rules: code comments in English (`.claude/rules/shared/code-comments.md`). Scripts use only tools the environment installs explicitly (`scripts-authoring.md`); POSIX `sh` plus coreutils fit that rule.
- Follow-up bead `gct-1c4` (add `-u` upper-case option) depends on this build and is a separate unit of work.

## Constraints

- Both files are POSIX sh (`#!/bin/sh`). No bashisms: no `[[ ]]`, no arrays, no `BASH_SOURCE`, no `local`.
- Use only POSIX utilities. No external test framework (bats, shunit2), since none is installed.
- Comments in English.
- Both files are executable (`chmod +x`). The test must also pass when run as `sh scripts/greet.test.sh`.
- The test must pass from any working directory. It finds `greet.sh` relative to its own location.

## Non-goals

- The `-u` upper-case option. It is tracked separately as `gct-1c4`.
- Option parsing, `--help`, localization, or multiple names.
- Wiring the test into CI or lefthook. The target does not ask for it. Per City rule 2 it is a separate proposal to mayor (see "Follow-ups").
- A generic test runner, like plan-completion's `run.sh`. One test file does not need a runner.

## Decisions (autonomous; derived from target text + conventions)

1. **Empty first argument** (`greet.sh ""`): treat it as missing, which prints `Hello, world!`. This uses `${1:-world}`. Basis: "Hello, !" is never a useful greeting. "Run without an argument" most naturally covers "no usable name". This keeps the behavior to one line, and it is pinned by a test case so it is explicit.
2. **Extra arguments** are ignored. Only `$1` is used, which matches "for its first argument".
3. **Output** goes through `printf 'Hello, %s!\n' "$name"`, not `echo`. Basis: `echo` behavior with backslashes or a leading `-n` differs between POSIX shells. `printf` with `%s` prints the name exactly as given.
4. **Exit status** is always 0. The script has no error cases.
5. **The test invokes `sh "$script_dir/greet.sh"`**, so it does not depend on the exec bit and runs the script under POSIX sh even if the caller's shell is bash.

## Approaches

### A. Single-line-logic script + self-contained POSIX test with a `check` helper (recommended)

- `greet.sh`: `name=${1:-world}` then `printf`.
- `greet.test.sh`: resolves its directory with `CDPATH= cd -- "$(dirname -- "$0")" && pwd`. It defines `check name expected actual`, which mirrors the repo's existing helper, runs cases, and exits 1 if any check failed.
- Pros: zero dependencies; matches the existing test style in the repo; easy for `gct-1c4` to extend with `-u` cases.
- Cons: hand-rolled assertions (acceptable at this size).

### B. Use a shell test framework (bats-core or shunit2)

- Pros: richer assertions and TAP output.
- Cons: neither is installed. Adding one breaks the "explicitly installed tools only" rule and needs devcontainer changes. Bats is also not POSIX sh, which contradicts the target.

### C. Table-driven test file (cases in a heredoc, looped)

- Pros: adding cases means adding lines.
- Cons: `read` loops have to handle quoting and empty-field edge cases, such as passing an empty argument versus no argument. That is more complex and more fragile than three explicit calls. YAGNI at three cases.

**Recommendation: A.** It satisfies the target exactly, uses the repo's own test idiom, and leaves a clean extension point for `gct-1c4`.

## Design

### Units

| File | Purpose | Interface | Depends on |
| --- | --- | --- | --- |
| `scripts/greet.sh` | Print a greeting | `greet.sh [name]` → stdout `Hello, <name>!\n` (or `Hello, world!\n`), exit 0 | POSIX sh, `printf` |
| `scripts/greet.test.sh` | Verify `greet.sh` | `scripts/greet.test.sh` (any cwd) → `ok`/`FAIL` lines, exit 0 if all pass else 1 | POSIX sh, `dirname`, `greet.sh` beside it |

### `scripts/greet.sh` behavior

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when it is missing or empty.
name=${1:-world}
printf 'Hello, %s!\n' "$name"
```

(Illustrative. The implementation lane owns the final text.)

### `scripts/greet.test.sh` behavior

- `set -u`. It finds `script_dir` from `$0` using only POSIX constructs.
- `check <name> <expected> <actual>` prints `ok   <name>`, or prints `FAIL <name>` followed by `expected:` / `actual:` lines and increments `failures`.
- Cases (actual = `$(sh "$script_dir/greet.sh" ...)`):
  1. `with name`: `greet.sh Alice` → `Hello, Alice!`
  2. `without argument`: `greet.sh` → `Hello, world!`
  3. `empty argument`: `greet.sh ""` → `Hello, world!` (pins Decision 1)
  4. `name with spaces`: `greet.sh "Ada Lovelace"` → `Hello, Ada Lovelace!` (pins the quoting from Decision 3)
- It exits with `[ "$failures" -eq 0 ]`.
- Command substitution strips the trailing newline. The single trailing newline is a property of the `printf` format string and does not need its own case.

### Error handling

`greet.sh` has no failure modes. The test reports each failed case and exits non-zero. A missing `greet.sh` shows up as FAIL lines, because `sh` errors to stderr and the output is empty.

### Testing / verification for the implementation lane

- `sh scripts/greet.test.sh` and `./scripts/greet.test.sh` both exit 0 when run from the repo root and from another directory, such as `cd /tmp && /path/to/scripts/greet.test.sh`.
- `dash -n` / `sh -n` syntax check on both files. `/bin/sh` is dash, which rejects bashisms.
- TDD order: write `greet.test.sh` first and watch it fail because `greet.sh` is missing, then add `greet.sh`.

## Acceptance criteria

1. `scripts/greet.sh` exists, is executable, starts with `#!/bin/sh`, and uses no bashisms.
2. `scripts/greet.sh Alice` prints exactly `Hello, Alice!` followed by a newline, and exits 0.
3. `scripts/greet.sh` with no argument prints exactly `Hello, world!` followed by a newline, and exits 0.
4. `scripts/greet.sh ""` prints `Hello, world!`.
5. `scripts/greet.test.sh` exists, is executable, is POSIX sh, and covers at least the with-name and without-argument cases (plus the empty and spaced-name cases above).
6. `scripts/greet.test.sh` exits 0 against the correct script and non-zero when the output is wrong (verified by temporarily breaking the expected string or the script during TDD).
7. The test passes regardless of the current working directory.
8. All code comments are in English.

## Follow-ups (outside this scope)

- Proposal to mayor: consider running `scripts/greet.test.sh` in CI (`.github/workflows/ci.yml`). The repo's lefthook/CI placement rule puts content checks such as tests in CI as required checks. Rig `gct`, to be recorded with `tech-debt-tracker`.

## Unresolved questions

None blocking. Decision 1 (empty argument → `world`) is the only interpretive choice. It is recorded above and pinned by a test, so a reviewer can flip it cheaply.

## Approval status

**Approved (autonomous).** Basis: `brainstorming_approval_mode=autonomous` and `interaction_mode=autonomous` on root `gct-l0p`. The target bead `gct-cav` fully determines the required behavior. The remaining choices (empty-argument handling, printf vs echo, test style) follow from the target wording and the existing repository conventions, and none needs a human answer. The approval lane owns the final loop verdict.
