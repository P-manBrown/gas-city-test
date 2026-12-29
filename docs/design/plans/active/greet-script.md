---
schema: gc.build.plan.v1
workflow:
  id: gct-b1o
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
      hash: sha256:960ae99c46f08950afba3db334a044c8a3f85e868a414857d2c43ddceb815325
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007]
    - path: docs/design/specs/greet-script/brainstorming/design.md
      hash: sha256:80ffc4be84be2510e88d8b27022b822154a7067eee5a89fbea0d2bdce303aa0a
    - path: docs/design/specs/greet-script/brainstorming/approval.md
      hash: sha256:a8e89f9718d368b27b24f09e8855067fc17d15c0d78eecc78d8f84f3662bb0de
    - path: beads/gct-5e2
      hash: bead:gct-5e2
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
      status: out_of_scope
      rationale: Option parsing such as -u belongs to the follow-up request gct-2k1.
    - id: REQ-007
      status: out_of_scope
      rationale: Running the test in CI or lefthook is outside request gct-5e2; proposed to mayor for the gct tech-debt tracker.
---

# greet-script 実装計画

Spec: docs/design/specs/greet-script

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 第1引数（無ければ `world`）への挨拶を出す POSIX sh の `scripts/greet.sh` と、その2つの場合を確かめる POSIX sh のテスト `scripts/greet.test.sh` を足す。

**Architecture:** greet.sh は `$#` で名前を決める処理と `printf` で出す処理を上から順に並べた、関数を持たない素直なスクリプトにする。greet.test.sh は比べる関数 `assert_output` を1つ持ち、ケースはその呼び出しを並べる。greet.sh は `sh` で実行し、実行の権限やカレントディレクトリに頼らない。

**Tech Stack:** POSIX sh（dash = `/bin/sh`）、`printf`・`dirname`・`sh`・`[`。テストの道具・shellcheck は使わない（入っていない）。

---

## Summary

- 依頼 `gct-5e2`（convoy `gct-5mv`、workflow root `gct-b1o`）の実装計画。承認済みの要件 `docs/design/specs/greet-script/requirements.md` の REQ-001〜REQ-005 を、実装の段1つ（下の Task 1）で満たす
- 作るファイルは `scripts/greet.sh` と `scripts/greet.test.sh` の2つだけ。両方とも新しいファイルで、既存のファイルは変えない
- 進め方は TDD: 先にテストを書いて失敗を見て、次に greet.sh を書いて通し、最後に greet.sh を一時的に壊してテストが失敗を拾うことを確かめる
- 下のコードは、計画を書く時点で dash の一時のディレクトリで走らせ、赤（greet.sh 無し → 終了コード 1）・緑（終了コード 0）・別のディレクトリからの実行・文言の変更と 0 以外の終了の検出を確かめてある

### 流れの中での位置

この計画は superpowers-build の流れの plan の段の成果物である。準備・要件・計画の審査・分解・実装・実装のまとめ・レビュー・仕上げ・公開の各段は流れ（formula）が行うため、この計画の Task には書かない。分解の段が実装の段に変えるのは `### Task N` の節だけで、この計画では Task 1 だけになる。

| 流れの段 | この計画との関係 |
| --- | --- |
| 計画の審査 | この文書を審査する |
| 分解 | `### Task 1` を実装の段1つにする |
| 実装 | Task 1 の手順を行う |
| レビュー・公開 | Task 1 のコミットを PR にする（1つの計画を1つの PR にする） |

## Current System

- リポジトリは Gas City の PR の流れを試すための試し用のリポジトリ（`README.md`）。根に `scripts/` は無い
- `/bin/sh` は dash（`/bin/sh -> dash`）。POSIX sh の確かめにそのまま使える
- shellcheck・checkbashisms・bats 等はコマンドとして入っていない
- CI（`.github/workflows/ci.yml`）は markdownlint のジョブだけ。lefthook（`lefthook.yml`）は無い
- コードのコメントは英語で書く（`.claude/rules/shared/code-comments.md`）。コミットメッセージ・PR は英語で書く（`git-spice-workflow` skill）。計画・設計は日本語で書く（`.claude/rules/shared/plans-maintenance.md`）
- 後続の依頼 `gct-2k1` が、この2つのファイルに `-u`（大文字で出す）とそのケースを足す

## Proposed Implementation

### ファイルの構成

| ファイル | 種類 | 受け持ち |
| --- | --- | --- |
| `scripts/greet.sh` | 新規 | 名前を決め（`$#` が 0 なら `world`、そうでなければ `$1`）、`printf 'Hello, %s!\n'` で1行を出す |
| `scripts/greet.test.sh` | 新規 | 同じディレクトリの greet.sh を `sh` で実行し、引数無し・`Alice` の2つの場合を `assert_output` で確かめ、失敗の数で終了コードを返す |

