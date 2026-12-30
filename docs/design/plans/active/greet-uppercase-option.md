---
schema: gc.build.plan.v1
workflow:
  id: gct-zxp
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
      hash: sha256:7ce7d728ef0388822970002818d59d79000e65b1d01ca43b98a7ad8b3c6ca01d
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006]
    - path: docs/design/specs/greet-uppercase-option/design-candidate.md
      hash: sha256:7b9ede744bae9b6e6d1099d0de00923c833d28393526010efe11a0da7a129498
    - path: beads/gct-4jw
      hash: bead:gct-4jw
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

# greet-uppercase-option 実装計画

Spec: docs/design/specs/greet-uppercase-option/

> **For agentic workers:** この計画の`### Task N`の節は、Gas Cityの流れが実装のbeadへ分ける。各Taskは`- [ ]`のチェックボックスの手順に従い、テストを先に書く（TDD）。

**Goal:** `scripts/greet.sh`に、第1引数が`-u`のときあいさつを大文字で出す`-u`オプションを加え、`scripts/greet.test.sh`に`-u`の2つの場合を加える。

**Architecture:** `greet.sh`は第1引数がちょうど`-u`なら`upper=true`にして`shift`し、名前を今までどおり決め、`upper`が`true`のときだけ`printf`の出力を`tr '[:lower:]' '[:upper:]'`に通す（設計の案A）。`-u`でないときは今のコードと同じ道を通る。`greet.test.sh`は今の`check`関数で場合を2つ足すだけにする。

**Tech Stack:** POSIX sh（開発環境の`/bin/sh`はdash）、`printf`・`tr`。`getopts`・テストの枠組み・shellcheckは使わない。

---

## Summary

依頼`gct-4jw`に基づき、土台のブランチ`feat/greet-script`の上で2つのファイルを変える。

- `scripts/greet.sh`: 第1引数がちょうど`-u`のとき、それを取り除いた残りの引数で今までどおり名前を決め、あいさつの1行を大文字にして出す（`-u`は`HELLO, WORLD!`、`-u Alice`は`HELLO, ALICE!`）。第1引数が`-u`でないときの出力と終了の状態は変えない
- `scripts/greet.test.sh`: 今の2つの場合を残し、`check`関数で`'-u without argument'`と`'-u with argument Alice'`の2つの場合を足す

承認済みの要求は`docs/design/specs/greet-uppercase-option/requirements.md`、承認済みの設計は`docs/design/specs/greet-uppercase-option/design-candidate.md`にある。実装の作業は下の「Task 1」の1つだけである。2つのファイルは一緒に変わり、テストが`greet.sh`の`-u`の動きを確かめるので、分けずに1つのTaskでテストを先に足して落ちる事を確かめ、次に`greet.sh`を変えて通す。

## Current System

- 土台のブランチ`feat/greet-script`（コミット`468df0a`）に`scripts/greet.sh`と`scripts/greet.test.sh`があり、どちらもモード`100755`
- 今の`scripts/greet.sh`の全文:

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

- 今の`greet.sh`はオプションを何も解釈しない。`-u`・`-x`・`--`等の`-`で始まる引数も名前として出す（`sh scripts/greet.sh -u`は今`Hello, -u!`を出す）
- 今の`scripts/greet.test.sh`は、`check <場合の名前> <期待する出力> [greet.shの引数...]`という関数で場合を確かめる。`dirname -- "$0"`で同じディレクトリの`greet.sh`を探し、`sh`で走らせ、標準出力と終了の状態を比べて`ok - <名前>`か`not ok - <名前>`（期待と実際の出力・終了の状態も）を出す。1つでも落ちたら1で終わる。今の場合は次の2行:

```sh
check 'no argument' 'Hello, world!'
check 'argument Alice' 'Hello, Alice!' Alice
```

- 開発環境の`/bin/sh`はdash。`tr`は`/usr/bin/tr`にある。shellcheckは入っていない
- テストはCI・lefthookからは走らない。手で`sh scripts/greet.test.sh`を走らせる
- `.claude/rules/shared/code-comments.md`により、コード中のコメントは英語で書く。`.claude/rules/shared/scripts-authoring.md`の考えに従い、`sh`とPOSIXの標準のコマンドだけを使う

## Proposed Implementation

### File Structure

| ファイル | 種類 | 役目 |
| --- | --- | --- |
| `scripts/greet.sh` | 変更（モード755のまま） | 第1引数の`-u`を解釈し、そのときだけあいさつを大文字で出す |
| `scripts/greet.test.sh` | 変更（モード755のまま） | `-u`だけと`-u Alice`の2つの場合を足す |

