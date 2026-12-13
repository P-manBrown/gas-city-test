---
stage: superpowers-brainstorming-design
root_bead: gct-18l
lane_bead: gct-5jo
attempt: 1
iteration: 1
approval_mode: autonomous
approval_status: approved (autonomous; confirmed by gct-ecq)
---

# Design candidate: greet-upper-option

## Requested outcome

From input convoy `gct-4l4` → task `gct-1c4`:

> Depends on gct-cav (scripts/greet.sh and scripts/greet.test.sh). Add a -u
> option to scripts/greet.sh that prints the greeting in upper case, and add
> its cases to scripts/greet.test.sh.

## Checklist state (Superpowers items 1-5)

| # | Item | State | Notes |
| --- | --- | --- | --- |
| 1 | Project context inspected | done | See "Project context" |
| 2 | Visual companion decision | done: not offered | No visual questions. The output is CLI text only |
| 3 | Clarifying questions | done: none needed from a human | The target text, the existing greet-script design, and POSIX conventions settle the open points. See "Decisions" |
| 4 | Two or three approaches with tradeoffs | done | See "Approaches". A is recommended |
| 5 | Design presented in sections | done | See "Design" |

## Project context

- Base branch is `feat/greet-script` (root var `base_branch`). It holds commit `417e360` with the files this task changes:
  - `scripts/greet.sh` (4 lines): `name=${1:-world}` then `printf 'Hello, %s!\n' "$name"`. It always exits 0.
  - `scripts/greet.test.sh`: POSIX sh, `set -u`. It finds its own directory from `$0` and has a `check <name> <expected> <actual>` helper that prints `ok   …` / `FAIL …` and counts failures. It has four cases: with name, without argument, empty argument, name with spaces. It calls the script as `sh "$script_dir/greet.sh" …`.
- Prior design `docs/design/specs/greet-script/brainstorming/design.md` (approved) set these conventions: an empty name is treated as missing, extra arguments are ignored, output goes through `printf`, and there are no external test frameworks. It listed `-u` as the follow-up `gct-1c4` and named "Option parsing, `--help`" as a non-goal *of that build*.
- `/bin/sh` is dash (`/bin/sh -> dash`), a strict POSIX shell. `tr` is GNU coreutils from the Debian bookworm base image, which `scripts-authoring.md` allows.
- CI runs only markdownlint. The test is run by hand or by the implementation lane. Wiring it into CI was already proposed to mayor as a separate follow-up.
- Project rule: code comments are in English (`.claude/rules/shared/code-comments.md`).
- City rule 1: this work stacks on the unmerged `feat/greet-script` branch as one chain. One plan means one PR.

## Constraints

- Keep both files POSIX sh (`#!/bin/sh`) with no bashisms. The implementation lane verifies them with `dash -n` / `sh -n`.
- Use only POSIX utilities (`getopts` is a shell built-in, `tr` is coreutils). Add no new dependencies.
- Keep the existing behavior without `-u` byte-for-byte. The four existing test cases must still pass unchanged.
- Extend the existing test file. Do not create a new one. Keep the `check` helper style.
- Write comments in English.

## Non-goals

- `--help`, long options (`--upper`), or other new options.
- Locale-aware upper-casing of non-ASCII letters (see Decision 3).
- Accepting `-u` after the name (see Decision 2).
- Wiring the test into CI. That is already a separate proposal to mayor.
- Refactoring the test into a table-driven runner.

## Decisions (autonomous; derived from target text + conventions)

1. **"The greeting in upper case" means the whole output line.** `greet.sh -u Alice` prints `HELLO, ALICE!`, not `Hello, ALICE!`. Basis: the target says the *greeting*, not the *name*.
2. **Use POSIX `getopts` for option parsing (Utility Syntax Guidelines).** Options come before the name. `--` ends options. Basis: this is the standard POSIX sh idiom and the only built-in parser. Consequences, checked under dash:
   - `greet.sh -u Alice` → `HELLO, ALICE!`. `greet.sh -u` / `greet.sh -u ""` → `HELLO, WORLD!` (the empty-name rule carries over).
   - `greet.sh Alice -u` → `Hello, Alice!`. Option parsing stops at the first operand, and the extra argument is ignored, as in the existing "extra arguments are ignored" decision.
   - `greet.sh -- -u` → `Hello, -u!`. `greet.sh -` → `Hello, -!`.
   - `greet.sh -uu bob` → `HELLO, BOB!`. A repeated flag is harmless.
