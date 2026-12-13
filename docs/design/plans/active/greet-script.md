---
schema: gc.build.plan.v1
workflow:
  id: gct-jdl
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
    - path: docs/design/specs/greet-script/requirements.md
      hash: sha256:cce146179fcfccc458a78919cbd69b8649901e1cc41e5a6a16d14dba6900aeb3
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009]
    - path: docs/design/specs/greet-script/brainstorming/design.md
      hash: sha256:926973fa43b15f8e8a53fe08dfdea0d377336e8b31954a99d065c425baaf2f5a
    - path: beads/gct-pg9
      hash: bead:gct-pg9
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
---

# greet-script Implementation Plan

Spec: docs/design/specs/greet-script

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `Hello, <name>!`（引数が無いときは`Hello, world!`）を出すPOSIX shのスクリプト`scripts/greet.sh`と、それを確かめる自己完結のPOSIX shのテスト`scripts/greet.test.sh`を足す。

**Architecture:** `greet.sh`は`${1:-world}`で名前を決め、`printf 'Hello, %s!\n'`で出す。`greet.test.sh`は自分の場所から`greet.sh`を見つけ、`sh "$greet" ...`で走らせ、手書きの`assert_eq`で比べて、全部のケースを走らせてから終了コードを決める。

**Tech Stack:** POSIX sh（devcontainerの`/bin/sh`はDebian bookwormのdash）、sh組み込みと`dirname`だけ。テストのフレームワークは使わない。

---

## Summary

- 対象のbead: gct-pg9。workflowの根: gct-jdl（`superpowers-build`）
- 承認済みの要件: `docs/design/specs/greet-script/requirements.md`（REQ-001〜REQ-009）
- 承認済みの設計: `docs/design/specs/greet-script/brainstorming/design.md`（方式A）
- 実装の作業は`### Task 1`の1つだけ。新しく作るファイルは`scripts/greet.sh`と`scripts/greet.test.sh`の2つで、両方ともmode 100755でコミットする
- 1つのplanを1つのPRで出す（City rules 1）

### Coverage

| ID | Status | Task | 確かめ方 |
| --- | --- | --- | --- |
| REQ-001 | covered | Task 1 | Step 3・Step 5・Step 7（shebang・`set -eu`・bashismが無いこと・`dash -n`・mode 100755） |
| REQ-002 | covered | Task 1 | Step 1のケース「no argument greets world」、Step 4 |
| REQ-003 | covered | Task 1 | Step 1のケース`Alice`・`Ada Lovelace`、Step 6の`-n`と`a\nb`の手動確認 |
| REQ-004 | covered | Task 1 | Step 6の`""`と`Alice Bob`の手動確認 |
| REQ-005 | covered | Task 1 | Step 1・Step 5・Step 7（shebang・bashismとフレームワークが無いこと・`dash -n`・mode 100755） |
| REQ-006 | covered | Task 1 | Step 1の3つのケース、Step 4の`ok:`の3行 |
| REQ-007 | covered | Task 1 | Step 2（greet.shが無い時に全ケースがFAILしexit 1）、Step 6のmutation確認 |
| REQ-008 | covered | Task 1 | Step 4でリポジトリの根と`/tmp`の両方から走らせる |
| REQ-009 | covered | Task 1 | Step 5のコメントの確認 |

## Current System

- リポジトリ`gas-city-test`は、Gas CityのPRの流れを試すためのリポジトリで、`README.md`・`e2e/`のMarkdown・`docs/design/`がある
- `scripts/`のディレクトリもシェルのコードもまだ無い
- CI（`.github/workflows/ci.yml`）は`**/*.md`へのmarkdownlint（`markdownlint-cli2@0.24.2`）だけを走らせる。lefthookの設定は無い
- devcontainerの`/bin/sh`はdash（`/bin/sh -> dash`）。shellcheckは入っていない
- ルール`.claude/rules/shared/code-comments.md`: コード中のコメントは英語で書く
- 後のbead gct-6aiが、`greet.sh`に`-u`（大文字にする）を足し、`greet.test.sh`を広げる

## Proposed Implementation

### ファイルの構成

| ファイル | 役目 |
| --- | --- |
| `scripts/greet.sh`（新規） | あいさつを1行出す。gct-6aiのオプション解析は`set -eu`と`name=...`の間に入れられる |
| `scripts/greet.test.sh`（新規） | `greet.sh`の自己完結のテスト。`assert_eq`と`check_greet`の2つの関数、ケースごとの呼び出し、失敗の数、最後の終了コード。gct-6aiは`check_greet`の行を足すだけで広げられる |

