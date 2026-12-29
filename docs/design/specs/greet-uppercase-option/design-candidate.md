---
kind: design-candidate
target: greet-uppercase-option
source_bead: gct-p3x
workflow_root: gct-32k
brainstorm_bead: gct-g44
iteration: 1
approval_mode: autonomous
approval_status: approved (autonomous, gate gct-2hi, iteration 1)
---

# Design candidate: greet-uppercase-option

## Requested outcome

From bead gct-p3x:

> Builds on the work that adds scripts/greet.sh and scripts/greet.test.sh
> (bead gct-490). Add a -u option to scripts/greet.sh that prints the greeting
> in upper case, and add its cases to the existing POSIX sh test
> scripts/greet.test.sh. Keep the script and test POSIX sh. Fully autonomous:
> no design approval step.

## Brainstorming checklist (Superpowers items 1-5)

| # | Item | State |
|---|------|-------|
| 1 | Project context inspected | Done. See "Project context" below. |
| 2 | Visual questions ahead / Visual Companion | Not offered. The work is a CLI option with text output; no question benefits from visuals. |
| 3 | Clarifying questions, one at a time | None asked. Approval mode is autonomous and gct-p3x says "Fully autonomous: no design approval step". The request and the existing code settle the outcome; the open points were settled with recorded defaults (see "Decisions made autonomously"). |
| 4 | Two or three approaches with tradeoffs and a recommendation | Done. See "Approaches". |
| 5 | Recommended design presented in sections | Done. See "Design". |

## Project context

- The base work (gct-490, workflow gct-7pd) lives on branch `greet-script`
  (commits `64094e2` feat and `1aec19a` docs). It is not merged into `main`
  yet; the workflow root sets `base_branch=greet-script`, so this change
  stacks on it.
- Current `scripts/greet.sh` on `greet-script`:
  - `name=${1:-world}` then `printf 'Hello, %s!\n' "$name"`.
  - No option parsing. Any first argument, including one that starts with
    `-`, is used as the name.
- Current `scripts/greet.test.sh` on `greet-script`:
  - Resolves `script_dir` from its own path and runs
    `sh "$script_dir/greet.sh" "$@"`.
  - Helper `assert_output <expected> [args...]` compares stdout only, prints
    `PASS: <description>` / `FAIL: <description>: expected '...', got '...'`,
    and counts failures.
  - Cases: no argument → `Hello, world!`; `Alice` → `Hello, Alice!`.
- The approved greet-script design and requirements
  (`docs/design/specs/greet-script/`) anticipated this work: TS-1 says a
  `getopts` loop can be added before the name is assigned without
  restructuring; TS-2 says new cases are one `assert_output` call each.
- Environment: Debian bookworm dev container; `/bin/sh` and coreutils
  (`tr`) are present. No shell test framework is installed. CI runs only
  `markdownlint-cli2` on Markdown.
- Project rules: code comments in English
  (`.claude/rules/shared/code-comments.md`); scripts use only tools the
  environment installs (`.claude/rules/shared/scripts-authoring.md`, applied
  in spirit).

## Constraints

- Both files stay POSIX sh (`#!/bin/sh`): no bashisms such as `${var^^}`,
  `[[ ]]`, `local` or arrays.
- Only standard POSIX utilities from the base image (`tr` for case
  conversion).
