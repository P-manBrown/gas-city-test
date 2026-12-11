---
stage: brainstorming
artifact: design-candidate
workflow_root: gct-5bv
brainstorm_bead: gct-rv4
iteration: 1
attempt: 1
approval_mode: autonomous
approval_status: approved
---

# Design candidate: greet-uppercase-option

## Requested outcome

Source: input convoy `gct-7uv`, which tracks `gct-9vy`
("Add -u upper-case option to scripts/greet.sh").

- Add a `-u` option to `scripts/greet.sh` that prints the greeting in upper
  case, both with and without a name argument.
- Add the `-u` cases to the existing POSIX sh test `scripts/greet.test.sh`.
- Both files stay POSIX sh.

## Superpowers checklist state (items 1-5)

| # | Item | State | Notes |
| --- | --- | --- | --- |
| 1 | Project context inspected | done | See "Project context" below |
| 2 | Visual companion decision | done: not offered | The work is a CLI option on a shell script. There are no layouts, mockups or diagrams to compare. Text-only brainstorming. |
| 3 | Clarifying questions, one at a time | done: resolved autonomously | Autonomous mode. Every open point is settled by the target text, the earlier greet-script design, repo context or a POSIX convention. No human answer is needed. See "Clarifying questions" below. |
| 4 | Two or three approaches, with a recommendation | done | See "Approaches" below |
| 5 | Design presented in sections | done | See "Design" below. Approval is owned by the approval lane. |

## Project context

- Base branch is `feat/greet-script` (worktree `worktrees/gct-x8n`). It adds
  `scripts/greet.sh` and `scripts/greet.test.sh` (commit `0967799`) plus the
  greet-script requirements, design and plan docs (commit `fb7b7c5`). `main`
  does not contain `scripts/` yet, so this work stacks on `feat/greet-script`
  (City rule 1).
- Current `scripts/greet.sh` on the base branch:

  ```sh
  #!/bin/sh
  # Print a greeting for the first argument, or for "world" when it is absent or empty.
  set -eu

  name=${1:-world}
  printf 'Hello, %s!\n' "$name"
  ```

- Current `scripts/greet.test.sh` defines `check DESC EXPECTED [ARGS...]`, which
  runs `sh "$greet" "$@"` and requires exit status 0 and an exact stdout match.
  It has five cases: no argument, a name, an empty argument, a name with
  spaces, and extra arguments ignored. It does not use `set -e`, so all cases
  run, and it exits non-zero if any case fails.
- The earlier greet-script design
  (`docs/design/specs/greet-script/brainstorming/design-candidate.md`)
  explicitly deferred option parsing to `gct-9vy`. It said that "`gct-9vy` can
  add a `getopts` loop in front of the `name=` line without restructuring" and
  that arguments starting with `-` are treated as plain names only "for now".
- `/bin/sh` in the dev container is `dash`. `tr` (`/usr/bin/tr`, coreutils) is
  part of the Debian base image, so it is an explicitly present POSIX utility.
  `shellcheck` is not installed, so the design must not depend on it.
- CI runs only markdownlint. The missing shell-test CI job was already sent to
  mayor as a tech-debt proposal during the greet-script run (branch
  `docs/record-ci-missing-shell-tests`). This design does not repeat it.
- Project rules that apply: `.claude/rules/shared/code-comments.md` (code
  comments in English) and, in spirit, `scripts-authoring.md` (use only tools
  that are explicitly present: POSIX `sh`, `getopts`, `printf`, `tr`).

## Constraints

- Both files stay POSIX sh: `#!/bin/sh`, and no bashisms (`[[ ]]`, arrays,
  `local`, `${var^^}`, `typeset -u`, `declare`, `echo -e`, `source`).
- Both files keep mode 755.
- Only POSIX utilities. The upper-case conversion uses `tr`, which is POSIX.
- The existing five test cases and their behavior stay unchanged.
- Comments in English.

## Non-goals

- Long options (`--upper`), `-h`/`--help`, or any other new option.
- Locale-aware upper-casing of non-ASCII names. ASCII letters are guaranteed to
  be upper-cased. Behavior for other characters follows the platform `tr` and
  is not tested.
- Joining several operands into one name. Extra operands stay ignored.
- README, ARCHITECTURE or CI changes. Wiring the test into CI is the existing
  tech-debt proposal, not this work.

## Clarifying questions (resolved autonomously)

Each question is recorded with the answer chosen and the basis for it. None
needs a human.

1. **Q: Which part of the output is upper-cased?**
   A: The whole greeting line. `greet.sh -u` prints `HELLO, WORLD!` and
   `greet.sh -u Alice` prints `HELLO, ALICE!`.
   Basis: the bead says "prints the greeting in upper case". The greeting is
   the whole line, not only the name.
