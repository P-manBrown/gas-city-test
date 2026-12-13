---
schema: gc.build.plan.v1
workflow:
  id: gct-j4l
  formula: superpowers-build
methodology:
  pack: superpowers
  name: superpowers-writing-plans
producer:
  formula: superpowers-build
  stage: plan
  attempt: 1
status: approved
trace:
  upstream:
    - path: docs/design/specs/greet-uppercase-option/requirements.md
      hash: sha256:762b6135834cbc30b34b66952111ca435fdc715d19d7a11518ff4e7875514999
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009, REQ-010]
    - path: docs/design/specs/greet-uppercase-option/brainstorming/design-candidate.md
      hash: sha256:d8a9c701b0c1eaca3911758a94132adec1e9c42305e6da47645415df50b7524a
    - path: docs/design/specs/greet-uppercase-option/brainstorming/design-approval.md
      hash: sha256:1ed3869f924a38d0a52880573ce4e4135be0ee6898782c01eaf77c51b8f57a12
    - path: beads/gct-6ai
      hash: bead:gct-6ai
  coverage:
    - id: REQ-001
      status: covered
    - id: REQ-002
      status: covered
    - id: REQ-003
      status: covered
    - id: REQ-004
      status: covered
    - id: REQ-005
      status: covered
    - id: REQ-006
      status: covered
    - id: REQ-007
      status: covered
    - id: REQ-008
      status: covered
    - id: REQ-009
      status: covered
    - id: REQ-010
      status: covered
---

# greet-uppercase-option Implementation Plan

Spec: docs/design/specs/greet-uppercase-option

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `scripts/greet.sh`に、あいさつの行をまるごと大文字で出す`-u`オプションを足し、`scripts/greet.test.sh`にそのケースを足す。

**Architecture:** `greet.sh`はPOSIXの`getopts u`でオプションを読み、`shift $((OPTIND - 1))`の後でこれまでどおり名前を決める。あいさつの行を1回だけ作り、`-u`があれば`tr '[:lower:]' '[:upper:]'`に通す（設計の方式A）。知らないオプションはstderrにusageの行を出してexit 2にする。`greet.test.sh`には`check_greet`の4ケースと、終了コードだけを比べる`check_status`の関数とそのケース1つを足す。

**Tech Stack:** POSIX sh（devcontainerの`/bin/sh`はDebian bookwormのdash）、sh組み込みと`tr`・`dirname`だけ。テストのフレームワークは使わない。

---

## Summary

- 対象のbead: gct-6ai。workflowの根: gct-j4l（`superpowers-build`）
- 承認済みの要件: `docs/design/specs/greet-uppercase-option/requirements.md`（REQ-001〜REQ-010）
- 承認済みの設計: `docs/design/specs/greet-uppercase-option/brainstorming/design-candidate.md`（方式A。gct-68bがautonomousで承認）
- 土台のブランチ: `feat/greet-script`（`scripts/greet.sh`と`scripts/greet.test.sh`がある。まだmainにマージされていない）
- 実装の作業は`### Task 1`の1つだけ。変えるファイルは既存の`scripts/greet.sh`と`scripts/greet.test.sh`の2つで、新しいファイルは作らない
- 1つのplanを1つのPRで出し、まだマージされていない`feat/greet-script`の上に積む（City rules 1）

### Coverage

| ID | Status | Task | 確かめ方 |
| --- | --- | --- | --- |
| REQ-001 | covered | Task 1 | Step 3の`getopts u`と`shift`、Step 6の`-uu Alice`・`-u -u Alice`・`Alice -u`の手動確認、Step 4の`--`のケース |
| REQ-002 | covered | Task 1 | Step 1の`-u`の3ケース、Step 4、Step 6の`-u ''`と`od -c` |
| REQ-003 | covered | Task 1 | Step 1で既存の3ケースを残し、Step 2とStep 4でそれらが`ok:`のままであること |
| REQ-004 | covered | Task 1 | Step 1の`check_status`のケース、Step 6の`-x`のstdoutとstderrの手動確認 |
| REQ-005 | covered | Task 1 | Step 1のケース「double dash ends the options」、Step 4 |
| REQ-006 | covered | Task 1 | Step 1（既存の部分を変えず4つの`check_greet`を足す）、Step 5の`git diff`の確認 |
| REQ-007 | covered | Task 1 | Step 1の`check_status`の関数とケース、Step 4の`ok:`の行 |
| REQ-008 | covered | Task 1 | Step 4でリポジトリの根と`/tmp`の両方から8つの`ok:`、Step 6の2つのmutation |
| REQ-009 | covered | Task 1 | Step 5（shebang・`set -eu`・bashismが無いこと・`dash -n`・使うコマンド）、Step 7のmode 100755 |
| REQ-010 | covered | Task 1 | Step 5のコメントの確認（英語であること、`greet.sh`の先頭のコメントが`-u`に触れること） |

