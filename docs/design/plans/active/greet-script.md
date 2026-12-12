---
schema: gc.build.plan.v1
workflow:
  id: gct-wzk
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
      hash: sha256:330b23fcff91850db3ed19abee9f439ef93478c1c88c5110987c85eac4f41f72
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009]
    - path: docs/design/specs/greet-script/brainstorming/design-candidate.md
      hash: sha256:b867a9c35f2564306139c5d35d00970621d146bfb39dd463819707b4f3b2212c
    - path: beads/gct-d2k
      hash: bead:gct-d2k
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

> **エージェントの作業者へ:** この計画は`### Task N`の節ごとに実装のビーズへ分けられる。各段は`- [ ]`のチェックボックスで進み具合を記す。TDD（`superpowers.test-driven-development`）の順で進める。

**Goal:** 第 1 引数の名前に挨拶する POSIX sh のスクリプト`scripts/greet.sh`と、その 2 つの場合を確かめる POSIX sh のテスト`scripts/greet.test.sh`を足す。

**Architecture:** `greet.sh`は`$#`で分けて`printf`で 1 行を出す。`greet.test.sh`は自分の置き場所から`greet.sh`の絶対パスを求め、`sh`で子のプロセスとして走らせ、標準出力と終了コードを`check`の関数で期待値と比べる（設計の案 A）。

**Tech Stack:** POSIX sh（`/bin/sh`は dash）、coreutils の`dirname`。テストの道具は使わない。

- ワークフローの根: `gct-wzk`（superpowers-build）
- 対象: `gct-d2k`（Add scripts/greet.sh greeting script with POSIX sh test）
- 書いたレーン: `gct-26b`（plan、attempt 1 / iteration 1）
- 基づく文書: `docs/design/specs/greet-script/requirements.md`（承認済み）、`docs/design/specs/greet-script/brainstorming/design-candidate.md`（承認済み）

## Summary

`scripts/`のディレクトリを新しく作り、`greet.sh`と`greet.test.sh`の 2 つのファイルを足す。実装のタスクは Task 1 の 1 つだけとする。2 つのファイルは TDD の組（テストを先に書いて失敗を見て、実装を書いて通す）で、別々に分けると片方だけでは確かめられないため。

ワークフローの段（prepare、requirements、plan、plan-review、decompose、implement、summarize-implementation、review、finalize、publish）は、この formula がすでに走らせている。この計画ではタスクにしない。対応は下の「ライフサイクルとの対応」に表で示す。

### ライフサイクルとの対応

| 段 | この計画との関わり |
| --- | --- |
| plan（この段） | この文書を書く |
| plan-review | この文書を要件と照らして確かめる |
| decompose | `### Task 1`を 1 つの実装のビーズにする |
| implement | Task 1 の段を順に行う |
| review・finalize・publish | Task 1 の差分を確かめ、1 つの PR にする |

### 要件との対応

| 要件 | 実装する段 | 確かめる段 |
| --- | --- | --- |
| REQ-001 | Task 1 Step 3・Step 5 | Task 1 Step 6 |
| REQ-002 | Task 1 Step 3 | Task 1 Step 4・Step 7 |
| REQ-003 | Task 1 Step 3 | Task 1 Step 4・Step 7 |
| REQ-004 | Task 1 Step 3 | Task 1 Step 7 |
| REQ-005 | Task 1 Step 1・Step 5 | Task 1 Step 6・Step 8 |
| REQ-006 | Task 1 Step 1 | Task 1 Step 2・Step 4・Step 9 |
| REQ-007 | Task 1 Step 1・Step 3 | Task 1 Step 4・Step 10 |
| REQ-008 | Task 1 Step 1・Step 3 | Task 1 Step 10 |
| REQ-009 | この計画の文書 | Task 1 Step 11 |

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
| REQ-009 | covered |

## Current System

- リポジトリは Gas City の PR の流れを試すためのもの。中身は Markdown（`e2e/`）と設定だけで、`scripts/`のディレクトリはまだ無い
- CI（`.github/workflows/ci.yml`）は markdownlint-cli2 だけを走らせる。シェルのテストを走らせる CI は無い
- 開発環境は Debian bookworm（`mcr.microsoft.com/devcontainers/javascript-node:1-22-bookworm`）。`/bin/sh`は dash（`/usr/bin/dash`がある）。shellcheck は無い
- `.claude/rules/shared/code-comments.md`: コード中のコメントは英語で書く
- `.markdownlint-cli2.jsonc`: Markdown の lint の設定。`npx markdownlint-cli2 <ファイル>`で走らせる
- 後続の`gct-57h`は、`-u`（大文字にする）オプションを`greet.sh`に、その場合を`greet.test.sh`に足す

