---
artifact: superpowers-design-candidate
topic: greet-uppercase-option
build_root: gct-j4l
target_bead: gct-6ai
lane_bead: gct-6wg
attempt: 1
iteration: 1
approval_mode: autonomous
approval_status: approved
---

# Design candidate: greet-uppercase-option

## Requested outcome

From gct-6ai:

> Depends on the work that adds scripts/greet.sh and scripts/greet.test.sh.
> Add a -u option to scripts/greet.sh that prints the greeting in upper case,
> and add its cases to scripts/greet.test.sh.

The base branch is `feat/greet-script`. It holds the current `scripts/greet.sh`
and `scripts/greet.test.sh`, plus the earlier design
`docs/design/specs/greet-script/design-candidate.md`.

## Brainstorming checklist state

| # | Item | State |
| --- | --- | --- |
| 1 | Project context inspected | Done. On `feat/greet-script`, `scripts/greet.sh` is 6 lines: `set -eu`, `name=${1:-world}`, `printf 'Hello, %s!\n' "$name"`. `scripts/greet.test.sh` is POSIX sh with `set -u`, an `assert_eq` helper, a `check_greet <description> <expected> [args...]` helper that counts a non-zero exit as a failure, three cases, and a failure counter with exit 1. The earlier design left room for option parsing between `set -eu` and `name=...`. CI runs only markdownlint. The devcontainer is Debian bookworm (`/bin/sh` is dash), and coreutils (`tr`, `dirname`) is in the base image. Verified in dash: `getopts u` parses `-u Bob`, and an unknown `-x` yields `?`. Rule `code-comments.md`: code comments in English. |
| 2 | Visual companion decision | Not offered. The deliverable is a CLI flag with no visual questions. |
| 3 | Clarifying questions | None asked (autonomous mode). The bead fixes the flag name, the effect (greeting in upper case) and the files. The remaining small gaps are settled under "Autonomous approval basis". |
| 4 | Approaches with tradeoffs | Done. See "Approaches". |
| 5 | Design presented in sections | Done. See "Design". |

## Constraints

- Both files stay POSIX sh (`#!/bin/sh`, no bashisms). They stay executable (mode 100755).
- Use only sh builtins plus coreutils from the base image (`tr`, already-used `dirname`). No new tools.
- Code comments are in English.
- The existing behavior without `-u` does not change for the existing test cases (no argument, `Alice`, `Ada Lovelace`).
- The existing three test cases stay as they are. New cases are added.

## Non-goals

- Long options (`--upper`) and other new flags (`-h`, `-l`, and so on).
- Options after the name (`greet.sh Alice -u`). POSIX `getopts` stops at the first non-option argument, so `-u` there is an ignored extra argument, just like any other extra argument today.
- Upper-casing outside ASCII in every locale. `tr '[:lower:]' '[:upper:]'` follows the current locale; under the C/POSIX locale only ASCII letters change. That is acceptable for this fixture.
- Wiring the test into CI or lefthook. That is still a separate follow-up (see the earlier design).

## Approaches

### A. `getopts` + `tr` (recommended)

- Parse options with the POSIX `getopts` builtin (`while getopts u opt`), then `shift $((OPTIND - 1))`.
- Build the greeting once. With `-u`, pipe it through `tr '[:lower:]' '[:upper:]'`.
- Pros: the standard POSIX way to parse options. `--` and grouped or unknown options are handled for free. The upper-casing is applied to the whole line, so the name and the fixed text are always consistent. It extends cleanly if more flags come later.
- Cons: `getopts` prints its own diagnostic for an unknown option (in dash: `Illegal option -x`) before our usage line. This is harmless.

### B. Manual `case "$1"` check + `tr`

- `if [ "${1:-}" = -u ]; then upper=true; shift; fi`.
- Pros: a few lines shorter.
- Cons: `--` is not supported, an unknown option such as `-x` is silently greeted as a name, and every future flag needs more hand-written parsing. Rejected.

### C. Upper-case without `tr` (`awk toupper`, or a pure-sh character map)

- Pros: `awk` gives `toupper()`. A pure-sh loop uses no external command at all.
- Cons: `awk` is a heavier dependency for one transform. A pure-sh map is long and error-prone. `tr` already ships in the same coreutils package as `dirname`, which the test already uses. Rejected.

**Recommendation:** Approach A.

## Design

### 1. `scripts/greet.sh`

Target shape (the implementer may adjust the wording but not the behavior):

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when none is given.
# With -u, print the greeting in upper case.
set -eu

upper=false
while getopts u opt; do
  case $opt in
    u) upper=true ;;
    *)
      printf 'usage: greet.sh [-u] [name]\n' >&2
      exit 2
      ;;
  esac
done
shift $((OPTIND - 1))

name=${1:-world}
greeting=$(printf 'Hello, %s!' "$name")
if [ "$upper" = true ]; then
  printf '%s\n' "$greeting" | tr '[:lower:]' '[:upper:]'
