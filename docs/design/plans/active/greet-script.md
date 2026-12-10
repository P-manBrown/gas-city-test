---
schema: gc.build.plan.v1
workflow:
  id: gct-7so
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
      hash: sha256:841b70105aa93c87921bb1934b9e26f85f45c53553fe036b042e7d348c9bffa9
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: docs/design/specs/greet-script/brainstorming/design.md
      hash: sha256:ed30a7c9069a80ce3b10d3728cd106af2b2a27529b600c5fffd89183549a7b38
    - path: _bmad-output/stories/1-1-greet-script.md
      hash: sha256:e3d17ef20bd047cb276d2babaea26a551153a58a100272e98898413819bca20c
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
      rationale: >-
        The approved requirements mark CI wiring of scripts/greet.test.sh as
        out of scope because story 1-1 forbids other repository changes. It
        was already proposed to the mayor as tech debt for rig gct.
---

# greet-script 実装計画

Spec: docs/design/specs/greet-script/

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `scripts/greet.sh`（`Hello, <name>!`を出すPOSIX `sh`のスクリプト）と、それを確かめる`scripts/greet.test.sh`を足す。

**Architecture:** `greet.sh`は`${1:-world}`で名前を決め、`printf 'Hello, %s!\n' "$name"`で出す。`greet.test.sh`は自分の置き場所から`greet.sh`を探し、実行ファイルとして直接呼び、標準出力と終了ステータスを各ケースで比べる。失敗が1件でもあれば1で終わる。

**Tech Stack:** POSIX `sh`（`#!/bin/sh`）と基本のPOSIXコマンドだけ。可搬性の確認に`dash`（`/usr/bin/dash`）を使う。

---

## Summary

- 要件（`docs/design/specs/greet-script/requirements.md`、承認済み）にある2つのファイルを足す。
  - `scripts/greet.sh`
  - `scripts/greet.test.sh`
- 実装のタスクは「Task 1」の1つだけ。2つのファイルはTDDの1回の周回（テストを先に書いて赤を確かめ、スクリプトを足して緑にする）で一緒に作るので、分けない。
- ほかの追跡されているファイルは変えない（REQ-005）。CIへの組み込み（REQ-008）は範囲外。
- ビルドのライフサイクル（requirements・plan・plan-review・decompose・implement・review・finalize・publish）は、formula `superpowers-build`がすでに動かしている。この計画の`### Task N`には入れない。対応は次の表のとおり。

| ライフサイクルの段 | この計画での扱い |
| --- | --- |
| requirements | 済み。`docs/design/specs/greet-script/requirements.md` |
| plan | この文書 |
| plan-review / decompose | formulaの後続の段。`### Task 1`だけを実装のbeadにする |
| implement | `### Task 1`の手順で行う |
| review / finalize / publish | formulaの後続の段。PR作成はこの計画のタスクに含めない |

## Current System

- リポジトリにはシードのコミットが2つあるだけで、`scripts/`のディレクトリはまだ無い。
- シェルのスクリプトは`.claude/skills/plan-completion/scripts/`の下にあるが、bashで書かれ、別のスキルのためのもの。今回は使わず、真似もしない（POSIX `sh`で書くため）。
- 開発コンテナには`dash`（`/usr/bin/dash`）がある。`shellcheck`は入っていないので、必須の確認にしない。
- `git config core.fileMode`は`true`。`chmod +x`した実行ビットは、そのままgitのmode `100755`として記録される。
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）。
- コミットのメッセージは英語でConventional Commitsに従う（`git-spice-workflow` skill）。

## Proposed Implementation

### ファイルの構成

| ファイル | 役割 |
| --- | --- |
| `scripts/greet.sh`（新規、mode `100755`） | 最初の引数（無いか空なら`world`）に挨拶を出す |
| `scripts/greet.test.sh`（新規、mode `100755`） | `greet.sh`を実行ファイルとして呼び、4つのケースを確かめる。失敗は標準エラー出力に出し、1件でも失敗すれば1で終わる |

### 要件との対応