## Proposed Implementation

### ファイルの構成

| ファイル | 種類 | 役割 |
| --- | --- | --- |
| `scripts/greet.sh` | 新規 | 挨拶の文を 1 行、標準出力に出す |
| `scripts/greet.test.sh` | 新規 | `greet.sh`を`sh`で走らせ、出力と終了コードを期待値と比べる |

ほかのファイルは変えない。

### Task 1: scripts/greet.sh と POSIX sh のテストを足す

**Files:**

- Create: `scripts/greet.test.sh`
- Create: `scripts/greet.sh`

**振る舞い:**

- `sh scripts/greet.sh`は`Hello, world!`と改行を出し、終了コード 0（REQ-002）
- `sh scripts/greet.sh NAME ...`は`Hello, NAME!`と改行を出し、終了コード 0。2 つ目より後の引数は無視する（REQ-003）
- 出力は`printf 'Hello, %s!\n' "$name"`で行い、名前を加工しない。`-n`・バックスラッシュ・空の文字列もそのまま出す。`set -eu`を付ける（REQ-004）
- `sh scripts/greet.test.sh`は「引数なし」と「名前あり」の 2 件を確かめ、全件が通れば終了コード 0、1 件でも FAIL なら終了コード 1（REQ-005、REQ-006）

- [ ] **Step 1: 失敗するテストを書く**

`scripts/`のディレクトリを作り、`scripts/greet.test.sh`を次の内容で作る。

```sh
#!/bin/sh
# Tests for greet.sh. Run from any directory: sh scripts/greet.test.sh
set -eu

dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
failures=0

# check DESCRIPTION EXPECTED [ARG...]
# Run greet.sh with ARG... and compare its stdout with EXPECTED.
# A non-zero exit status from greet.sh also counts as a failure.
check() {
  description=$1
  expected=$2
  shift 2
  if actual=$(sh "$dir/greet.sh" "$@"); then
    status=0
  else
    status=$?
  fi
  if [ "$status" -eq 0 ] && [ "$actual" = "$expected" ]; then
    printf 'PASS: %s\n' "$description"
  else
    printf 'FAIL: %s\n' "$description"
    printf '  expected: %s (exit 0)\n' "$expected"
    printf '  actual:   %s (exit %s)\n' "$actual" "$status"
    failures=$((failures + 1))
  fi
}

check 'no argument' 'Hello, world!'
check 'with name' 'Hello, Alice!' Alice

if [ "$failures" -ne 0 ]; then
  exit 1
fi
```

要点:

- `if actual=$(...)`の形で`greet.sh`の終了コードを受ける。`set -e`の下でも、`greet.sh`が失敗したときに比較の前でテストが止まらない
- `local`を使わない（POSIX sh に無い）。`check`の中の変数はグローバルになるが、呼び出しごとに上書きするので問題ない
- コマンド置換は末尾の改行を落とすので、比べるのは改行を除いた文字列

- [ ] **Step 2: テストを走らせ、失敗を確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected: `greet.sh`がまだ無いので、2 件とも FAIL になり、終了コード 1。

```text
sh: 0: cannot open .../scripts/greet.sh: No such file
FAIL: no argument
  expected: Hello, world! (exit 0)
  actual:    (exit 2)
sh: 0: cannot open .../scripts/greet.sh: No such file
FAIL: with name
  expected: Hello, Alice! (exit 0)
  actual:    (exit 2)
exit=1
```

これで、テストが失敗を見つけられること（REQ-006 の「文言を変えると FAIL」の確かめ）と、`greet.sh`が 0 以外で終わった場合も FAIL として数えることを確かめたことになる。要件の「テストの期待」は、TDD で`greet.sh`を書く前に失敗を見ることで、文言をわざと変える確かめに代えてよいとしている。

- [ ] **Step 3: 最小の実装を書く**

`scripts/greet.sh`を次の内容で作る。

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when none is given.
set -eu

if [ "$#" -eq 0 ]; then
  name=world
else
  name=$1
fi

printf 'Hello, %s!\n' "$name"
```

`$1`は`$#`を確かめた後でだけ参照するので、`set -u`で落ちない。`${1:-world}`は使わない（空の文字列を world に寄せてしまい、REQ-004 に反する）。

- [ ] **Step 4: テストを走らせ、通ることを確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected:

