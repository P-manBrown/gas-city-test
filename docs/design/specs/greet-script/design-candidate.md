---
stage: brainstorming
artifact: design-candidate
workflow_root: gct-q58
brainstorm_bead: gct-egk
iteration: 1
attempt: 1
approval_mode: autonomous
approval_status: approved
---

# Design candidate: greet-script

## Requested outcome

Source: input convoy `gct-k80`, which tracks `gct-jmv`
("Add scripts/greet.sh greeting script with POSIX sh test").

- Add a POSIX sh script `scripts/greet.sh` that prints `Hello, <name>!` for its
  first argument, or `Hello, world!` when no argument is given.
- Add a POSIX sh test `scripts/greet.test.sh` that covers both cases.

## Superpowers checklist state (items 1-5)

| # | Item | State | Notes |
| --- | --- | --- | --- |
| 1 | Project context inspected | done | See "Project context" below |
| 2 | Visual companion decision | done: not offered | The work is a CLI script with no visual questions (no layouts, mockups or diagrams). Text-only brainstorming. |
| 3 | Clarifying questions, one at a time | done: resolved autonomously | Autonomous mode. Every open point is settled by the target text, repo context or a conventional default. No human answer is needed. See "Clarifying questions" below. |
| 4 | Two or three approaches, with a recommendation | done | See "Approaches" below |
| 5 | Design presented in sections | done | See "Design" below. Approval is owned by the approval lane. |

## Project context

- The repository is a seed test repo (two commits). It holds only `.claude/`
  rules and skills, `.devcontainer*`, `.github/` (PR template, CI) and
  `README.md`. No `scripts/` directory exists yet, and there is no
  `ARCHITECTURE.md`.
- CI (`.github/workflows/ci.yml`) runs only `markdownlint-cli2` over `**/*.md`
  on pull requests. No shell tests run in CI today, and there is no `checks`
  aggregator job.
- The dev container is `javascript-node:1-22-bookworm`, with common-utils. On
  that image, `/bin/sh` is `dash`, a strict POSIX-ish shell, so it is a good
  target for checking POSIX compliance. The `shellcheck` binary is not
  explicitly installed (only a VS Code extension is), so the design must not
  depend on it.
- Project rules that apply:
  - `.claude/rules/shared/code-comments.md`: code comments in English.
  - `.claude/rules/shared/scripts-authoring.md` (in spirit): use only explicitly
    installed tools. Here that means POSIX `sh` and POSIX utilities only
    (`printf`, `dirname`, `cd`, `pwd`).
  - `.claude/rules/shared/lefthook-ci-placement.md`: applies only when CI or
    lefthook files change. This design changes neither (see Non-goals).
- Downstream: bead `gct-9vy` (blocked on this workflow) will later add a `-u`
  upper-case option to the same two files. This design must leave room for that
  without implementing it.

## Constraints

- Both files are POSIX sh: `#!/bin/sh` shebang, and no bashisms (`[[ ]]`,
  arrays, `local`, `function`, `$'...'`, `echo -e`, `source`).
- Both files are committed executable (mode 755).
- Only POSIX utilities are used. No test framework (bats, shunit2), because none
  is installed and the requirement says the test itself is POSIX sh.
- Comments in English.

## Non-goals

- The `-u` upper-case option. Bead `gct-9vy` owns it.
- Any option parsing (`getopts`, `--help`, `--`). Arguments that start with
  `-` are treated as plain names for now. `gct-9vy` will introduce option
  parsing.
- Using more than the first argument (joining all arguments, for example).
- Wiring `scripts/greet.test.sh` into CI or lefthook. This is outside the
  scope of `gct-jmv`. Per City rule 2, it goes to mayor as a separate proposal
  to record with the `gct` rig's `tech-debt-tracker` skill. It is not done in
  this PR.
- README or other documentation changes.

## Clarifying questions (resolved autonomously)

Each question is recorded with the answer chosen and the basis for it. None
needs a human.

1. **Q: What happens with an empty-string argument (`greet.sh ""`)?**
   A: It is treated like no argument and prints `Hello, world!`.
   Basis: `Hello, !` is never a useful greeting. The conventional
   `${1:-world}` idiom gives exactly this. The bead text says nothing about this
   case, so the choice is pinned by a test so that it is explicit.
2. **Q: What happens with more than one argument?**
   A: Only `$1` is used. The extra arguments are ignored, and the exit status
   is 0.
   Basis: the bead says "for its first argument". Pinned by a test.
3. **Q: How is output written?**
   A: Exactly one line on stdout through `printf '%s\n'`. Nothing goes to
   stderr. The exit status is 0.
   Basis: POSIX `echo` behaves differently across implementations with
   backslashes and with leading `-n`. `printf '%s\n'` prints any name verbatim.
4. **Q: How are names with spaces handled?**
   A: They are printed verbatim (`greet.sh "Jane Doe"` prints
   `Hello, Jane Doe!`).
   Basis: correct quoting. Pinned by a test, because quoting bugs are the most
   likely defect in a script like this.
5. **Q: How does the test find and run the script?**
   A: It resolves its own directory from `$0` and runs
   `sh "$dir/greet.sh" ...`.
   Basis: the test then works from any current directory, and it always runs
   the script under POSIX `sh`, whatever the user's login shell is (zsh here).
6. **Q: What does the test report?**
   A: One `ok - <desc>` or `not ok - <desc>` line per case. A failure also
   prints the expected and actual output. The test exits 0 only if every case
   passes, and 1 otherwise.
   Basis: a minimal, readable, framework-free convention that CI could adopt
   later without changes.

## Approaches

### A. Minimal script plus a self-contained assertion test (recommended)

