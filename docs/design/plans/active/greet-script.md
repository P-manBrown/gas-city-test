---
schema: gc.build.plan.v1
workflow:
  id: gct-c97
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
      hash: sha256:736d4425e6d2f53c9175f6699e60c8c491e7ec059613e9bf3f27703233c82ec0
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006]
    - path: docs/design/specs/greet-script/design-candidate.md
      hash: sha256:a3ee0219a75a776c9395f1aa3301e726575bc493e73f27068d8225a3bad82973
    - path: beads/gct-39t
      hash: bead:gct-39t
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
---

# greet-script 実装計画

Spec: docs/design/specs/greet-script/

> **For agentic workers:** この計画の`### Task N`の節は、Gas Cityの流れが実装のbeadへ分ける。各Taskは`- [ ]`のチェックボックスの手順に従い、テストを先に書く（TDD）。

**Goal:** POSIX shのあいさつのスクリプト`scripts/greet.sh`と、その2つの場合を確かめるPOSIX shのテスト`scripts/greet.test.sh`を加える。

**Architecture:** `greet.sh`は`$#`で引数の有無を分け、`printf 'Hello, %s!\n'`で1行を出す（設計の案A）。`greet.test.sh`は自分の場所を`dirname -- "$0"`で求め、同じディレクトリの`greet.sh`を`sh`で走らせ、出力を期待の文字列と比べて`ok`/`not ok`を出す。

**Tech Stack:** POSIX sh（開発環境の`/bin/sh`はdash）、`printf`・`dirname`。テストの枠組みやshellcheckは使わない。

---

## Summary

依頼`gct-39t`に基づき、新しいディレクトリ`scripts/`へ2つのファイルを加える。

- `scripts/greet.sh`: 引数がなければ`Hello, world!`を、引数があれば`Hello, <第1引数>!`を標準出力へ1行出し、0で終わる
- `scripts/greet.test.sh`: `greet.sh`を引数なしと引数`Alice`で走らせ、場合ごとに`ok - <名前>`か`not ok - <名前>`（期待と実際の出力も）を出す。1つでも落ちれば1、すべて通れば0で終わる

承認済みの要求は`docs/design/specs/greet-script/requirements.md`、承認済みの設計は`docs/design/specs/greet-script/design-candidate.md`にある。実装の作業は下の「Task 1」の1つだけである。2つのファイルは一緒に変わり、テストが`greet.sh`を確かめるので、分けずに1つのTaskでテストを先に書いて落ちる事を確かめ、次に`greet.sh`を書いて通す。

## Current System

- リポジトリにはシェルスクリプトもテストもなく、`scripts/`ディレクトリもない
- CI（`.github/workflows/ci.yml`）はmarkdownlintだけを走らせる。lefthookの設定（`lefthook.yml`）はない
- 開発環境の`/bin/sh`はdash（`/usr/bin/dash`）。bashも入っているが使わない。shellcheck・bats・shunit2は入っていない
- `.claude/rules/shared/code-comments.md`により、コード中のコメントは英語で書く
- `.claude/rules/shared/scripts-authoring.md`は環境で明示的に入れてある道具だけを使うよう定める。対象の道に`scripts/**`は入らないが、同じ考えに従い`sh`とPOSIXの標準のコマンドだけを使う

## Proposed Implementation

### File Structure

| ファイル | 種類 | 役目 |
| --- | --- | --- |
| `scripts/greet.sh` | 新規（モード755） | あいさつを1行出す。入力は引数だけ |
| `scripts/greet.test.sh` | 新規（モード755） | `greet.sh`を`sh`で走らせ、引数なしと引数`Alice`の2つの場合を確かめる |

ほかのファイルは変えない。CI・lefthook・READMEには手を入れない（「Non-Goals」を参照）。

### 使う構文の範囲

dashだけで確かめるため、POSIXにないがdashが受け付ける書き方を見落とさないよう、使う構文を`if`・`[ ]`・`$(...)`・`$((...))`・`printf`・`dirname`・`shift`・関数の定義`name() { ...; }`に絞る。bashだけの機能（`[[ ]]`・配列・`local`・`$'...'`・`function`のキーワード・`echo -e`等）は使わない。関数の中の変数は`local`を使わず、そのまま大域の変数として扱う。

### Task 1: `scripts/greet.sh`とそのテスト`scripts/greet.test.sh`を加える

**Files:**
- Create: `scripts/greet.test.sh`
- Create: `scripts/greet.sh`
- Test: `scripts/greet.test.sh`

**対応する要求:** REQ-001・REQ-002・REQ-003・REQ-004・REQ-005・REQ-006

- [ ] **Step 1: 落ちるテストを書く**

`scripts/greet.test.sh`を次の内容で作る。

