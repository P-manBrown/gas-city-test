---
schema: gc.build.plan.v1
workflow:
  id: gct-q58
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
      hash: sha256:59a422c47faebe5651554ab93a6da0012413a7135577542fc0916795b4f1889c
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009, REQ-010]
    - path: docs/design/specs/greet-script/brainstorming/design-candidate.md
      hash: sha256:db6360d93edfdb7941177c737f85e21ff6025594028435001d2dd4281292d1bd
    - path: beads/gct-jmv
      hash: bead:gct-jmv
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
      status: out_of_scope
      rationale: Owned by bead gct-9vy (the -u option); requirements mark it out of scope for gct-jmv.
---

# greet-script Implementation Plan

Spec: docs/design/specs/greet-script

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `scripts/greet.sh`（`Hello, <name>!`、引数が無いか空なら`Hello, world!`を出す）と、フレームワークを使わないPOSIX shのテスト`scripts/greet.test.sh`（5件）を追加する。

**Architecture:** `greet.sh`は`name=${1:-world}`と`printf 'Hello, %s!\n' "$name"`だけの最小のスクリプト。`greet.test.sh`は自分の置き場所から`greet.sh`を探し、`sh "$dir/greet.sh" ...`で走らせて、stdoutと終了ステータスを`check`という1つの関数で比べる。オプションの解析は入れない（`-u`はbead `gct-9vy`が担当）。

**Tech Stack:** POSIX sh（dev containerの`/bin/sh`は`dash`）、POSIXのユーティリティ（`printf`・`dirname`・`cd`・`pwd`）。テストフレームワーク・`shellcheck`は使わない。

---

## Summary

bead `gct-jmv`（input convoy `gct-k80`）の実装の計画。承認済みの要件`docs/design/specs/greet-script/requirements.md`（REQ-001〜REQ-009）を、実装のタスク1つ（Task 1）で満たす。REQ-010（`-u`オプション）は対象外で、bead `gct-9vy`が担当する。

追加するファイルは`scripts/greet.sh`と`scripts/greet.test.sh`の2つだけで、どちらもmode 755。TDDで進める。先にテストを書いて失敗（red）を確かめてから、スクリプトを足して成功（green）を確かめる。

Superpowersのbuildの流れ（prepare・requirements・plan・plan-review・decompose・implement・summarize-implementation・review・finalize・publish）は、このformula（`superpowers-build`）が段として回す。そのため、これらは`### Task N`にしない。流れとこの計画の対応は次のとおり。

| 段 | この計画との関係 |
| --- | --- |
| plan-review | この計画の文書をレビューする |
| decompose | `### Task 1`だけを実装のbeadに分ける |
| implement | Task 1の手順を、計画のブランチの上で実行する |
| review・finalize・publish | 1つの計画を1つのPRとして出す（City rule 1） |

## Current System

- リポジトリは試し用の種のリポジトリで、commitは2つだけ（`74a3adf`・`3b2d321`）。中身は`.claude/`のrules・skills、`.devcontainer*`、`.github/`（PRのテンプレート・CI）、`README.md`、`.markdownlint-cli2.jsonc`だけ。
- `scripts/`ディレクトリは無い。シェルのスクリプトもテストもまだ無い。
- CI（`.github/workflows/ci.yml`）は、PRで`**/*.md`に`markdownlint-cli2`を走らせるだけ。シェルのテストはCIで走らない。
- dev containerは`javascript-node:1-22-bookworm`で、`/bin/sh`は`/usr/bin/dash`。`dash`はPATHにある。`shellcheck`は入っていない。
- `git config core.fileMode`は`true`なので、`chmod 755`はmodeの`100755`としてgitに記録される。
- 当てはまるプロジェクトのルール: `.claude/rules/shared/code-comments.md`（コードのコメントは英語で書く）。

## Proposed Implementation

### ファイルの構成

| ファイル | 作るか直すか | 役割 |
| --- | --- | --- |
| `scripts/greet.test.sh` | 作る（mode 755） | `greet.sh`の振る舞いを5件で固定する、フレームワークを使わないテスト |
| `scripts/greet.sh` | 作る（mode 755） | 1つめの引数、無いか空なら`world`へのあいさつを1行出す |

ほかのファイル（`.github/`・lefthook・`README.md`）は変えない（REQ-009）。

### Task 1: Add scripts/greet.sh with its POSIX sh test