ほかのファイルは変えない。CI・lefthook・READMEには手を入れない（「Non-Goals」を参照）。

### 使う構文の範囲

dashだけで確かめるため、POSIXにないがdashが受け付ける書き方を見落とさないよう、`greet.sh`で使う構文を`if`・`[ ]`・`&&`・`shift`・パイプ・`printf`・`tr`に絞る。bashだけの機能（`[[ ]]`・配列・`local`・`$'...'`・`function`のキーワード・`${name^^}`等）と`getopts`は使わない。

### Task 1: `scripts/greet.sh`に`-u`オプションを加え、`scripts/greet.test.sh`に`-u`の場合を足す

**Files:**
- Modify: `scripts/greet.test.sh`（`check 'argument Alice' ...`の行の直後に2行を足す）
- Modify: `scripts/greet.sh`（全体を下の内容に置き換える）
- Test: `scripts/greet.test.sh`

**対応する要求:** REQ-001・REQ-002・REQ-003・REQ-004・REQ-005・REQ-006

作業は土台のブランチ`feat/greet-script`の上に積んだブランチで行う。始める前に`git ls-tree HEAD scripts/`で2つのファイルがあり、`scripts/greet.sh`が上の「Current System」の全文と同じである事を確かめる。

- [ ] **Step 1: 落ちるテストを書く**

`scripts/greet.test.sh`の次の行:

```sh
check 'argument Alice' 'Hello, Alice!' Alice
```

の直後に、次の2行を足す。ほかの行（`check`関数・今の2つの場合・最後の`failures`の確かめ）は変えない。

```sh
check '-u without argument' 'HELLO, WORLD!' -u
check '-u with argument Alice' 'HELLO, ALICE!' -u Alice
```

足した後の場合の並びは次のとおり:

```sh
check 'no argument' 'Hello, world!'
check 'argument Alice' 'Hello, Alice!' Alice
check '-u without argument' 'HELLO, WORLD!' -u
check '-u with argument Alice' 'HELLO, ALICE!' -u Alice
```

要点:

- 場合の名前は`-`で始まるが、`check`の中では`printf 'ok - %s\n' "$case_name"`の引数として出すだけなので問題ない
- `check`は`greet.sh`の引数を`"$@"`でそのまま渡すので、新しい関数や仕組みは要らない（REQ-005）

- [ ] **Step 2: テストを走らせて落ちる事を確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected（今の`greet.sh`は`-u`を名前として出すので、`-u`の2つの場合が落ちる）:

```text
ok - no argument
ok - argument Alice
not ok - -u without argument
  expected: HELLO, WORLD! (exit 0)
  actual:   Hello, -u! (exit 0)
not ok - -u with argument Alice
  expected: HELLO, ALICE! (exit 0)
  actual:   Hello, -u! (exit 0)
exit=1
```

- [ ] **Step 3: 最小の実装を書く**

`scripts/greet.sh`の全体を次の内容に置き換える。1行目・`set -eu`・モード755は今のまま保つ。

```sh
#!/bin/sh
# Print "Hello, <first argument>!", or "Hello, world!" when no argument is given.
# With -u as the first argument, drop it and print the greeting in upper case.
set -eu

upper=false
if [ "$#" -gt 0 ] && [ "$1" = -u ]; then
  upper=true
  shift
fi

if [ "$#" -eq 0 ]; then
  name=world
else
  name=$1
fi

if [ "$upper" = true ]; then
  printf 'Hello, %s!\n' "$name" | tr '[:lower:]' '[:upper:]'
else
  printf 'Hello, %s!\n' "$name"
fi
```

要点:

- `-u`と見なすのは第1引数がちょうど`-u`のときだけ。`[ "$#" -gt 0 ]`で引数があるのを確かめてから`$1`を読むので、`set -u`でも落ちない（REQ-001・REQ-003）
- 名前の決め方（`$#`が0なら`world`、そうでなければ`$1`）は今のままで、`shift`の後の引数に当てる。`-u`の後の`-u`や空の文字列も名前として扱う（REQ-002）
- `-u`でないときは今と同じ`printf`だけの道を通る（REQ-003）
- 大文字にするのは`tr '[:lower:]' '[:upper:]'`だけ。英字でない文字は変わらない。パイプの終了の状態は`tr`のもので0（REQ-004）
- 先頭のコメントに`-u`の説明を英語で1行足す（REQ-006）
- ファイルを置き換えた後もモードが755である事を確かめる。変わっていたら戻す:

```bash
chmod 755 scripts/greet.sh
```

- [ ] **Step 4: テストを走らせて通る事を確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected:

```text
ok - no argument
ok - argument Alice
ok - -u without argument
ok - -u with argument Alice
exit=0
```

別のディレクトリからも通る事を確かめる（`dirname -- "$0"`で`greet.sh`を探すため）。

Run: `(cd / && sh "$OLDPWD/scripts/greet.test.sh"); echo "exit=$?"`

Expected: 上と同じ`ok`の4行と`exit=0`

- [ ] **Step 5: 要求の残りの動きを手で確かめる（REQ-002・REQ-003・REQ-004）**

Run:

```bash
sh scripts/greet.sh -u -u; echo "exit=$?"
sh scripts/greet.sh -u ""; echo "exit=$?"
sh scripts/greet.sh -u Alice Bob; echo "exit=$?"
sh scripts/greet.sh -u bob-2; echo "exit=$?"
sh scripts/greet.sh; echo "exit=$?"
sh scripts/greet.sh Alice; echo "exit=$?"
sh scripts/greet.sh -x; echo "exit=$?"
sh scripts/greet.sh -U; echo "exit=$?"
sh scripts/greet.sh -uu; echo "exit=$?"
sh scripts/greet.sh --; echo "exit=$?"
sh scripts/greet.sh Alice -u; echo "exit=$?"
```

Expected:

```text
HELLO, -U!
exit=0
HELLO, !
exit=0
HELLO, ALICE!
exit=0
HELLO, BOB-2!
exit=0
Hello, world!
exit=0
Hello, Alice!
exit=0
Hello, -x!
exit=0
Hello, -U!
exit=0
Hello, -uu!
exit=0
Hello, --!
exit=0
Hello, Alice!
exit=0
```

- [ ] **Step 6: テストが`-u`の壊れを見つける事を確かめて元へ戻す（REQ-005のAC5）**

Run:

```bash
cp scripts/greet.sh /tmp/greet.sh.bak
sed -i "s/ | tr '\[:lower:\]' '\[:upper:\]'//" scripts/greet.sh
grep -n '| tr' scripts/greet.sh || echo "tr removed"
sh scripts/greet.test.sh; echo "exit=$?"
cp /tmp/greet.sh.bak scripts/greet.sh
chmod 755 scripts/greet.sh
sh scripts/greet.test.sh; echo "exit=$?"
```

Expected: 壊した後は`grep`が`tr removed`を出し、テストは次を出して`exit=1`:

```text
ok - no argument
ok - argument Alice
not ok - -u without argument
  expected: HELLO, WORLD! (exit 0)
  actual:   Hello, world! (exit 0)
not ok - -u with argument Alice
  expected: HELLO, ALICE! (exit 0)
  actual:   Hello, Alice! (exit 0)
exit=1
```

戻した後は`ok`の4行と`exit=0`。最後に`git diff scripts/greet.sh`で、差分がStep 3の変更だけである（`tr`を外した跡が残っていない）事を確かめる。

- [ ] **Step 7: ファイルの形を確かめる（REQ-006）**

Run:

```bash
ls -l scripts/
head -n 1 scripts/greet.sh scripts/greet.test.sh
grep -nE '\[\[|local |function |\$'"'"'|echo|getopts|\^\^' scripts/greet.sh scripts/greet.test.sh || echo "no bashisms"
```

Expected: 2つのファイルが`-rwxr-xr-x`、どちらも1行目が`#!/bin/sh`、grepは何も見つけず`no bashisms`を出す。`greet.sh`の先頭のコメントに`-u`の説明があり、コメントがすべて英語である事を目で確かめる。

- [ ] **Step 8: コミットする**

コミットはプロジェクトの`git-spice-workflow` skillに従う（メッセージは英語のConventional Commits）。pushとPRは流れの後の段が行うので、ここではしない。

```bash
git add scripts/greet.sh scripts/greet.test.sh
git-spice commit create --no-restack -m 'feat: add -u option to greet.sh to print the greeting in upper case'
```

コミットの後、`git show --stat HEAD`で2つのファイルだけが変わっている事を、`git ls-tree HEAD scripts/`で2つのファイルがモード`100755`のままである事を確かめる。

**受け入れの基準:**