```sh
#!/bin/sh
# Run greet.sh with sh for each case and report ok / not ok.
set -eu

script_dir=$(dirname -- "$0")
greet="$script_dir/greet.sh"
failures=0

# check <case name> <expected output> [greet.sh arguments...]
check() {
  case_name=$1
  expected=$2
  shift 2
  # Capture the exit status here so that set -e does not stop the run.
  if actual=$(sh "$greet" "$@"); then
    status=0
  else
    status=$?
  fi
  if [ "$status" -eq 0 ] && [ "$actual" = "$expected" ]; then
    printf 'ok - %s\n' "$case_name"
  else
    printf 'not ok - %s\n' "$case_name"
    printf '  expected: %s (exit 0)\n' "$expected"
    printf '  actual:   %s (exit %s)\n' "$actual" "$status"
    failures=$((failures + 1))
  fi
}

check 'no argument' 'Hello, world!'
check 'argument Alice' 'Hello, Alice!' Alice

if [ "$failures" -ne 0 ]; then
  exit 1
fi
```

要点:

- `if actual=$(...)`の形で受けるので、`greet.sh`が見つからない・0以外で終わっても`set -e`で止まらず、その場合を`not ok`として数え、残りの場合を走らせる（REQ-004）
- 標準エラー出力は受けない。比べるのは標準出力だけ
- `$(...)`は末尾の改行を落とすので、`greet.sh`が改行を1つ付けて出しても期待の文字列と一致する
- 実行の権限を付ける

```bash
chmod 755 scripts/greet.test.sh
```

- [ ] **Step 2: テストを走らせて落ちる事を確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected（`greet.sh`がまだないので2つとも落ちる。dashのエラーの行は標準エラー出力に出る）:

```text
sh: 0: cannot open scripts/greet.sh: No such file
not ok - no argument
  expected: Hello, world! (exit 0)
  actual:    (exit 2)
sh: 0: cannot open scripts/greet.sh: No such file
not ok - argument Alice
  expected: Hello, Alice! (exit 0)
  actual:    (exit 2)
exit=1
```

- [ ] **Step 3: 最小の実装を書く**

`scripts/greet.sh`を次の内容で作る。

```sh
#!/bin/sh
# Print "Hello, <first argument>!", or "Hello, world!" when no argument is given.
set -eu

if [ "$#" -eq 0 ]; then
  name=world
else
  name=$1
fi
printf 'Hello, %s!\n' "$name"
```

要点:

- 「引数がない」は`$#`が0の事。空の文字列`""`は引数とみなし`Hello, !`を出す。`${1:-world}`は使わない（REQ-003）
- `$1`は`$#`で分けた後でだけ読むので、`set -u`でも落ちない
- 名前は`printf '%s'`で文字どおりに出す。`echo`は使わない（REQ-002）
- 第2引数より後は読まない。標準入力・環境変数・ファイルも読まない（REQ-003）
- 実行の権限を付ける

```bash
chmod 755 scripts/greet.sh
```

- [ ] **Step 4: テストを走らせて通る事を確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected:

```text
ok - no argument
ok - argument Alice
exit=0
```

別のディレクトリからも通る事を確かめる（`dirname -- "$0"`で`greet.sh`を探すため）。

Run: `(cd / && sh "$OLDPWD/scripts/greet.test.sh"); echo "exit=$?"`

Expected: 上と同じ`ok`の2行と`exit=0`

- [ ] **Step 5: 要求の残りの動きを手で確かめる（REQ-002・REQ-003）**

Run:

```bash
sh scripts/greet.sh; echo "exit=$?"
sh scripts/greet.sh Alice; echo "exit=$?"
sh scripts/greet.sh -n; echo "exit=$?"
sh scripts/greet.sh ""; echo "exit=$?"
sh scripts/greet.sh Alice Bob; echo "exit=$?"
sh scripts/greet.sh 'a\nb'; echo "exit=$?"
```

Expected:

```text
Hello, world!
exit=0
Hello, Alice!
exit=0
Hello, -n!
exit=0
Hello, !
exit=0
Hello, Alice!
exit=0
Hello, a\nb!
exit=0
```

- [ ] **Step 6: テストが壊れを見つける事を確かめて元へ戻す（AC4）**

Run:

```bash
cp scripts/greet.sh /tmp/greet.sh.bak
sed -i 's/Hello, %s!/Hi, %s!/' scripts/greet.sh
sh scripts/greet.test.sh; echo "exit=$?"
cp /tmp/greet.sh.bak scripts/greet.sh
chmod 755 scripts/greet.sh
sh scripts/greet.test.sh; echo "exit=$?"
```

Expected: 壊した後は`not ok - no argument`・`not ok - argument Alice`と期待・実際の出力（`actual:   Hi, world! (exit 0)`等）が出て`exit=1`。戻した後は`ok`の2行と`exit=0`。最後に`git diff --stat`で`scripts/greet.sh`に壊した跡が残っていない事を確かめる。

- [ ] **Step 7: ファイルの形を確かめる（REQ-005・REQ-006）**

Run:

