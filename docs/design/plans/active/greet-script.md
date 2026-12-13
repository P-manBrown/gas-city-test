---
schema: gc.build.plan.v1
workflow:
  id: gct-bbr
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
      hash: sha256:299a2162d453a4121bdc269c1a5db89f70fd23d1e3c680455db48af2aaa67865
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: docs/design/specs/greet-script/brainstorming/design-candidate.md
      hash: sha256:3446df1a3e9c14737ffb82754b7529f5f6987e3b7c99d45cedb57dfad022b1fe
    - path: beads/gct-aly
      hash: bead:gct-aly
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
---

# greet-script 実装計画

Spec: docs/design/specs/greet-script

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 第1引数の人に挨拶する（引数が無ければ`world`に挨拶する）POSIX `sh`のスクリプト`scripts/greet.sh`と、それを確かめる自己完結のテスト`scripts/greet.test.sh`を足す。

**Architecture:** `greet.sh`は`$#`で名前を決め、`printf 'Hello, %s!\n'`を1回だけ呼ぶ。`greet.test.sh`は自分の場所から`greet.sh`を探し、ケースごとに`sh`の子プロセスで実行して、終了コードと標準出力を`assert_output`で比べる。

**Tech Stack:** POSIX `sh`（Debianの`/bin/sh`は`dash`）、シェルの組み込みコマンド、`dirname`。テストのフレームワーク・shellcheckは使わない。

---

## Summary

対象のbead `gct-aly`（入力のconvoy `gct-acq`）が求める挨拶のスクリプトとそのテストを、1つの実装タスク（Task 1）で足す。要件は`docs/design/specs/greet-script/requirements.md`のREQ-001〜REQ-008で、設計は`docs/design/specs/greet-script/brainstorming/design-candidate.md`の案A（素のスクリプトと、小さな`assert_output`を持つ自己完結のPOSIX `sh`のテスト）。

作るファイルは次の2つだけ。どちらも`#!/bin/sh`で始め、実行ビットを付ける。

| ファイル | 責務 | 呼び方 |
| --- | --- | --- |
| `scripts/greet.sh` | 挨拶を1行、標準出力に書く | `greet.sh [name]`。常に終了コード0 |
| `scripts/greet.test.sh` | `greet.sh`の振る舞いを確かめる | `sh scripts/greet.test.sh`（どのディレクトリからでも）。全件通れば0、1件でも落ちれば1 |

ビルドのライフサイクル（requirements・plan・plan-review・decompose・implement・review・finalize・publish）は、このformula（`superpowers-build`）がすでに進めている。この計画の`### Task`の節は、ソースコードの作業だけを書く。

## Current System

- リポジトリ`gas-city-test`の`main`（`bbf4979`の時点）には`README.md`・`e2e/`・`docs/`だけがある。`scripts/`ディレクトリも、シェルのコードも無い。従うべき既存のシェルのコードは無い。
- 開発のイメージ（`.devcontainer.json`）はDebian bookwormのNode 22で、`/bin/sh`は`dash`、`/usr/bin/dash`もある。shellcheckはVS Codeの拡張としてだけあり、コマンドとしては入っていない。
- CI（`.github/workflows/ci.yml`）はプルリクエストで`npx --yes markdownlint-cli2@0.24.2 "**/*.md"`だけを走らせる。テストのjobもlefthookの設定も無い。
- markdownlintの設定は`.markdownlint-cli2.jsonc`（`MD013`・`MD032`・`MD033`・`MD060`は無効、`MD007`はindent 2）。
- コードのコメントは英語で書く（`.claude/rules/shared/code-comments.md`）。
- 後続のbead `gct-cvp`（`-u`で大文字にするオプション）はこの作業の上に乗る。今回は作らないが、足しやすい形にしておく。

## Proposed Implementation

### 進め方

1. Task 1の手順どおり、先にテスト`scripts/greet.test.sh`を書いて、`greet.sh`が無い状態で落ちること（赤）を確かめる。
2. `scripts/greet.sh`を書いて、テストが通ること（緑）を確かめる。
3. 「Verification」の確認（`sh`・`dash`、3つのディレクトリ、出力の厳密さ、リグレッションの検出、markdownlint）をすべて行う。
4. 2つのファイルを1つのコミットにする（新しいスクリプトとそのテストは1つの目的なので分けない）。

タスクは1つだけなので、タスクの間の依存は無い。

