---
schema: gc.build.plan.v1
workflow:
  id: gct-y4y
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
      hash: sha256:efbfe6bdfa690e06da09d6b96f93f7f3488c91131222f5023cb36db2e1ec55dc
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: docs/design/specs/greet-script/design-candidate.md
      hash: sha256:2b2b022029ec7816cb7945d9ec7f8547281a38c7efc8c425416a91445018665f
    - path: beads/gct-5e9
      hash: bead:gct-5e9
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
      status: out_of_scope
      rationale: 要件で範囲の外とした。今の CI にはまとめ役のジョブ`checks`が無く、テストを必須のチェックにつなぐには CI の組み直しが要るため、この計画にはタスクを置かない
---

# greet-script 実装計画

Spec: docs/design/specs/greet-script/

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 第1引数の名前（無ければ`world`）に挨拶する POSIX sh のスクリプト`scripts/greet.sh`と、その2つの場合を確かめる POSIX sh のテスト`scripts/greet.test.sh`を足す。

**Architecture:** `greet.sh`は`set -eu`の下で`printf 'Hello, %s!\n' "${1:-world}"`を1行出すだけのスクリプトにする。`greet.test.sh`は自分の置き場所を`dirname -- "$0"`で求め、同じディレクトリの`greet.sh`を`sh`で呼び、出力を期待値と文字列で比べ、落ちた数で終了コードを決める。

**Tech Stack:** POSIX sh（Debian bookworm の`/bin/sh`は dash）、`dirname`。テストの枠組み・`shellcheck`は使わない。

---

## Summary

- 依頼`gct-5e9`の承認済みの要件（`docs/design/specs/greet-script/requirements.md`）と設計（`docs/design/specs/greet-script/design-candidate.md`の案A）を、1つの実装タスク（Task 1）にする
- Task 1 は TDD の順で進める: 先に`scripts/greet.test.sh`を書き、`scripts/greet.sh`が無い状態で落ちるのを見てから`scripts/greet.sh`を書く
- 2つのファイルは1つのコミットに入れる。テストと、テストが確かめる対象は同じ1つの目的の変更のため
- REQ-008（CI・lefthook へのつなぎ）は範囲の外で、タスクを置かない

### Coverage

| ID | Status | 対応 |
| --- | --- | --- |
| REQ-001 | covered | Task 1 の Step 4（`greet.sh`）・Step 5（テストの場合「no argument」）・Step 6（`od -c`で末尾の改行が1つ） |
| REQ-002 | covered | Task 1 の Step 4（`printf`の書式の外に名前を置く）・Step 5（テストの場合「Alice」）・Step 6（`\`・`-n`・空白を含む名前） |
| REQ-003 | covered | Task 1 の Step 4（`${1:-world}`）・Step 6（空文字・余分な引数を手で確かめる） |
| REQ-004 | covered | Task 1 の Step 1（`check`関数の`ok`/`not ok`の報告）・Step 7（壊した`greet.sh`で`not ok`と期待値・実際の値が出る） |
| REQ-005 | covered | Task 1 の Step 1（`set -eu`・`exit 1`）・Step 2（`greet.sh`が無いと0以外）・Step 7（不一致で`exit 1`） |
| REQ-006 | covered | Task 1 の Step 1（`dirname -- "$0"`・`sh "$script"`）・Step 8（`scripts/`の中から・実行の権限無しで走らせる） |
| REQ-007 | covered | Task 1 の Step 1・Step 4（`#!/bin/sh`・POSIX sh だけ・英語のコメント・`755`）・Step 9（`dash`・`sh -n`・bash 固有の書き方が無いこと・モード） |
| REQ-008 | out_of_scope | タスク無し。下の「Non-Goals」を参照 |

### ビルドの流れとの対応

この計画は Gas City の`superpowers-build`の流れの`plan`の段で書いた。この後、計画の見直し・タスクへの分け方・実装・実装の見直し・公開は、その流れの後の段が行う。そのため、それらを`### Task N`にはしない。実装のタスクは、依頼のソースの作業である Task 1 だけ。

## Current System