2. **Q: How are options parsed?**
   A: With the POSIX `getopts` builtin and the option string `u`. Options must
   come before the name. `--` ends options. After parsing, the first remaining
   operand is the name, exactly as today.
   Basis: the earlier design reserved `getopts` for this bead. `getopts`
   follows the POSIX Utility Syntax Guidelines that users expect from shell
   commands.
3. **Q: What does `greet.sh Alice -u` do?**
   A: It prints `Hello, Alice!` and exits 0. `getopts` stops at the first
   operand, so `-u` becomes an extra operand, and extra operands are already
   ignored.
   Basis: this is the standard POSIX behavior, and it keeps the existing "extra
   arguments are ignored" rule. Pinned by a test, because it is the most likely
   surprise.
4. **Q: What happens with an unknown option such as `greet.sh -x`?**
   A: Nothing is written to stdout. A usage line `usage: greet.sh [-u] [name]`
   goes to stderr, after the diagnostic that `getopts` prints itself, and the
   exit status is 2.
   Basis: exit status 2 for a usage error is the common convention for
   command-line tools. This changes the behavior for names that start with
   `-`, which the earlier design explicitly allowed only "for now". Such a name
   can still be greeted with `greet.sh -- -x`. Pinned by tests.
5. **Q: How does `-u` combine with the existing edge cases?**
   A: Exactly as without `-u`, then upper-cased. `greet.sh -u ''` prints
   `HELLO, WORLD!`, and `greet.sh -u 'Jane Doe'` prints `HELLO, JANE DOE!`.
   Repeating the option (`-u -u` or `-uu`) is the same as giving it once.
   Basis: `-u` changes only the case of the output, not the name selection.
   The empty and spaces cases are pinned by tests. The repeat case follows
   from setting a flag, and is not tested.
6. **Q: How is the text upper-cased?**
   A: `printf '%s\n' "$greeting" | tr '[:lower:]' '[:upper:]'`.
   Basis: `tr` with POSIX character classes is the portable way to do this.
   It avoids `a-z` ranges, which depend on the locale, and it avoids bash-only
   `${var^^}`. Piping keeps the output byte-exact, while command substitution
   would strip trailing newlines.
7. **Q: How are the new test cases expressed?**
   A: The success cases reuse the existing `check` helper. One new helper,
   `check_usage_error DESC [ARGS...]`, asserts exit status 2 and empty stdout.
   stderr is discarded, because the `getopts` diagnostic text differs between
   shells (dash prints `Illegal option -x`, while bash prints a different
   message).
   Basis: this is the smallest change that pins the new error path without
   making the test depend on the shell.

## Approaches

### A. `getopts` loop plus `tr` on the whole line (recommended)

Parse options with `getopts u`, set a flag, `shift` the parsed options away,
build the greeting from the first operand, and pipe it through `tr` only when
the flag is set.

- Pros: standard POSIX option handling, so `--`, grouped flags and unknown
  options all behave as users expect. It is the extension point that the
  earlier design reserved. Future options become one more `case` branch.
- Cons: names that start with `-` now need `--`. This is an intended, pinned
  behavior change. The script grows from 2 to about 15 lines of logic.

### B. Check `$1` literally (`if [ "${1-}" = -u ]; then upper=1; shift; fi`)

- Pros: the smallest diff. Every other argument keeps today's meaning, so
  `greet.sh -x` still prints `Hello, -x!`.
- Cons: it is not real option handling. `--` is not supported, `-uu` is a name,
  and every future option needs more special cases. There is also no way to
  greet a person literally named `-u`. It contradicts the `getopts` plan in the
  earlier design. Rejected.

### C. Upper-case with `awk` (`awk '{ print toupper($0) }'`)

This is about the conversion step only. Option parsing would be the same as in
A.

- Pros: `toupper` is POSIX, and `awk` is present.
- Cons: it starts a heavier tool for a plain character mapping. `tr` states
  the intent more directly. Rejected in favor of `tr`.

**Recommendation: A.**

## Design

### 1. `scripts/greet.sh`

The target shape (the exact wording is left to the implementer, and the
behavior is fixed):

```sh
#!/bin/sh
# Print a greeting for the first operand, or for "world" when it is absent or empty.
# With -u, print the greeting in upper case.
set -eu

usage() {
  printf 'usage: greet.sh [-u] [name]\n' >&2
}

upper=0
while getopts u opt; do
  case $opt in
    u) upper=1 ;;
    *) usage; exit 2 ;;
  esac
done
shift $((OPTIND - 1))

greeting="Hello, ${1:-world}!"
if [ "$upper" -eq 1 ]; then
  printf '%s\n' "$greeting" | tr '[:lower:]' '[:upper:]'
else
  printf '%s\n' "$greeting"
fi
```

- Interface: `greet.sh [-u] [name]`.
- Success: exactly one line on stdout, nothing on stderr, exit status 0.
- Usage error (unknown option): nothing on stdout, the `getopts` diagnostic
  and the usage line on stderr, exit status 2.
