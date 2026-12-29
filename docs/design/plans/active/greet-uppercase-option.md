---
schema: gc.build.plan.v1
workflow:
  id: gct-32k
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
      hash: sha256:70426dc16ab69ac3cec591d3922805ecba76d987d7d27a1455a164ef3daf5cc3
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: docs/design/specs/greet-uppercase-option/brainstorming/design-candidate.md
      hash: sha256:ddd9c16d2c5d1a4bcc1aa6b1085109f7a18a8b522210ebb87bdf3d741e99c91d
    - path: beads/gct-p3x
      hash: bead:gct-p3x
    - path: git/greet-script
      hash: git:1aec19a6ca01d6cb7cac9f2676807a6ba7176891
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

# greet-uppercase-option Implementation Plan

Spec: docs/design/specs/greet-uppercase-option

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `scripts/greet.sh`に、挨拶の行全体を大文字で出す`-u`のオプション（`HELLO, ALICE!`）を足し、`scripts/greet.test.sh`に`-u`と`-u Alice`の2つのケースを足す。

**Architecture:** `greet.sh`の先頭で`while getopts u opt`のループと`shift $((OPTIND - 1))`でオプションを解析し、その後は今までどおり`name=${1:-world}`で名前を決める。`-u`のときだけ、今までと同じ`printf`の出力を`tr '[:lower:]' '[:upper:]'`に通す。知らないオプションは、stderrに使い方の行を出して2で終わる。`greet.test.sh`は構造を変えず、既存の`assert_output`の呼び出しを2行足すだけにする（設計の案A）。

**Tech Stack:** POSIX sh（dev containerの`/bin/sh`はdash）、`getopts`・`printf`・`tr`などのPOSIXの標準の道具だけ。

---

## Summary

bead gct-p3xの依頼を、承認済みの要件（`docs/design/specs/greet-uppercase-option/requirements.md`のREQ-001〜REQ-008）どおりに実装する計画。実装の作業は`### Task 1`の1つだけで、既存の`scripts/greet.sh`と`scripts/greet.test.sh`を変更する。テスト駆動で進める（`-u`のケースを先に足し、今の`greet.sh`で失敗するのを見てから実装する）。

この変更は、まだmainにマージされていないブランチ`greet-script`（gct-490、ワークフローgct-7pd）の上に積む。実装はそのブランチの内容（`scripts/greet.sh`と`scripts/greet.test.sh`があり、オプション解析が無い状態）から始める。

このformula（superpowers-build）の流れ（prepare・requirements・plan・plan-review・decompose・implement・summarize-implementation・review・finalize・publish）は、formula自身が段として進める。この計画はその中のplanの段の成果物で、実装の作業として分解されるのは`### Task 1`だけ。ブランチの作成・push・PRの作成は後の段（publish）が行い、この計画の作業には含めない。

### 要件と作業の対応

| ID | Status | Task | 確かめ方 |
|----|--------|------|----------|
| REQ-001 | covered | Task 1 | Step 3・Step 7（モード755、1行目、ヘッダーのコメントの使い方、bashismが無い） |
| REQ-002 | covered | Task 1 | Step 3・Step 5（`getopts`と`shift`、`-uu`、`--`、名前の後の`-u`、余分な引数） |
| REQ-003 | covered | Task 1 | Step 4・Step 5（既存の2ケース、空の名前、`100%`、`a\b`、stderrが空） |
| REQ-004 | covered | Task 1 | Step 4・Step 5（`-u`、`-u Alice`、`-u ''`、`-u '100%'`、stderrが空） |
| REQ-005 | covered | Task 1 | Step 5（`-x`でstdoutが空、stderrの最後の行が使い方、終了ステータス2） |
| REQ-006 | covered | Task 1 | Step 1・Step 7（テストのファイルの構造が変わらず、差分が2行の追加だけ） |
| REQ-007 | covered | Task 1 | Step 2・Step 4・Step 6（失敗の2行と`exit=1`、成功の4行と`exit=0`） |
| REQ-008 | covered | Task 1 | Step 7（英語のコメント、変更の範囲、依存・CI・helperを足さない、markdownlint） |