```text
PASS: no argument
PASS: with name
exit=0
```

Run: `dash scripts/greet.test.sh; echo "exit=$?"`

Expected: 上と同じ出力で`exit=0`（REQ-007）。

- [ ] **Step 5: 実行の権限を付ける**

Run: `chmod +x scripts/greet.sh scripts/greet.test.sh`

- [ ] **Step 6: 先頭の行と実行の権限を確かめる（REQ-001、REQ-005）**

Run:

```sh
head -n 1 scripts/greet.sh scripts/greet.test.sh
test -x scripts/greet.sh && test -x scripts/greet.test.sh && echo executable
```

Expected: どちらのファイルも先頭の行が`#!/bin/sh`で、最後に`executable`が出る。

- [ ] **Step 7: greet.sh の決め事を手で確かめる（REQ-002、REQ-003、REQ-004）**

Run:

```sh
sh scripts/greet.sh; echo "exit=$?"
sh scripts/greet.sh Alice; echo "exit=$?"
sh scripts/greet.sh Alice Bob
sh scripts/greet.sh 'Mary Ann'
sh scripts/greet.sh -n
sh scripts/greet.sh 'a\tb'
sh scripts/greet.sh ''
```

Expected:

```text
Hello, world!
exit=0
Hello, Alice!
exit=0
Hello, Alice!
Hello, Mary Ann!
Hello, -n!
Hello, a\tb!
Hello, !
```

`a\tb`の`\t`は、タブではなく 2 文字のまま出る。これらの例はテストに足さない（REQ-006 はテストの対象を 2 件に決めている）。

- [ ] **Step 8: 走らせ方で結果が変わらないことを確かめる（REQ-005）**

Run:

```sh
repo=$(pwd)
(cd /tmp && sh "$repo/scripts/greet.test.sh"; echo "exit=$?")
chmod -x scripts/greet.sh
sh scripts/greet.test.sh; echo "exit=$?"
chmod +x scripts/greet.sh
test -x scripts/greet.sh && echo restored
```

Expected: どちらの走らせ方でも`PASS:`の行が 2 つと`exit=0`。最後に`restored`が出る（実行の権限を必ず戻す）。

- [ ] **Step 9: 文言が違うとテストが失敗することを確かめる（REQ-006）**

Step 2 で失敗を見ていれば、この段は省いてよい。省かずに確かめるときは次のとおり。

Run:

```sh
cp scripts/greet.sh /tmp/greet.sh.bak
sed -i 's/Hello,/Hi,/' scripts/greet.sh
sh scripts/greet.test.sh; echo "exit=$?"
cp /tmp/greet.sh.bak scripts/greet.sh
sh scripts/greet.test.sh; echo "exit=$?"
```

Expected: 1 回目は`FAIL: no argument`・`FAIL: with name`と、それぞれの`expected:`・`actual:   Hi, ... (exit 0)`の行が出て`exit=1`。戻した後の 2 回目は`PASS:`が 2 つで`exit=0`。`git diff --stat scripts/greet.sh`で、戻した後に意図しない変更が残っていないことを確かめる。

- [ ] **Step 10: POSIX sh の書き方とコメントを確かめる（REQ-007、REQ-008）**

Run: `grep -nE '\[\[|local |\$'"'"'|declare|function ' scripts/greet.sh scripts/greet.test.sh; echo "exit=$?"`

Expected: 何も出ず`exit=1`（bash 固有の書き方が無い）。あわせて 2 つのファイルを読み、コメントがすべて英語であることを確かめる。

- [ ] **Step 11: Markdown の lint を確かめる（REQ-009）**

この Task で Markdown を足し・変えたときだけ行う。Task 1 は Markdown を変えないので、通常は不要。変えた場合は次を走らせる。

Run: `npx markdownlint-cli2 <変えた Markdown のファイル>`

Expected: 終了コード 0。

- [ ] **Step 12: コミットする**

`git-spice-workflow` skill に従い、`git-spice commit create`でコミットする。メッセージは`.github/COMMIT_CONVENTION/COMMIT_CONVENTION.md`に従う。例:

```sh
git add scripts/greet.sh scripts/greet.test.sh
git-spice commit create -m "feat: add scripts/greet.sh with POSIX sh test"
```

`git ls-files -s scripts/`で、2 つのファイルのモードが`100755`であることを確かめる。

**受け入れの基準:**

