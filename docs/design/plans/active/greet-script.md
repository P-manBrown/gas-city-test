---
schema: gc.build.plan.v1
workflow:
  id: gct-g01
  formula: superpowers-build
methodology:
  pack: superpowers
  name: superpowers-writing-plans
producer:
  formula: superpowers-planning
  stage: plan
  attempt: 1
status: approved
trace:
  upstream:
    - path: docs/design/specs/greet-script/requirements.md
      hash: sha256:ba9fa673cb3146cca4677d7faad34c213e3e709410cde82470f818395277be7a
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007]
    - path: docs/design/specs/greet-script/design-candidate.md
      hash: sha256:d0c3b45d0d00d8794c859068c3bee93f2ba83909636e6813b5e592fb4ca132ab
    - path: docs/design/specs/greet-script/spec-approval.md
      hash: sha256:f2618d21e8b822da52230bec11c45111579ea4f7aedd888dd215e332cf23f1b7
    - path: beads/gct-a0n
      hash: bead:gct-a0n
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
---

# greet-script 実装計画

Spec: docs/design/specs/greet-script/

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 名前の挨拶を1行出すPOSIX shのスクリプト`scripts/greet.sh`と、そのテスト`scripts/greet.test.sh`を足す。

**Architecture:** 素のPOSIX sh（設計の案A）。`greet.sh`は引数の扱いを`name=${1:-world}`の1か所にまとめ、`printf`で出す。`greet.test.sh`は自分の置き場所から`greet.sh`を見つけ、比較の関数`assert_output`で出力と終了コードを確かめる。

**Tech Stack:** POSIX sh（`/bin/sh`。開発環境では`dash`）だけ。外部のテストフレームワーク・新しい道具は使わない。

---

## Summary

- 元の作業: `gct-a0n`（入力のconvoy `gct-63m`）。承認済みの要求仕様は`docs/design/specs/greet-script/requirements.md`（REQ-001〜REQ-007）
- 作るもの: `scripts/greet.sh`と`scripts/greet.test.sh`の2つのファイルだけ
- 実装のtaskは1つ（Task 1）。2つのファイルは互いを確かめ合う一組で、片方だけでは受け入れ基準（REQ-003）を満たせないため分けない
- 後続の`gct-1fv`（`-u`で大文字にする）はこの成果の上に作られる。この計画では`-u`を作らないが、引数の扱いの1か所（`greet.sh`）とテストの場合を1行で足せる関数（`greet.test.sh`）を用意しておく

### ワークフローの段との対応

この計画はSuperpowersのbuildのformula（`superpowers-build`）の`plan`の段の成果物。準備・要求・計画・計画のレビュー・分解・実装・実装の要約・レビュー・仕上げ・公開の各段はformulaが進めるため、ここではtaskにしない。分解の段が実装のbeadにするのは下の`### Task 1`だけ。

| 段 | この計画との関わり |
| --- | --- |
| requirements | 入力。`requirements.md`（承認済み） |
| plan-review | この計画を読み、`status`を判定する |
| decompose | `### Task 1`を実装のbead 1つにする |
| implement | Task 1の手順を、TDDの順で行う |
| review / publish | 1つのplanを1つのPRにする（Cityの規則） |

## Current System

- リポジトリはGas CityのPRの流れを確かめるための試し用。追跡されているのは`README.md`、`e2e/`、`.claude/`、`.devcontainer*`、`.github/`、`docs/`の類で、`scripts/`ディレクトリはまだ無い
- 開発環境は`.devcontainer.json`（`javascript-node:1-22-bookworm`）。`/bin/sh`は`dash`。`bats`・`shunit2`・`shellcheck`のCLIは無い
- CI（`.github/workflows/ci.yml`）はmarkdownlintだけで、シェルのテストのjobは無い。この計画でも足さない（REQ-007）
- 守る規則:
  - `.claude/rules/shared/code-comments.md`: コード中のコメントは英語（REQ-006）
  - `.claude/rules/shared/scripts-authoring.md`: 環境に明示的に入れた言語・コマンドだけを使う（対象パスは別だが、考え方として従う）
  - `.claude/skills/git-spice-workflow`: コミット・ブランチ・PRはgit-spiceで行い、コミットのメッセージは英語のConventional Commits

## Proposed Implementation