### 要件とタスクの対応

| ID | Status | 実装する所 | 確かめる所 |
| --- | --- | --- | --- |
| REQ-001 | covered | Task 1 Step 4・5（`greet.sh`のshebangと実行ビット） | Verification 1 |
| REQ-002 | covered | Task 1 Step 4（`$# -eq 0`で`world`） | Task 1 Step 6、Verification 2 |
| REQ-003 | covered | Task 1 Step 4（`$1`、`printf 'Hello, %s!\n' "$name"`） | Task 1 Step 6、Verification 3 |
| REQ-004 | covered | Task 1 Step 1・2（`greet.test.sh`、`assert_output`、2つのケース、要約の行） | Task 1 Step 6、Verification 4 |
| REQ-005 | covered | Task 1 Step 1（`script_dir`で`greet.sh`を探す） | Verification 5 |
| REQ-006 | covered | Task 1 Step 1（ケースごとの`status=0`と終了コードの受け取り、失敗を数えて`exit 1`） | Task 1 Step 3、Verification 6 |
| REQ-007 | covered | Task 1 Step 1・4（POSIX `sh`の構文だけ） | Verification 7 |
| REQ-008 | covered | Task 1 Step 1・4（英語のコメント） | Verification 8 |

### Task 1: 挨拶のスクリプト`scripts/greet.sh`とそのテスト`scripts/greet.test.sh`を足す

**Files:**

- Create: `scripts/greet.sh`
- Create: `scripts/greet.test.sh`
- Test: `scripts/greet.test.sh`

**振る舞い:**

- `greet.sh`は、引数が無い（`$# -eq 0`）ときに`Hello, world!`と改行1つ、引数があるときに`Hello, <$1>!`と改行1つを標準出力に書き、標準エラー出力には何も書かず、0で終わる。2つ目以降の引数は無視する。空の文字列`""`も引数として扱い、`Hello, !`を書く。`${1:-world}`は使わない。出力は`printf 'Hello, %s!\n' "$name"`の1回だけで、`echo`は使わない。
- `greet.test.sh`は、`assert_output <description> <expected> [args...]`で引数なしのケース（`Hello, world!`）と`Alice`のケース（`Hello, Alice!`）を確かめ、ケースごとに`ok - <description>`か`not ok - <description>`を書く。`not ok`のときは期待値と実際の値（と終了コード）も書く。最後に要約の行を書き、1件でも落ちれば1、全件通れば0で終わる。1件落ちても残りのケースを続ける。

**受け入れ基準:** requirements.mdの受け入れ基準1〜8。確かめ方は「Verification」の1〜8。

- [ ] **Step 1: 落ちるテストを書く**

`scripts/greet.test.sh`を次の内容で作る。

```sh
#!/bin/sh
# Self-contained POSIX sh test for greet.sh. Runs from any directory.
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
total=0
failures=0

# assert_output <description> <expected> [args...]
# Runs greet.sh with the given args and checks its exit status and stdout.
assert_output() {
  description=$1
  expected=$2
  shift 2
  total=$((total + 1))
  status=0
  actual=$(sh "$script_dir/greet.sh" "$@") || status=$?
  if [ "$status" -eq 0 ] && [ "$actual" = "$expected" ]; then
    printf 'ok - %s\n' "$description"
  else
    failures=$((failures + 1))
    printf 'not ok - %s\n' "$description"
    printf '  expected: %s (exit 0)\n' "$expected"
    printf '  actual:   %s (exit %s)\n' "$actual" "$status"
  fi
}

assert_output "no argument prints Hello, world!" "Hello, world!"
assert_output "Alice prints Hello, Alice!" "Hello, Alice!" Alice

printf '%s passed, %s failed, %s total\n' "$((total - failures))" "$failures" "$total"
[ "$failures" -eq 0 ] || exit 1
```

要点:

- `status=0`をケースごとに戻し、`|| status=$?`で受けるので、`set -e`の下でも`greet.sh`の失敗で全体が止まらず、前のケースの失敗も次のケースに持ち越さない。
- `local`・配列・`[[ ]]`・`function`・`echo -e`・`$'...'`は使わない。`assert_output`の変数は大域の変数だが、ケースごとに必ず代入し直すので問題ない。

- [ ] **Step 2: テストに実行ビットを付ける**

Run: `chmod +x scripts/greet.test.sh`