### Build lifecycleとの対応（実装のタスクではない）

prepare・requirements・plan・plan-review・decompose・implement・review・finalize・publishの各段はformula `superpowers-build`が走らせるので、`### Task N`にはしない。下の表は対応を示すだけである。

| 段 | 扱い |
| --- | --- |
| requirements・design | 済み（REQ-001〜REQ-009、承認済み） |
| plan | このファイル |
| plan-review・decompose | このplanの`### Task 1`だけを実装のbeadにする |
| implement | `### Task 1`の手順を実行する |
| review・finalize・publish | formulaの後の段が行う。ブランチとPRは`git-spice-workflow` skillに従う |

### Task 1: `scripts/greet.sh`と`scripts/greet.test.sh`を足す

**Files:**

- Create: `scripts/greet.test.sh`
- Create: `scripts/greet.sh`
- Test: `scripts/greet.test.sh`

**Behavior / Acceptance criteria:** REQ-001〜REQ-009のすべて（上のCoverageの表）。

**Dependencies:** 無し。

- [ ] **Step 1: 失敗するテストを書く**

`scripts/greet.test.sh`を次の内容で作る（中身をそのまま使う）。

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

check_greet 'no argument greets world' 'Hello, world!'
check_greet 'one argument greets that name' 'Hello, Alice!' Alice
check_greet 'name with a space is kept intact' 'Hello, Ada Lovelace!' 'Ada Lovelace'

if [ "$failures" -gt 0 ]; then
  printf '%s test case(s) failed\n' "$failures" >&2
  exit 1
fi
printf 'all test cases passed\n'
```

注意:

- `local`は使わない（bashism）。関数の中の変数はグローバルで良い
- `actual=$(...)`の直後の`$?`は、コマンド置換の中のコマンドの終了コードになる（POSIX）
- コマンド置換は末尾の改行を落とすので、「改行が1つ」はStep 6の`od -c`で確かめる

- [ ] **Step 2: テストを走らせて失敗を確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected: `greet.sh`がまだ無いので、3つのケースすべてで`FAIL: <description>: greet.sh exited with status 2`がstderrに出て（dashの`cannot open ... No such file`も出る）、最後に`3 test case(s) failed`、`exit=1`。3つとも出ることで、`set -e`で途中で止まらずに全ケースを走らせること（REQ-007）も確かめられる。

- [ ] **Step 3: 最小の実装を書く**

`scripts/greet.sh`を次の内容で作る。

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when none is given.
set -eu

name=${1:-world}
printf 'Hello, %s!\n' "$name"
```

- `echo`は使わない。`-n`で始まる名前やバックスラッシュを文字どおりに出すため
- `${1:-world}`なので、空の引数`""`も`world`になる。2つ目からの引数は使わない

- [ ] **Step 4: テストを走らせて通ることを確かめる**

Run（リポジトリの根から）: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected:

```text
ok: no argument greets world
ok: one argument greets that name
ok: name with a space is kept intact
all test cases passed
exit=0
```

Run（別のディレクトリから。REQ-008）: `(cd /tmp && sh "$OLDPWD/scripts/greet.test.sh"); echo "exit=$?"`

Expected: 上と同じ4行と`exit=0`。

- [ ] **Step 5: 実行の許可・構文・コメントを確かめる**

Run:

```sh
chmod 755 scripts/greet.sh scripts/greet.test.sh
head -n 1 scripts/greet.sh scripts/greet.test.sh
dash -n scripts/greet.sh && dash -n scripts/greet.test.sh && echo syntax-ok
grep -nE '\[\[|local |\$'"'"'|echo -e|declare|function ' scripts/greet.sh scripts/greet.test.sh || echo no-bashisms
grep -nE 'bats|shunit' scripts/greet.test.sh || echo no-framework
grep -n '#' scripts/greet.sh scripts/greet.test.sh
```

Expected: 両方の1行目が`#!/bin/sh`、`syntax-ok`、`no-bashisms`、`no-framework`。最後の`grep`で出るコメントがすべて英語であること（REQ-009）を目で確かめる。shellcheckが入っていれば`shellcheck scripts/greet.sh scripts/greet.test.sh`も走らせてよいが、必須ではない。

- [ ] **Step 6: 境目のケースとmutationを手で確かめる**

Run:

```sh
sh scripts/greet.sh | od -c
sh scripts/greet.sh "" ; echo "exit=$?"
sh scripts/greet.sh Alice Bob ; echo "exit=$?"
sh scripts/greet.sh -n ; echo "exit=$?"
sh scripts/greet.sh 'a\nb' ; echo "exit=$?"
```