## Current System

- ブランチ`greet-script`（コミット`1aec19a`）に、`scripts/greet.sh`と`scripts/greet.test.sh`がある。どちらもモード755で、1行目は`#!/bin/sh`。
- 今の`scripts/greet.sh`は8行で、オプション解析が無い。`name=${1:-world}`で第1引数（無い・空なら`world`）を名前にし、`printf 'Hello, %s!\n' "$name"`で出す。第1引数より後は無視する。そのため`greet.sh -u`は`Hello, -u!`を出す。
- 今の`scripts/greet.test.sh`は、`script_dir`で自分の場所から`greet.sh`を探し、`assert_output <expected> [args...]`でstdoutを比べる。成功は`PASS: <description>`をstdoutに、失敗は`FAIL: <description>: expected '...', got '...'`をstderrに出す。`<description>`は引数が無ければ`no argument`、あれば`args: $*`。ケースは`assert_output 'Hello, world!'`と`assert_output 'Hello, Alice!' Alice`の2つ（36〜37行目）。最後に失敗の数で`All cases passed`（stdout、exit 0）か`<数> case(s) failed`（stderr、exit 1）を出す。
- dev containerの`/bin/sh`は`dash`（`/usr/bin/dash`）。`tr`は基本のイメージに入っている。bats・shunit2・shellcheckは入っていない。
- CI（`.github/workflows/ci.yml`）はPRで`**/*.md`に`markdownlint-cli2`を走らせるだけで、シェルのテストのジョブは無い。
- プロジェクトの規則: コードのコメントは英語で書く（`.claude/rules/shared/code-comments.md`）。planの中身は日本語で書く（`.claude/rules/shared/plans-maintenance.md`）。

## Proposed Implementation

変更するファイル:

| ファイル | 役目と変更 |
|----------|------------|
| `scripts/greet.sh` | `getopts u`のオプション解析を足し、`-u`のとき出力を`tr`で大文字にする。知らないオプションは使い方をstderrに出して2で終わる。ヘッダーのコメントに使い方を書く。モード755のまま |
| `scripts/greet.test.sh` | 既存の2ケースの後に`-u`のケースを2行足す。ほかは変えない。モード755のまま |

作るファイル・消すファイルは無い。

### Task 1: scripts/greet.sh に -u（大文字）のオプションを足し、テストのケースを足す

**Files:**

- Modify: `scripts/greet.test.sh:37`（既存の`assert_output 'Hello, Alice!' Alice`の直後に2行足す）
- Modify: `scripts/greet.sh:1-8`（ファイル全体を置き換える）
- Test: `scripts/greet.test.sh`

**受け入れ基準:** 上の「要件と作業の対応」の表の全てのIDについて、表の「確かめ方」の欄のStepが期待どおりの結果になること。

**始める前に:** 作業のツリーが`greet-script`の内容（`scripts/greet.sh`にオプション解析が無い状態）を持っていることを確かめる。`grep -c getopts scripts/greet.sh`が`0`を出し、`sh scripts/greet.test.sh`が`PASS:`の2行と`All cases passed`を出して0で終わればよい。

- [ ] **Step 1: 失敗するテストを先に足す**

`scripts/greet.test.sh`の`assert_output 'Hello, Alice!' Alice`の行の直後に、次の2行を足す。ほかの行は変えない。

```sh
assert_output 'HELLO, WORLD!' -u
assert_output 'HELLO, ALICE!' -u Alice
```

足した後、ケースの部分は次のようになる。

```sh
assert_output 'Hello, world!'
assert_output 'Hello, Alice!' Alice
assert_output 'HELLO, WORLD!' -u
assert_output 'HELLO, ALICE!' -u Alice
```