3. **Upper-case with `LC_ALL=C tr '[:lower:]' '[:upper:]'`.** Only ASCII `a-z` change. Every other byte, including UTF-8 multibyte characters, passes through unchanged (`-u café` → `HELLO, CAFé!`). Basis: GNU `tr` cannot map multibyte characters in any locale. Pinning the C locale makes the output the same on every machine instead of depending on the caller's locale. The conversion is applied to the formatted line, so `printf` still prints the name exactly as given.
4. **An unknown option is a usage error.** `greet.sh -x` writes the shell's getopts diagnostic plus `usage: greet.sh [-u] [name]` to stderr, writes nothing to stdout, and exits 2 (the conventional usage-error status). This is the script's first error path.
5. **Accepted behavior change: names that start with `-` now need `--`.** Before, `greet.sh -Bob` printed `Hello, -Bob!`. Now it is a usage error (exit 2), and `greet.sh -- -Bob` works. Basis: this follows from Decision 2. Such names are unrealistic for a greeting, and the cost is one explicit `--`. Rejecting typos such as `-U` loudly is better than silently greeting a person named "-U".

## Approaches

### A. `getopts` loop + conditional `tr` pipe (recommended)

- `greet.sh`: parse with `while getopts u opt`, `shift $((OPTIND - 1))`, keep `name=${1:-world}`, and pipe the `printf` output through `LC_ALL=C tr …` only when `-u` was given.
- Pros: the standard POSIX idiom; `--` and unknown-option detection come built in; adding more options later is easy; the change is about 10 lines.
- Cons: adds an error path (exit 2) and the Decision 5 behavior change.

### B. Manual `case "$1" in -u) upper=1; shift ;; esac`

- Pros: smallest diff. Every input that did not start with exactly `-u` behaves as before, including `-Bob`.
- Cons: a non-standard syntax. A typo like `-U` or `-x` is silently printed as a name. There is no way to greet a person literally named `-u` unless `--` is also hand-rolled, at which point this is a partial `getopts`.

### C. Put the case conversion in the shell instead of `tr`

- An example is a `case` or parameter-expansion loop over each character. POSIX sh has no `${var^^}`, which is a bashism.
- Pros: no external command.
- Cons: much more code and slower, and it reimplements `tr` badly. `tr` is part of the explicitly installed coreutils, so the dependency is free.

**Recommendation: A.** It is the conventional POSIX sh shape for a flag, it rejects mistakes loudly, and it adds the least code to keep correct. Approach C is rejected in favor of `tr`. Approach B's only advantage, keeping `-Bob` working, does not matter for this script.

## Design

### Units (unchanged boundaries)

| File | Purpose | Interface | Depends on |
| --- | --- | --- | --- |
| `scripts/greet.sh` | Print a greeting | `greet.sh [-u] [--] [name]` → stdout `Hello, <name>!\n` (or upper-cased with `-u`), exit 0; unknown option → usage on stderr, exit 2 | POSIX sh (`getopts`, `printf`), `tr` |
| `scripts/greet.test.sh` | Verify `greet.sh` | unchanged: any cwd → `ok`/`FAIL` lines, exit 0 if all pass else 1 | POSIX sh, `dirname`, `greet.sh` beside it |

### `scripts/greet.sh` shape

```sh
#!/bin/sh
# Print a greeting for the first operand, or for "world" when it is missing or empty.
# With -u, print the whole greeting in upper case (ASCII letters only).
upper=0
while getopts u opt; do
  case $opt in
    u) upper=1 ;;
    *) printf 'usage: greet.sh [-u] [name]\n' >&2; exit 2 ;;
  esac
done
shift $((OPTIND - 1))

name=${1:-world}
if [ "$upper" -eq 1 ]; then
  printf 'Hello, %s!\n' "$name" | LC_ALL=C tr '[:lower:]' '[:upper:]'
else
  printf 'Hello, %s!\n' "$name"
fi
```

(Illustrative. The implementation lane owns the final text. This shape was checked under dash for every case listed below.)

### `scripts/greet.test.sh` additions

