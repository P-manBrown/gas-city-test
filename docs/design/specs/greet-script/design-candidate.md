---
artifact: superpowers-design-candidate
topic: greet-script
build_root: gct-jdl
target_bead: gct-pg9
attempt: 1
iteration: 1
approval_mode: autonomous
approval_status: approved
---

# Design candidate: greet-script

## Requested outcome

From gct-pg9:

> Add a POSIX sh script `scripts/greet.sh` that prints "Hello, <name>!" for its
> first argument, or "Hello, world!" when no argument is given. Add a POSIX sh
> test `scripts/greet.test.sh` that covers both cases.

## Brainstorming checklist state

| # | Item | State |
| --- | --- | --- |
| 1 | Project context inspected | Done. The repo (`gas-city-test`) is a test fixture repo for the Gas City PR flow. It has `README.md`, `e2e/` markdown fixtures and `docs/design/`, but no `scripts/` directory and no shell code yet. CI (`.github/workflows/ci.yml`) runs only markdownlint on `**/*.md`. There is no lefthook config. The devcontainer image is Debian bookworm (`/bin/sh` is dash), so POSIX sh is available. Rule `.claude/rules/shared/code-comments.md`: code comments must be in English. Follow-on bead gct-6ai will later add a `-u` upper-case option to `scripts/greet.sh` and extend `scripts/greet.test.sh`. |
| 2 | Visual companion decision | Not offered. The deliverable is a CLI script with no visual questions. |
| 3 | Clarifying questions | None asked (autonomous mode). The bead fully determines the behavior. The remaining small ambiguities are settled below under "Autonomous approval basis". |
| 4 | Approaches with tradeoffs | Done. See "Approaches". |
| 5 | Design presented in sections | Done. See "Design". |

## Constraints

- Both files are POSIX sh: shebang `#!/bin/sh`, with no bashisms (`[[ ]]`, arrays, `local`, `$'..'`, `echo -e`).
- Use only tools already present in the base environment: sh builtins plus `dirname`. No test frameworks (bats, shunit2) are installed, and project rules forbid relying on tools that are not explicitly installed.
- Code comments are in English.
- Both files are committed as executable (mode 100755).

## Non-goals

- The `-u` upper-case option. gct-6ai covers it. This design only has to leave room for it.
- Wiring `scripts/greet.test.sh` into CI or lefthook. The bead does not ask for it, and the repo has no shell-check job yet. See "Unresolved questions".
- Greeting more than one name, localization, and reading names from stdin.
- shellcheck as a gate. The implementer may run it locally if it is available, but it is not a requirement.

## Approaches

### A. Parameter-expansion script + self-contained sh test with an assert helper (recommended)

- `greet.sh`: `name=${1:-world}` then `printf 'Hello, %s!\n' "$name"`.
- `greet.test.sh`: a small `assert_eq` function, one call per case, a failure counter, and a non-zero exit on any failure.
- Pros: smallest possible code, POSIX-portable, no dependencies, and easy for gct-6ai to extend with an option-parsing loop and new assert lines.
- Cons: the hand-rolled assert helper is not shared with other tests. That is acceptable because this is the only shell test in the repo.

### B. Test with an external framework (bats-core / shunit2)

- Pros: richer reporting and conventional structure.
- Cons: neither framework is installed, and adding one breaks the "explicitly installed tools only" rule. The bead also says the test is "a POSIX sh test". Rejected.

### C. Golden-file test (expected outputs in `scripts/testdata/*.out`, diffed)

- Pros: easy to add cases without editing code.
- Cons: extra files and a dependency on `diff`, which is too much for two cases (YAGNI). Rejected.

**Recommendation:** Approach A.

## Design

### 1. `scripts/greet.sh`

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when none is given.
set -eu

name=${1:-world}
printf 'Hello, %s!\n' "$name"
```

- `printf` instead of `echo`, so names that start with `-` or contain backslashes print literally.
- `${1:-world}` means an empty first argument (`greet.sh ""`) also greets "world". The alternative, "Hello, !", is useless output.
- Arguments after the first are ignored. Exit status is 0.
- Structure for gct-6ai: the later option parsing (`-u`) can go between `set -eu` and `name=...` without restructuring.

### 2. `scripts/greet.test.sh`

- Locates the script relative to itself: `script_dir=$(dirname "$0")` and `greet="$script_dir/greet.sh"`. The test then works from any working directory.
- Runs the script through `sh "$greet" ...`, which does not depend on the exec bit or `/bin/sh` resolution of the shebang.
- `assert_eq <description> <expected> <actual>`: on mismatch it prints `FAIL: <description>: expected '<e>', got '<a>'` to stderr and increments `failures`. On match it prints `ok: <description>`.
- Cases (both required by the bead, plus one edge case from this design):
  1. No argument → `Hello, world!`
  2. `Alice` → `Hello, Alice!`
  3. A name with a space, `"Ada Lovelace"` → `Hello, Ada Lovelace!` (checks quoting)
- At the end, exit 1 if `failures` is greater than 0 (with a summary line), else exit 0.
- No `set -e` around captured command substitutions where a failure would abort before the report. Use `set -u` only, and capture the output and exit status of each run explicitly.

### 3. Error handling

- `greet.sh` has no failure modes on valid invocation. `set -eu` guards future edits.
- In the test, a non-zero exit from `greet.sh` counts as a failure for that case.

### 4. Testing / verification

- `sh scripts/greet.test.sh` exits 0 and prints `ok:` lines for all cases.
- Mutation sanity check (manual, during implementation): temporarily changing the greeting text makes the test exit non-zero.
- `npx markdownlint-cli2` still passes. No Markdown is added beyond docs artifacts.

## Acceptance criteria

1. `scripts/greet.sh` exists, is executable, has shebang `#!/bin/sh`, and is POSIX sh.
2. `sh scripts/greet.sh` prints exactly `Hello, world!` followed by a newline, and exits 0.
3. `sh scripts/greet.sh Alice` prints exactly `Hello, Alice!` followed by a newline, and exits 0.
4. `scripts/greet.test.sh` exists, is executable, is POSIX sh, and covers at least the no-argument and one-argument cases.
5. `sh scripts/greet.test.sh` exits 0 on the correct implementation and non-zero when the output is wrong.
6. The test runs correctly from the repo root and from another directory.
7. All code comments are in English.

## Autonomous approval basis

The approval mode is `autonomous` (`gc.var.brainstorming_approval_mode` on gct-jdl). The target bead fully specifies file paths, language (POSIX sh), output format and the two required cases. The only gaps were these, and each was settled by a conservative default that does not contradict the bead:

- Empty-string argument: greets "world".
- Extra arguments: ignored.
- `printf` instead of `echo`: portability.
- Test location of the script: relative to the test file.

No human answer is required.

## Unresolved questions

- None that block this design.
- Follow-up outside this scope: the repo's CI does not run shell tests. Adding a `checks` job that runs `sh scripts/greet.test.sh` should be proposed separately (per project rule `lefthook-ci-placement.md`), not added in this PR.

## Approval status

Approved by the design-approval lane (gct-m82) in autonomous mode. See `approval-summary.md`.