- Existing behaviour without `-u` is unchanged: `greet.sh` →
  `Hello, world!`, `greet.sh Alice` → `Hello, Alice!`, empty first argument
  → `world`, extra arguments ignored, `%` and `\` printed literally.
- Comments in English. Markdown added passes the repo's markdownlint config.

## Non-goals

- Other options (lower case, custom greeting, `-h`/`--help`, long options).
- Upper-casing non-ASCII letters. `tr` with POSIX character classes is used;
  multibyte behaviour depends on the platform's `tr` and is not specified.
- Accepting options after the name (`greet.sh Alice -u`). POSIX utility
  syntax puts options first; `getopts` stops at the first operand.
- Adding a CI job that runs the shell test.
- Restructuring `greet.test.sh` or adding new helpers beyond what the
  required cases need.

## Approaches

### A. `getopts` loop plus `tr` on the printed line (recommended)

- Parse options with `while getopts u opt`, set a flag, then
  `shift $((OPTIND - 1))` before `name=${1:-world}`.
- When the flag is set, pipe the same `printf` output through
  `tr '[:lower:]' '[:upper:]'`.
- Tradeoffs: standard POSIX option handling (supports `--` to end options,
  rejects unknown options with a usage error, `-uu` works). Matches the
  extension point TS-1 recorded. Cost: a first argument starting with `-`
  is now parsed as an option, so `greet.sh -x` becomes a usage error instead
  of `Hello, -x!`; a name starting with `-` needs `greet.sh -- -x`. That is
  conventional for POSIX utilities and the base request never covered such
  names.

### B. Check only `"$1" = -u` by hand

- `if [ "$1" = -u ]; then upper=true; shift; fi`.
- Tradeoffs: smallest diff and no change for any other input (`-x` still
  greets `-x`). But it does not handle `--`, unknown options or combined
  flags, gives no usage error, and has to be rewritten as soon as a second
  option is added. It also departs from the extension point the previous
  design recorded. Rejected.

### C. Upper-case inside the shell, or only the name

- C1: shell-only case conversion. POSIX sh has no case-conversion expansion
  (`${var^^}` is a bashism, `typeset -u` is ksh). Rejected by the POSIX
  constraint.
- C2: upper-case only the name (`Hello, ALICE!`). Contradicts "prints the
  greeting in upper case". Rejected.

Recommendation: **A**.

## Design

### Section 1: `scripts/greet.sh`

- Header comment updated to describe usage `greet.sh [-u] [name]` and that
  `-u` prints the greeting in upper case.
- Option parsing, before the name is assigned:

  ```sh
  upper=false
  while getopts u opt; do
    case $opt in
      u) upper=true ;;
      *) printf 'usage: greet.sh [-u] [name]\n' >&2; exit 2 ;;
    esac
  done
  shift $((OPTIND - 1))
  ```

- Name assignment unchanged: `name=${1:-world}` (now taken from the first
  operand after options).
- Output:
  - Without `-u`: `printf 'Hello, %s!\n' "$name"` exactly as today.
  - With `-u`: the same `printf` piped through
    `tr '[:lower:]' '[:upper:]'`, so the whole line is upper case, for
    example `HELLO, WORLD!` and `HELLO, ALICE!`. The fixed format string
    still prints `%` and `\` in the name literally.
- Exit status 0 and empty stderr on success, as today.
- Unknown option (for example `-x`): `getopts` writes its own diagnostic to
  stderr, the script adds the usage line to stderr, writes nothing to
  stdout, and exits 2.
- `--` ends options: `greet.sh -- -u` prints `Hello, -u!`.
- Operands after the first are still ignored; an option after the name is
  an ignored operand (`greet.sh Alice -u` → `Hello, Alice!`).

### Section 2: `scripts/greet.test.sh`

- No structural change. The existing `assert_output` helper already passes
  arbitrary args, and its `args: $*` description identifies the new cases.
- Existing cases stay as they are (regression check for the no-`-u` path).
- New cases appended after the existing ones:
  1. `-u` with no name → `HELLO, WORLD!`.
  2. `-u Alice` → `HELLO, ALICE!`.
- Summary and exit status logic unchanged (exit 1 if any case failed, else
  0).

### Section 3: Verification

- `sh scripts/greet.test.sh` exits 0 and prints four `PASS:` lines.
- TDD order: add the two `-u` cases first and see them fail against the
  current script (it prints `Hello, -u!` for `-u`), then implement the
  option.
- Manual checks: `sh scripts/greet.sh -u ''` → `HELLO, WORLD!`;
  `sh scripts/greet.sh -u '100%'` → `HELLO, 100%!`;
  `sh scripts/greet.sh -x` → nothing on stdout, usage line on stderr,
  exit 2; `sh scripts/greet.sh -- -u` → `Hello, -u!`.
- Optional, if installed locally: `shellcheck -s sh` on both files reports
  no issues.

## Decisions made autonomously

These points were not specified by gct-p3x. Each was settled with a
conventional default rather than a human question, because approval mode is
autonomous and none changes the requested `-u` behaviour:

1. The whole greeting line is upper-cased (`HELLO, ALICE!`), not only the
   name, following "prints the greeting in upper case".
2. Options are parsed with `getopts` (approach A), following the extension
   point the greet-script design recorded (TS-1).
3. An unknown option is a usage error: usage line on stderr, nothing on
   stdout, exit 2. This changes the old behaviour for first arguments that
   start with `-`; `--` gives a way to greet such names.
4. Case conversion uses `tr '[:lower:]' '[:upper:]'`. Non-ASCII letters are
   out of scope.
5. Test cases added are the two `-u` cases the request needs (`-u` and
   `-u Alice`). The unknown-option, `--` and empty-name-with-`-u` paths are
   checked manually, because `assert_output` compares stdout only and the
   request does not ask for a new helper.

## Acceptance criteria

- `scripts/greet.sh` and `scripts/greet.test.sh` still start with
  `#!/bin/sh`, keep file mode 755, and use only POSIX sh features.
- `sh scripts/greet.sh` prints `Hello, world!`; `sh scripts/greet.sh Alice`
  prints `Hello, Alice!` (unchanged).
- `sh scripts/greet.sh -u` prints `HELLO, WORLD!` and exits 0 with empty
  stderr.
- `sh scripts/greet.sh -u Alice` prints `HELLO, ALICE!` and exits 0 with
  empty stderr.
- `sh scripts/greet.sh -x` writes nothing to stdout, writes a usage line to
  stderr, and exits 2.
- `sh scripts/greet.sh -- -u` prints `Hello, -u!`.
- `scripts/greet.test.sh` contains the two existing cases plus the `-u` and
  `-u Alice` cases, exits 0 when the script is correct, and exits non-zero
  when any of the four outputs is wrong.
- Comments in both files are in English. No new dependencies or CI jobs.

## Unresolved questions

None that block the design. No human answer is required.

## Approval status

- Status: approved (autonomous) by gate gct-2hi, iteration 1. See
  `docs/design/specs/greet-uppercase-option/brainstorming/design-approval.md`.
- Autonomous approval basis: workflow root gct-32k sets
  `brainstorming_approval_mode=autonomous` and `interaction_mode=autonomous`,
  and gct-p3x says "Fully autonomous: no design approval step". The request,
  the existing `greet-script` code and its recorded extension points fully
  determine the required behaviour; the remaining open points are minor and
  recorded above with conventional defaults.