- [ ] **Step 2: テストが失敗するのを確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected: 今の`greet.sh`は`-u`を名前として扱うので、stdoutに`PASS: no argument`と`PASS: args: Alice`、stderrに次の3行が出て、`exit=1`になる。

```text
FAIL: args: -u: expected 'HELLO, WORLD!', got 'Hello, -u!'
FAIL: args: -u Alice: expected 'HELLO, ALICE!', got 'Hello, -u!'
2 case(s) failed
```

- [ ] **Step 3: 最小の実装を書く**

`scripts/greet.sh`の全体を次の内容に置き換える。既存のファイルに上書きするので、モード755はそのまま残る。

```sh
#!/bin/sh
# Print a greeting for the first operand, or for "world" when it is missing
# or empty. Operands after the first are ignored.
#
# Usage: greet.sh [-u] [name]
#   -u  Print the greeting in upper case.

upper=0
while getopts u opt; do
  case $opt in
    u) upper=1 ;;
    *)
      printf 'usage: greet.sh [-u] [name]\n' >&2
      exit 2
      ;;
  esac
done
shift $((OPTIND - 1))

name=${1:-world}

# Use printf with a fixed format so "%" and "\" in the name print literally.
if [ "$upper" -eq 1 ]; then
  printf 'Hello, %s!\n' "$name" | tr '[:lower:]' '[:upper:]'
else
  printf 'Hello, %s!\n' "$name"
fi
```

- [ ] **Step 4: テストが通るのを確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected（stdout）、stderrは空:

```text
PASS: no argument
PASS: args: Alice
PASS: args: -u
PASS: args: -u Alice
All cases passed
exit=0
```

- [ ] **Step 5: 要件の例を手で確かめる**

Run:

```bash
[ "$(sh scripts/greet.sh)" = 'Hello, world!' ] && echo ok-default
[ "$(sh scripts/greet.sh '')" = 'Hello, world!' ] && echo ok-empty
[ "$(sh scripts/greet.sh Alice)" = 'Hello, Alice!' ] && echo ok-alice
[ "$(sh scripts/greet.sh 'a\b')" = 'Hello, a\b!' ] && echo ok-backslash
[ "$(sh scripts/greet.sh -u)" = 'HELLO, WORLD!' ] && echo ok-upper
[ "$(sh scripts/greet.sh -u Alice)" = 'HELLO, ALICE!' ] && echo ok-upper-alice
[ "$(sh scripts/greet.sh -u '')" = 'HELLO, WORLD!' ] && echo ok-upper-empty
[ "$(sh scripts/greet.sh -u '100%')" = 'HELLO, 100%!' ] && echo ok-upper-percent
[ "$(sh scripts/greet.sh -uu)" = 'HELLO, WORLD!' ] && echo ok-uu
[ "$(sh scripts/greet.sh -- -u)" = 'Hello, -u!' ] && echo ok-dashdash
[ "$(sh scripts/greet.sh Alice -u)" = 'Hello, Alice!' ] && echo ok-after-name
[ "$(sh scripts/greet.sh -u Bob Carol)" = 'HELLO, BOB!' ] && echo ok-extra
sh scripts/greet.sh -u Alice >/dev/null 2>/tmp/greet-err.txt; echo "exit=$?"; test -s /tmp/greet-err.txt || echo stderr-empty
sh scripts/greet.sh -x >/tmp/greet-out.txt 2>/tmp/greet-err.txt; echo "exit=$?"
test -s /tmp/greet-out.txt || echo stdout-empty
tail -n 1 /tmp/greet-err.txt
rm -f /tmp/greet-out.txt /tmp/greet-err.txt
```

Expected: `ok-default`・`ok-empty`・`ok-alice`・`ok-backslash`・`ok-upper`・`ok-upper-alice`・`ok-upper-empty`・`ok-upper-percent`・`ok-uu`・`ok-dashdash`・`ok-after-name`・`ok-extra`が出る。`-u Alice`では`exit=0`と`stderr-empty`が出る。`-x`では`exit=2`・`stdout-empty`が出て、stderrの最後の行が`usage: greet.sh [-u] [name]`になる（その前の`getopts`自身の行、dashなら`Illegal option -x`は文言を問わない）。

