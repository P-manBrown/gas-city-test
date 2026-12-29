---
schema: gc.build.plan.v1
workflow:
  id: gct-7pd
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
      hash: sha256:1bcc10a86a481965921cf71aa3edb009422ffbf9048316d244fa01768c9cd3cc
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009]
    - path: docs/design/specs/greet-script/brainstorming/design-candidate.md
      hash: sha256:464bf4afde07a5f985ce290e6d43a6ce3f906fdaf8958a04f5cd04e668c4b581
    - path: beads/gct-490
      hash: bead:gct-490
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

**Goal:** `Hello, <name>!`（引数が無い・空なら`Hello, world!`）を出すPOSIX shの`scripts/greet.sh`と、その2つのケースを確かめるPOSIX shの`scripts/greet.test.sh`を足す。

**Architecture:** `greet.sh`は「名前を決める→`printf`で出す」だけの直線的なスクリプトにする。`greet.test.sh`は自分の場所から`greet.sh`を探し、`assert_output`という小さな関数でケースごとに出力を比べ、失敗の数で終了ステータスを決める。テストのフレームワークは使わない（設計の案A）。

**Tech Stack:** POSIX sh（dev containerの`/bin/sh`はdash）、`printf`・`dirname`・`cd`・`pwd`などのPOSIXの標準の道具だけ。

---

## Summary

bead gct-490の依頼を、承認済みの要件（`docs/design/specs/greet-script/requirements.md`のREQ-001〜REQ-009）どおりに実装する計画。実装の作業は`### Task 1`の1つだけで、新しいファイル`scripts/greet.sh`と`scripts/greet.test.sh`を作る。テスト駆動で進める（テストを先に書き、`greet.sh`が無い状態で失敗するのを見てから実装する）。

このformula（superpowers-build）の流れ（prepare・requirements・plan・plan-review・decompose・implement・summarize-implementation・review・finalize・publish）は、formula自身が段として進める。この計画はその中のplanの段の成果物で、実装の作業として分解されるのは`### Task 1`だけ。ブランチの作成・push・PRの作成は後の段（publish）が行い、この計画の作業には含めない。

### 要件と作業の対応

| ID | Status | Task | 確かめ方 |
|----|--------|------|----------|
| REQ-001 | covered | Task 1 | Step 5・Step 9（`test -x`、1行目、POSIX shの書き方） |
| REQ-002 | covered | Task 1 | Step 6（引数無し・空の引数） |
| REQ-003 | covered | Task 1 | Step 6（`Alice`、`100%`、`a\b`） |
| REQ-004 | covered | Task 1 | Step 6（余分な引数、stderrが空、終了ステータス0） |
| REQ-005 | covered | Task 1 | Step 1・Step 9（`test -x`、1行目、フレームワーク無し） |
| REQ-006 | covered | Task 1 | Step 7（リポジトリの根と`/tmp`から実行） |
| REQ-007 | covered | Task 1 | Step 2・Step 8（PASS/FAILの行の形と出力先） |
| REQ-008 | covered | Task 1 | Step 4・Step 8（2ケース、まとめの行、終了ステータス0/1） |
| REQ-009 | covered | Task 1 | Step 9（英語のコメント、依存・CI・オプション解析を足さない、markdownlint） |

## Current System

- リポジトリ`gct`はGas CityのPRの流れを試すための小さなリポジトリ。中身は`README.md`、`docs/`、`e2e/`、`.github/`、`.devcontainer/`などで、`scripts/`のディレクトリはまだ無い。
- dev containerはDebian bookwormのNodeのイメージ。`/bin/sh`は`dash`へのシンボリックリンク。bats・shunit2・shellcheckは入っていない。
- CI（`.github/workflows/ci.yml`）はPRで`**/*.md`に`markdownlint-cli2`を走らせるだけで、シェルのテストのジョブは無い。markdownlintの設定は`.markdownlint-cli2.jsonc`。
- プロジェクトの規則: コードのコメントは英語で書く（`.claude/rules/shared/code-comments.md`）。planの中身は日本語で書く（`.claude/rules/shared/plans-maintenance.md`）。
- 後続の作業gct-p3xが、同じ2つのファイルに`-u`（大文字）のオプションとそのテストを足す予定。