**Files:**
- Create: `scripts/greet.test.sh`
- Create: `scripts/greet.sh`
- Test: `scripts/greet.test.sh`

**Requirements:** REQ-001〜REQ-009（REQ-010は対象外）

- [ ] **Step 1: 失敗するテストを書く**

`scripts/greet.test.sh`を次の内容で作る（説明の文言も含めてこのとおりに書く）。

```sh
#!/bin/sh
# Tests for greet.sh. Run with: sh scripts/greet.test.sh
set -u

dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
greet="$dir/greet.sh"
failures=0

# check DESC EXPECTED [ARGS...]: run greet.sh with ARGS and compare stdout and exit status.
check() {
  desc=$1
  expected=$2
  shift 2
  actual=$(sh "$greet" "$@")
  status=$?
  if [ "$status" -eq 0 ] && [ "$actual" = "$expected" ]; then
    printf 'ok - %s\n' "$desc"
  else
    printf 'not ok - %s\n' "$desc"
    printf '  expected: %s (exit 0)\n  actual:   %s (exit %s)\n' "$expected" "$actual" "$status"
    failures=$((failures + 1))
  fi
}

check 'no argument greets world' 'Hello, world!'
check 'name argument greets name' 'Hello, Alice!' Alice
check 'empty argument greets world' 'Hello, world!' ''
check 'name with spaces is kept intact' 'Hello, Jane Doe!' 'Jane Doe'
check 'extra arguments are ignored' 'Hello, Alice!' Alice Bob

[ "$failures" -eq 0 ]
```

注意:

- `set -e`は使わない。1件が失敗しても残りの件を走らせるため（REQ-007）。
- `greet.sh`は`sh`で走らせる。呼ぶ人のログインシェルや実行権限に左右されないため。
- bashism（`[[ ]]`・配列・`local`・`function`・`$'...'`・`echo -e`・`source`）は使わない。

実行権限を付ける。

```bash
chmod 755 scripts/greet.test.sh
```

- [ ] **Step 2: テストが失敗することを確かめる（red）**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected: 5件すべてが`not ok - ...`になり、それぞれに`expected:`・`actual:`の行が付く。最後に`exit=1`。stderrには、件ごとに`sh: 0: cannot open .../scripts/greet.sh: No such file`が出る。例:

```text
not ok - no argument greets world
  expected: Hello, world! (exit 0)
  actual:    (exit 2)
...
not ok - extra arguments are ignored
  expected: Hello, Alice! (exit 0)
  actual:    (exit 2)
exit=1
```

5件すべてが走って`exit=1`で終わることが、AC-7の確かめになる。

- [ ] **Step 3: 最小の実装を書く**

`scripts/greet.sh`を次の内容で作る。

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when it is absent or empty.
set -eu

name=${1:-world}
printf 'Hello, %s!\n' "$name"
```

注意:

- `set -eu`の`-u`はシェルのnounsetで、コマンドラインの`-u`オプション（REQ-010）とは関係ない。`${1:-world}`は`$1`が無くてもnounsetに引っかからない。
- 名前は`printf '%s'`でそのまま出す。`echo`は使わない（`%`・バックスラッシュ・先頭の`-`を解釈させないため。REQ-003）。
- オプションの解析（`getopts`・`--`・`--help`）は入れない。`gct-9vy`が、`name=`の行の前に`getopts`のループを足せる形のままにしておく。

実行権限を付ける。

```bash
chmod 755 scripts/greet.sh
```

- [ ] **Step 4: テストが通ることを確かめる（green）**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected:

```text
ok - no argument greets world
ok - name argument greets name
ok - empty argument greets world
ok - name with spaces is kept intact
ok - extra arguments are ignored
exit=0
```

続けて、`dash`と、リポジトリの根でない作業ディレクトリでも確かめる（REQ-008・AC-6）。

Run:

```bash
dash scripts/greet.test.sh; echo "exit=$?"
repo=$(pwd); (cd /tmp && sh "$repo/scripts/greet.test.sh"; echo "exit=$?")
(cd /tmp && dash "$repo/scripts/greet.test.sh"; echo "exit=$?")
```

Expected: どれも5件の`ok - ...`と`exit=0`。

- [ ] **Step 5: スクリプトを直接確かめる（AC-2〜AC-4）**

Run:

```bash
sh scripts/greet.sh 2>/tmp/greet.err; echo "exit=$?"; wc -c </tmp/greet.err
sh scripts/greet.sh Alice; echo "exit=$?"
sh scripts/greet.sh ''; echo "exit=$?"
sh scripts/greet.sh 'Jane Doe'; echo "exit=$?"
sh scripts/greet.sh Alice Bob; echo "exit=$?"
```

Expected（順に）:

```text
Hello, world!
exit=0
0
Hello, Alice!
exit=0
Hello, world!
exit=0
Hello, Jane Doe!
exit=0
Hello, Alice!
exit=0
```

- [ ] **Step 6: ステージしてmodeと差分を確かめる（AC-1・AC-5・AC-8）**

Run:

```bash
git add scripts/greet.sh scripts/greet.test.sh
git ls-files -s scripts/
head -n 1 scripts/greet.sh scripts/greet.test.sh
git diff --cached --name-only
grep -nE '\[\[|^[[:space:]]*local |^[[:space:]]*function |\$'"'"'|echo -e|^[[:space:]]*source ' scripts/greet.sh scripts/greet.test.sh; echo "bashism-grep-exit=$?"
```

Expected:

- `git ls-files -s scripts/`の2行がどちらも`100755`で始まる。
- 両ファイルの1行めが`#!/bin/sh`。
- `git diff --cached --name-only`は`scripts/greet.sh`と`scripts/greet.test.sh`の2行だけ（`.github/`・lefthook・`README.md`が無い）。
- bashismのgrepは何も出さず、`bashism-grep-exit=1`。
- コメントはすべて英語（目で確かめる）。