### 要件との対応

| 要件 | 満たす所 |
| --- | --- |
| REQ-001 | Task 1 Step 3 の `name=world` と `printf`。Step 4・Step 7 で確かめる |
| REQ-002 | Task 1 Step 3 の `name=$1` と `printf`。Step 4・Step 7 で確かめる |
| REQ-003 | Task 1 Step 1 の greet.test.sh。Step 2（赤）・Step 4（緑）・Step 5（別のディレクトリ）・Step 6（壊したとき）で確かめる |
| REQ-004 | 両方のファイルの `#!/bin/sh`・`set -eu`・英語のコメントと、Step 1・Step 3 の `chmod +x`。Step 7 で確かめる |
| REQ-005 | greet.sh の「名前を決める」「出す」の2つの塊と、greet.test.sh の `assert_output` の呼び出しの並び |

### Task 1: greet.sh とそのテストを足す

**Files:**

- Create: `scripts/greet.test.sh`
- Create: `scripts/greet.sh`
- Test: `scripts/greet.test.sh`（`sh scripts/greet.test.sh` で走らせる）

**受け入れの基準:**

1. `scripts/greet.sh` と `scripts/greet.test.sh` があり、両方に実行の権限が付いている
2. `sh scripts/greet.sh` が `Hello, world!` と改行1つを出し、0 で終わる（REQ-001）
3. `sh scripts/greet.sh Alice` が `Hello, Alice!` と改行1つを出し、0 で終わる（REQ-002）
4. `sh scripts/greet.test.sh` が、リポジトリの根からでも別のディレクトリからでも `PASS:` の行を2つ出し、0 で終わる（REQ-003）
5. greet.sh の文言を変えると `sh scripts/greet.test.sh` が `FAIL:` を出して 1 で終わる（REQ-003）
6. 2つのファイルの先頭は `#!/bin/sh`、次に `set -eu` があり、bash 固有の書き方（`[[`・`local`・配列・`function`・`$'…'`・`echo -e` 等）を使わず、コメントは英語（REQ-004）
7. greet.sh は関数を持たず、名前を決める塊と出す塊が分かれている。greet.test.sh のケースは `assert_output` の呼び出しで並んでいる。`-u` は無い（REQ-005・REQ-006）
8. `.github/workflows/ci.yml` と lefthook の設定を変えていない（REQ-007）

- [ ] **Step 1: 失敗するテストを書く**

`scripts/greet.test.sh` を次の内容で作る（`scripts/` が無ければ作る）。

```sh
#!/bin/sh
# Tests for greet.sh. Run from anywhere: sh scripts/greet.test.sh
set -eu

script_dir=$(dirname "$0")
greet="$script_dir/greet.sh"
failures=0

# assert_output <description> <expected> <command> [args...]
# Run the command, compare its standard output with the expected value, and
# count a failure when they differ or when the command exits non-zero.
assert_output() {
  description=$1
  expected=$2
  shift 2
  # Capture the exit status inside an if so that set -e does not stop the run.
  if actual=$("$@"); then
    status=0
  else
    status=$?
  fi
  if [ "$status" -eq 0 ] && [ "$actual" = "$expected" ]; then
    printf 'PASS: %s\n' "$description"
  else
    printf 'FAIL: %s\n' "$description"
    printf '  expected: %s\n' "$expected"
    printf '  actual:   %s\n' "$actual"
    printf '  exit status: %s\n' "$status"
    failures=$((failures + 1))
  fi
}

assert_output "no argument prints Hello, world!" "Hello, world!" sh "$greet"
assert_output "name argument prints Hello, Alice!" "Hello, Alice!" sh "$greet" Alice

if [ "$failures" -ne 0 ]; then
  printf '%s test(s) failed\n' "$failures"
  exit 1
fi
```

続けて実行の権限を付ける。

```sh
mkdir -p scripts
chmod +x scripts/greet.test.sh
```

テストを設計するときの注意:

- `if actual=$("$@"); then` の形は、`set -e` の下でも greet.sh の失敗で止まらずに終了コードを受けるためのもの。`actual=$("$@")` を `if` の外に出すと、greet.sh が 0 以外で終わったときにテスト全体が止まり、REQ-003 の「残りのケースを続ける」を満たさない
- 期待値の末尾の改行は command substitution が落とすため、ここでは比べない（改行は Step 7 で `od -c` を使って確かめる）
- `gct-2k1` は `assert_output "..." "HELLO, ALICE!" sh "$greet" -u Alice` のような呼び出しを1行足すだけでケースを増やせる

- [ ] **Step 2: テストを走らせ、失敗することを確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected（greet.sh がまだ無いため、2つのケースが両方 FAIL になり、途中で止まらない。実際の `actual:` の行は末尾に空白が続くが、ここでは省いて書く）:

```text
sh: 0: cannot open scripts/greet.sh: No such file
FAIL: no argument prints Hello, world!
  expected: Hello, world!
  actual:
  exit status: 2
sh: 0: cannot open scripts/greet.sh: No such file
FAIL: name argument prints Hello, Alice!
  expected: Hello, Alice!
  actual:
  exit status: 2
2 test(s) failed
exit=1
```

- [ ] **Step 3: greet.sh を書く**

`scripts/greet.sh` を次の内容で作り、実行の権限を付ける。

```sh
#!/bin/sh
# Print "Hello, <name>!" for the first argument, or "Hello, world!" when no
# argument is given.
set -eu

# Decide the name. Check $# first so that set -u never reads an unset $1.
if [ "$#" -eq 0 ]; then
  name=world
else
  name=$1
fi

# Print the greeting. printf is used because echo treats "-n" and "\" differently across shells.
printf 'Hello, %s!\n' "$name"
```

```sh
chmod +x scripts/greet.sh
```

書くときの注意:

- `${1:-world}` は使わない。`greet.sh ""` が `Hello, world!` になり、REQ-002（空文字列も渡された引数として `Hello, !` を出す）に反する
- `echo` は使わない（REQ-002）
- 関数に分けない（REQ-005）。`-u` の解析は足さない（REQ-006）

- [ ] **Step 4: テストを走らせ、通ることを確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected:

```text
PASS: no argument prints Hello, world!
PASS: name argument prints Hello, Alice!
exit=0
```

- [ ] **Step 5: 別のディレクトリから走らせる**

Run: `(cd /tmp && sh "$OLDPWD/scripts/greet.test.sh"); echo "exit=$?"`

Expected: Step 4 と同じ2行の `PASS:` と `exit=0`。

- [ ] **Step 6: テストが失敗を拾うことを確かめ、元に戻す**

greet.sh の文言を一時的に変えて走らせ、終わったら必ず元に戻す。

```sh
cp scripts/greet.sh /tmp/greet.sh.orig
sed -i 's/Hello, %s!/Hi, %s!/' scripts/greet.sh
sh scripts/greet.test.sh; echo "exit=$?"
cp /tmp/greet.sh.orig scripts/greet.sh
rm /tmp/greet.sh.orig
sh scripts/greet.test.sh; echo "exit=$?"
```

Expected: 1回目は2つのケースが `FAIL:`（`actual:   Hi, world!`・`actual:   Hi, Alice!`）、`2 test(s) failed`、`exit=1`。戻した後の2回目は `PASS:` が2行で `exit=0`。

- [ ] **Step 7: 改行・権限・POSIX の書き方を手で確かめる**

```sh
sh scripts/greet.sh | od -c
sh scripts/greet.sh Alice | od -c
sh scripts/greet.sh "Mary Ann"; sh scripts/greet.sh Alice Bob; sh scripts/greet.sh ""; sh scripts/greet.sh -n
ls -l scripts/greet.sh scripts/greet.test.sh
head -n 1 scripts/greet.sh scripts/greet.test.sh
grep -nE '\[\[|\blocal\b|\bfunction\b|\$'"'"'|echo -e|declare|source ' scripts/greet.sh scripts/greet.test.sh || echo "no bashisms found"
git status --short -- .github lefthook.yml
```

Expected:

- `od -c` の出力が `H e l l o , w o r l d ! \n` と `H e l l o , A l i c e ! \n` で、末尾の `\n` がちょうど1つ
- 例の行が順に `Hello, Mary Ann!`・`Hello, Alice!`・`Hello, !`・`Hello, -n!`
- 両方のファイルの権限に `x` が付いている（`-rwxr-xr-x` 等）
- 両方の1行目が `#!/bin/sh`
- grep は `no bashisms found` を出す
- `git status` は `.github` と `lefthook.yml` について何も出さない

- [ ] **Step 8: コミットする**

`git-spice-workflow` skill に従い、英語のメッセージで、body 付きでコミットする。2つのファイルは同じ目的の1つの変更なので、1つのコミットにする。

```sh
git add scripts/greet.sh scripts/greet.test.sh
git-spice commit create --no-restack -m "feat: add greet.sh and its POSIX sh test

Add scripts/greet.sh, which prints \"Hello, <name>!\" for its first
argument or \"Hello, world!\" when no argument is given, and
scripts/greet.test.sh, which runs it with sh and checks both cases.

Both scripts use only POSIX sh so they run under dash. The test keeps one
assert_output helper so that the follow-up -u option can add its case with
a single call."
```

Expected: コミットが1つでき、`git show --stat HEAD` が `scripts/greet.sh` と `scripts/greet.test.sh` の2つだけを示す。両方のモードが `100755`。

## Non-Goals