### File Structure

| ファイル | 種別 | 役目 |
| --- | --- | --- |
| `scripts/greet.sh` | 新規（mode `100755`） | 第1引数（無いか空なら`world`）で`Hello, <name>!`と改行を標準出力に出し、終了コード0で終わる。引数の扱いはこのファイルの1か所 |
| `scripts/greet.test.sh` | 新規（mode `100755`） | `greet.sh`を`sh`で呼び、2つの場合の標準出力（改行の数を含む）と終了コードを確かめる。全部通れば0、失敗があれば1 |

### 要求とtaskの対応

| 要求 | 実装する場所 | 確かめる手順 |
| --- | --- | --- |
| REQ-001 | Task 1 Step 3（`greet.sh`） | Task 1 Step 4・Step 5 |
| REQ-002 | Task 1 Step 3（`greet.sh`） | Task 1 Step 4・Step 5 |
| REQ-003 | Task 1 Step 1（`greet.test.sh`） | Task 1 Step 2・Step 4・Step 6・Step 8 |
| REQ-004 | Task 1 Step 1・Step 3 | Task 1 Step 7 |
| REQ-005 | Task 1 Step 1・Step 3（`chmod +x`） | Task 1 Step 9 |
| REQ-006 | Task 1 Step 1・Step 3 | Task 1 Step 7 |
| REQ-007 | Task 1全体（2つのファイルだけ） | Task 1 Step 9 |

### Task 1: `scripts/greet.sh`とそのテスト`scripts/greet.test.sh`を足す

`gct-a0n`の要求をTDDの順で満たす。先にテストを書いて失敗を見てから、`greet.sh`を書く。

**Files:**
- Create: `scripts/greet.test.sh`
- Create: `scripts/greet.sh`
- Test: `scripts/greet.test.sh`（`sh scripts/greet.test.sh`で走らせる）

- [ ] **Step 1: 失敗するテストを書く**

`scripts/greet.test.sh`を次の内容で作り、実行の権限を付ける。

```sh
#!/bin/sh
# Tests for greet.sh. Run from anywhere with: sh scripts/greet.test.sh

script_dir=$(cd "$(dirname "$0")" && pwd)
greet="$script_dir/greet.sh"
failures=0

# assert_output <description> <expected> [args...]
# Runs greet.sh with args and checks that stdout is exactly <expected> plus one
# newline and that the exit status is 0. The trailing "exit=" marker keeps the
# newline count visible, because command substitution strips trailing newlines.
assert_output() {
  description=$1
  expected=$2
  shift 2
  actual=$(sh "$greet" "$@"; printf 'exit=%s\n' "$?")
  want=$(printf '%s\nexit=0\n' "$expected")
  if [ "$actual" = "$want" ]; then
    printf 'ok - %s\n' "$description"
  else
    printf 'FAIL - %s\n  want: %s\n  got:  %s\n' "$description" "$want" "$actual"
    failures=$((failures + 1))
  fi
}

assert_output "no argument greets the world" "Hello, world!"
assert_output "first argument is the name" "Hello, Alice!" Alice

if [ "$failures" -ne 0 ]; then
  printf '%s test(s) failed\n' "$failures"
  exit 1
fi
printf 'all tests passed\n'
```

```sh
mkdir -p scripts
chmod +x scripts/greet.test.sh
```

注意:

- `local`・配列・`[[ ]]`・`$'...'`を使わない（REQ-004）。関数の中の変数は大域の変数のままでよい
- 比較は`$(...)`が末尾の改行を消すため、`exit=<終了コード>`の印を後ろに付けて「出力と改行1つと終了コード0」を一度に比べる。改行が無い・余分な改行がある・終了コードが0でない、のどれでも`FAIL`になる
- `gct-1fv`はこの末尾の`assert_output`の並びに1行足すだけで場合を増やせる

- [ ] **Step 2: テストが失敗することを確かめる（`greet.sh`がまだ無い）**

Run: `sh scripts/greet.test.sh; echo "rc=$?"`

Expected: `greet.sh`を開けないという`sh`のエラーが標準エラーに出て、2つの場合とも`FAIL`、最後に`2 test(s) failed`と`rc=1`。

- [ ] **Step 3: 最小の実装を書く**

`scripts/greet.sh`を次の内容で作り、実行の権限を付ける。