- AC1: `sh scripts/greet.sh -u`が`HELLO, WORLD!`と改行を出し、0で終わる
- AC2: `sh scripts/greet.sh -u Alice`が`HELLO, ALICE!`と改行を出し、0で終わる。`-u -u`は`HELLO, -U!`、`-u ""`は`HELLO, !`を出し、どちらも0で終わる
- AC3: `sh scripts/greet.sh`は`Hello, world!`、`sh scripts/greet.sh Alice`は`Hello, Alice!`、`sh scripts/greet.sh -x`は`Hello, -x!`、`sh scripts/greet.sh Alice -u`は`Hello, Alice!`を出し、どれも0で終わる
- AC4: `sh scripts/greet.test.sh`が4つの場合を確かめ、すべて通って0で終わる
- AC5: `greet.sh`の`tr`を外すと、`greet.test.sh`が`-u`の2つの場合を`not ok`として1で終わる
- AC6: 2つのファイルは`#!/bin/sh`で始まり、モード755を持ち、bashだけの機能を使わない（dashで走って通る）
- AC7: コード中のコメントは英語で、`greet.sh`の先頭のコメントは`-u`のことを書いている
- REQ-004の`sh scripts/greet.sh -u bob-2`が`HELLO, BOB-2!`を出す事をStep 5で手で確かめた

## Non-Goals

- `-u`の他のオプション（`--upper`・`--help`・`-l`等）を足す事
- `getopts`等による一般的なオプションの解釈。`-u`を第2引数より後に置いたときに大文字にする事。知らないオプションをエラーにする事
- ASCII以外の文字（例: `é`）を大文字にする動きを決める事・テストする事
- `greet.test.sh`で依頼の2つの`-u`の場合の他（`-u -u`・`-u ""`・`-x`等）をテストする事。動きはREQ-002〜REQ-004で決め、Step 5で手で確かめるだけにする
- CIやlefthookへテストを加える事。READMEへの使い方の追記

## Verification

要求とTaskの対応:

| ID | Status | Task | 確かめ方 |
| --- | --- | --- | --- |
| REQ-001 | covered | Task 1 | Step 4の`ok - -u without argument` |
| REQ-002 | covered | Task 1 | Step 4の`ok - -u with argument Alice`、Step 5の`-u -u`・`-u ""`・`-u Alice Bob` |
| REQ-003 | covered | Task 1 | Step 4の`ok - no argument`・`ok - argument Alice`、Step 5の`-x`・`-U`・`-uu`・`--`・`Alice -u` |
| REQ-004 | covered | Task 1 | Step 5の`-u bob-2`、Step 3で`tr '[:lower:]' '[:upper:]'`を使う事 |
| REQ-005 | covered | Task 1 | Step 2（足した2つの場合が`not ok`で1）、Step 4（4つすべて通って0）、Step 6（`tr`を外すと1） |
| REQ-006 | covered | Task 1 | Step 7の`ls -l`・`head -n 1`・grep、コメントを目で確かめる事、dashで走って通る事 |

全体の確かめ方:

- `sh scripts/greet.test.sh`（dash）が`ok`の4行を出して0で終わる
- `greet.sh`の`tr`を一時的に外すと`greet.test.sh`が1で終わり、戻すと0に戻る
- `ls -l scripts/`でモード755、`head -n 1`で`#!/bin/sh`
- shellcheckは環境にないので使わない。POSIX shだけで書いた事は、dashで走って通る事と「使う構文の範囲」に絞った事で確かめる

この計画には、mainへのマージ後でないと確かめられない項目はない。そのため`Post-merge Checks`の節は置かない。

## Decision Log

- 2026-12-30: 実装のTaskは「Task 1」の1つにした。`greet.test.sh`と`greet.sh`は一緒に変わり、テストを先に足して落ちる事を確かめるTDDの流れが1つのTaskの中で閉じるため
- 2026-12-30: `greet.sh`は差分の当て方で迷わないよう、全体を置き換える形で示した。ファイルが短く、置き換えた後の全文を見れば`-u`なしの道が今と同じ`printf`だけである事が分かるため
- 2026-12-30: `-u`の2つの場合は`check 'argument Alice' ...`の直後に足し、今の2つの場合の後に並べた。今の場合を変えずに残す事で、`-u`なしの動きが変わらない事の確かめを兼ねるため
- 2026-12-30: Step 6で壊す方法は`tr`のパイプを外す事にした。要求のAC5が「大文字にしない」を例に挙げ、そのとき`-u`の2つの場合だけが落ち、今の2つの場合は通る事で、テストが`-u`の動きを見分けている事が分かるため
- 2026-12-30: 計画に書いたコードは、書く前に土台のブランチ`feat/greet-script`の2つのファイルを一時ディレクトリへ写し、dash（`/usr/bin/dash`）で走らせて、Step 2・4・5・6・7の期待の出力と一致する事を確かめた