| ID | 要件 | 対応するタスク・確認 | Status |
| --- | --- | --- | --- |
| REQ-001 | `greet.sh <name>`は`Hello, <name>!`と改行1つを出し、0で終わる | Task 1のケース`named`、Step 6のバイト単位の確認 | covered |
| REQ-002 | 引数なしの`greet.sh`は`Hello, world!`と改行1つを出し、0で終わる | Task 1のケース`default`、Step 6のバイト単位の確認 | covered |
| REQ-003 | `greet.test.sh`は両方のケースを全部走らせ、全部通れば0、どれか落ちれば1で終わる | Task 1のStep 1〜2（赤）、Step 4（緑）、Step 5（否定の確認） | covered |
| REQ-004 | 両方とも`#!/bin/sh`でbash固有の構文を使わず、mode `100755`で記録する | Task 1のStep 7（`dash`、構文の検査）、Step 9（`git ls-files -s`） | covered |
| REQ-005 | ほかの追跡されているファイルを変えない | Task 1のStep 9（`git status`） | covered |
| REQ-006 | 空の引数は引数なしと同じ扱い。2つ目以降の引数は無視する | Task 1のケース`empty-argument`、Step 8 | covered |
| REQ-007 | 名前は`printf`の書式でなくデータとして渡す | Task 1のケース`percent-is-data`、Step 8 | covered |
| REQ-008 | `greet.test.sh`を必須のCIで走らせる | 範囲外（要件で`out_of_scope`）。mayorにtech-debtとして提案済み | out_of_scope |

### Task 1: `scripts/greet.sh`とそのテスト`scripts/greet.test.sh`を足す

**Files:**

- Create: `scripts/greet.test.sh`
- Create: `scripts/greet.sh`
- Test: `scripts/greet.test.sh`

**受け入れ基準（要件のAcceptance Criteria 1〜7）:**

1. `scripts/greet.sh Alice`は`Hello, Alice!`と改行1つだけを出し、0で終わる。
2. 引数なしの`scripts/greet.sh`は`Hello, world!`と改行1つだけを出し、0で終わる。
3. `scripts/greet.test.sh`は正しいスクリプトに対して0で終わる。`greet.sh`が無いとき・実行できないとき・違う挨拶を出すときは1で終わり、落ちたケースをすべて標準エラー出力に出す。
4. 両方のファイルが`#!/bin/sh`で始まり、bash固有の構文（`[[ ]]`、配列、`local`、`$'..'`、`echo -e`、`pipefail`、`function`キーワード、`source`）を含まず、`dash`でも通る。
5. `git ls-files -s scripts/`で両方のファイルがmode `100755`になっている。
6. `scripts/greet.sh ""`は`Hello, world!`、`scripts/greet.sh '100%s'`は`Hello, 100%s!`を出し、どちらも0で終わる。
7. 変更は`scripts/greet.sh`と`scripts/greet.test.sh`の追加だけ（`docs/design/`の下の作業の成果物は除く）。

- [ ] **Step 1: 落ちるテストを書く**

`scripts/greet.test.sh`を次の内容で作る。

```sh
#!/bin/sh
# Test greet.sh: run every case, report failures on stderr, exit 1 if any fail.
set -u

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
greet=$script_dir/greet.sh
cases=0
failures=0

# check <case-name> <expected-stdout> [greet.sh arguments...]
check() {
  case_name=$1
  expected=$2
  shift 2
  cases=$((cases + 1))
  actual=$("$greet" "$@")
  status=$?
  if [ "$status" -ne 0 ] || [ "$actual" != "$expected" ]; then
    failures=$((failures + 1))
    printf 'FAIL %s: expected stdout [%s] status 0, got stdout [%s] status %s\n' \
      "$case_name" "$expected" "$actual" "$status" >&2
  fi
}

check named 'Hello, Alice!' Alice
check default 'Hello, world!'
check empty-argument 'Hello, world!' ''
check percent-is-data 'Hello, 100%s!' '100%s'

if [ "$failures" -eq 0 ]; then
  printf 'ok: %s cases passed\n' "$cases"
  exit 0
fi
printf 'FAIL: %s of %s cases failed\n' "$failures" "$cases" >&2
exit 1
```

注意点:

- `set -e`は使わない。`greet.sh`の0でないステータスを受け取って、残りのケースも走らせるため。
- `"$greet"`を`sh`経由でなく直接呼ぶ。実行ビットが無ければ126、ファイルが無ければ127で落ち、ケースが失敗になる。
- `$(...)`は末尾の改行を取り除くので、このテストは末尾の改行を確かめない。改行はStep 6で確かめる（要件のとおり）。