- [ ] **Step 3: テストが落ちることを確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected（`greet.sh`がまだ無いので、2件とも`not ok`。`sh`のエラーの文言と`exit`の数はシェルによって違ってよい）:

```text
sh: 0: cannot open .../scripts/greet.sh: No such file
not ok - no argument prints Hello, world!
  expected: Hello, world! (exit 0)
  actual:    (exit 2)
sh: 0: cannot open .../scripts/greet.sh: No such file
not ok - Alice prints Hello, Alice!
  expected: Hello, Alice! (exit 0)
  actual:    (exit 2)
0 passed, 2 failed, 2 total
exit=1
```

- [ ] **Step 4: 最小の実装を書く**

`scripts/greet.sh`を次の内容で作る。

```sh
#!/bin/sh
# Print "Hello, <name>!" for the first argument, or "Hello, world!" without one.
set -eu

# The default applies only when no argument is given; "" is still a name.
if [ "$#" -eq 0 ]; then
  name=world
else
  name=$1
fi

printf 'Hello, %s!\n' "$name"
```

`gct-cvp`の`-u`は、`if`の前にオプションの解析を、`printf`の前に大文字への変換を足せば入る。今回はその準備のコードを書かない。

- [ ] **Step 5: スクリプトに実行ビットを付ける**

Run: `chmod +x scripts/greet.sh`

- [ ] **Step 6: テストが通ることを確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected:

```text
ok - no argument prints Hello, world!
ok - Alice prints Hello, Alice!
2 passed, 0 failed, 2 total
exit=0
```

- [ ] **Step 7: 「Verification」の1〜8をすべて行う**

1件でも期待と違えば、コミットせずに原因を直してStep 6からやり直す。

- [ ] **Step 8: コミットする**

`git-spice-workflow` skillに従い、実装のレーンが用意したブランチの上で、2つのファイルを1つのコミットにする。コミットメッセージは英語で、bodyを付ける。

```bash
git add scripts/greet.sh scripts/greet.test.sh
git-spice commit create -m "feat: add greet.sh greeting script with POSIX sh test" -m "Add scripts/greet.sh, which prints Hello, <name>! for its first argument or Hello, world! without one, and scripts/greet.test.sh, a self-contained POSIX sh test that runs from any directory and covers both cases. Requested by gct-aly."
```

コミットの後、`git show --stat HEAD`で`scripts/greet.sh`と`scripts/greet.test.sh`の2つだけが`create mode 100755`で入っていることを確かめる。

## Non-Goals

- `-u`で大文字にするオプション（後続のbead `gct-cvp`）。その準備のコードも書かない。
- そのほかのオプションの解析、`--help`、多言語化、名前の検証。
- シェルのテストをCI・lefthookに組み込むこと。CIで走らないので、リグレッションは手で走らせたときにしか見つからない。これはrequirements.mdで受け入れ済みで、`gct`のrigの`tech-debt-tracker`へ記録する提案としてmayorに送る（City rule 2）。このPRには入れない。
- テストのフレームワーク（bats・shunit2）の追加、shellcheckのインストール。
- requirements.mdのExample Mappingの3行目以降（余分な引数・空の引数・書式の文字）をテストのケースにすること。振る舞いはVerification 3で確かめるが、テストのケースは必須の2件だけにする（Decision Log参照）。

## Verification

リポジトリの根で行う。番号はrequirements.mdの受け入れ基準の番号と同じ。

1. REQ-001: `head -n 1 scripts/greet.sh`が`#!/bin/sh`で、`test -x scripts/greet.sh && echo executable`が`executable`を出す。
2. REQ-002: `sh scripts/greet.sh | od -c`が`H e l l o , w o r l d ! \n`（`\n`は1つだけ）を出し、`sh scripts/greet.sh >/dev/null 2>/tmp/greet.err; echo "exit=$?"; test ! -s /tmp/greet.err && echo nostderr`が`exit=0`と`nostderr`を出す。
3. REQ-003: `sh scripts/greet.sh Alice | od -c`が`H e l l o , A l i c e ! \n`を出し、`sh scripts/greet.sh Alice >/dev/null 2>/tmp/greet.err; echo "exit=$?"; test ! -s /tmp/greet.err && echo nostderr`が`exit=0`と`nostderr`を出す。あわせて次を確かめる。
   - `sh scripts/greet.sh Alice Bob`が`Hello, Alice!`
   - `sh scripts/greet.sh ""`が`Hello, !`
   - `sh scripts/greet.sh '%s\n'`が`Hello, %s\n!`（`%s\n`の文字のまま）
   - `sh scripts/greet.sh -n`が`Hello, -n!`