Keep the four existing cases unchanged as regression coverage. Add:

1. `upper with name`: `-u Alice` → `HELLO, ALICE!`
2. `upper without name`: `-u` → `HELLO, WORLD!`
3. `upper empty name`: `-u ''` → `HELLO, WORLD!`
4. `upper name with spaces`: `-u 'Ada Lovelace'` → `HELLO, ADA LOVELACE!`
5. `double dash ends options`: `-- -u` → `Hello, -u!` (pins Decision 2/5)
6. `unknown option status`: exit status of `greet.sh -x` → `2`
7. `unknown option stdout`: stdout of `greet.sh -x` → empty (stderr discarded with `2>/dev/null`)

For 6 and 7, capture both in one call: `out=$(sh "$script_dir/greet.sh" -x 2>/dev/null); status=$?`. Then use `check … 2 "$status"` and `check … '' "$out"`. A plain assignment from a command substitution takes that command's exit status in POSIX sh, so `set -u` is unaffected. Do not use `set -e`, because the expected exit 2 would abort the test.

The test does not cover `Alice -u` or non-ASCII input. Those are documented consequences of Decisions 2 and 3, not requirements of the target. Pinning `Alice -u` would freeze a behavior nobody asked for.

### Error handling

- `greet.sh`: the only failure is an unknown option, which exits 2 with usage on stderr. With `-u`, the exit status is `tr`'s exit status, which is 0 in normal use.
- Test: unchanged. Each failing case prints `FAIL` with expected and actual values, and the script exits 1.

### Testing / verification for the implementation lane

- TDD order: add the seven new cases first and run `sh scripts/greet.test.sh`. The new cases should FAIL (for example, `-u Alice` prints `Hello, -u!` before the change) and the old four should pass. Then change `greet.sh` and see all eleven pass.
- `sh scripts/greet.test.sh` and `./scripts/greet.test.sh` both exit 0 from the repo root and from another directory.
- `dash -n scripts/greet.sh scripts/greet.test.sh` reports no errors.
- Both files keep their exec bits.

## Acceptance criteria

1. `scripts/greet.sh -u Alice` prints exactly `HELLO, ALICE!` and a newline, then exits 0.
2. `scripts/greet.sh -u` and `scripts/greet.sh -u ""` print exactly `HELLO, WORLD!` and a newline, then exit 0.
3. Without `-u`, every existing behavior is unchanged: `Alice` → `Hello, Alice!`, no argument or empty argument → `Hello, world!`, `'Ada Lovelace'` → `Hello, Ada Lovelace!`.
4. `scripts/greet.sh -- -u` prints `Hello, -u!`.
5. `scripts/greet.sh -x` prints nothing on stdout, prints a usage line on stderr, and exits 2.
6. Upper-casing changes only ASCII letters, and the result does not depend on the caller's locale.
7. `scripts/greet.test.sh` includes the seven new cases listed above and keeps the four existing ones. It exits 0 against the correct script and non-zero against the pre-change script.
8. Both files stay POSIX sh (`#!/bin/sh`, no bashisms, `dash -n` clean) and executable. The test still passes from any working directory.
9. All code comments are in English.

## Follow-ups (outside this scope)

- None new. The CI-wiring proposal for `scripts/greet.test.sh` already exists from the greet-script build.

## Unresolved questions

None block the work. Three interpretive choices are recorded above, and any of them can be reversed at small cost:

- Decision 1: upper-case the whole line rather than only the name.
- Decision 3: upper-case ASCII letters only.
- Decision 5: names starting with `-` now need `--`.

If a human reviewer disagrees, the narrowest question to ask is: "Should `-u` upper-case only the name (`Hello, ALICE!`) instead of the whole greeting (`HELLO, ALICE!`)?"

## Approval status

**Approved (autonomous; confirmed by gct-ecq).** Root `gct-18l` sets `brainstorming_approval_mode=autonomous` and `interaction_mode=autonomous`. Target bead `gct-1c4` fully determines the required behavior: there is a `-u` flag, it upper-cases the greeting, and the tests are extended. The remaining choices (parser, conversion tool, locale, unknown-option handling) follow from POSIX conventions, the project's tool rules, and the approved greet-script design. None of them needs a human answer. The approval lane owns the final loop verdict.