続けて実行ビットを付ける。

```sh
chmod +x scripts/greet.test.sh
```

- [ ] **Step 2: テストが落ちることを確かめる（赤）**

Run: `scripts/greet.test.sh; echo "exit=$?"`

Expected: 4つのケースがすべて`status 127`で落ち、標準エラー出力の最後の行が`FAIL: 4 of 4 cases failed`、最後に`exit=1`。各ケースの前に、シェルが出す`greet.sh: not found`の行も出る。

- [ ] **Step 3: 最小の実装を書く**

`scripts/greet.sh`を次の内容で作り、実行ビットを付ける。

```sh
#!/bin/sh
# Print "Hello, <name>!" for the first argument, or "Hello, world!" when it is missing or empty.
set -eu

name=${1:-world}
printf 'Hello, %s!\n' "$name"
```

```sh
chmod +x scripts/greet.sh
```

- [ ] **Step 4: テストが通ることを確かめる（緑）**

Run: `scripts/greet.test.sh; echo "exit=$?"`

Expected:

```text
ok: 4 cases passed
exit=0
```

- [ ] **Step 5: 否定の確認（テストが本当に間違いを捕まえるか）**

`scripts/greet.sh`の`'Hello, %s!\n'`を一時的に`'Hi, %s!\n'`に変えてから走らせる。

Run: `sed -i 's/Hello, %s!/Hi, %s!/' scripts/greet.sh && scripts/greet.test.sh; echo "exit=$?"`

Expected: 4つのケースが`got stdout [Hi, ...] status 0`で落ち、`FAIL: 4 of 4 cases failed`と`exit=1`。

確かめたら元に戻し、Step 4をもう一度走らせて`ok: 4 cases passed`に戻ったことを確かめる。

Run: `sed -i 's/Hi, %s!/Hello, %s!/' scripts/greet.sh && scripts/greet.test.sh; echo "exit=$?"`

Expected: `ok: 4 cases passed`、`exit=0`。

Run: `grep -c "Hello, %s" scripts/greet.sh`

Expected: `1`（元の挨拶に戻っている）。

- [ ] **Step 6: 末尾の改行をバイト単位で確かめる（REQ-001・REQ-002）**

Run: `scripts/greet.sh Alice | od -c; scripts/greet.sh | od -c`

Expected:

```text
0000000   H   e   l   l   o   ,       A   l   i   c   e   !  \n
0000016
0000000   H   e   l   l   o   ,       w   o   r   l   d   !  \n
0000016
```

- [ ] **Step 7: 可搬性と、別のディレクトリからの実行を確かめる（REQ-004、TS-3）**

Run: `dash scripts/greet.test.sh; echo "exit=$?"`

Expected: `ok: 4 cases passed`、`exit=0`。

Run: `(cd / && "$OLDPWD/scripts/greet.test.sh"); echo "exit=$?"`

Expected: `ok: 4 cases passed`、`exit=0`。

Run: `head -n 1 scripts/greet.sh scripts/greet.test.sh`

Expected: 両方のファイルの1行目が`#!/bin/sh`。

Run: `grep -nE '\[\[|\blocal\b|\$'"'"'|echo -e|pipefail|^function |\bsource\b|\bdeclare\b' scripts/greet.sh scripts/greet.test.sh`

Expected: 何も出ない（bash固有の構文が無い）。

- [ ] **Step 8: 境界の例を確かめる（REQ-006・REQ-007）**

Run: `scripts/greet.sh ""; scripts/greet.sh '100%s'; scripts/greet.sh Alice Bob; scripts/greet.sh "Ada Lovelace"; scripts/greet.sh '-n x\t'`

Expected（この順で、どれも0で終わる）:

```text
Hello, world!
Hello, 100%s!
Hello, Alice!
Hello, Ada Lovelace!
Hello, -n x\t!
```

- [ ] **Step 9: コミットし、modeと変更の範囲を確かめる（REQ-004・REQ-005）**

`git-spice-workflow` skillに従い、計画のブランチ（ベースは`gctest-a6e09d-base`）で、英語のConventional Commitsのメッセージでコミットする。

```bash
git add scripts/greet.test.sh scripts/greet.sh
git-spice commit create -m "feat: add POSIX sh greeting script and its test"
```