```bash
ls -l scripts/
head -n 1 scripts/greet.sh scripts/greet.test.sh
grep -nE '\[\[|local |function |\$'"'"'|echo' scripts/greet.sh scripts/greet.test.sh || echo "no bashisms"
```

Expected: 2つのファイルが`-rwxr-xr-x`、どちらも1行目が`#!/bin/sh`、grepは何も見つけず`no bashisms`を出す。コメントがすべて英語である事を目で確かめる。

- [ ] **Step 8: コミットする**

コミットはプロジェクトの`git-spice-workflow` skillに従う（メッセージは英語のConventional Commits）。pushとPRは流れの後の段が行うので、ここではしない。

```bash
git add scripts/greet.sh scripts/greet.test.sh
git-spice commit create --no-restack -m 'feat: add POSIX sh greet script and its test'
```

コミットの後、`git show --stat HEAD`で2つのファイルがモード`100755`で入っている事を確かめる。

**受け入れの基準:**

- AC1: `sh scripts/greet.sh`が`Hello, world!`と改行を出し、0で終わる
- AC2: `sh scripts/greet.sh Alice`が`Hello, Alice!`と改行を出し、0で終わる
- AC3: `sh scripts/greet.test.sh`が2つの場合を確かめ、どちらも通って0で終わる
- AC4: `greet.sh`の出力を変えて壊すと、`greet.test.sh`が0以外で終わる
- AC5: 2つのファイルは`#!/bin/sh`で始まり、モード755を持ち、bashだけの機能を使わない（dashで走って通る）
- AC6: コード中のコメントは英語
- REQ-003の動き（空の文字列で`Hello, !`、`Alice Bob`で`Hello, Alice!`）をStep 5で手で確かめた

## Non-Goals

- `greet.test.sh`で引数なしと`Alice`より後の場合（空の文字列・空白を含む名前・複数の引数）をテストする事。動きはREQ-003で決め、Step 5で手で確かめるだけにする
- CIやlefthookへテストを加える事
- READMEへの使い方の追記
- オプション（`--help`等）・多言語のあいさつ
- テストの枠組み（bats・shunit2等）やshellcheckを入れる事

## Verification

要求とTaskの対応:

| ID | Status | Task | 確かめ方 |
| --- | --- | --- | --- |
| REQ-001 | covered | Task 1 | Step 4の`greet.test.sh`の`ok - no argument`、Step 5の`sh scripts/greet.sh` |
| REQ-002 | covered | Task 1 | Step 4の`ok - argument Alice`、Step 5の`-n`と`a\nb`の場合 |
| REQ-003 | covered | Task 1 | Step 5の`""`と`Alice Bob`の場合（手で確かめる） |
| REQ-004 | covered | Task 1 | Step 2（`greet.sh`がない時に`not ok`で1）、Step 4（すべて通って0）、Step 6（壊すと1） |
| REQ-005 | covered | Task 1 | Step 7の`ls -l`・`head -n 1`・grep、dashで走って通る事 |
| REQ-006 | covered | Task 1 | Step 7でコメントが英語である事を目で確かめる |

全体の確かめ方:

- `sh scripts/greet.test.sh`（dash）が`ok`の2行を出して0で終わる
- `greet.sh`を一時的に壊すと`greet.test.sh`が1で終わり、戻すと0に戻る
- `ls -l scripts/`でモード755、`head -n 1`で`#!/bin/sh`
- shellcheckは環境にないので使わない。POSIX shだけで書いた事は、dashで走って通る事と「使う構文の範囲」に絞った事で確かめる

この計画には、mainへのマージ後でないと確かめられない項目はない。そのため`Post-merge Checks`の節は置かない。

## Decision Log

- 2026-12-30: 実装のTaskは「Task 1」の1つにした。`greet.test.sh`と`greet.sh`は一緒に変わり、テストを先に書いて落ちる事を確かめるTDDの流れが1つのTaskの中で閉じるため
- 2026-12-30: `greet.test.sh`は`greet.sh`の標準出力だけを比べ、標準エラー出力は受けない事にした。要求REQ-004は出力の比べ方を`$(...)`と`[ "$actual" = "$expected" ]`と定め、エラーの文言を比べる場合がないため
- 2026-12-30: `greet.test.sh`の場合ごとの確かめを関数`check`にまとめた。2つの場合で同じ手順（走らせる・終了の状態を受ける・比べる・出す・数える）を繰り返すため。`local`はbashだけの機能に近く使わないので、関数の中の変数は大域のままにする
- 2026-12-30: `not ok`の時は、期待と実際の出力に加えて終了の状態も出す事にした。要求REQ-004は`greet.sh`が0以外で終わった時も`not ok`と数えるよう求めており、出力が同じで終了の状態だけが違う時に理由が分かるようにするため
- 2026-12-30: 計画に書いたコードは、書く前にdash（`/usr/bin/dash`）の一時ディレクトリで走らせ、Step 2・4・5・6の期待の出力と一致する事を確かめた