## Current System

- `feat/greet-script`の`scripts/greet.sh`（6行、mode 100755）は、`set -eu`、`name=${1:-world}`、`printf 'Hello, %s!\n' "$name"`だけで、オプションを読まない。`-`で始まる引数もそのまま名前としてあいさつする
- `feat/greet-script`の`scripts/greet.test.sh`（mode 100755）は`set -u`だけを使い、`assert_eq <description> <expected> <actual>`と`check_greet <description> <expected> [args...]`の2つの関数、3つのケース、失敗の数、最後の終了コード（失敗があればexit 1）を持つ。`check_greet`は`greet.sh`の0でない終了コードを失敗として数えるので、エラーの道筋には使えない
- `check_greet`の関数は35行目の`}`で終わり、ケースは36〜38行目にある
- CI（`.github/workflows/ci.yml`）は`**/*.md`へのmarkdownlint（`markdownlint-cli2@0.24.2`）だけを走らせる。`greet.test.sh`はCIでもlefthookでも走らない
- devcontainerの`/bin/sh`はdash。`tr`と`dirname`はベースイメージのcoreutilsにある。shellcheckは入っていない
- ルール`.claude/rules/shared/code-comments.md`: コード中のコメントは英語で書く

## Proposed Implementation

### ファイルの構成

| ファイル | 役目 |
| --- | --- |
| `scripts/greet.sh`（変更） | `getopts u`でオプションを読み、あいさつを1行出す。`-u`なら行をまるごと`tr`で大文字にする。知らないオプションはusageの行をstderrに出してexit 2 |
| `scripts/greet.test.sh`（変更） | 既存の`assert_eq`・`check_greet`・3ケースはそのまま。`check_status`の関数と、`check_greet`の4ケース・`check_status`の1ケースを足す |

### Build lifecycleとの対応（実装のタスクではない）

prepare・requirements・plan・plan-review・decompose・implement・summarize-implementation・review・finalize・publishの各段はformula `superpowers-build`が走らせるので、`### Task N`にはしない。下の表は対応を示すだけである。

| 段 | 扱い |
| --- | --- |
| requirements・design | 済み（REQ-001〜REQ-010、承認済み） |
| plan | このファイル |
| plan-review・decompose | このplanの`### Task 1`だけを実装のbeadにする |
| implement | `### Task 1`の手順を実行する |
| summarize-implementation | Step 6の手動確認とmutationの結果をimplementation summaryに書く |
| review・finalize・publish | formulaの後の段が行う。ブランチとPRは`git-spice-workflow` skillに従う（City rules 1が優先） |

### Task 1: `scripts/greet.sh`に`-u`オプションを足し、`scripts/greet.test.sh`にケースを足す

**Files:**

- Modify: `scripts/greet.test.sh:35-38`（35行目の`check_greet`の`}`の後に`check_status`を足し、38行目の後に5つのケースを足す）
- Modify: `scripts/greet.sh:1-6`（ファイル全体を書き換える）
- Test: `scripts/greet.test.sh`

**Behavior / Acceptance criteria:** REQ-001〜REQ-010のすべて（上のCoverageの表）。

**Dependencies:** `feat/greet-script`のブランチ（`scripts/greet.sh`と`scripts/greet.test.sh`がある）の上で作業する。

- [ ] **Step 1: 失敗するテストを書く**

`scripts/greet.test.sh`を次の内容にする（中身をそのまま使う。既存の部分は1文字も変えず、`check_status`の関数と最後の5つのケースだけが増える）。