```sh
#!/bin/sh
# Print "Hello, <name>!" for the first argument, or "Hello, world!" when it is missing or empty.

# Keep all argument handling in this one place so later options (such as -u) have a single spot to change.
name=${1:-world}

printf 'Hello, %s!\n' "$name"
```

```sh
chmod +x scripts/greet.sh
```

注意:

- `echo`は使わない（`-n`で始まる名前やバックスラッシュの扱いが実装で違うため）
- `${1:-world}`により、空文字の引数（`greet.sh ""`）も`Hello, world!`になる。これは設計の既定で、受け入れ基準には入れない
- 2つ目以降の引数は使わない

- [ ] **Step 4: テストが通ることを確かめる**

Run: `sh scripts/greet.test.sh; echo "rc=$?"`

Expected:

```text
ok - no argument greets the world
ok - first argument is the name
all tests passed
rc=0
```

- [ ] **Step 5: 直接の出力も確かめる（REQ-001・REQ-002）**

Run:

```sh
sh scripts/greet.sh | od -c; echo "rc=$?"
sh scripts/greet.sh Alice | od -c; echo "rc=$?"
```

Expected: 1つ目は`H e l l o ,   w o r l d ! \n`だけ、2つ目は`H e l l o ,   A l i c e ! \n`だけで、どちらも`rc=0`。

- [ ] **Step 6: テストが壊れた実装を見つけることを確かめ、元に戻す（REQ-003）**

Run:

```sh
cp scripts/greet.sh /tmp/greet.sh.bak
sed -i 's/Hello, %s/Hi, %s/' scripts/greet.sh
sh scripts/greet.test.sh; echo "rc=$?"
cp /tmp/greet.sh.bak scripts/greet.sh
sh scripts/greet.test.sh; echo "rc=$?"
git diff --stat
```

Expected: 1回目は2つの場合とも`FAIL`で`rc=1`。元に戻した後の2回目は`all tests passed`で`rc=0`。`git diff --stat`は`greet.sh`に差分を出さない（まだ追跡されていないファイルなら何も出ない）。`sed -i`の後に`greet.sh`の中身が戻っていることを`cat scripts/greet.sh`で目でも確かめる。

- [ ] **Step 7: POSIXに合うか・コメントが英語かを確かめる（REQ-004・REQ-006）**

Run:

```sh
head -n 1 scripts/greet.sh scripts/greet.test.sh
grep -nE '\[\[|local |\$'"'"'|declare |[a-z_]+=\(' scripts/greet.sh scripts/greet.test.sh; echo "grep rc=$?"
dash scripts/greet.test.sh; echo "rc=$?"
```

Expected: 2つのファイルとも1行目が`#!/bin/sh`。`grep`は何も出さず`grep rc=1`。`dash`で`all tests passed`と`rc=0`。2つのファイルの`#`のコメントがすべて英語であることを目で確かめる。

- [ ] **Step 8: 別の場所から走らせても通ることを確かめる**

Run: `(cd /tmp && sh "$OLDPWD/scripts/greet.test.sh"; echo "rc=$?")`

Expected: `all tests passed`と`rc=0`。

- [ ] **Step 9: コミットする（REQ-005・REQ-007）**

`.claude/skills/git-spice-workflow`に従い、git-spiceでこのplanのブランチにコミットする。コミットのメッセージは英語のConventional Commits。

```sh
git add scripts/greet.sh scripts/greet.test.sh
git ls-files -s scripts/
git status --short
```

Expected: `git ls-files -s scripts/`で2つとも`100755`。`git status --short`の`scripts/`の下の変更は`A  scripts/greet.sh`と`A  scripts/greet.test.sh`だけで、`.github/workflows/ci.yml`・`.devcontainer.json`・`package.json`の類に変更が無い。

コミットのメッセージ（例）:

```text
feat: add greet.sh with a POSIX sh test

Add scripts/greet.sh, which prints "Hello, <name>!" for its first
argument or "Hello, world!" when none is given, and
scripts/greet.test.sh, which checks both cases and exits 1 on failure.
```

**Acceptance Criteria:**