else
  printf '%s\n' "$greeting"
fi
```

Behavior:

| Invocation | Output (stdout) | Exit |
| --- | --- | --- |
| `greet.sh` | `Hello, world!` | 0 |
| `greet.sh Alice` | `Hello, Alice!` | 0 |
| `greet.sh -u` | `HELLO, WORLD!` | 0 |
| `greet.sh -u Alice` | `HELLO, ALICE!` | 0 |
| `greet.sh -u 'Ada Lovelace'` | `HELLO, ADA LOVELACE!` | 0 |
| `greet.sh -u ''` | `HELLO, WORLD!` | 0 |
| `greet.sh -- -u` | `Hello, -u!` | 0 |
| `greet.sh -x` | nothing on stdout; usage line on stderr | 2 |

- The whole greeting line is upper-cased, not only the name ("prints the greeting in upper case").
- `-u` may be repeated (`-uu`). That is the same as `-u`.
- Exit status 2 for a usage error follows the common CLI convention.
- Compatibility note: before this change, `greet.sh -x` printed `Hello, -x!`. After it, a leading `-` argument is an option, so `-x` is an error. `--` lets callers greet such names. No existing test covers that case, and the bead asks for option parsing, so this is accepted.

### 2. `scripts/greet.test.sh`

- Keep `assert_eq`, `check_greet` and the three existing cases unchanged.
- Add these `check_greet` cases:
  1. `-u` with no name → `HELLO, WORLD!`
  2. `-u Alice` → `HELLO, ALICE!`
  3. `-u 'Ada Lovelace'` → `HELLO, ADA LOVELACE!` (checks quoting with the option)
  4. `-- -u` → `Hello, -u!` (`--` ends the options)
- Add one small helper for the error path, because `check_greet` counts any non-zero exit as a failure:
  - `check_status <description> <expected-status> [greet.sh arguments...]`: runs `sh "$greet" "$@"` with stdout and stderr discarded, then compares the exit status with `assert_eq`.
  - Case: `-x` exits with status 2.
- The test still locates `greet.sh` relative to itself and runs it through `sh`.

### 3. Error handling

- An unknown option prints `usage: greet.sh [-u] [name]` to stderr and exits 2. Nothing goes to stdout.
- `set -eu` stays. A failing `tr` in the pipeline makes the script exit non-zero, because `tr` is the last command of the pipeline.

### 4. Testing / verification

- `sh scripts/greet.test.sh` exits 0 and prints an `ok:` line for each of the 8 cases (3 existing + 5 new).
- Mutation sanity checks (manual, during implementation): removing the `tr` pipe makes the `-u` cases fail, and removing the `*)` branch makes the `-x` case fail.
- Run from the repo root and from another directory (for example `cd /tmp && sh <repo>/scripts/greet.test.sh`).
- `npx markdownlint-cli2` still passes for any Markdown added.

## Acceptance criteria

1. `sh scripts/greet.sh -u` prints exactly `HELLO, WORLD!` followed by a newline, and exits 0.
2. `sh scripts/greet.sh -u Alice` prints exactly `HELLO, ALICE!` followed by a newline, and exits 0.
3. Without `-u`, the output of `sh scripts/greet.sh` and `sh scripts/greet.sh Alice` is the same as before (`Hello, world!`, `Hello, Alice!`).
4. `sh scripts/greet.sh -x` prints nothing on stdout, prints a usage line on stderr, and exits 2.
5. `sh scripts/greet.sh -- -u` prints `Hello, -u!`.
6. `scripts/greet.test.sh` keeps its three existing cases and adds cases for `-u` with no name, `-u` with a name, `-u` with a name that has a space, `--`, and an unknown option's exit status.
7. `sh scripts/greet.test.sh` exits 0 on the correct implementation, and non-zero when the `-u` handling or the unknown-option handling is broken.
8. Both files stay POSIX sh and executable, use only sh builtins and coreutils, and have English-only comments.

## Autonomous approval basis

The approval mode is `autonomous` (`gc.var.brainstorming_approval_mode` on gct-j4l). The target bead names the flag (`-u`), its effect (the greeting in upper case) and the files to change. The remaining gaps are each settled with a conservative, conventional default that does not contradict the bead:

- Scope of upper-casing: the whole greeting line, which is the literal reading of "the greeting".
- Option parsing: POSIX `getopts`, so options come before the name and `--` is supported.
- Unknown option: a usage line on stderr and exit 2.
- Upper-casing tool: `tr` from coreutils, which is already in the base image next to `dirname`.

No human answer is required.

## Unresolved questions

- None that block this design.
- Already-known follow-up outside this scope: CI does not run `scripts/greet.test.sh`. This was recorded by the earlier greet-script design and is not repeated here.

## Approval status

Approved autonomously by the approval lane gct-68b (iteration 1). See `design-approval.md`.