- リポジトリは Gas City の PR の流れを試すための試し用のもの。中身は文書（`docs/`・`e2e/`・`README.md`）だけで、`scripts/`のディレクトリは無い
- CI（`.github/workflows/ci.yml`）は`npx --yes markdownlint-cli2@0.24.2 "**/*.md"`だけを走らせる。まとめ役のジョブ`checks`は無い。`lefthook.yml`も無い
- 開発環境は`mcr.microsoft.com/devcontainers/javascript-node:1-22-bookworm`（Debian bookworm）。`/bin/sh`は dash で、`/usr/bin/dash`もある。`shellcheck`・`checkbashisms`は入っていない
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）
- コミットは`git-spice-workflow` skill に従い、`git-spice commit create`で作る。メッセージは Conventional Commits の形で、原則 body 付き

## Proposed Implementation

### ファイルの構成

| ファイル | 操作 | 役目 |
| --- | --- | --- |
| `scripts/greet.test.sh` | 作る（モード`755`） | `greet.sh`を`sh`で呼び、引数無し・`Alice`の2つの場合の出力を期待値と比べ、`ok`/`not ok`の行を出し、どれかが落ちれば`exit 1`で終わる |
| `scripts/greet.sh` | 作る（モード`755`） | 第1引数の名前（無い・空文字なら`world`）に`Hello, <name>!`を1行出す |

ほかのファイルは変えない。インデントは空白2つにする（下のコードのとおり）。

### Task 1: `scripts/greet.sh`とその POSIX sh のテスト

**Files:**

- Create: `scripts/greet.test.sh`
- Create: `scripts/greet.sh`
- Test: `scripts/greet.test.sh`

**受け入れの条件:** 要件の AC-1〜AC-6 を満たす。つまり、`sh scripts/greet.sh`が`Hello, world!`を、`sh scripts/greet.sh Alice`が`Hello, Alice!`を1行で出して0で終わり、`sh scripts/greet.sh ''`が`Hello, world!`を出す。`sh scripts/greet.test.sh`と`dash scripts/greet.test.sh`がリポジトリの根から通り、`greet.sh`が無い・壊れたときは0以外で終わる。`sh -n`が両方のファイルで通り、両方が`#!/bin/sh`で始まり、bash 固有の書き方を含まず、モードが`755`で、コメントが英語。

すべてのコマンドはリポジトリの根（`git rev-parse --show-toplevel`）で走らせる。

- [ ] **Step 1: 落ちるテストを書く**

`scripts/greet.test.sh`を次の内容で作り、実行の権限を付ける。

```sh
#!/bin/sh
# Check that greet.sh greets the given name, or "world" when none is given.
set -eu

script="$(dirname -- "$0")/greet.sh"
failures=0

# check <name> <expected> [args...]: run greet.sh with args and compare stdout.
check() {
  name=$1
  expected=$2
  shift 2
  actual=$(sh "$script" "$@")
  if [ "$actual" = "$expected" ]; then
    printf 'ok - %s\n' "$name"
  else
    printf 'not ok - %s\n' "$name"
    printf '  expected: %s\n' "$expected"
    printf '  actual:   %s\n' "$actual"
    failures=$((failures + 1))
  fi
}

check 'no argument greets world' 'Hello, world!'
check 'name argument greets the name' 'Hello, Alice!' Alice

if [ "$failures" -ne 0 ]; then
  exit 1
fi
```

```bash
mkdir -p scripts
chmod 755 scripts/greet.test.sh
```

要点:

- `actual=$(sh "$script" "$@")`は、`greet.sh`が無い・0以外で終わると`set -e`でテスト全体を止め、0以外で終わらせる（REQ-005）。`check`は`if`等の条件の中で呼ばないので、関数の中でも`set -e`が効く
- `$(...)`は末尾の改行を取り除くので、期待値には改行を含めない。末尾の改行が1つだけであることは Step 6 で`od -c`で確かめる
- `local`・`[[ ]]`・配列・`echo`を使わない（REQ-007）

- [ ] **Step 2: テストを走らせて落ちるのを見る**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected: `greet.sh`を開けないという dash のエラー（dash では`sh: 0: cannot open scripts/greet.sh: No such file`）が標準エラー出力に出て、`ok - ...`の行は1つも出ず、`exit=`の後が0以外（dash では`2`）。

- [ ] **Step 3: 落ち方が想定どおりかを確かめる**

落ちた理由が「`greet.sh`が無い」ことだけであり、テストの構文の誤りでないことを確かめる。

Run: `sh -n scripts/greet.test.sh && echo syntax-ok`