`greet.sh` is three lines of logic: `name=${1:-world}`, then
`printf 'Hello, %s!\n' "$name"`. `greet.test.sh` defines one `check` helper and
calls it once per case.

- Pros: smallest correct design. Trivially POSIX, and easy to review. `gct-9vy`
  can add a `getopts` loop in front of the `name=` line without restructuring.
- Cons: none for the stated scope.

### B. Build option parsing in now (`getopts`, ready for `-u`)

- Pros: `gct-9vy` would only add a case branch.
- Cons: YAGNI. It adds untested parsing paths that `gct-jmv` does not ask for,
  and it changes behavior for names that start with `-` before the follow-up
  bead decides those semantics. Rejected.

### C. Table-driven test (cases in a here-doc, looped)

- Pros: adding cases is a one-line change.
- Cons: in POSIX sh, splitting expected output and arguments out of a table
  needs `IFS` and `read` handling that is harder to get right than the five
  explicit calls it replaces, especially for the empty-argument and space cases.
  Rejected for now. Approach A's explicit `check` calls stay readable at this
  size.

**Recommendation: A.**

## Design

### 1. `scripts/greet.sh`

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when it is absent or empty.
set -eu

name=${1:-world}
printf 'Hello, %s!\n' "$name"
```

- `set -eu` is safe here. `${1:-world}` does not trip `-u` when `$1` is unset.
- Interface: `greet.sh [name]`. Writes one line to stdout. Exits 0.
- Error handling: there are no error paths. Any argument string is valid.

### 2. `scripts/greet.test.sh`

The structure (the exact wording is left to the implementer, and the behavior is
fixed):

```sh
#!/bin/sh
# Tests for greet.sh. Run with: sh scripts/greet.test.sh
set -u

dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
greet="$dir/greet.sh"
failures=0

# check DESC EXPECTED [ARGS...]: run greet.sh with ARGS and compare stdout and exit status.
check() {
  desc=$1
  expected=$2
  shift 2
  actual=$(sh "$greet" "$@")
  status=$?
  if [ "$status" -eq 0 ] && [ "$actual" = "$expected" ]; then
    printf 'ok - %s\n' "$desc"
  else
    printf 'not ok - %s\n' "$desc"
    printf '  expected: %s (exit 0)\n  actual:   %s (exit %s)\n' "$expected" "$actual" "$status"
    failures=$((failures + 1))
  fi
}

check 'no argument greets world' 'Hello, world!'
check 'name argument greets name' 'Hello, Alice!' Alice
check 'empty argument greets world' 'Hello, world!' ''
check 'name with spaces is kept intact' 'Hello, Jane Doe!' 'Jane Doe'
check 'extra arguments are ignored' 'Hello, Alice!' Alice Bob

[ "$failures" -eq 0 ]
```

- `set -e` is deliberately not used, so that one failing case does not abort
  the remaining cases.
- `$(...)` strips trailing newlines, so the comparison checks the line content.
  The single-line contract comes from `printf '%s\n'` in the script.

### 3. Data flow

`argv` → `${1:-world}` → `printf` → stdout. The test captures stdout and the
exit status through command substitution and compares them against literals.

### 4. Testing and verification

- Run `sh scripts/greet.test.sh`. Expect five `ok` lines and exit status 0.
- Also run `dash scripts/greet.test.sh`. `/bin/sh` is dash here, so this
  confirms POSIX compliance directly.
- Regression check for the test itself (TDD red step): write the test before
  the script exists, or temporarily break the script, and confirm that the
  test exits non-zero with `not ok` lines.
- Confirm mode 755 for both files with `git ls-files -s scripts/`.

## Acceptance criteria

1. `scripts/greet.sh` exists, has mode 755 and a `#!/bin/sh` shebang, and
   contains no bashisms.
2. `sh scripts/greet.sh` prints exactly `Hello, world!` and exits 0.
3. `sh scripts/greet.sh Alice` prints exactly `Hello, Alice!` and exits 0.
4. `sh scripts/greet.sh ''` prints `Hello, world!`. `sh scripts/greet.sh 'Jane Doe'`
   prints `Hello, Jane Doe!`. `sh scripts/greet.sh Alice Bob` prints
   `Hello, Alice!`.
5. `scripts/greet.test.sh` exists, has mode 755 and a `#!/bin/sh` shebang, and
   is POSIX sh. It covers at least the no-argument and name-argument cases (the
   design adds the three pinned cases above). It exits 0 when all cases pass
   and non-zero otherwise, and it can be run from any working directory.
6. `sh scripts/greet.test.sh` and `dash scripts/greet.test.sh` both pass.
7. All code comments are in English. No CI, lefthook or README changes.

## Unresolved questions

None. Every open point is resolved above, with a recorded basis.

## Follow-ups outside this scope

- Running `scripts/*.test.sh` in CI (and adding a `checks` aggregator job, as
  `lefthook-ci-placement.md` expects) belongs to the `gct` rig. Per City rule 2,
  it goes to mayor as a proposal mail, to record with `tech-debt-tracker`.
  Proposal mail sent during brainstorm attempt 1.

## Approval status

Approved (autonomous) by approval lane `gct-smw` in iteration 1. Approval
summary: `docs/design/specs/greet-script/brainstorming/design-approval.md`.

Autonomous approval basis: the target bead text plus the repository context
fully determine the outcome. The only choices beyond the text (the empty
argument, extra arguments, output mechanism, how the test runs the script, and
the test report format) are conventional defaults. Each is recorded with its
rationale and pinned by an acceptance criterion. No requirement is invented
beyond `gct-jmv`. The `-u` option and the CI wiring are explicitly excluded.
