---
schema: gc.build.plan.v1
workflow:
  id: gct-5bv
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
      hash: sha256:c3ea006a56d4f004689ebe8d3922b915f262374ef2730227d861f3d72eb81193
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009, REQ-010, REQ-011, REQ-012]
    - path: docs/design/specs/greet-uppercase-option/brainstorming/design-candidate.md
      hash: sha256:6aacb46d0d49ad1cc179111b00b46d7b9a8f09a58458deb708241f8bfff78085
    - path: beads/gct-9vy
      hash: bead:gct-9vy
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
      status: covered
    - id: REQ-011
      status: covered
    - id: REQ-012
      status: covered
---

# greet-uppercase-option Implementation Plan

Spec: docs/design/specs/greet-uppercase-option

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `scripts/greet.sh`に、あいさつの行全体を大文字にする`-u`オプションを足し、`scripts/greet.test.sh`に7件のテストと1つのヘルパー`check_usage_error`を足す（合わせて12件）。

**Architecture:** `greet.sh`の先頭で`getopts u`のループを回してフラグ`upper`を立て、`shift $((OPTIND - 1))`で解析したオプションを落とす。あいさつは`"Hello, ${1:-world}!"`で作り、`upper=1`のときだけ`tr '[:lower:]' '[:upper:]'`に流す。知らないオプションは、使い方の行をstderrに出して終了ステータス2で終わる。`--`より後ろの引数は、`-`で始まっていても名前として扱う。

**Tech Stack:** POSIX sh（dev containerの`/bin/sh`は`dash`）、`sh`の組み込みコマンド（`getopts`・`printf`等）と`tr`。テストは今までどおり`printf`・`dirname`・`cd`・`pwd`だけを使う。テストフレームワーク・`shellcheck`は使わない。

---

## Summary

bead `gct-9vy`（「Add -u upper-case option to scripts/greet.sh」、input convoy `gct-7uv`）の実装の計画。承認済みの要件`docs/design/specs/greet-uppercase-option/requirements.md`（REQ-001〜REQ-012）を、実装のタスク1つ（Task 1）で満たす。

変えるファイルは`scripts/greet.sh`と`scripts/greet.test.sh`の2つだけで、どちらもmode 755のまま。TDDで進める。先にテストを足して、変える前の`greet.sh`で失敗（red）を確かめる。その後で`greet.sh`を変えて成功（green）を確かめる。

ベースのブランチは`feat/greet-script`（まだmainへマージされていない）。この計画の作業は、その上に積む1つのPRとして出す（City rule 1、REQ-012）。

Superpowersのbuildの流れ（prepare・requirements・plan・plan-review・decompose・implement・summarize-implementation・review・finalize・publish）は、このformula（`superpowers-build`）が段として回す。そのため、これらは`### Task N`にしない。流れとこの計画の対応は次のとおり。

| 段 | この計画との関係 |
| --- | --- |
| plan-review | この計画の文書をレビューする |
| decompose | `### Task 1`だけを実装のbeadに分ける |
| implement | Task 1の手順を、`feat/greet-script`の上に積んだ計画のブランチで実行する |
| review・finalize・publish | 1つの計画を1つのPRとして、`feat/greet-script`をベースに出す（City rule 1） |

## Current System

- `feat/greet-script`（先端`fb7b7c5`）には、`scripts/greet.sh`と`scripts/greet.test.sh`がある。どちらもmode `100755`。このブランチはまだmainへマージされていない。mainには`scripts/`ディレクトリが無い。
- いまの`scripts/greet.sh`（6行）は次のとおり。オプションの解析は無い。`-`で始まる引数も名前として扱う（`greet.sh -u`は`Hello, -u!`を出す）。

  ```sh
  #!/bin/sh
  # Print a greeting for the first argument, or for "world" when it is absent or empty.
  set -eu

  name=${1:-world}
  printf 'Hello, %s!\n' "$name"
  ```