- `-u` 等の option の解析（後続の `gct-2k1` の範囲、REQ-006）
- テストを CI・lefthook で走らせる仕組み（REQ-007。mayor へ gct の tech-debt-tracker で記録する提案を送る扱いで、この計画では作らない）
- テストの道具（bats・shunit2 等）や shellcheck の導入
- 空文字列の引数・余分な引数・末尾の改行のテストのケース（振る舞いは Step 7 で手で確かめるだけ）
- `scripts/` の他のスクリプト、既存のファイルの変更

## Verification

### 受け入れの判定

| 受け入れの基準 | 確かめ方 | 期待 |
| --- | --- | --- |
| 1（ファイルと権限） | `ls -l scripts/greet.sh scripts/greet.test.sh` | 2つがあり `x` が付く |
| 2（REQ-001） | `sh scripts/greet.sh \| od -c; echo $?` | `Hello, world!\n`、0 |
| 3（REQ-002） | `sh scripts/greet.sh Alice \| od -c; echo $?` | `Hello, Alice!\n`、0 |
| 4（REQ-003） | `sh scripts/greet.test.sh` を根と `/tmp` から | `PASS:` が2行、0 |
| 5（REQ-003） | Task 1 Step 6 | `FAIL:`、1。戻した後は 0 |
| 6（REQ-004） | Task 1 Step 7 の `head`・`grep` と目視 | `#!/bin/sh`・`set -eu`・bash 固有の書き方無し・英語のコメント |
| 7（REQ-005・REQ-006） | 目視 | greet.sh に関数無し、`-u` 無し。ケースは `assert_output` の呼び出し |
| 8（REQ-007） | `git diff --stat <base>...HEAD` | `scripts/` の2つのファイルだけが変わる |

### 要件の対応表

| ID | Status | 満たす所 |
| --- | --- | --- |
| REQ-001 | covered | Task 1 Step 3・Step 4・Step 7 |
| REQ-002 | covered | Task 1 Step 3・Step 4・Step 7 |
| REQ-003 | covered | Task 1 Step 1・Step 2・Step 4・Step 5・Step 6 |
| REQ-004 | covered | Task 1 Step 1・Step 3・Step 7 |
| REQ-005 | covered | Task 1 Step 1・Step 3 |
| REQ-006 | out_of_scope | 後続の `gct-2k1` の範囲 |
| REQ-007 | out_of_scope | 依頼の範囲外。mayor への提案で扱う |

### 危うい点

- 末尾の改行の欠けや二重はテストで拾えない。Step 7 の `od -c` で手で補う
- テストを CI で走らせないため、後の変更で壊れても自動では気付けない（REQ-007）
- `gct-2k1` が `set -u` の下で option の解析を足すとき、`$#` を確かめずに `$1` を読むと失敗する。greet.sh のコメントにこの点を書いておく

## Decision Log

- 実装の段は Task 1 の1つにする。greet.test.sh は greet.sh 無しでは緑にできず、2つのファイルは1つの目的（依頼 `gct-5e2`）の1つの変更であるため。分けると、テストだけの段が赤のまま終わる
- TDD の順として、テストを先に書いて greet.sh が無い状態で赤を見る。greet.sh が無いときの `sh` の失敗（終了コード 2）も `assert_output` が FAIL として数えるため、赤が「途中で止まらずに全ケースを数える」ことの確かめも兼ねる
- `assert_output` は終了コードを `if actual=$("$@"); then ... else status=$?; fi` で受ける。`set -e` の下で greet.sh の失敗で止まらないため（REQ-003）。dash で、greet.sh が 3 で終わる場合も FAIL として数えることを確かめた
- 比べる関数の名前は `assert_output`、引数の順は「説明・期待値・コマンドと引数」にする。要件 REQ-005 の「説明・期待値・コマンドを受ける」の順に合わせ、コマンドを `"$@"` で受けて引数の空白を崩さないため
- bash 固有の書き方の確かめは `grep` の目安だけにする。shellcheck・checkbashisms が入っておらず、scripts-authoring の決まりの趣旨（入っていない道具を使わない）に合わせるため
- コミットの type は `feat` にする。リポジトリに使える新しいスクリプトを足す変更であるため。PR のタイトルの type は公開の段が `git-spice-workflow` skill で決める
- この計画には `Post-merge Checks` の節を作らない。main へのマージ後でないと確かめられない項目が無いため
- 計画の段の指示文は「build fixture では slugger.py / slugify() の Task を1つ」と例を挙げているが、承認済みの要件は `scripts/greet.sh`・`scripts/greet.test.sh` を求めている。要件を正とし、slugger.py の Task は作らない
- `docs/design/specs/greet-script/` とこの計画は、計画を書いた時点で git に入っていない（untracked）。これらの文書を PR に入れるかどうかは公開の段の扱いとし、Task 1 のコミットには含めない
