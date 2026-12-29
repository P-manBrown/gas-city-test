---
schema: gc.build.plan.v1
workflow:
  id: gct-mju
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
    - path: /private/tmp/gctest-65fd00/rigs/gct/docs/design/specs/greet-script/requirements.md
      hash: sha256:5de7c0d1a28a3bf14c7b0c1ede4d20f84a4f91d5e46cc6533cd9fa1267c0e35b
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009]
    - path: /private/tmp/gctest-65fd00/rigs/gct/docs/design/specs/greet-script/brainstorming/design-candidate.md
      hash: sha256:a307ad2a6fad3275829b496c9d9b6dcda6e3285beaa7c454e2ee21c9f8157750
    - path: beads/gct-q3b
      hash: bead:gct-q3b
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

# greet-script 実装計画

Spec: docs/design/specs/greet-script

> **実装する人へ:** この計画は Gas City の superpowers-build の流れの中で実装される。`### Task N` の節だけが実装のビードになる。各ステップはチェックボックス（`- [ ]`）で進み具合を記録する。

**Goal:** POSIX shの`scripts/greet.sh`（挨拶を出す本体）と、その振る舞いを確かめるPOSIX shの`scripts/greet.test.sh`を足す。

**Architecture:** 案A（小さな本体と、外から呼ぶテスト）。本体は`${1-world}`で名前を決めて`printf`で1行を出す。テストは本体を別のプロセスとして直に実行し、標準出力と終了コードを期待と比べる関数`check`を、場合ごとに1行ずつ呼ぶ。

**Tech Stack:** POSIX sh（`/bin/sh`はdash）。外のテストの道具は使わない。

## Summary

gct-q3bの求め（`docs/design/specs/greet-script/requirements.md`、REQ-001〜REQ-009、承認済み）を、1つの実装タスク（Task 1）で満たす。Task 1はテストを先に書き（TDD）、本体を足し、2つのファイルに実行権を付けて1つのコミットにする。コードとして足すファイルは`scripts/greet.sh`と`scripts/greet.test.sh`の2つだけ。

このビルドの流れ（prepare・requirements・plan・plan-review・decompose・implement・review・finalize・publish）は、superpowers-buildのformulaがすでに段として持つ。この計画はそれらの段を実装タスクにしない。各段とこの計画の対応は次のとおり。

| 段 | この計画との関わり |
| --- | --- |
| requirements | 入力。`docs/design/specs/greet-script/requirements.md` |
| plan | この文書を書く段 |
| plan-review | この文書を確かめ、`status`を`approved`にする |
| decompose | `### Task 1`を1つの実装のビードにする |
| implement | Task 1のステップを行う |
| review・finalize・publish | Task 1のコミットを確かめ、1つのPRにする（1つの計画を1つのPRにする） |

### 網羅

| ID | Status |
| --- | --- |
| REQ-001 | covered |
| REQ-002 | covered |
| REQ-003 | covered |
| REQ-004 | covered |
| REQ-005 | covered |
| REQ-006 | covered |
| REQ-007 | covered |
| REQ-008 | covered |
| REQ-009 | covered |

### 求めとタスクの対応

| 求め | 満たす所 |
| --- | --- |
| REQ-001 | Task 1 Step 3（shebang・`set -eu`）・Step 4（実行権） |
| REQ-002 | Task 1 Step 3（`${1-world}`）、テストの場合「no argument」、Step 6の`od -c` |
| REQ-003 | Task 1 Step 3（`${1-world}`は空の文字列を名前として残し、`$2`以降を見ない）、テストの場合「argument Alice」、Step 6の例 |
| REQ-004 | Task 1 Step 3（`printf 'Hello, %s!\n' "$name"`）、Step 6の`-n`の例 |
| REQ-005 | Task 1 Step 1（`dirname -- "$0"`から道を決め、直に実行）・Step 4（実行権）・Step 5（作業ディレクトリを変えて走らせる） |
| REQ-006 | Task 1 Step 1（`check`関数・失敗を数える・1で終わる）・Step 2（本体が無いとき）・Step 7（出力を変えたとき） |
| REQ-007 | Task 1 Step 5（`dash`で走らせる） |
| REQ-008 | Task 1 Step 1・Step 3（コメントは英語） |
| REQ-009 | Task 1 Step 8（`git status`で足したファイルを確かめる）。`-u`は足さない |

## Current System

- リポジトリに`scripts/`のディレクトリは無い。挨拶のスクリプトもそのテストも無い
- CIはMarkdownのlint（markdownlint-cli2、`.markdownlint-cli2.jsonc`）だけを走らせる。シェルのテストのjobは無く、この計画でも足さない
- `/bin/sh`はdash。bats・shunit2は入っていない
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）
- コミットとPRは`git-spice-workflow` skillに従う（git-spiceを使う・メッセージは英語・Conventional Commits）
- 後の作業gct-dt5（`-u`のオプション）がこの作業の上に積まれる。テストに場合を足すときは`check`の呼び出しを1行足すだけで済む形にする

## Proposed Implementation

### Task 1: scripts/greet.shとscripts/greet.test.shを足す