- [ ] **Step 7: コミットする**

`git-spice-workflow` skillに従い、計画のブランチの上で`git-spice commit create`を使う。コミットメッセージは英語で、bodyを付ける。コミットの前に、メッセージ全文の日本語訳を示す。

```bash
git-spice commit create -m "feat(scripts): add greet.sh with POSIX sh test" -m "Add scripts/greet.sh, which prints 'Hello, <name>!' for its first argument and 'Hello, world!' when the argument is absent or empty, for bead gct-jmv.

Add scripts/greet.test.sh, a framework-free POSIX sh test that pins five cases (no argument, name, empty argument, name with spaces, extra arguments) and checks both stdout and exit status. Option parsing such as -u is left to gct-9vy."
```

Expected: コミットが1つでき、`git status --short scripts/`が空になる。

**Acceptance criteria（Task 1）:**

- AC-1〜AC-8（`requirements.md`の「Acceptance Criteria」）をすべて満たす。
- `scripts/`の下のファイルは`greet.sh`と`greet.test.sh`の2つだけで、どちらもmode `100755`。
- `sh`・`dash`のどちらでも、リポジトリの根からでもほかのディレクトリからでも、`scripts/greet.test.sh`が5件の`ok`を出して終了ステータス0で終わる。

### Coverage

| ID | Status | Task / Evidence |
| --- | --- | --- |
| REQ-001 | covered | Task 1 Step 3・Step 6（AC-1） |
| REQ-002 | covered | Task 1 Step 1・Step 4・Step 5（AC-2、件`no argument greets world`） |
| REQ-003 | covered | Task 1 Step 1・Step 4・Step 5（AC-3、件`name argument greets name`） |
| REQ-004 | covered | Task 1 Step 1・Step 4・Step 5（AC-4、件`empty argument greets world`） |
| REQ-005 | covered | Task 1 Step 1・Step 4・Step 5（AC-4、件`name with spaces is kept intact`） |
| REQ-006 | covered | Task 1 Step 1・Step 4・Step 5（AC-4、件`extra arguments are ignored`） |
| REQ-007 | covered | Task 1 Step 1・Step 2・Step 4・Step 6（AC-5・AC-6・AC-7） |
| REQ-008 | covered | Task 1 Step 4（AC-6） |
| REQ-009 | covered | Task 1 Step 6（AC-8） |
| REQ-010 | out_of_scope | bead `gct-9vy`が担当 |

## Non-Goals

- `-u`（大文字にする）オプションと、すべてのオプションの解析（`getopts`・`--help`・`--`）。bead `gct-9vy`が担当する（REQ-010）。それまでは、`-`で始まる引数もただの名前として扱う（`greet.sh -u`は`Hello, -u!`）。この件はテストで固定しない。
- 2つめ以降の引数をあいさつに使うこと（すべての引数をつなげる等）。
- `scripts/*.test.sh`をCI・lefthookで走らせることと、`checks`のまとめのjobを足すこと。これは`gct`のrigの技術的負債で、brainstormingの段でmayorへ提案のメールを送ってある（City rule 2）。このPRには入れない。
- `README.md`ほか、利用者向けの文書の変更。
- `-`で始まる名前・`%`やバックスラッシュを含む名前・改行を含む名前の振る舞いをテストで固定すること。