- [ ] **Step 6: 別のディレクトリから実行しても同じ結果になるのを確かめる**

Run: `repo=$(pwd); (cd /tmp && sh "$repo/scripts/greet.test.sh"; echo "exit=$?")`

Expected: Step 4と同じ5行と`exit=0`。

- [ ] **Step 7: 書き方と変更の範囲を確かめる**

Run:

```bash
test -x scripts/greet.sh && test -x scripts/greet.test.sh && echo mode-ok
head -n 1 scripts/greet.sh scripts/greet.test.sh
grep -nE '\[\[|\$\{[A-Za-z_]+\^|typeset|local |function |declare |echo ' scripts/greet.sh scripts/greet.test.sh || echo no-bashisms
grep -n 'Usage: greet.sh \[-u\] \[name\]' scripts/greet.sh
git diff --stat
git diff scripts/greet.test.sh
git status --short
```

Expected:

- `mode-ok`が出て、両方のファイルの1行目が`#!/bin/sh`（REQ-001・REQ-006）。
- `no-bashisms`が出る（REQ-001・REQ-006）。
- ヘッダーのコメントの`Usage: greet.sh [-u] [name]`の行が見つかる（REQ-001）。
- `git diff scripts/greet.test.sh`は、`assert_output 'HELLO, WORLD!' -u`と`assert_output 'HELLO, ALICE!' -u Alice`の2行を足すだけの差分になる（REQ-006・REQ-007）。
- `git diff --stat`と`git status --short`に出るのは`scripts/greet.sh`と`scripts/greet.test.sh`だけ（planまでの段で作った`docs/`の成果物を除く）。`.github/workflows/`、`.devcontainer*`、パッケージの管理ファイルは変わっていない（REQ-008）。

さらに両方のファイルを読み、コメントが英語であることを確かめる（REQ-008）。shellcheckがその場にあれば`shellcheck -s sh scripts/greet.sh scripts/greet.test.sh`を走らせ、警告が無いことを確かめる（必須の依存にはしない）。Markdownを足した・変えた場合は、`npx markdownlint-cli2`でその`.md`ファイルを確かめる。

- [ ] **Step 8: コミットする**

プロジェクトの`git-spice-workflow` skillに従い、2つのファイルを1つのコミットにする（`-u`の実装と、それを確かめるテストのケースを同じコミットに入れる）。コミットメッセージは英語で、bodyを付ける。

```bash
git add scripts/greet.sh scripts/greet.test.sh
git-spice commit create -m "feat: add -u option to greet script for upper-case output" -m "Parse options with getopts in scripts/greet.sh. With -u the unchanged greeting is piped through tr, so the whole line is upper case (HELLO, ALICE!). An unknown option prints a usage line on stderr and exits 2, and -- ends options. Add the -u and -u Alice cases to scripts/greet.test.sh. Requested by gct-p3x."
```

Expected: コミットができ、`git show --stat HEAD`に2つのファイルが出て、どちらもモード`100755`のまま（`git show HEAD --summary`にmode changeが出ない）。

## Non-Goals

- `-u`以外のオプション（`-h`など）。足すときは`getopts`の文字列と`case`の枝を1つ足せばよい（TS-1）。
- 非ASCIIの文字の大文字化。`tr '[:lower:]' '[:upper:]'`のロケールでの振る舞いに任せ、決めない。
- 名前の後に書いたオプション（`greet.sh Alice -u`）の解釈。POSIXの`getopts`どおり、無視する引数として扱う。
- 新しいテストのhelper（stderrや終了ステータスを比べるもの）。知らないオプション・`--`・`-u ''`はStep 5で手で確かめるだけにする。
- `scripts/greet.test.sh`を走らせるCIのジョブ。CIはmarkdownlintだけのまま。
- シェルのテストのフレームワークの導入、shellcheckを必須の依存にすること。