```sh
#!/bin/sh
# Tests for greet.sh. Runs every case, then exits 1 if any case failed.
# Only set -u: set -e would abort on the first failing case before the report.
set -u

script_dir=$(dirname "$0")
greet="$script_dir/greet.sh"
failures=0

# assert_eq <description> <expected> <actual>
assert_eq() {
  if [ "$2" = "$3" ]; then
    printf 'ok: %s\n' "$1"
  else
    printf "FAIL: %s: expected '%s', got '%s'\n" "$1" "$2" "$3" >&2
    failures=$((failures + 1))
  fi
}

# check_greet <description> <expected> [greet.sh arguments...]
# Runs greet.sh with the given arguments; a non-zero exit counts as a failure.
check_greet() {
  description=$1
  expected=$2
  shift 2
  actual=$(sh "$greet" "$@")
  status=$?
  if [ "$status" -ne 0 ]; then
    printf 'FAIL: %s: greet.sh exited with status %s\n' "$description" "$status" >&2
    failures=$((failures + 1))
    return 0
  fi
  assert_eq "$description" "$expected" "$actual"
}

# check_status <description> <expected-status> [greet.sh arguments...]
# Runs greet.sh with stdout and stderr discarded and checks only its exit status.
check_status() {
  description=$1
  expected=$2
  shift 2
  sh "$greet" "$@" >/dev/null 2>&1
  status=$?
  assert_eq "$description" "$expected" "$status"
}

check_greet 'no argument greets world' 'Hello, world!'
check_greet 'one argument greets that name' 'Hello, Alice!' Alice
check_greet 'name with a space is kept intact' 'Hello, Ada Lovelace!' 'Ada Lovelace'
check_greet 'option -u with no name greets WORLD' 'HELLO, WORLD!' -u
check_greet 'option -u upper-cases the whole greeting' 'HELLO, ALICE!' -u Alice
check_greet 'option -u keeps a name with a space intact' 'HELLO, ADA LOVELACE!' -u 'Ada Lovelace'
check_greet 'double dash ends the options' 'Hello, -u!' -- -u
check_status 'unknown option exits with status 2' 2 -x

if [ "$failures" -gt 0 ]; then
  printf '%s test case(s) failed\n' "$failures" >&2
  exit 1
fi
printf 'all test cases passed\n'
```

注意:

- `local`は使わない（bashism）。`description`・`expected`・`status`は`check_greet`と同じくグローバルで良い
- `greet.test.sh`は`set -e`を使わないので、`sh "$greet" "$@" >/dev/null 2>&1`が0でない終了コードで終わっても止まらず、直後の`$?`で終了コードを取れる
- `check_status`はstderrの文言を比べない。`getopts`の診断の文言がシェルごとに違うため（REQ-007）

- [ ] **Step 2: テストを走らせて失敗を確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected（まだ`greet.sh`を変えていないので、既存の3ケースは通り、新しい5ケースが落ちる）:

```text
ok: no argument greets world
ok: one argument greets that name
ok: name with a space is kept intact
FAIL: option -u with no name greets WORLD: expected 'HELLO, WORLD!', got 'Hello, -u!'
FAIL: option -u upper-cases the whole greeting: expected 'HELLO, ALICE!', got 'Hello, -u!'
FAIL: option -u keeps a name with a space intact: expected 'HELLO, ADA LOVELACE!', got 'Hello, -u!'
FAIL: double dash ends the options: expected 'Hello, -u!', got 'Hello, --!'
FAIL: unknown option exits with status 2: expected '2', got '0'
5 test case(s) failed
exit=1
```

`FAIL:`の行と`5 test case(s) failed`はstderrに出る。

- [ ] **Step 3: 最小の実装を書く**

`scripts/greet.sh`を次の内容にする（ファイル全体）。

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when none is given.
# With -u, print the whole greeting in upper case.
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

- 名前はこれまでどおり`printf`の`%s`で文字どおりに出す。`echo`は使わない
- `-u`は行をまるごと`tr`に通すので、`Hello`も名前も大文字になる
- `tr`はパイプの最後のコマンドなので、`tr`が失敗すれば`set -e`でスクリプトも0でない終了コードで終わる
- `getopts`は最初のオプションでない引数か`--`で止まるので、`Alice -u`の`-u`は使わない余分の引数になる（REQ-001。範囲外）