- `scripts/greet.sh`と`scripts/greet.test.sh`があり、どちらも`#!/bin/sh`で始まり、実行の権限がある（モード`100755`でコミットされている）
- `sh scripts/greet.test.sh`と`dash scripts/greet.test.sh`が、`PASS:`の行を 2 つ出して終了コード 0 で終わる
- `/tmp`から絶対パスで走らせても、`greet.sh`の実行の権限を外しても、同じ結果になる
- Step 7 の 7 つのコマンドが、Expected のとおりに出す
- テストが失敗を見つけられることを、Step 2 または Step 9 で確かめた
- bash 固有の書き方とテストの道具が無く、コメントが英語

## Non-Goals

- `-u`（大文字にする）オプション。後続の`gct-57h`の範囲。`check`の関数は、呼び出しを 1 行足せば場合を足せる形にしてある
- 引数の検証、`--help`、そのほかのオプション
- 名前の加工（前後の空白を除く、大文字・小文字を変える、空の文字列を world に寄せる等）
- CI（`.github/workflows/ci.yml`）にシェルのテストや shellcheck を足すこと
- テストの道具（bats、shunit2 等）や devcontainer の変更
- Step 7 の決め事の例（余分な引数、`-n`、空の文字列等）をテストの場合に足すこと
- `docs/superpowers/specs/`・`docs/superpowers/plans/`への写し

## Verification

実装の後、リポジトリの根で次を走らせる。

| 確かめる事 | コマンド | 期待 |
| --- | --- | --- |
| テストが sh で通る | `sh scripts/greet.test.sh` | `PASS:`が 2 行、終了コード 0 |
| テストが dash で通る | `dash scripts/greet.test.sh` | `PASS:`が 2 行、終了コード 0 |
| 別の場所から走る | `(cd /tmp && sh "$OLDPWD/scripts/greet.test.sh")` | `PASS:`が 2 行、終了コード 0 |
| 先頭の行 | `head -n 1 scripts/greet.sh scripts/greet.test.sh` | どちらも`#!/bin/sh` |
| 実行の権限 | `git ls-files -s scripts/` | どちらもモード`100755` |
| 引数なし・名前あり | `sh scripts/greet.sh`・`sh scripts/greet.sh Alice` | `Hello, world!`・`Hello, Alice!` |
| 名前を加工しない | `sh scripts/greet.sh -n`・`sh scripts/greet.sh ''` | `Hello, -n!`・`Hello, !` |
| Markdown の lint | `npx markdownlint-cli2 docs/design/plans/active/greet-script.md` | 終了コード 0 |

この計画を書く時に、Task 1 のコードを一時のディレクトリで走らせ、上の挙動（dash、別の場所、実行の権限なし、文言を変えたときと`greet.sh`が 0 以外で終わったときの FAIL と終了コード 1）を確かめた。CI はシェルのテストを走らせないので、テストは手で走らせる。

## Decision Log

- 実装のタスクを 1 つ（Task 1）にした。`greet.sh`と`greet.test.sh`は TDD の組で、片方だけのビーズでは確かめられないため。formula の指示（原則 1 つの実装のタスク）とも合う
- formula の指示文は build の fixture として`slugger.py`/`slugify()`を挙げるが、承認済みの要件の対象は`scripts/greet.sh`と`scripts/greet.test.sh`である。要件を正としてそちらを計画した
- 計画の置き場所は、Superpowers の既定（`docs/superpowers/plans/`）ではなく、ワークフローの`gc.build.plan_path`とプロジェクトの規則（`.claude/rules/shared/plans-maintenance.md`）に合わせて`docs/design/plans/active/greet-script.md`にした
- テストが失敗を見つけられることの確かめは、Step 2（`greet.sh`を書く前に走らせて FAIL と終了コード 1 を見る）を主とし、Step 9（文言をわざと変える）は省いてよい段にした。要件の「テストの期待」がこの代え方を認めているため
- `check`の中の変数は`local`を使わずグローバルにした。POSIX sh に`local`が無く（REQ-007）、呼び出しごとに上書きするので害が無いため
- REQ-007 の確かめに shellcheck は使わず、`dash`で走らせることと`grep`で bash 固有の書き方を探すことにした。環境に shellcheck が無いため
- `Post-merge Checks`の節は作らない。すべての確かめが、マージの前にブランチの上でできるため
- `status: draft`で出す。plan-review の段がこの計画を確かめる前なので
- plan-review（iteration 1、`gct-fpb`）が必要な変更なしで approve したので、`status: approved`にした。レビュー報告は`docs/design/specs/greet-script/plan-review-report.md`