## Verification

実装の後、次の全てが成り立つことを確かめる。

- `sh scripts/greet.test.sh`がリポジトリの根から実行しても、`/tmp`から絶対パスで実行しても、`PASS:`の4行と`All cases passed`を出して0で終わる（REQ-007）。Task 1のStep 4・Step 6。
- `-u`の実装が無い状態（`greet-script`の`greet.sh`）では、`greet.test.sh`が`-u`と`-u Alice`の`FAIL:`の行を出して1で終わる（REQ-007）。Task 1のStep 2。
- 要件のExample Mappingの各行が、Task 1のStep 5の期待どおりになる（REQ-002〜REQ-005）。`-u`を付けない出力は今までと同じ（REQ-003）。
- 両方のファイルがモード755で、1行目が`#!/bin/sh`で、POSIX shの書き方だけを使い、`greet.sh`のヘッダーのコメントに使い方がある（REQ-001・REQ-006）。Task 1のStep 7。
- テストのファイルの差分が2行の追加だけで、コメントが英語で、依存・CIのジョブ・helperを足しておらず、`scripts/`の外のファイル（このワークフローの`docs/`を除く）を変えていない。足した・変えたMarkdownがmarkdownlintを通る（REQ-008）。Task 1のStep 7。

mainへのマージの後でないと確かめられない項目は無いので、`Post-merge Checks`の節は作らない。

## Decision Log

- 実装の作業は`### Task 1`の1つにした。理由: 変更は2つの小さなシェルのファイルで、テストのケースと実装を1つのTDDの流れで作るのが自然で、分けると片方だけではテストが通らない。planの段のbeadの説明には「build fixtureでは`slugger.py`/`slugify()`の1つの作業」とあるが、承認済みの要件（gct-p3x、REQ-001〜REQ-008）が対象にしているのは`scripts/greet.sh`と`scripts/greet.test.sh`なので、要件に従いその作業を1つ書いた。`slugger.py`はこのリポジトリに無く、要件にも出てこない。
- 知らないオプションの処理は、`getopts`の`case`の`*)`の枝に直接書き、使い方を出す関数は作らない。理由: 使い方を出す場所は1か所だけで、関数にする理由が無い（YAGNI）。`getopts`の文字列は`u`のまま（先頭に`:`を付けない）にし、`getopts`自身の診断の行も出す。REQ-005がその行を許している。
- `-u`の状態は`upper=0`/`upper=1`の変数で持ち、`[ "$upper" -eq 1 ]`で分ける。理由: POSIX shに真偽の型が無く、`-u`を繰り返しても（`-uu`）同じ値になる（REQ-002）。
- `-u`のときは`printf`の出力を`tr`に通し、`printf`の書式（`'Hello, %s!\n'`）は`-u`の有無で変えない。理由: 設計の案Aと要件（REQ-004）が「同じ`printf`の出力を`tr`に通す」と決めていて、`%`と`\`をそのまま出す性質も保たれる。
- コメントの`# Use printf with a fixed format ...`は、`if`の前に1つだけ置く。理由: 2つの`printf`の両方に当てはまる説明で、重ねて書く必要が無い。
- この計画の案のコードは、計画を書く前にdashで試し、Step 2・Step 4・Step 5の期待どおりの出力（`-x`でのdashの`Illegal option -x`を含む）になるのを確かめた。
- コミットのtypeは`feat`にした。理由: 開発者が使えるオプションを足す変更で、`git-spice-workflow` skillの基準ではエンドユーザーが触れる機能が増える変更にあたる。
- 前提のブランチ`greet-script`がmainにマージされていないので、この変更はその上に積む。どのブランチで実装し、PRをどう積むかは後の段（implement・publish）が決める。