- いまの`scripts/greet.test.sh`は、`check DESC EXPECTED [ARGS...]`というヘルパー1つで5件を確かめる。`check`は`sh "$greet" "$@"`のstdoutと終了ステータス0を比べ、件ごとに`ok - ...`か`not ok - ...`を出す。最後の行は`[ "$failures" -eq 0 ]`。`set -e`は使っていない（1件が失敗しても残りの件を走らせるため）。
- CI（`.github/workflows/ci.yml`）は`**/*.md`に`markdownlint-cli2`を走らせるだけ。シェルのテストはCIで走らない。CIでテストを走らせる件は、mayorへ`gct`の技術的負債として提案済み（ブランチ`docs/record-ci-missing-shell-tests`）。
- dev containerの`/bin/sh`は`/usr/bin/dash`で、`dash`はPATHにある。`shellcheck`は入っていない。
- 当てはまるプロジェクトのルール: `.claude/rules/shared/code-comments.md`（コードのコメントは英語で書く）。

## Proposed Implementation

### ファイルの構成

| ファイル | 作るか直すか | 役割 |
| --- | --- | --- |
| `scripts/greet.test.sh` | 直す（mode 755のまま） | ヘルパー`check_usage_error`と7件を、今の5件の後ろ、最後の失敗数のチェックの前に足す |
| `scripts/greet.sh` | 直す（mode 755のまま） | `getopts u`のループ・`usage`関数・`tr`での大文字化を足す |

ほかのファイル（`.github/`・lefthook・`README.md`）は変えない（REQ-012）。

### Task 1: Add the -u upper-case option to scripts/greet.sh with tests

**Files:**
- Modify: `scripts/greet.test.sh:30`（最後の行`[ "$failures" -eq 0 ]`の前に足す。1〜29行めは変えない）
- Modify: `scripts/greet.sh:1-6`（ファイル全体を置き換える）
- Test: `scripts/greet.test.sh`

**Requirements:** REQ-001〜REQ-012

**前提:** 作業のブランチは`feat/greet-script`の上に積んである（`git log --oneline -1 feat/greet-script`が`fb7b7c5`で、`git merge-base --is-ancestor feat/greet-script HEAD`が成功する）。`git status --short scripts/`が空。

- [ ] **Step 1: 失敗するテストを書く**

`scripts/greet.test.sh`の最後の行`[ "$failures" -eq 0 ]`の直前（`check 'extra arguments are ignored' ...`の行と空行の後ろ）に、次のブロックを足す。説明の文言も含めて、このとおりに書く。今の1〜29行め（`check`ヘルパーと5件）は1文字も変えない（REQ-010・AC-5）。

```sh
# check_usage_error DESC [ARGS...]: run greet.sh with ARGS and expect exit status 2 and no stdout.
check_usage_error() {
  desc=$1
  shift
  actual=$(sh "$greet" "$@" 2>/dev/null)
  status=$?
  if [ "$status" -eq 2 ] && [ -z "$actual" ]; then
    printf 'ok - %s\n' "$desc"
  else
    printf 'not ok - %s\n' "$desc"
    printf '  expected: no output (exit 2)\n  actual:   %s (exit %s)\n' "$actual" "$status"
    failures=$((failures + 1))
  fi
}

check 'upper-case option without name greets WORLD' 'HELLO, WORLD!' -u
check 'upper-case option with name' 'HELLO, ALICE!' -u Alice
check 'upper-case option with empty argument greets WORLD' 'HELLO, WORLD!' -u ''
check 'upper-case option keeps spaces' 'HELLO, JANE DOE!' -u 'Jane Doe'
check 'option after name is an ignored extra argument' 'Hello, Alice!' Alice -u
check 'double dash lets a name start with a dash' 'Hello, -u!' -- -u
check_usage_error 'unknown option is a usage error' -x

```

足した後のファイルの末尾は次のようになる（最後の行は今の`[ "$failures" -eq 0 ]`のまま）。