**Files:**

- Create: `scripts/greet.sh`
- Create: `scripts/greet.test.sh`
- Test: `scripts/greet.test.sh`

**振る舞い:** `./scripts/greet.sh`は`Hello, world!`と改行を、`./scripts/greet.sh Alice`は`Hello, Alice!`と改行を出し、どちらも0で終わる。1つ目の引数が空の文字列でも`Hello, !`を出し、2つ目より後の引数は無視する。`scripts/greet.test.sh`は本体を直に実行して2つの場合（引数なし・`Alice`）を確かめ、すべて合えば0、1つでも合わなければ1で終わる。

**受け入れ基準:** requirements.mdのAcceptance Criteria 1〜9（REQ-001〜REQ-009）。

**依存:** 無い。

- [ ] **Step 1: 失敗するテストを書く**

`scripts/greet.test.sh`を次の内容で作る。

```sh
#!/bin/sh
# Behavior tests for greet.sh. Run from any directory: sh scripts/greet.test.sh
# No set -e: a failing case must be counted, not abort the run.
set -u

script_dir=$(dirname -- "$0")
greet="$script_dir/greet.sh"
failures=0

# check NAME EXPECTED_STDOUT EXPECTED_STATUS [ARGS...]
# Runs greet.sh directly (not via sh) so a missing exec bit or a bad shebang fails.
# $(...) strips trailing newlines, so the newline itself is checked by hand.
check() {
  case_name=$1
  expected_out=$2
  expected_status=$3
  shift 3
  actual_status=0
  actual_out=$("$greet" "$@") || actual_status=$?
  if [ "$actual_out" != "$expected_out" ] || [ "$actual_status" != "$expected_status" ]; then
    printf 'FAIL: %s\n  expected: stdout=%s status=%s\n  actual:   stdout=%s status=%s\n' \
      "$case_name" "$expected_out" "$expected_status" "$actual_out" "$actual_status" >&2
    failures=$((failures + 1))
  fi
}

check "no argument" "Hello, world!" 0
check "argument Alice" "Hello, Alice!" 0 Alice

if [ "$failures" -ne 0 ]; then
  printf '%s case(s) failed\n' "$failures" >&2
  exit 1
fi
printf 'all cases passed\n'
```

- [ ] **Step 2: テストを走らせ、失敗することを確かめる**

Run: `dash scripts/greet.test.sh; echo "exit=$?"`

Expected: `greet.sh`がまだ無いため、2つの場合がどちらも`FAIL`（`status=127`）になり、`2 case(s) failed`と`exit=1`が出る。途中で止まらずに2つの場合を両方数えることも、ここで確かめる（REQ-006）。

- [ ] **Step 3: 本体を書く**

`scripts/greet.sh`を次の内容で作る。

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when no argument is given.
set -eu

# ${1-world} keeps an empty first argument as the name; only a missing one falls back.
name=${1-world}
printf 'Hello, %s!\n' "$name"
```

`echo`は使わない（名前が`-n`で始まる・`\`を含むときにも名前をそのまま出すため。REQ-004）。

- [ ] **Step 4: 実行権を付ける**

Run: `chmod +x scripts/greet.sh scripts/greet.test.sh && ls -l scripts/ && head -n 1 scripts/greet.sh scripts/greet.test.sh`

Expected: 2つのファイルがどちらも`-rwxr-xr-x`で、1行目が`#!/bin/sh`。

- [ ] **Step 5: テストを走らせ、通ることを確かめる**

Run:

```sh
sh scripts/greet.test.sh; echo "exit=$?"
./scripts/greet.test.sh; echo "exit=$?"
dash scripts/greet.test.sh; echo "exit=$?"
(cd scripts && ./greet.test.sh; echo "exit=$?")
(cd / && dash "$OLDPWD/scripts/greet.test.sh"; echo "exit=$?")
```

Expected: 5つとも`all cases passed`と`exit=0`。リポジトリの根・`scripts/`の中・別のディレクトリ（`/`）のどこから走らせても通る（REQ-005・REQ-007）。

- [ ] **Step 6: テストが比べない所を手で確かめる**

Run:

```sh
./scripts/greet.sh | od -c
./scripts/greet.sh Alice | od -c
./scripts/greet.sh Alice Bob
./scripts/greet.sh ''
./scripts/greet.sh -n
```

Expected:

- `od -c`の2つは、それぞれ`H e l l o , w o r l d ! \n`と`H e l l o , A l i c e ! \n`で終わり、末尾の`\n`は1つだけ（AC 2・3）
- `Hello, Alice!`（2つ目は無視）
- `Hello, !`（空の文字列も引数）
- `Hello, -n!`（`printf`のため名前をそのまま出す）

- [ ] **Step 7: 本体の誤りでテストが失敗することを確かめ、戻す**

Run:

```sh
cp scripts/greet.sh /tmp/greet.sh.bak
sed -i 's/Hello, %s/Hi, %s/' scripts/greet.sh
dash scripts/greet.test.sh; echo "exit=$?"
cp /tmp/greet.sh.bak scripts/greet.sh
chmod -x scripts/greet.sh
dash scripts/greet.test.sh; echo "exit=$?"
chmod +x scripts/greet.sh
dash scripts/greet.test.sh; echo "exit=$?"
git diff --stat
```