## Proposed Implementation

作るファイル:

| ファイル | 役目 |
|----------|------|
| `scripts/greet.sh` | 第1引数（無い・空なら`world`）への挨拶を標準出力に1行出す。モード755 |
| `scripts/greet.test.sh` | `greet.sh`の出力を2ケースで確かめ、失敗があれば1で終わる。モード755 |

変更するファイル・消すファイルは無い。

### Task 1: scripts/greet.sh とその POSIX sh テストを足す

**Files:**

- Create: `scripts/greet.test.sh`
- Create: `scripts/greet.sh`
- Test: `scripts/greet.test.sh`

**受け入れ基準:** 上の「要件と作業の対応」の表の全てのIDについて、表の「確かめ方」の欄のStepが期待どおりの結果になること。

- [ ] **Step 1: 失敗するテストを先に書く**

`scripts/greet.test.sh`を次の内容で作り、モードを755にする。

```sh
#!/bin/sh
# Tests for greet.sh. Works from any working directory:
#   sh scripts/greet.test.sh
# Exits 1 if any case fails, 0 otherwise.

# Locate greet.sh relative to this file, not the caller's directory.
script_dir=$(cd "$(dirname "$0")" && pwd)
failures=0

# assert_output <expected> [args...]
# Run greet.sh with the given args and compare its stdout with <expected>.
# Prints PASS to stdout on a match; prints FAIL to stderr and counts the
# failure on a mismatch.
assert_output() {
  expected=$1
  shift
  if [ "$#" -eq 0 ]; then
    description='no argument'
  else
    description="args: $*"
  fi
  actual=$(sh "$script_dir/greet.sh" "$@")
  if [ "$actual" = "$expected" ]; then
    printf 'PASS: %s\n' "$description"
  else
    printf "FAIL: %s: expected '%s', got '%s'\n" \
      "$description" "$expected" "$actual" >&2
    failures=$((failures + 1))
  fi
}

assert_output 'Hello, world!'
assert_output 'Hello, Alice!' Alice

if [ "$failures" -ne 0 ]; then
  printf '%s case(s) failed\n' "$failures" >&2
  exit 1
fi
printf 'All cases passed\n'
exit 0
```

```bash
mkdir -p scripts
# (write the file above to scripts/greet.test.sh)
chmod 755 scripts/greet.test.sh
```

- [ ] **Step 2: テストが失敗するのを確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected: `greet.sh`がまだ無いので、`sh`の「開けない」というエラーと、次の2行がstderrに出て、`exit=1`になる。

```text
FAIL: no argument: expected 'Hello, world!', got ''
FAIL: args: Alice: expected 'Hello, Alice!', got ''
2 case(s) failed
```

- [ ] **Step 3: 最小の実装を書く**

`scripts/greet.sh`を次の内容で作り、モードを755にする。

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when the first
# argument is missing or empty. Arguments after the first are ignored.

name=${1:-world}

# Use printf with a fixed format so "%" and "\" in the name print literally.
printf 'Hello, %s!\n' "$name"
```

```bash
chmod 755 scripts/greet.sh
```

- [ ] **Step 4: テストが通るのを確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected（stdout）、stderrは空:

```text
PASS: no argument
PASS: args: Alice
All cases passed
exit=0
```

- [ ] **Step 5: 実行の権限と1行目を確かめる**

Run: `test -x scripts/greet.sh && test -x scripts/greet.test.sh && echo ok; head -n 1 scripts/greet.sh scripts/greet.test.sh`

Expected: `ok`と、両方のファイルの1行目が`#!/bin/sh`。

- [ ] **Step 6: 要件の例を手で確かめる**

Run:

```bash
[ "$(sh scripts/greet.sh)" = 'Hello, world!' ] && echo ok-default
[ "$(sh scripts/greet.sh '')" = 'Hello, world!' ] && echo ok-empty
[ "$(sh scripts/greet.sh Alice)" = 'Hello, Alice!' ] && echo ok-alice
[ "$(sh scripts/greet.sh '100%')" = 'Hello, 100%!' ] && echo ok-percent
[ "$(sh scripts/greet.sh 'a\b')" = 'Hello, a\b!' ] && echo ok-backslash
sh scripts/greet.sh Bob Carol 2>/tmp/greet-err.txt; echo "exit=$?"; test -s /tmp/greet-err.txt || echo stderr-empty
sh scripts/greet.sh | od -c | head -n 2
rm -f /tmp/greet-err.txt
```

Expected: `ok-default`・`ok-empty`・`ok-alice`・`ok-percent`・`ok-backslash`が出る。`Bob Carol`では`Hello, Bob!`・`exit=0`・`stderr-empty`が出る。`od -c`の出力は`Hello, world!`の後に`\n`が1つだけで終わる（REQ-002の「ちょうど1行」）。

- [ ] **Step 7: 別のディレクトリから実行しても同じ結果になるのを確かめる**

Run: `repo=$(pwd); (cd /tmp && sh "$repo/scripts/greet.test.sh"; echo "exit=$?")`

Expected: Step 4と同じ3行と`exit=0`。

- [ ] **Step 8: 壊れた実装でテストが失敗するのを確かめ、元に戻す**

Run:

```bash
cp scripts/greet.sh /tmp/greet.sh.orig
sed -i 's/Hello/Hi/' scripts/greet.sh
sh scripts/greet.test.sh; echo "exit=$?"
cp /tmp/greet.sh.orig scripts/greet.sh
rm -f /tmp/greet.sh.orig
sh scripts/greet.test.sh; echo "exit=$?"
```

Expected: 壊した状態では、stderrに次の行が出て`exit=1`。戻した後はStep 4と同じ出力と`exit=0`。

```text
FAIL: no argument: expected 'Hello, world!', got 'Hi, world!'
FAIL: args: Alice: expected 'Hello, Alice!', got 'Hi, Alice!'
2 case(s) failed
```

さらに`git diff --stat`と`ls -l scripts/greet.sh`で、`greet.sh`がStep 3の内容とモード755に戻っていることを確かめる。

- [ ] **Step 9: 書き方と変更の範囲を確かめる**

Run:

```bash
grep -nE '\[\[|local |function |declare |echo ' scripts/greet.sh scripts/greet.test.sh || echo no-bashisms
git status --short
```

Expected: `no-bashisms`。`git status --short`に出るのは`scripts/greet.sh`と`scripts/greet.test.sh`だけ（planの段で作った`docs/`の成果物を除く）。`.github/workflows/`、`.devcontainer*`、パッケージの管理ファイルは変わっていない。両方のファイルを読み、コメントが英語で、`getopts`などのオプション解析が無いことを確かめる。shellcheckがその場にあれば`shellcheck -s sh scripts/greet.sh scripts/greet.test.sh`を走らせ、警告が無いことを確かめる（必須の依存にはしない）。Markdownを足した・変えた場合は、`npx markdownlint-cli2`でその`.md`ファイルを確かめる。

- [ ] **Step 10: コミットする**

プロジェクトの`git-spice-workflow` skillに従い、2つのファイルを1つのコミットにする（関数`assert_output`はそれを使うテストのケースと同じコミットに入る）。コミットメッセージは英語で、bodyを付ける。

```bash
git add scripts/greet.sh scripts/greet.test.sh
git-spice commit create -m "feat: add greet script with POSIX sh test" -m "Add scripts/greet.sh, which prints Hello, <name>! for its first argument or Hello, world! when it is missing or empty, and scripts/greet.test.sh, which checks both cases without a test framework. Requested by gct-490; gct-p3x will extend both files with a -u option."
```

Expected: コミットができ、`git show --stat HEAD`に2つのファイルがモード`100755`で出る。