```sh
check 'extra arguments are ignored' 'Hello, Alice!' Alice Bob

# check_usage_error DESC [ARGS...]: run greet.sh with ARGS and expect exit status 2 and no stdout.
check_usage_error() {
  ...
}

check 'upper-case option without name greets WORLD' 'HELLO, WORLD!' -u
...
check_usage_error 'unknown option is a usage error' -x

[ "$failures" -eq 0 ]
```

注意:

- `check_usage_error`はstderrを`2>/dev/null`で捨てる。`getopts`が出す診断の文言はシェルごとに違う（`dash`は`Illegal option -x`）ため、テストではstderrの文言を比べない（TS-3）。
- `set -e`は足さない。12件すべてを走らせるため（REQ-010）。
- bashism（`[[ ]]`・配列・`local`・`function`・`$'...'`・`echo -e`・`source`）は使わない。

modeが変わっていないことを確かめる。

```bash
git diff --summary scripts/greet.test.sh
```

Expected: `mode change`の行が出ない。

- [ ] **Step 2: テストが失敗することを確かめる（red、AC-10）**

`scripts/greet.sh`はまだ変えない。

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected（計画を作る段で、同じ中身を一時ディレクトリで走らせて確かめた出力）:

```text
ok - no argument greets world
ok - name argument greets name
ok - empty argument greets world
ok - name with spaces is kept intact
ok - extra arguments are ignored
not ok - upper-case option without name greets WORLD
  expected: HELLO, WORLD! (exit 0)
  actual:   Hello, -u! (exit 0)
not ok - upper-case option with name
  expected: HELLO, ALICE! (exit 0)
  actual:   Hello, -u! (exit 0)
not ok - upper-case option with empty argument greets WORLD
  expected: HELLO, WORLD! (exit 0)
  actual:   Hello, -u! (exit 0)
not ok - upper-case option keeps spaces
  expected: HELLO, JANE DOE! (exit 0)
  actual:   Hello, -u! (exit 0)
ok - option after name is an ignored extra argument
not ok - double dash lets a name start with a dash
  expected: Hello, -u! (exit 0)
  actual:   Hello, --! (exit 0)
not ok - unknown option is a usage error
  expected: no output (exit 2)
  actual:   Hello, -x! (exit 0)
exit=1
```

`ok`が6件（今の5件と`Alice -u`の件）、`not ok`が6件（`-u`の4件・`--`の件・知らないオプションの件）で、12件すべてが走って`exit=1`で終わる。`Alice -u`の件は今の振る舞いを固定する件なので、redの段でも通るのが正しい。

- [ ] **Step 3: 最小の実装を書く**

`scripts/greet.sh`の中身全体を次の内容で置き換える（ファイルを消して作り直さず、上書きしてmode 755を保つ）。

```sh
#!/bin/sh
# Print a greeting for the first operand, or for "world" when it is absent or empty.
# With -u, print the greeting in upper case.
set -eu

# usage: print the usage line to stderr.
usage() {
  printf 'usage: greet.sh [-u] [name]\n' >&2
}

upper=0
while getopts u opt; do
  case $opt in
    u) upper=1 ;;
    *) usage; exit 2 ;;
  esac
done
shift $((OPTIND - 1))

greeting="Hello, ${1:-world}!"
if [ "$upper" -eq 1 ]; then
  printf '%s\n' "$greeting" | tr '[:lower:]' '[:upper:]'
else
  printf '%s\n' "$greeting"
fi
```

注意:

- `set -eu`の`-u`はシェルのnounsetで、コマンドラインの`-u`オプションとは関係ない。`${1:-world}`は、`shift`の後に引数が残っていなくてもnounsetに引っかからない。`getopts`がオプションの終わりで0以外を返しても、`while`の条件なので`-e`は働かない。
- 知らないオプションのとき、`getopts`は`opt`に`?`を入れて自分で診断をstderrに出す。その後で`usage`が使い方の行を出し、`exit 2`で終わる（REQ-009）。stdoutには何も出さない。
- 大文字化は`tr '[:lower:]' '[:upper:]'`で、行全体に対して、パイプで行う（REQ-005）。`$(...)`で受け取ってから出し直さない。出力のバイト列（末尾の改行1つ）をそのまま保つため。
- `"Hello, ${1:-world}!"`の`!`は、POSIX shのダブルクォートの中では文字どおりの`!`。
- オプション文字列は`u`だけ。`-uu`・`-u -u`はフラグを2回立てるだけで、1回と同じ（REQ-004）。
- コメントは英語で書く（`.claude/rules/shared/code-comments.md`）。

modeが変わっていないことを確かめる。

```bash
git diff --summary scripts/greet.sh
```

Expected: `mode change`の行が出ない。

- [ ] **Step 4: テストが通ることを確かめる（green、AC-9）**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected:

```text
ok - no argument greets world
ok - name argument greets name
ok - empty argument greets world
ok - name with spaces is kept intact
ok - extra arguments are ignored
ok - upper-case option without name greets WORLD
ok - upper-case option with name
ok - upper-case option with empty argument greets WORLD
ok - upper-case option keeps spaces
ok - option after name is an ignored extra argument
ok - double dash lets a name start with a dash
ok - unknown option is a usage error
exit=0
```

続けて`dash`でも確かめる。`bash`があれば`bash --posix`でも確かめる（任意）。

Run:

```bash
dash scripts/greet.test.sh; echo "exit=$?"
command -v bash >/dev/null && { bash --posix scripts/greet.test.sh; echo "exit=$?"; }
```

Expected: どちらも上と同じ12件の`ok - ...`と`exit=0`。

- [ ] **Step 5: スクリプトを直接確かめる（AC-2〜AC-4・AC-6・AC-7、stderrを含む）**

テストはstderrを確かめないので、ここで手で確かめる。

Run:

```bash
err=$(mktemp); out=$(mktemp)
sh scripts/greet.sh -u 2>"$err"; echo "exit=$? stderr-bytes=$(wc -c <"$err")"
sh scripts/greet.sh -u Alice 2>"$err"; echo "exit=$? stderr-bytes=$(wc -c <"$err")"
sh scripts/greet.sh -u ''; echo "exit=$?"
sh scripts/greet.sh -u 'Jane Doe'; echo "exit=$?"
sh scripts/greet.sh -uu Alice; echo "exit=$?"
sh scripts/greet.sh Alice -u; echo "exit=$?"
sh scripts/greet.sh -- -u; echo "exit=$?"
sh scripts/greet.sh -x >"$out" 2>"$err"; echo "exit=$? stdout-bytes=$(wc -c <"$out")"; cat "$err"
rm -f "$err" "$out"
```

Expected（順に）:

```text
HELLO, WORLD!
exit=0 stderr-bytes=0
HELLO, ALICE!
exit=0 stderr-bytes=0
HELLO, WORLD!
exit=0
HELLO, JANE DOE!
exit=0
HELLO, ALICE!
exit=0
Hello, Alice!
exit=0
Hello, -u!
exit=0
exit=2 stdout-bytes=0
<getopts の診断の行。dash では "...: Illegal option -x" のような文言>
usage: greet.sh [-u] [name]
```

最後の2行のうち、`getopts`の診断の文言はシェルによって違ってよい。`[-u]`を含む使い方の行が、診断の後に出ていればよい（REQ-009）。

- [ ] **Step 6: ステージしてmode・差分・bashismを確かめる（AC-1・AC-5・AC-8・AC-11）**

Run:

```bash
git add scripts/greet.sh scripts/greet.test.sh
git ls-files -s scripts/
head -n 1 scripts/greet.sh scripts/greet.test.sh
git diff --cached --name-only
git diff --cached -U0 scripts/greet.test.sh | grep -E '^-[^-]'; echo "removed-lines-grep-exit=$?"
grep -nE '\[\[|^[[:space:]]*local |^[[:space:]]*function |^[[:space:]]*declare |^[[:space:]]*typeset |\$'"'"'|\$\{[^}]*\^\^|echo -e|^[[:space:]]*source ' scripts/greet.sh scripts/greet.test.sh; echo "bashism-grep-exit=$?"
grep -n 'getopts u ' scripts/greet.sh
grep -n "tr '\[:lower:\]' '\[:upper:\]'" scripts/greet.sh
```

Expected:

- `git ls-files -s scripts/`の2行がどちらも`100755`で始まる。
- 両ファイルの1行めが`#!/bin/sh`。
- `git diff --cached --name-only`は`scripts/greet.sh`と`scripts/greet.test.sh`の2行だけ（`.github/`・lefthook・`README.md`が無い）。
- `greet.test.sh`の差分に消した行が無い（`removed-lines-grep-exit=1`）。今の5件と`check`ヘルパーが変わっていない（AC-5）。
- bashismのgrepは何も出さず、`bashism-grep-exit=1`。
- `getopts u opt`の行と、`tr '[:lower:]' '[:upper:]'`の行がそれぞれ1つ見つかる。
- 目で確かめる: コメントはすべて英語。`greet.sh`が使う外部コマンドは`tr`だけ（`printf`・`getopts`・`shift`・`[`は組み込み）。大文字化はパイプで、`$(...)`で受けていない。

- [ ] **Step 7: コミットする**

`git-spice-workflow` skillに従い、`feat/greet-script`の上に積んだ計画のブランチで`git-spice commit create`を使う。コミットメッセージは英語で、bodyを付ける。コミットの前に、メッセージ全文の日本語訳を示す。

```bash
git-spice commit create -m "feat(scripts): add -u upper-case option to greet.sh" -m "Parse options in scripts/greet.sh with a POSIX getopts loop. With -u, the whole greeting line is upper-cased through tr '[:lower:]' '[:upper:]', for bead gct-9vy.

An unknown option now prints a usage line to stderr and exits 2, and -- ends option parsing so a name may start with a dash. Previously greet.sh -x printed 'Hello, -x!'.

Add a check_usage_error helper and seven cases to scripts/greet.test.sh, for twelve cases in total."
```

Expected: コミットが1つでき、`git status --short scripts/`が空になる。

**Acceptance criteria（Task 1）:**

- AC-1〜AC-11（`requirements.md`の「Acceptance Criteria」）をすべて満たす。
- `scripts/`の下のファイルは`greet.sh`と`greet.test.sh`の2つだけで、どちらもmode `100755`のまま。
- `sh scripts/greet.test.sh`と`dash scripts/greet.test.sh`のどちらも、12件の`ok - ...`を出して終了ステータス0で終わる。
- redの段（Step 2）で、6件の`ok`と6件の`not ok`、`exit=1`を確かめてある。

### Coverage

| ID | Status | Task / Evidence |
| --- | --- | --- |
| REQ-001 | covered | Task 1 Step 3・Step 6（AC-1） |
| REQ-002 | covered | Task 1 Step 1・Step 4・Step 5（AC-2、件`upper-case option without name greets WORLD`） |
| REQ-003 | covered | Task 1 Step 1・Step 4・Step 5（AC-3、件`upper-case option with name`） |
| REQ-004 | covered | Task 1 Step 1・Step 4・Step 5（AC-4、件`upper-case option with empty argument greets WORLD`・`upper-case option keeps spaces`、`-uu`はStep 5） |
| REQ-005 | covered | Task 1 Step 3・Step 6（AC-4、`tr`をパイプで使う） |
| REQ-006 | covered | Task 1 Step 2・Step 4・Step 6（AC-5、今の5件） |
| REQ-007 | covered | Task 1 Step 1・Step 4・Step 5（AC-6、件`option after name is an ignored extra argument`） |
| REQ-008 | covered | Task 1 Step 1・Step 4・Step 5（AC-6、件`double dash lets a name start with a dash`） |
| REQ-009 | covered | Task 1 Step 1・Step 3・Step 4・Step 5（AC-7、件`unknown option is a usage error`） |
| REQ-010 | covered | Task 1 Step 1・Step 2・Step 4・Step 6（AC-8・AC-9・AC-10） |
| REQ-011 | covered | Task 1 Step 4（AC-9） |
| REQ-012 | covered | Task 1 Step 6・Step 7（AC-11）、PRのベースはpublishの段で`feat/greet-script` |