- [ ] **Step 4: テストを走らせて通ることを確かめる**

Run（リポジトリの根から）: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected:

```text
ok: no argument greets world
ok: one argument greets that name
ok: name with a space is kept intact
ok: option -u with no name greets WORLD
ok: option -u upper-cases the whole greeting
ok: option -u keeps a name with a space intact
ok: double dash ends the options
ok: unknown option exits with status 2
all test cases passed
exit=0
```

Run（別のディレクトリから。REQ-008）: `(cd /tmp && sh "$OLDPWD/scripts/greet.test.sh"); echo "exit=$?"`

Expected: 上と同じ9行と`exit=0`。

- [ ] **Step 5: 構文・bashism・コメント・差分を確かめる**

Run:

```sh
head -n 1 scripts/greet.sh scripts/greet.test.sh
grep -n 'set -eu' scripts/greet.sh
dash -n scripts/greet.sh && dash -n scripts/greet.test.sh && echo syntax-ok
grep -nE '\[\[|local |\$'"'"'|echo -e|declare|function ' scripts/greet.sh scripts/greet.test.sh || echo no-bashisms
grep -nE 'bats|shunit|awk|sed ' scripts/greet.sh scripts/greet.test.sh || echo no-extra-tools
grep -n '#' scripts/greet.sh scripts/greet.test.sh
git diff -- scripts/greet.test.sh
```

Expected:

- 両方の1行目が`#!/bin/sh`。`greet.sh`に`set -eu`がある
- `syntax-ok`、`no-bashisms`、`no-extra-tools`
- `grep -n '#'`で出るコメントがすべて英語で、`greet.sh`の先頭のコメントに`With -u, print the whole greeting in upper case.`がある（REQ-010）
- `git diff -- scripts/greet.test.sh`が足した行（`+`）だけを示し、消した行（`-`）が無い（REQ-006）

shellcheckが入っていれば`shellcheck scripts/greet.sh scripts/greet.test.sh`も走らせてよいが、必須ではない。

- [ ] **Step 6: 境目のケースとmutationを手で確かめる**

Run:

```sh
sh scripts/greet.sh -u | od -c
sh scripts/greet.sh -u '' ; echo "exit=$?"
sh scripts/greet.sh -uu Alice ; echo "exit=$?"
sh scripts/greet.sh -u -u Alice ; echo "exit=$?"
sh scripts/greet.sh Alice -u ; echo "exit=$?"
sh scripts/greet.sh -x >/tmp/greet-x.out 2>/tmp/greet-x.err ; echo "exit=$?"
wc -c </tmp/greet-x.out
cat /tmp/greet-x.err
```

Expected:

- `od -c`: `H E L L O , W O R L D ! \n`（改行が1つだけ。REQ-002）
- `-u ''` → `HELLO, WORLD!`、`exit=0`（REQ-002）
- `-uu Alice`と`-u -u Alice` → どちらも`HELLO, ALICE!`、`exit=0`（REQ-001）
- `Alice -u` → `Hello, Alice!`、`exit=0`（REQ-001）
- `-x` → `exit=2`、stdoutは`0`バイト、stderrは`Illegal option -x`（dashの`getopts`の診断）の後に`usage: greet.sh [-u] [name]`（REQ-004）

Mutation（REQ-008）。`greet.sh`は土台のブランチで既にコミットされているので、`git checkout -- scripts/greet.sh`で戻すと古い版に戻ってしまう。必ず控えのコピーから戻す。

```sh
cp scripts/greet.sh /tmp/greet.sh.bak

sed -i "s/ | tr '\[:lower:\]' '\[:upper:\]'//" scripts/greet.sh
grep -n '| tr' scripts/greet.sh || echo tr-removed
sh scripts/greet.test.sh; echo "exit=$?"
cp /tmp/greet.sh.bak scripts/greet.sh

sed -i '/^    \*)$/,/^      ;;$/d' scripts/greet.sh
grep -n 'usage' scripts/greet.sh || echo usage-branch-removed
sh scripts/greet.test.sh; echo "exit=$?"
cp /tmp/greet.sh.bak scripts/greet.sh

cmp scripts/greet.sh /tmp/greet.sh.bak && echo restored
sh scripts/greet.test.sh; echo "exit=$?"
```