## Non-Goals

- オプション解析（`-u`の大文字のオプションを含む）。gct-p3xが行う。
- `scripts/greet.test.sh`を走らせるCIのジョブ。CIはmarkdownlintだけのまま。
- 2つ以上の名前への挨拶。第1引数より後は無視し、エラーにはしない。
- 挨拶の文言の多言語化・設定化。
- シェルのテストのフレームワーク（bats-core・shunit2）の導入、shellcheckを必須の依存にすること。
- 必須の2ケースより多いテストのケース（空の引数・`%`・余分な引数はStep 6で手で確かめるだけにする）。

## Verification

実装の後、次の全てが成り立つことを確かめる。

- `sh scripts/greet.test.sh`がリポジトリの根から実行しても、`/tmp`から絶対パスで実行しても、`PASS:`の2行とまとめの行を出して0で終わる（REQ-006・REQ-008）。
- `greet.sh`をわざと壊すと、`greet.test.sh`がstderrに`FAIL: ...: expected '...', got '...'`の行を出して1で終わる（REQ-007・REQ-008）。Task 1のStep 8で確かめ、元に戻す。
- 要件のExample Mappingの各行（引数無し、空の引数、`Alice`、`100%`、`Bob Carol`）がTask 1のStep 6の期待どおりになる（REQ-002〜REQ-004）。
- 両方のファイルがモード755で、1行目が`#!/bin/sh`で、POSIX shの書き方だけを使う（REQ-001・REQ-005）。
- コメントが英語で、依存・CIのジョブ・オプション解析を足していない。足した・変えたMarkdownがmarkdownlintを通る（REQ-009）。

mainへのマージの後でないと確かめられない項目は無いので、`Post-merge Checks`の節は作らない。

## Decision Log

- 実装の作業は`### Task 1`の1つにした。理由: 変更は2つの小さなシェルのファイルで、テストと実装を1つのTDDの流れで作るのが自然で、分けると片方だけではテストが通らない。planの段のbeadの説明には「build fixtureでは`slugger.py`/`slugify()`の1つの作業」とあるが、承認済みの要件（gct-490、REQ-001〜REQ-009）が対象にしているのは`scripts/greet.sh`なので、要件に従い`greet.sh`の作業を1つ書いた。`slugger.py`はこのリポジトリに無く、要件にも出てこない。
- `assert_output <expected> [args...]`の`<description>`は、引数から作る（引数が無ければ`no argument`、あれば`args: <引数をスペースでつないだもの>`）。理由: REQ-007は関数の引数の形を`<expected> [args...]`に決めていて、説明を渡す引数が無い。引数から作れば、gct-p3xが`assert_output 'HELLO, ALICE!' -u Alice`のように1行足すだけでケースを増やせる（TS-2）。
- まとめの行は、成功のときstdoutに`All cases passed`、失敗のときstderrに`<数> case(s) failed`を出す。理由: REQ-008は「まとめの行で終わる」とだけ決めている。PASS/FAILの行の出力先（REQ-007）に合わせ、失敗の情報はstderrにまとめた。
- `assert_output`の中の変数は`local`を使わずグローバルにする。理由: `local`はPOSIX shに無い（要件のRisks）。テストは小さく、変数の名前がぶつかるおそれは無い。
- テストは`$(...)`で出力を取るので、末尾の改行の数はテストでは区別できない。「ちょうど1行」（REQ-002・REQ-003）はTask 1のStep 6の`od -c`で手で確かめる。理由: テストで改行まで比べると、必須の2ケースのための小さな関数が込み入る。
- 壊れた実装での確認（Step 8）は、コミットの前に`/tmp`へ写しを取って行い、`cp`で戻す。理由: まだコミットしていないので`git checkout`では戻せない。`cp`は既存のファイルに上書きするのでモード755が保たれる。
- コミットのtypeは`feat`にした。理由: 開発者が使える新しいコマンドを足す変更で、`git-spice-workflow` skillの基準ではエンドユーザーが触れる機能が増える変更にあたる。