- `sh scripts/greet.sh`が`Hello, world!`と改行だけを出し、終了コード0（REQ-001）
- `sh scripts/greet.sh Alice`が`Hello, Alice!`と改行だけを出し、終了コード0（REQ-002）
- `sh scripts/greet.test.sh`が2つの場合を確かめて終了コード0。`greet.sh`を一時的に壊すと終了コード1（REQ-003）
- 2つのファイルとも`#!/bin/sh`で始まり、bash固有の書き方が無い。`dash`でもテストが通る（REQ-004）
- `git ls-files -s scripts/`で2つとも`100755`（REQ-005）
- コメントはすべて英語（REQ-006）
- 差分は`scripts/greet.sh`・`scripts/greet.test.sh`と`docs/design/`の下の文書だけ（REQ-007）

## Non-Goals

- `-u`オプション（大文字にする）。`gct-1fv`の範囲
- CIにシェルのテストやshellcheckのjobを足すこと
- 複数の引数の連結、名前の検証やエスケープ
- `README.md`の更新
- `bats`・`shunit2`など外部のテストフレームワークを入れること
- 空文字の引数（`greet.sh ""`）・2つ目以降の引数・空白を含む名前を、テストの場合に入れること。振る舞いは設計の既定どおりになるが、受け入れ基準ではない。入れるかは実装者が決めてよい

## Verification

計画全体の確かめ方。Task 1のStep 4〜Step 9で、すべて手元で行う（CIでは走らせない）。

| 確かめること | コマンド | 期待 |
| --- | --- | --- |
| テストが通る | `sh scripts/greet.test.sh; echo $?` | `all tests passed`、`0` |
| `dash`でも通る | `dash scripts/greet.test.sh; echo $?` | `0` |
| 別の場所から通る | `(cd /tmp && sh "$OLDPWD/scripts/greet.test.sh")` | 終了コード0 |
| テストが壊れた実装を見つける | Task 1 Step 6 | 壊すと`1`、戻すと`0` |
| 出力が1行と改行だけ | `sh scripts/greet.sh \| od -c` | `Hello, world!\n`だけ |
| 実行の権限 | `git ls-files -s scripts/` | 2つとも`100755` |
| 差分の範囲 | `git diff --stat main...HEAD` | `scripts/`の2つと`docs/design/`の下の文書だけ |

### カバレッジ

| ID | Status |
| --- | --- |
| REQ-001 | covered |
| REQ-002 | covered |
| REQ-003 | covered |
| REQ-004 | covered |
| REQ-005 | covered |
| REQ-006 | covered |
| REQ-007 | covered |

## Decision Log

- 実装のtaskは1つにした。`greet.test.sh`と`greet.sh`は互いを確かめ合う一組で、TDDの順（テストを書く→失敗を見る→実装する）を1つのtaskの手順の中で行うのが自然なため。計画の段のbeadの指示は試し用のfixtureの例として`slugger.py`/`slugify()`の単一のtaskを挙げているが、「承認済みの要求が別のソースの作業を示すならそちらに従う」とあり、この入力（`gct-a0n`）の承認済みの要求は`scripts/greet.sh`・`scripts/greet.test.sh`だけを示すため、`slugger.py`は計画に入れない
- テストの比較に`exit=<終了コード>`の印を付けた。`$(...)`は末尾の改行を消すため、そのままでは「改行だけを出す」（REQ-001・REQ-002）を確かめられない。印を付ければ、改行の数と終了コードを1回の文字列の比較で確かめられる。計画を書くときに一時ディレクトリで、正しい実装で`sh`・`dash`とも通り、`Hi`に変えた場合・改行を消した場合・`greet.sh`が無い場合でいずれも終了コード1になることを確かめた
- `greet.test.sh`では`echo`ではなく`printf`を使う。`greet.sh`の設計（`echo`を使わない）と揃え、`-n`やバックスラッシュの扱いの違いを避けるため
- `greet.sh`の失敗時（開けない等）の標準エラーはテストで捨てずにそのまま出す。失敗の理由が見えるほうが直しやすいため
- `Post-merge Checks`の節は作らない。mainへのマージの後でないと確かめられない項目が無いため（すべて手元のコマンドで確かめられる）
- 計画の置き場所はリポジトリの規則（`.claude/rules/shared/plans-maintenance.md`）に従い`docs/design/plans/active/greet-script.md`にした。Superpowersの既定の`docs/superpowers/plans/`は使わない