Expected: `syntax-ok`

- [ ] **Step 4: 最小の実装を書く**

`scripts/greet.sh`を次の内容で作り、実行の権限を付ける。

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when none is given.
set -eu

printf 'Hello, %s!\n' "${1:-world}"
```

```bash
chmod 755 scripts/greet.sh
```

要点:

- `echo`でなく`printf`を使い、名前を書式の外（`%s`の引数）に置く。名前の中の`\`や先頭の`-`がそのまま出る（REQ-002）
- `${1:-world}`は、引数が無いときと空文字のときに`world`を使い、`set -u`の下でも落ちない（REQ-001・REQ-003）。2つ目以降の引数は使わない

- [ ] **Step 5: テストを走らせて通るのを見る**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected:

```text
ok - no argument greets world
ok - name argument greets the name
exit=0
```

- [ ] **Step 6: テストの場合に入れない振る舞いを手で確かめる**

Run:

```bash
sh scripts/greet.sh | od -c
sh scripts/greet.sh ''
sh scripts/greet.sh Alice Bob
sh scripts/greet.sh 'Mary Ann'
sh scripts/greet.sh '-n'
sh scripts/greet.sh 'a\nb'
```

Expected（上から順に）:

- `od -c`の出力が`H e l l o , w o r l d ! \n`で、`\n`が末尾に1つだけ（REQ-001）
- `Hello, world!`（REQ-003）
- `Hello, Alice!`（REQ-003）
- `Hello, Mary Ann!`（REQ-002）
- `Hello, -n!`（REQ-002）
- `Hello, a\nb!`（`\n`が改行にならず、2文字のまま出る。REQ-002）

- [ ] **Step 7: 壊れた`greet.sh`でテストが落ちることを確かめる**

リポジトリのファイルは変えず、一時のディレクトリの写しで確かめる（REQ-004・REQ-005）。

Run:

```bash
tmp=$(mktemp -d)
cp scripts/greet.test.sh "$tmp/"
printf '#!/bin/sh\nprintf '\''Hi, %%s!\\n'\'' "${1:-world}"\n' > "$tmp/greet.sh"
sh "$tmp/greet.test.sh"; echo "exit=$?"
rm -rf "$tmp"
```

Expected:

```text
not ok - no argument greets world
  expected: Hello, world!
  actual:   Hi, world!
not ok - name argument greets the name
  expected: Hello, Alice!
  actual:   Hi, Alice!
exit=1
```

- [ ] **Step 8: どこからでも・実行の権限が無くても動くことを確かめる**

Run:

```bash
(cd scripts && sh greet.test.sh; echo "exit=$?")
tmp=$(mktemp -d)
cp scripts/greet.sh scripts/greet.test.sh "$tmp/"
chmod 644 "$tmp/greet.sh"
(cd / && sh "$tmp/greet.test.sh"; echo "exit=$?")
rm -rf "$tmp"
```

Expected: どちらも`ok - ...`の行が2つ出て`exit=0`（REQ-006）。

- [ ] **Step 9: POSIX sh への合い・モード・コメントを確かめる**

Run:

```bash
dash scripts/greet.test.sh; echo "exit=$?"
sh -n scripts/greet.sh scripts/greet.test.sh && echo syntax-ok
head -n 1 scripts/greet.sh scripts/greet.test.sh
grep -nE '\[\[|\blocal\b|\bfunction\b|echo|\$'"'"'|declare|typeset|source ' scripts/greet.sh scripts/greet.test.sh || echo no-bashisms
stat -c '%a %n' scripts/greet.sh scripts/greet.test.sh
grep -n '#' scripts/greet.sh scripts/greet.test.sh
```

Expected:

- `dash`で`ok - ...`の行が2つ出て`exit=0`（AC-4）
- `syntax-ok`（AC-5）
- 両方のファイルの1行目が`#!/bin/sh`（AC-6）
- `no-bashisms`（`grep`が`[[`・`local`・`function`・`echo`・`$'...'`・`declare`・`typeset`・`source`のどれも見つけない。Step 1 の`$((...))`は POSIX の算術展開なので探さない）（AC-6）
- `755 scripts/greet.sh`と`755 scripts/greet.test.sh`（AC-6）
- `#`の行（シバンと`# ...`のコメント）がすべて英語（AC-6）