## Non-Goals

- 長いオプション（`--upper`）、`-h`・`--help`、`-u`のほかのオプション。
- ASCIIでない名前を、ロケールに合わせて大文字にすること。ASCIIでない入力のテスト（REQ-005）。
- 2つめ以降の引数をつなげて名前にすること。余分な引数は今までどおり無視する。
- テストでstderrの文言を比べること。`getopts`の診断はシェルごとに違う（TS-3）。
- `README.md`・`ARCHITECTURE.md`・CI・lefthookの変更。`scripts/*.test.sh`をCIで走らせる件は、mayorへ`gct`の技術的負債として提案済み（ブランチ`docs/record-ci-missing-shell-tests`）で、このPRには入れない（City rule 2）。

## Verification

実装の後、計画のブランチの先端で次を確かめる。Task 1のStep 4〜Step 6と同じコマンドで、受け入れ基準を1件ずつ判定する。

1. `sh scripts/greet.test.sh`と`dash scripts/greet.test.sh`が、どちらも12件の`ok - ...`を出して終了ステータス0で終わる（AC-9）。
2. TDDのredの段（Task 1 Step 2）の記録で、6件の`ok`・6件の`not ok`・終了ステータス1になっている（AC-10）。記録が無ければ、`git stash`等で`greet.sh`だけを`feat/greet-script`の版に一時的に戻して走らせ、確かめた後で元に戻して作業ツリーに差分を残さない。
3. `sh scripts/greet.sh -u`・`-u Alice`・`-u ''`・`-u 'Jane Doe'`・`Alice -u`・`-- -u`・`-x`の出力・stderr・終了ステータスが、`requirements.md`の「Example Mapping」の表とTask 1 Step 5のExpectedと一致する（AC-2〜AC-4・AC-6・AC-7）。
4. `git ls-files -s scripts/`が2つとも`100755`、両ファイルの1行めが`#!/bin/sh`、`getopts u`と`tr '[:lower:]' '[:upper:]'`を使い、bashismが無く、コメントが英語（AC-1・AC-4）。
5. `git diff feat/greet-script...HEAD -- scripts/greet.test.sh`で、消した行が無い（今の5件と`check`が変わっていない）。足したのは`check_usage_error`と7件だけ（AC-5・AC-8）。
6. `git diff --name-only feat/greet-script...HEAD`に`.github/`・lefthookのファイル・`README.md`が無い。出るのは`scripts/greet.sh`・`scripts/greet.test.sh`と`docs/design/`の下のworkflowの成果物だけ。PRのベースが`feat/greet-script`（AC-11）。

この計画には、mainへのマージ後でないと確かめられない項目は無い。そのため`Post-merge Checks`の節は作らない。

### Risks

- 振る舞いが変わる: `-`で始まる名前はオプションとして解析される。`greet.sh -x`は`Hello, -x!`だったが、使い方のエラー（終了ステータス2）になる。REQ-008・REQ-009で新しい振る舞いを固定し、`--`を使えばそういう名前でもあいさつできる。
- テストは`$(...)`で末尾の改行を落としてから比べるので、余分な空行を出しても見逃す。`greet.sh`は`printf '%s\n'`を1回だけ呼び、`tr`へパイプで流すので、作りの上では起きない。コードレビューで確かめる。
- テストは成功の件のstderrを確かめない。Task 1 Step 5の手での確かめで補う。
- テストはCIで走らないので、後の変更で壊れても、だれかが手で走らせるまで気づかない。mayorへの提案で追跡する。
- `feat/greet-script`がこの作業の途中でmainへマージされたり書き換えられたりした場合は、implement・publishの段で`git-spice-workflow`に従って積み直す（restack）。