Expected:

- `tr`のパイプを消した時: `tr-removed`。`-u`の3ケースが`FAIL: ...: expected 'HELLO, ...', got 'Hello, ...'`になり、`3 test case(s) failed`、`exit=1`
- `*)`の枝を消した時: `usage-branch-removed`。`FAIL: unknown option exits with status 2: expected '2', got '0'`、`1 test case(s) failed`、`exit=1`
- 戻した後: `restored`、8つの`ok:`、`exit=0`

Step 6の結果は、implementation summaryに書く（requirementsのTesting expectations）。

- [ ] **Step 7: コミットする**

`git-spice-workflow` skillに従ってコミットする。ブランチは`feat/greet-script`の上に積み、このplanの作業を1つのPRにする（City rules 1）。

```sh
git add scripts/greet.sh scripts/greet.test.sh
git ls-files -s scripts/greet.sh scripts/greet.test.sh
git-spice commit create -m "feat: add -u option to greet.sh"
```

Expected: `git ls-files -s`が両方のファイルで`100755`を示す（REQ-009）。`100644`なら`git update-index --chmod=+x scripts/greet.sh scripts/greet.test.sh`で直してからコミットする。

## Non-Goals

- 長いオプション（`--upper`）と、ほかの新しいオプション（`-h`・`-l`など）
- 名前の後のオプション（`greet.sh Alice -u`）。`getopts`は最初のオプションでない引数で止まる
- `--`を付けずに、`-`で始まる名前をこれまでどおりあいさつすること。この互換性の変更は承認済みの設計で受け入れている
- どのロケールでもASCIIの外まで大文字にすること。テストはASCIIの名前だけを使う
- `scripts/greet.test.sh`をCIやlefthookで走らせること。前のgreet-scriptの設計で既に別の作業として記録されているので、ここでは繰り返さない
- shellcheckを必須のチェックにすること

## Verification

- 自動のテスト: `sh scripts/greet.test.sh`がexit 0で、`ok:`の行が8つ出る。PRを出す前に通っていること
- 別のディレクトリから: `(cd /tmp && sh "$OLDPWD/scripts/greet.test.sh")`も同じ結果
- 構文: `dash -n scripts/greet.sh`と`dash -n scripts/greet.test.sh`が通る
- 実行の許可: `git ls-files -s scripts/greet.sh scripts/greet.test.sh`が両方`100755`
- 手動の確認（結果をimplementation summaryに書く）: Step 6の境目のケース、`-x`のstdoutとstderr、2つのmutation
- Markdown: `npx --yes markdownlint-cli2@0.24.2 "**/*.md"`が通る（CIと同じ）

## Decision Log

- 2026-12-13: 実装のタスクは`### Task 1`の1つにした。変えるのは小さな2つのファイルで、テストと実装を一緒に変えないと意味のある単位にならないため。build lifecycleの段はタスクにせず、表で対応だけを示した
- 2026-12-13: テストのケースの説明を`option -u ...`・`double dash ...`のように`-`で始めない文にした。説明は`printf`の`%s`で出すので`-`で始まっても動くが、ログで読みやすくするため
- 2026-12-13: `check_status`は`check_greet`と同じ形（`description`・`expected`・`shift 2`）にし、比べるのは`assert_eq`に任せた。失敗の数と`ok:`・`FAIL:`の出し方を1か所にまとめるため
- 2026-12-13: Step 6のmutationの後は、`git checkout`ではなく控えのコピーから戻す手順にした。`greet.sh`は土台のブランチで既にコミットされていて、`git checkout`では変更前の版に戻ってしまうため
- 2026-12-13: このplanに`Post-merge Checks`の節は作らない。mainへのマージ後でないと確かめられない項目が無いため
- 2026-12-13: 計画のコードは、書く前に一時ディレクトリで`feat/greet-script`の2つのファイルから作り、dashで実際に走らせて、Step 2・Step 4・Step 6の期待どおりの出力になることを確かめた