4. REQ-004: `head -n 1 scripts/greet.test.sh`が`#!/bin/sh`で、`test -x scripts/greet.test.sh && echo executable`が`executable`を出し、`sh scripts/greet.test.sh`の出力に`ok - no argument prints Hello, world!`と`ok - Alice prints Hello, Alice!`の2行と、要約の行`2 passed, 0 failed, 2 total`がある。
5. REQ-005: 次の3つがどれも`exit=0`を出す。
   - `sh scripts/greet.test.sh; echo "exit=$?"`（リポジトリの根）
   - `(cd scripts && sh greet.test.sh); echo "exit=$?"`
   - `repo=$(pwd); (cd /tmp && sh "$repo/scripts/greet.test.sh"); echo "exit=$?"`
6. REQ-006: `greet.sh`を一時的に変えて、テストが落ちることを確かめる。作業ツリーのファイルは書き換えず、写しで行う。

   ```sh
   tmp=$(mktemp -d)
   cp scripts/greet.sh scripts/greet.test.sh "$tmp"/
   sed -i 's/Hello, %s!/Hi, %s!/' "$tmp/greet.sh"
   sh "$tmp/greet.test.sh"; echo "exit=$?"
   rm -rf "$tmp"
   git status --short scripts/
   ```

   Expected: `not ok - no argument prints Hello, world!`（`actual:   Hi, world! (exit 0)`付き）と`not ok - Alice prints Hello, Alice!`、要約の行`0 passed, 2 failed, 2 total`、`exit=1`。最後の`git status --short scripts/`で、`scripts/`のファイルが変わっていないこと（コミット前なら`??`の2行だけ、コミット後なら何も出ない）を確かめる。
7. REQ-007: 次の3つがどれも`exit=0`を出す。
   - `dash scripts/greet.test.sh; echo "exit=$?"`
   - `(cd scripts && dash greet.test.sh); echo "exit=$?"`
   - `repo=$(pwd); (cd /tmp && dash "$repo/scripts/greet.test.sh"); echo "exit=$?"`

   あわせて`grep -nE '\[\[|local |function |echo -e|\$'"'"'|declare ' scripts/greet.sh scripts/greet.test.sh`が何も出さないことを確かめる（POSIXの算術展開`$((...))`は使ってよいので、この検索に含めない）。
8. REQ-008: 2つのスクリプトのコメント（`#`で始まる行）を目で見て、すべて英語であることを確かめる（`grep -n '#' scripts/greet.sh scripts/greet.test.sh`）。この作業で足したMarkdownは計画のこのファイルだけで、`npx --yes markdownlint-cli2@0.24.2 "**/*.md"`がエラーを出さないことを確かめる（CIと同じ版）。

### Coverage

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

## Decision Log

- 実装のタスクは`### Task 1`の1つだけにした。2つのファイルは同じ機能の実装とそのテストで、片方だけでは確かめられず、別々のbeadに分けると依存の向きしか生まない。
- テストのケースは、requirements.mdで必須の2件（引数なし・`Alice`）だけにした。余分な引数・空の引数・書式の文字・先頭の`-`の振る舞いはVerification 3で手で確かめる。必須のケースだけにすると、要件の「`ok`の行が2つ」という例と出力が一致し、`gct-cvp`が足すケースとも混ざらない。
- REQ-006のリグレッションの確認は、作業ツリーの`greet.sh`を書き換えて戻すのではなく、一時ディレクトリの写しを書き換えて行う。戻し忘れで変更が残る危険が無く、`greet.test.sh`は自分の場所から`greet.sh`を探すので、写しでも同じ確認になる。
- `greet.test.sh`の`not ok`の行には、期待値・実際の値に加えて終了コードも出す。REQ-006は「誤った出力」と「0以外の終了」の両方を落ちとして扱うので、どちらで落ちたかを1目で分かるようにした。
- `assert_output`の中の変数は`local`を使えないので大域の変数にした。ケースごとに必ず代入し直すので、前のケースの値は残らない。
- この計画には`Post-merge Checks`の節を作らない。受け入れ基準はすべてブランチの上で確かめられ、mainへのマージ後でないと確かめられない項目が無い。