## Decision Log

- **実装のタスクは1つ（Task 1）にする。** `greet.sh`と`greet.test.sh`は一緒に変わり、合わせて約35行しか足さない。TDDの手順（テストを先に足してredを確かめ、実装してgreenを確かめる）は、1つのタスクの中のステップで表す。タスクを分けると、テストだけで実装の無い、失敗する状態のbeadができてしまう。
- **コミットはTask 1の終わりに1つだけ作る。** red・greenの途中の状態はコミットしない。テストと実装を1つの決定（`gct-9vy`の実装）としてまとめ、コミットの中身を単一の目的に絞るため（`git-spice-workflow`のコミット内容ルール）。
- **コミットのtypeは`feat(scripts)`にする。** 利用者が使えるオプションが増えるため。PRのタイトルのtypeは、publishの段で`git-spice-workflow`の基準に従って決める。
- **ブランチの作成・積み方・push・PRはタスクにしない。** これらはformulaのimplement・publishの段が受け持つ。City rule 1に従い、この計画は`feat/greet-script`の上に積んだ1つのPRとして出す。
- **テスト・スクリプトの中身は、承認済みの設計（design candidateのApproach A）と要件の「Accepted design」のとおりに固定して書く。** 要件はコメント・メッセージの文言を実装者に任せているが、計画では1つに決めて書いた。`usage`関数の上に、何をする関数かを書く英語のコメントを1行足した。既存の`check`ヘルパーの上のコメントと形をそろえるため。
- **red・greenの期待する出力は、計画を作る段で確かめた。** `feat/greet-script`の2つのファイルを一時ディレクトリへ写し、Step 1のブロックを足して走らせた。redは6件の`ok`・6件の`not ok`・終了ステータス1（AC-10と一致）。Step 3の`greet.sh`に置き換えた後は、`sh`・`dash`・`bash --posix`のどれでも12件の`ok`・終了ステータス0。`-u`・`-u Alice`のstderrは空、`-x`はstdoutが空で、`dash`の`Illegal option -x`の後に`usage: greet.sh [-u] [name]`が出て終了ステータス2。`-uu Alice`・`-u -u Alice`はどちらも`HELLO, ALICE!`。一時ディレクトリは確かめた後で消した。
- **知らないオプションの終了ステータスは2にする。** 要件のREQ-009のとおり。使い方のエラーに2を使うのは、多くのPOSIXユーティリティの慣習。
- **計画の本文は日本語で書き、節の見出し（`Summary`等）は英語のままにする。** `.claude/rules/shared/plans-maintenance.md`は内容を日本語で書くよう求めている。一方、`gc.build.plan.v1`の検証は英語の節の見出しを求めている。そのため見出しだけ英語にする。前の計画（`greet-script.md`）と同じ。
- **beadの記述にある`slugger.py`・`slugify()`の例は使わない。** これはbuildのfixtureについての注意で、承認済みの要件（`gct-9vy`の`greet.sh`の`-u`）が別の実装を求めているため。
- **計画のファイルは`docs/design/plans/active/greet-uppercase-option.md`に置く。** stockのSuperpowersの置き場所（`docs/superpowers/plans/`）ではなく、リポジトリの決まり（`plans-maintenance.md`の保存ルール）とworkflowの`plan_path`に合わせる。

## Open Questions

なし。要件の段で、beadの文面が決めていない点（大文字にする範囲・オプションの解析の仕方・名前の後ろのオプション・知らないオプション・`-u`と今のエッジケースの組み合わせ・大文字化の道具・新しいテストの書き方）はすべて決まっている。