- `set -eu` stays safe. `${1:-world}` does not trip `-u` when no operand is
  left, and `getopts` returning 1 at the end of the options ends the `while`
  loop without triggering `-e`.
- `!` inside double quotes is literal in POSIX sh, because only interactive
  bash does history expansion.
- This shape was prototyped under `dash` during brainstorming. It gave the
  outputs in the acceptance criteria below.

### 2. `scripts/greet.test.sh`

Keep the file as it is, and add:

```sh
# check_usage_error DESC [ARGS...]: run greet.sh with ARGS and expect exit status 2 and no stdout.
check_usage_error() {
  desc=$1
  shift
  actual=$(sh "$greet" "$@" 2>/dev/null)
  status=$?
  if [ "$status" -eq 2 ] && [ -z "$actual" ]; then
    printf 'ok - %s\n' "$desc"
  else
    printf 'not ok - %s\n' "$desc"
    printf '  expected: no output (exit 2)\n  actual:   %s (exit %s)\n' "$actual" "$status"
    failures=$((failures + 1))
  fi
}

check 'upper-case option without name greets WORLD' 'HELLO, WORLD!' -u
check 'upper-case option with name' 'HELLO, ALICE!' -u Alice
check 'upper-case option with empty argument greets WORLD' 'HELLO, WORLD!' -u ''
check 'upper-case option keeps spaces' 'HELLO, JANE DOE!' -u 'Jane Doe'
check 'option after name is an ignored extra argument' 'Hello, Alice!' Alice -u
check 'double dash lets a name start with a dash' 'Hello, -u!' -- -u
check_usage_error 'unknown option is a usage error' -x
```

- The new cases go after the existing five, before the final
  `[ "$failures" -eq 0 ]`.
- The header comment stays accurate. Update it only if the implementer finds
  that it no longer describes the file.

### 3. Data flow

`argv` → `getopts` (sets `upper`, or exits 2) → `shift` → `${1:-world}` →
`"Hello, ...!"` → (`tr`, only when `upper=1`) → stdout.

### 4. Testing and verification

- TDD red step: add the new test cases first, and run
  `sh scripts/greet.test.sh` against the unchanged script. Expect the `-u`
  cases and the unknown-option case to print `not ok`, and the test to exit
  non-zero. The `Alice -u` case already passes, which is expected, because it
  pins existing behavior.
- Green: implement the script change. Then run `sh scripts/greet.test.sh` and
  `dash scripts/greet.test.sh`. Expect 12 `ok` lines and exit status 0.
- Check the shell portability of `getopts`, if `bash` is present, with
  `bash --posix scripts/greet.test.sh`. This is optional. `dash` is the
  required target.
- Confirm that both files keep mode 755, with `git ls-files -s scripts/`.

## Acceptance criteria

1. `sh scripts/greet.sh -u` prints exactly `HELLO, WORLD!` and exits 0.
2. `sh scripts/greet.sh -u Alice` prints exactly `HELLO, ALICE!` and exits 0.
3. `sh scripts/greet.sh -u ''` prints `HELLO, WORLD!`, and
   `sh scripts/greet.sh -u 'Jane Doe'` prints `HELLO, JANE DOE!`.
4. Without `-u`, the five existing behaviors are unchanged: `Hello, world!`,
   `Hello, Alice!`, empty argument gives world, spaces are kept, and extra
   arguments are ignored.
5. `sh scripts/greet.sh Alice -u` prints `Hello, Alice!` and exits 0.
   `sh scripts/greet.sh -- -u` prints `Hello, -u!` and exits 0.
6. `sh scripts/greet.sh -x` writes nothing to stdout, writes a usage line
   containing `[-u]` to stderr, and exits 2.
7. `scripts/greet.test.sh` contains the existing five cases plus the seven
   cases in Design §2, which cover `-u` with and without a name.
   `sh scripts/greet.test.sh` and `dash scripts/greet.test.sh` both exit 0.
8. Both files keep `#!/bin/sh`, mode 755, and no bashisms. Only `sh` builtins
   and `tr` are used. All comments are in English.
9. No README, CI or lefthook changes. The work is published as one PR stacked
   on `feat/greet-script`.

## Unresolved questions

None. Every open point is resolved above, with a recorded basis.

## Follow-ups outside this scope

None new. CI wiring for `scripts/*.test.sh` is already recorded as a proposal
(branch `docs/record-ci-missing-shell-tests`).

## Approval status

Approved autonomously by approval bead `gct-igv` (`design_review.verdict=done`).
See `design-approval.md`.

Proposed autonomous approval basis: the target bead `gct-9vy` fixes the
outcome (a `-u` upper-case option, tests for it with and without a name, and
POSIX sh). The earlier approved greet-script design fixes the extension point
(`getopts` in front of the `name=` line). The remaining choices are standard
POSIX conventions: option order, `--`, exit status 2 for usage errors, and
`tr` with character classes. Each is recorded with its rationale and pinned by
an acceptance criterion. No requirement is invented beyond `gct-9vy`.