## Verification

実装の後、計画のブランチの先端で次を確かめる。Task 1のStep 4〜Step 6と同じコマンドで、受け入れ基準を1件ずつ判定する。

1. `sh scripts/greet.test.sh`と`dash scripts/greet.test.sh`が、どちらも5件の`ok - ...`を出して終了ステータス0で終わる（AC-6）。
2. 同じことを`/tmp`から絶対パスで走らせても成り立つ（AC-6）。
3. `greet.sh`を一時的に壊すと（例: `printf`の文言を変える）、テストが`not ok - ...`と期待値・実際の値を出し、5件すべてを走らせて終了ステータス1で終わる（AC-7）。確かめたら元に戻し、作業ツリーに差分を残さない。TDDのredの段（Task 1 Step 2）の記録で代えてもよい。
4. `sh scripts/greet.sh`・`Alice`・`''`・`'Jane Doe'`・`Alice Bob`の出力と終了ステータスが、`requirements.md`の「Example Mapping」の表と一致し、stderrが空（AC-2〜AC-4）。
5. `git ls-files -s scripts/`が2つとも`100755`で、両ファイルの1行めが`#!/bin/sh`、bashismが無く、コメントが英語（AC-1・AC-5）。
6. `git diff --name-only main...HEAD`に`.github/`・lefthookのファイル・`README.md`が無い。出るのは`scripts/greet.sh`・`scripts/greet.test.sh`と`docs/design/`の下のworkflowの成果物だけ（AC-8）。

この計画には、mainへのマージ後でないと確かめられない項目は無い。そのため`Post-merge Checks`の節は作らない。

### Risks

- テストは`$(...)`で末尾の改行を落としてから比べるので、余分な空行を出しても見逃す。`greet.sh`は`printf`を1回だけ呼ぶので、作りの上では起きない。コードレビューで確かめる。
- テストはCIで走らないので、後の変更で壊れても、だれかが手で走らせるまで気づかない。mayorへの提案で追跡する。

## Decision Log

- **実装のタスクは1つ（Task 1）にする。** `greet.sh`と`greet.test.sh`は一緒に変わり、合わせて約35行しかない。TDDの手順（テストを先に書いてredを確かめ、実装してgreenを確かめる）は、1つのタスクの中のステップで表す。タスクを分けると、テストだけで実装の無い、失敗する状態のbeadができてしまう。
- **コミットはTask 1の終わりに1つだけ作る。** red・greenの途中の状態はコミットしない。テストと実装を1つの決定（`gct-jmv`の実装）としてまとめ、コミットの中身を単一の目的に絞るため（`git-spice-workflow`のコミット内容ルール）。
- **コミットのtypeは`feat(scripts)`にする。** 利用者が走らせられるスクリプトが増えるため。PRのタイトルのtypeは、publishの段で`git-spice-workflow`の基準に従って決める。
- **ブランチの作成・push・PRはタスクにしない。** これらはformulaのimplement・publishの段が受け持つ。City rule 1に従い、この計画は1つのPRとして出す。
- **テスト・スクリプトの中身は、承認済みの設計（design candidateのApproach A）のとおりに固定して書く。** 計画を作る段で、一時ディレクトリで同じ中身を走らせて確かめた。`greet.sh`が無い状態で5件の`not ok`と終了ステータス1、`greet.sh`を足した状態で`sh`・`dash`ともに5件の`ok`と終了ステータス0になった。
- **計画の本文は日本語で書き、節の見出し（`Summary`等）は英語のままにする。** `.claude/rules/shared/plans-maintenance.md`は内容を日本語で書くよう求めている。一方、`gc.build.plan.v1`の検証は英語の節の見出しを求めている。そのため見出しだけ英語にする。
- **beadの記述にある`slugger.py`・`slugify()`の例は使わない。** これはbuildのfixtureについての注意で、承認済みの要件（`gct-jmv`の`greet.sh`）が別の実装を求めているため。

## Open Questions

なし。要件の段で、beadの文面が決めていない点（空の引数・余分な引数・出し方・空白を含む名前・テストからの走らせ方・報告の形）はすべて決まっている。