- [ ] **Step 10: コミットする**

`git-spice-workflow` skill に従ってコミットする。push・PR の作成はしない（この流れの公開の段が行う）。

```bash
git add scripts/greet.sh scripts/greet.test.sh
git ls-files -s scripts/greet.sh scripts/greet.test.sh
git-spice commit create -m "feat: add greet.sh greeting script with POSIX sh test" -m "Add scripts/greet.sh, which prints Hello, <name>! for the first argument and Hello, world! when it is missing or empty, and scripts/greet.test.sh, which runs it with sh and checks both cases without any test framework. Both are POSIX sh so they run under dash."
```

Expected: `git ls-files -s`の両方の行が`100755`で始まる。コミットが1つでき、`git status --short scripts/`が何も出さない。`100644`だった場合は、コミットの前に`git update-index --chmod=+x scripts/greet.sh scripts/greet.test.sh`で直してから確かめ直す。

## Non-Goals

- テストを CI・lefthook の必須のチェックにつなぐこと（REQ-008）。今の CI にはまとめ役のジョブ`checks`が無く、`.claude/rules/shared/lefthook-ci-placement.md`に従ってつなぐには CI の組み直しが要る。要件・設計（`docs/design/specs/greet-script/design-candidate.md`の「Out-of-scope Follow-up」）のとおり、この PR には入れず、mayor を通して`tech-debt-tracker`で記録する後の作業とする
- 2つ目以降の引数を使うこと（無視する）
- オプション（`-h`等）・多言語・名前の検証
- テストの枠組み（bats・shunit2等）を入れること
- `shellcheck`・`checkbashisms`を入れること
- 空文字・余分な引数・特別な文字の場合を自動のテストに足すこと（依頼は2つの場合だけを求める。Step 6 で手で確かめる）

## Verification

実装の後、リポジトリの根で次を走らせ、すべて期待どおりであることを確かめる。

| 確かめる事 | コマンド | 期待 | 対応 |
| --- | --- | --- | --- |
| テストが sh で通る | `sh scripts/greet.test.sh` | `ok - ...`が2行、終了コード0 | AC-1・AC-3 |
| テストが dash で通る | `dash scripts/greet.test.sh` | `ok - ...`が2行、終了コード0 | AC-4 |
| 構文 | `sh -n scripts/greet.sh scripts/greet.test.sh` | 出力無し、終了コード0 | AC-5 |
| 空文字 | `sh scripts/greet.sh ''` | `Hello, world!` | AC-2 |
| 無いときに落ちる | Task 1 の Step 2 | 0以外 | AC-3 |
| 壊れたときに落ちる | Task 1 の Step 7 | `not ok`と期待値・実際の値、終了コード1 | AC-3 |
| 置き場所・権限に頼らない | Task 1 の Step 8 | 終了コード0 | REQ-006 |
| シバン・bash 固有の書き方・モード・コメント | Task 1 の Step 9 | `#!/bin/sh`・`no-bashisms`・`755`・英語 | AC-6 |
| Markdown | `npx --yes markdownlint-cli2@0.24.2 "**/*.md"` | 誤り無し（この計画を含む`docs/`の文書が CI の対象のため） | CI |

## Decision Log

- 2026-12-31: 実装のタスクを Task 1 の1つにした。理由: 2つのファイルは同じ1つの目的（挨拶のスクリプトとそのテスト）の変更で、テストが確かめる対象と同じコミットに入れるのが`git-spice-workflow` skill の「コミット内容ルール」に合うため
- 2026-12-31: スクリプトのインデントは空白2つにした。理由: リポジトリにシェルのインデントの決まりが無く、計画の中のコードを markdownlint の MD010（タブの禁止）に通したまま、実装と同じ形で示すため
- 2026-12-31: 不一致の報告は、空白2つで字下げした`expected: ...`・`actual: ...`の2行にした。理由: 要件 REQ-004 が期待値と実際の値を出すことを求め、形は決めていないため。TAP に近い`ok`/`not ok`の行の下に字下げして置き、読みやすくする
- 2026-12-31: 壊れた`greet.sh`での確かめ（Step 7）と権限が無いときの確かめ（Step 8）は一時のディレクトリの写しで行う。理由: リポジトリのファイルを書き換えて戻す手順を置かず、確かめの後に作業ツリーが汚れないようにするため