Expected:

- `od -c`: `H e l l o , w o r l d ! \n`（改行が1つだけ）
- `""` → `Hello, world!`、`exit=0`（REQ-004）
- `Alice Bob` → `Hello, Alice!`、`exit=0`（REQ-004）
- `-n` → `Hello, -n!`、`exit=0`（REQ-003）
- `'a\nb'` → `Hello, a\nb!`（バックスラッシュがそのまま）、`exit=0`（REQ-003）

Mutation（REQ-007）:

```sh
sed -i 's/Hello/Hi/' scripts/greet.sh
sh scripts/greet.test.sh; echo "exit=$?"
git checkout -- scripts/greet.sh 2>/dev/null || sed -i 's/Hi,/Hello,/' scripts/greet.sh
sh scripts/greet.test.sh; echo "exit=$?"
```

Expected: 1回目は`FAIL: ...: expected 'Hello, world!', got 'Hi, world!'`などの3行と`3 test case(s) failed`がstderrに出て`exit=1`。元に戻した後の2回目は`exit=0`。`greet.sh`がまだコミットされていなければ`git checkout`は失敗するので、`sed`で戻る。戻した後に`grep -c Hello scripts/greet.sh`が`1`であることも確かめる。

Step 6の結果は、implementation summaryに書く（requirementsのTesting expectations）。

- [ ] **Step 7: コミットする**

`git-spice-workflow` skillに従ってコミットする（ブランチ・PRもこのskillに従う。1つのplanを1つのPRにする）。

```sh
git add scripts/greet.sh scripts/greet.test.sh
git ls-files -s scripts/greet.sh scripts/greet.test.sh
git-spice commit create -m "feat: add greet.sh with a POSIX sh test"
```

Expected: `git ls-files -s`が両方のファイルで`100755`を示す。`100644`なら`git update-index --chmod=+x scripts/greet.sh scripts/greet.test.sh`で直してからコミットする。

## Non-Goals

- `-u`（大文字にする）オプション。gct-6aiが扱う。このplanでは、そのオプション解析を`set -eu`と`name=...`の間に入れられる形にするだけにする
- `scripts/greet.test.sh`をCIやlefthookで走らせること。City rules 2に従い、実装者はmayorへ「gct rigの`tech-debt-tracker` skillで記録する」提案のメールを1通送り、このPRには入れない（ルール`lefthook-ci-placement.md`では、CIの`checks`ジョブに入れるのが筋）
- 複数の名前・多言語化・stdinからの名前の読み込み
- テストのフレームワーク（bats・shunit2）とgolden fileのテスト（設計の方式B・C）
- shellcheckを必須のチェックにすること

## Verification

- 自動のテスト: `sh scripts/greet.test.sh`がexit 0で、`ok:`の行が3つ出る。PRを出す前に通っていること
- 別のディレクトリから: `(cd /tmp && sh "$OLDPWD/scripts/greet.test.sh")`も同じ結果
- 構文: `dash -n scripts/greet.sh`と`dash -n scripts/greet.test.sh`が通る
- 実行の許可: `git ls-files -s scripts/greet.sh scripts/greet.test.sh`が両方`100755`
- 手動の確認（結果をimplementation summaryに書く）: Step 6の境目のケースとmutation
- Markdown: `npx --yes markdownlint-cli2@0.24.2 "**/*.md"`が通る（CIと同じ）

## Decision Log

- 2026-12-13: 実装のタスクは`### Task 1`の1つにした。2つのファイルは小さく、テストと実装を一緒に足さないと意味のある単位にならないため。build lifecycleの段はタスクにせず、表で対応だけを示した
- 2026-12-13: テストに`check_greet`の関数を足した。`greet.sh`を走らせ、終了コードを見て、`assert_eq`で比べる処理を、ケースごとに繰り返さないため。gct-6aiは`check_greet`の行を足すだけで`-u`のケースを広げられる
- 2026-12-13: TDDの順に、テストを先に書き、`greet.sh`が無い状態で全ケースがFAILしexit 1になることを確かめる手順にした。これでREQ-007の「全ケースを走らせてから決める」も同時に確かめられる
- 2026-12-13: bashismの確かめは、shellcheckが入っていないので、`dash -n`と`grep`とレビューで行う
- 2026-12-13: このplanに`Post-merge Checks`の節は作らない。mainへのマージ後でないと確かめられない項目が無いため
- 2026-12-13: 計画のコードは、書く前に一時ディレクトリで実際に走らせ、Step 2・Step 4・Step 6の期待どおりの出力になることを確かめた