Run: `git ls-files -s scripts/`

Expected:

```text
100755 <blob> 0	scripts/greet.sh
100755 <blob> 0	scripts/greet.test.sh
```

Run: `git show --stat --format= HEAD`

Expected: 追加されたファイルが`scripts/greet.sh`と`scripts/greet.test.sh`の2つだけ。

Run: `git status --short`

Expected: 追跡されているファイルの変更（`M`の行）が無い。追跡されていない項目は`docs/design/`などの作業の成果物と実行環境のもの（`.beads/`、`.gc/`、`_bmad-output/`）だけ。

## Non-Goals

- `scripts/greet.test.sh`を`.github/workflows/ci.yml`やlefthookに組み込むこと（REQ-008、`out_of_scope`）。要件の段でmayorにrig `gct`のtech-debtとして提案済み。
- 複数の名前の扱い、`--help`などのオプション、地域化、標準入力や環境変数から名前を読むこと。
- 共有のアサーションのヘルパー、テストのフレームワーク（`scripts/lib/`など）。
- 既存の追跡されているファイル（README、CI、設定）の変更。
- 要件を`docs/superpowers/specs/`に複写すること。
- ビルドのライフサイクルの段（plan-review・decompose・review・finalize・publish・PR作成）を実装のタスクにすること。これらはformulaの後続の段が行う。

## Verification

実装の後、次をすべて満たすこと。どれもTask 1の手順に含まれている。

| 確かめる事 | コマンド | 期待する結果 |
| --- | --- | --- |
| テストが通る | `scripts/greet.test.sh` | `ok: 4 cases passed`、終了ステータス0 |
| テストが赤になり得る | Task 1 Step 2（`greet.sh`が無い）とStep 5（挨拶を変える） | どちらも終了ステータス1、落ちたケースが標準エラー出力に出る |
| 末尾の改行 | `scripts/greet.sh Alice \| od -c`、`scripts/greet.sh \| od -c` | 最後のバイトが`\n`で1つだけ |
| POSIX `sh`での動作 | `dash scripts/greet.test.sh` | 終了ステータス0 |
| どのディレクトリからでも動く | `(cd / && <repo>/scripts/greet.test.sh)` | 終了ステータス0 |
| 実行ビット | `git ls-files -s scripts/` | 両方とも`100755` |
| 変更の範囲 | `git show --stat --format= HEAD`、`git status --short` | `scripts/`の2つのファイルの追加だけ |

## Decision Log

| 決定 | 理由 |
| --- | --- |
| 実装のタスクを1つ（Task 1）にまとめる | テストを先に書いて赤を確かめ、スクリプトを足して緑にするTDDの1回の周回で2つのファイルができる。テストだけのタスクは赤のまま終わるので、単独で検証できる単位にならない |
| テストに任意のケース`empty-argument`と`percent-is-data`も入れる | 要件は任意としているが、受け入れ基準6（REQ-006・REQ-007）を手で確かめるだけでなく、回帰のテストで守れる。コストは2行 |
| 成功時の要約の文言を`ok: 4 cases passed`にする | 要件の例（`ok: 2 cases passed`）の形に合わせ、ケースの数を数えて出す |
| 失敗時のメッセージで期待値と実際の値を`[...]`で囲む | 空の出力（ステータス126/127のとき）でも、何が出たかが読み取れる |
| 計画を`docs/design/plans/active/greet-script.md`に置き、本文を日本語で書く | `.claude/rules/shared/plans-maintenance.md`の保存のルールが、writing-plans skillの既定の置き場所（`docs/superpowers/plans/`）より優先する |
| 入力のbeadの説明にある「`slugger.py` / `slugify()`」の例には従わない | それはビルドの試験用のfixtureの例で、承認済みの要件（story 1-1）は`scripts/greet.sh`と`scripts/greet.test.sh`を求めている。要件を優先する |
| `Post-merge Checks`の節を作らない | mainへのマージの後でないと確かめられない項目が無い（CIへの組み込みは範囲外） |
| 埋め込んだスクリプトを、計画を書く前に一時ディレクトリで試した | 赤（ファイル無し: 127、実行ビット無し: 126）・緑・否定の確認・`dash`・別ディレクトリからの実行・`od -c`の結果が、この計画の期待値と一致することを確かめた |