Expected:

- 出力を変えたとき: 2つの場合が`FAIL`（`actual: stdout=Hi, world!`・`stdout=Hi, Alice!`）になり`exit=1`（AC 6）
- 実行権を外したとき: 2つの場合が`FAIL`（`status=126`）になり`exit=1`（REQ-006）
- 戻した後: `all cases passed`と`exit=0`
- `git diff --stat`は何も出さない（2つのファイルはまだ追跡されていない新しいファイルのため）。`scripts/greet.sh`の中身がStep 3と同じであることを`cat scripts/greet.sh`で確かめる

- [ ] **Step 8: 変更の範囲を確かめてコミットする**

`git-spice-workflow` skillに従い、ブランチが無ければ`git-spice branch create --no-commit`で作ってから、git-spiceでコミットする。

Run:

```sh
git add scripts/greet.sh scripts/greet.test.sh
git status --short
git ls-files -s scripts/
```

Expected: `git status --short`に出るコードのファイルは`scripts/greet.sh`と`scripts/greet.test.sh`の2つだけ（このビルドの設計・計画の文書は除く。REQ-009）。`git ls-files -s scripts/`の2つの行のモードがどちらも`100755`。

```sh
git-spice commit create -m "feat: add POSIX sh greeting script with tests" -m "Add scripts/greet.sh, which prints \"Hello, <name>!\" for its first argument or \"Hello, world!\" when no argument is given, and scripts/greet.test.sh, which runs greet.sh directly and checks both cases by stdout and exit code without external test tools. The -u option is left to a follow-up task."
```

Expected: hookを飛ばさずにコミットが通る（`--no-verify`を使わない）。

## Non-Goals

- `-u`のオプションと大文字の出力（gct-dt5の範囲）
- オプションの解釈（`-h`・`--help`等）、2つ目より後の引数の扱いの工夫
- CIへのシェルのテストのjobの追加、shellcheckの導入
- ARCHITECTURE.md・READMEの更新
- `docs/superpowers/specs/`・`docs/superpowers/plans/`への写し
- 2つのスクリプトのほかのコードのファイルの追加・変更

## Verification

Task 1のステップの中で、次をすべて確かめる。

| 確かめる事 | コマンド | 期待 | AC |
| --- | --- | --- | --- |
| 実行権とshebang | `ls -l scripts/` と `head -n 1 scripts/*.sh` | 2つとも`-rwxr-xr-x`・`#!/bin/sh` | 1・4 |
| テストが根から通る | `sh scripts/greet.test.sh` と `./scripts/greet.test.sh` | 終了コード0 | 4・5 |
| テストが別の作業ディレクトリから通る | `(cd scripts && ./greet.test.sh)` | 終了コード0 | 5 |
| dashで動く | `dash scripts/greet.test.sh` | 終了コード0 | 7 |
| 改行が1つだけ付く | `./scripts/greet.sh \| od -c` と `./scripts/greet.sh Alice \| od -c` | 末尾が`\n`1つ | 2・3 |
| 誤りでテストが失敗する | Step 7（出力を変える・実行権を外す） | 終了コード1、標準エラー出力に場合の名前・期待・実際 | 6 |
| コメントが英語 | `grep -n '#' scripts/greet.sh scripts/greet.test.sh` | コメントに日本語が無い | 8 |
| 範囲 | `git status --short` と `git ls-files -s scripts/` | コードのファイルは2つだけ・モード`100755`・`-u`が無い | 9 |
| Markdownのlint | `npx markdownlint-cli2 docs/design/plans/active/greet-script.md` | エラーが無い（CIと同じ確かめ） | — |

## Decision Log

- 実装タスクは1つ（Task 1）にした。2つのファイルは互いの振る舞いを確かめ合い、別々のコミットにするとテストだけ・本体だけの、確かめられない状態ができるため。TDDの順（テストを先に書いて失敗を見る）はTask 1のステップの中で守る
- テストは`set -e`を付けず`set -u`だけにした。本体の失敗で途中で止まらず、すべての場合を数えて1で終わるため（requirements.mdの「危うい点」）
- テストの`check`は本体の標準エラー出力を捨てない。本体が無い・実行できないときのシェルの知らせが、失敗の手がかりとして見えるようにするため
- 本体は`${1-world}`を使い、`${1:-world}`を使わない。空の文字列の引数を「引数がある」として扱う（REQ-003）ため
- Step 5で別のディレクトリから走らせる確かめに`/`を使った。どのリポジトリの外のディレクトリでもよく、どの環境にもあるため
- この計画には`Post-merge Checks`の節を作らない。確かめる事はすべてマージの前にブランチの上で確かめられるため
- 段の指示の例は`slugger.py`/`slugify()`を挙げていたが、承認済みのrequirements.mdはgct-q3b（`scripts/greet.sh`・`scripts/greet.test.sh`）を対象にしている。requirementsに従い、`slugger.py`の作業は計画に入れない
