---
schema: gc.build.plan.v1
workflow:
  id: gct-wbr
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
    - path: docs/design/specs/count-script/requirements.md
      hash: sha256:ee6ea2f10876535a4527522f4135366efef22bc1c2f0c136d6006edede9c5214
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006]
    - path: docs/design/specs/count-script/brainstorming/design.md
      hash: sha256:61b57885926794d7542eccd20be3d41e847e211ae92444bcdeb2b2bc7ac84b24
    - path: beads/gct-91p
      hash: bead:gct-91p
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

# count-script 実装計画

Spec: docs/design/specs/count-script/

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 引数の数を出すPOSIX `sh`のスクリプト`scripts/count.sh`と、それを確かめる`scripts/count.test.sh`を足す。ほかのファイルは変えない。

**Architecture:** `count.sh`は`printf '%s\n' "$#"`の1文だけ（設計の案A）。`count.test.sh`は自分の置き場所（`dirname -- "$0"`）から`count.sh`を探し、`sh`経由で呼ぶ。6つのケースについて標準出力と終了ステータスを比べ、ケースごとに`ok`または`FAIL`の行を出す。1件でも落ちれば1で終わる。

**Tech Stack:** POSIX `sh`（`#!/bin/sh`）と基本のPOSIXコマンドだけ。開発コンテナでは`/bin/sh`が`dash`を指す。`shellcheck`は入っていないので、必須の確認にしない。

---

## Summary

- 承認済みの要件（`docs/design/specs/count-script/requirements.md`、REQ-001〜REQ-006）にある2つのファイルを足す。
  - `scripts/count.sh`
  - `scripts/count.test.sh`
- 実装のタスクは「Task 1」の1つだけ。2つのファイルは、TDDの1回の周回で一緒に作る。テストを先に書いて赤を確かめ、スクリプトを足して緑にする。だから分けない。
- ほかの追跡されているファイル（CI・lefthook・`README.md`を含む）は変えない（REQ-005）。
- ビルドのライフサイクルの段（prepare・requirements・plan・plan-review・decompose・implement・summarize-implementation・review・finalize・publish）は、formula `superpowers-build`がすでに動かしている。この計画の`### Task N`には入れない。対応は次の表のとおり。

| ライフサイクルの段 | この計画での扱い |
| --- | --- |
| prepare / requirements | 済み。`docs/design/specs/count-script/requirements.md`（承認済み） |
| plan | この文書 |
| plan-review / decompose | formulaの後続の段。`### Task 1`だけを実装のbeadにする |
| implement | `### Task 1`の手順で行う |
| summarize-implementation / review / finalize / publish | formulaの後続の段。PRの作成はこの計画のタスクに含めない |

## Current System

- リポジトリには、シードのコミットが2つ（`74a3adf`、`3b2d321`）あるだけ。`scripts/`のディレクトリはまだ無い。
- シェルのスクリプトは`.claude/skills/plan-completion/scripts/`の下にある。ただし、それらはbashで書かれた共有のファイルで、別のスキルのためのもの。今回は触らず、真似もしない。
- 同じ形の先行の計画に`docs/design/plans/active/greet-script.md`がある。`scripts/<name>.sh`と`scripts/<name>.test.sh`の組で作り、テストは失敗のとき0でない値で終わる。この計画もその形に合わせる。ただし今回の要件はテストに`count.sh`を`sh`経由で呼ぶよう求めている（REQ-004）。そのため、実行ファイルとして直接呼ぶgreetのテストとは呼び方が違う。
- CI（`.github/workflows/ci.yml`）は`**/*.md`へのmarkdownlintだけを走らせ、シェルのテストは走らせない。
- 開発コンテナでは`/bin/sh`は`dash`へのリンク。`/usr/bin/dash`がある。`shellcheck`は入っていない。
- `git config core.fileMode`は`true`。`chmod +x`した実行ビットは、そのままgitのmode `100755`として記録される。
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）。
- コミットのメッセージは英語でConventional Commitsに従う（`git-spice-workflow` skill）。

## Proposed Implementation

### ファイルの構成

| ファイル | 役割 |
| --- | --- |
| `scripts/count.sh`（新規、mode `100755`） | 位置引数の数（`$#`）と改行1つを標準出力に出し、0で終わる。オプションは無く、標準入力・環境変数・ファイルを読まない |
| `scripts/count.test.sh`（新規、mode `100755`） | `count.sh`を`sh`経由で呼び、6つのケースを確かめる。ケースごとに`ok`/`FAIL`の行を出し、失敗のときは期待値と実際の値を標準エラー出力に出す。1件でも落ちれば1で終わる |

### 要件との対応

| ID | 要件 | 対応するタスク・確認 | Status |
| --- | --- | --- | --- |
| REQ-001 | 引数なしの`count.sh`は`0`と改行だけを出し、標準エラー出力に何も出さず、0で終わる | Task 1のケース`no-arguments`（Step 4）、Step 6のバイト単位と標準エラー出力の確認 | covered |
| REQ-002 | N個の引数で`N`と改行だけを出し、0で終わる。空文字列・空白を含む引数・`-`で始まる引数もそれぞれ1つと数える | Task 1のケース`one-argument`〜`option-like-argument`（Step 4）、Step 6・Step 8 | covered |
| REQ-003 | 両方とも`#!/bin/sh`で始まり、bash固有の構文を使わず、mode `100755`で記録する | Task 1のStep 7（`dash`、1行目、構文の検査）、Step 9（`git ls-files -s`） | covered |
| REQ-004 | テストは自分の置き場所から`count.sh`を探して`sh`経由で呼び、各ケースの標準出力と終了ステータスを確かめ、全部のケースを走らせ、1件でも落ちれば1で終わる | Task 1のStep 1〜2（赤）、Step 4（緑、リポジトリの根と`scripts/`から）、Step 5（否定の確認）、Step 7（`dash`） | covered |
| REQ-005 | `scripts/count.sh`と`scripts/count.test.sh`以外のファイルを足さず・変えず・消さない（`docs/design/`の作業の成果物は除く）。新しい依存を入れない | Task 1のStep 9（`git show --stat`、`git status`）、Step 10（markdownlint） | covered |
| REQ-006 | 両方のスクリプトのコメントは英語で書く | Task 1のStep 1・Step 3の内容、Step 7の目視の確認 | covered |

### Task 1: `scripts/count.sh`とそのテスト`scripts/count.test.sh`を足す

**Files:**

- Create: `scripts/count.test.sh`
- Create: `scripts/count.sh`
- Test: `scripts/count.test.sh`

**受け入れ基準（要件のAC-1〜AC-8）:**

1. リポジトリの根での`sh scripts/count.test.sh`と、`cd scripts && ./count.test.sh`の両方が、6つのケースすべてに`ok`を出し、0で終わる（AC-1）。
2. `sh scripts/count.sh a b | od -c`が`2`と`\n`だけを示す。`count.sh`は標準エラー出力に何も出さない（AC-2）。
3. `dash scripts/count.test.sh`が0で終わる（AC-3）。
4. `git ls-files -s scripts/`で両方のファイルがmode `100755`。両方の1行目が`#!/bin/sh`で、bash固有の構文（`[[ ]]`、配列、`local`、`$'...'`、`function`、プロセス置換）を含まない（AC-4）。
5. ケースの期待値を一時的に壊すと、そのケースに`FAIL`が出て、残りのケースも走り、1で終わる。壊した所は元に戻す（AC-5）。
6. 変更は`scripts/count.sh`と`scripts/count.test.sh`の追加だけ（`docs/design/`の下の作業の成果物は除く）（AC-6）。
7. `npx markdownlint-cli2 "**/*.md"`が通る（AC-7）。
8. 両方のスクリプトのコメントがすべて英語（AC-8）。

- [ ] **Step 1: 落ちるテストを書く**

`scripts/count.test.sh`を次の内容で作る。

```sh
#!/bin/sh
# Test count.sh: run every case, print ok/FAIL per case, exit 1 if any case fails.
set -u

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
count=$script_dir/count.sh
failures=0

# check <case-name> <expected-stdout> [count.sh arguments...]
check() {
  case_name=$1
  expected=$2
  shift 2
  actual=$(sh "$count" "$@")
  status=$?
  if [ "$status" -eq 0 ] && [ "$actual" = "$expected" ]; then
    printf 'ok %s\n' "$case_name"
  else
    failures=$((failures + 1))
    printf 'FAIL %s\n' "$case_name"
    printf '  expected: stdout [%s] status 0\n  actual:   stdout [%s] status %s\n' \
      "$expected" "$actual" "$status" >&2
  fi
}

check no-arguments 0
check one-argument 1 a
check three-arguments 3 a b c
check argument-with-space 1 'a b'
check empty-argument 1 ''
check option-like-argument 1 -n

[ "$failures" -eq 0 ]
```

注意点:

- `set -e`は使わない。`count.sh`が0でないステータスを返しても、残りのケースを走らせるため。
- `count.sh`を`sh "$count"`で呼ぶ。実行ビットに左右されないようにするため（REQ-004）。実行ビットはStep 9で別に確かめる。
- `actual=$(...)`の直後の`$?`は、コマンド置換のステータスになる（POSIXの決まり）。
- `$(...)`は末尾の改行を取り除くので、このテストは末尾の改行を確かめない。改行はStep 6で確かめる（要件の注記のとおり）。
- 最後の`[ "$failures" -eq 0 ]`の終了ステータスが、スクリプトの終了ステータスになる（全部通れば0、それ以外は1）。

続けて実行ビットを付ける。

```sh
chmod +x scripts/count.test.sh
```

- [ ] **Step 2: テストが落ちることを確かめる（赤）**

Run: `sh scripts/count.test.sh; echo "exit=$?"`

Expected: 6つのケースすべてに`FAIL <case-name>`の行が出る。標準エラー出力には、各ケースについて`sh: 0: cannot open .../scripts/count.sh: No such file`と、`actual:   stdout [] status 2`が出る。最後に`exit=1`。

- [ ] **Step 3: 最小の実装を書く**

`scripts/count.sh`を次の内容で作り、実行ビットを付ける。

```sh
#!/bin/sh
# Print the number of arguments followed by a newline.
printf '%s\n' "$#"
```

```sh
chmod +x scripts/count.sh
```

`set -eu`は付けない（失敗し得る所も、未定義になり得る変数も無い）。要件はどちらでもよいとしている。

- [ ] **Step 4: テストが通ることを確かめる（緑）**

Run: `sh scripts/count.test.sh; echo "exit=$?"`

Expected:

```text
ok no-arguments
ok one-argument
ok three-arguments
ok argument-with-space
ok empty-argument
ok option-like-argument
exit=0
```

Run: `(cd scripts && ./count.test.sh); echo "exit=$?"`

Expected: 上と同じ6行の`ok`と`exit=0`。

- [ ] **Step 5: 否定の確認（テストが本当に間違いを捕まえるか、AC-5）**

ケース`three-arguments`の期待値を一時的に`3`から`4`に変えて走らせる。

Run: `sed -i 's/^check three-arguments 3 a b c$/check three-arguments 4 a b c/' scripts/count.test.sh && sh scripts/count.test.sh; echo "exit=$?"`

Expected: `FAIL three-arguments`が出る。標準エラー出力には`expected: stdout [4] status 0`と`actual:   stdout [3] status 0`が出る。ほかの5つのケースは`ok`のまま全部走り、最後に`exit=1`。

確かめたら元に戻す。

Run: `sed -i 's/^check three-arguments 4 a b c$/check three-arguments 3 a b c/' scripts/count.test.sh && sh scripts/count.test.sh; echo "exit=$?"`

Expected: 6行の`ok`と`exit=0`。

Run: `grep -c '^check three-arguments 3 a b c$' scripts/count.test.sh`

Expected: `1`（元に戻っている）。

- [ ] **Step 6: 末尾の改行と標準エラー出力をバイト単位で確かめる（REQ-001・REQ-002、AC-2）**

Run: `sh scripts/count.sh a b | od -c; sh scripts/count.sh | od -c`

Expected:

```text
0000000   2  \n
0000002
0000000   0  \n
0000002
```

Run: `sh -c 'sh scripts/count.sh a 2>&1 >/dev/null' | wc -c`

Expected: `0`（標準エラー出力に何も出ない）。

注意: 外側を`sh -c`で包む。zshでは、`MULTIOS`のせいで`2>&1 >/dev/null |`と書くと標準出力もパイプに流れ、`2`と数えられてしまう（計画を書くときに確かめた）。

- [ ] **Step 7: 可搬性・1行目・構文・コメントを確かめる（REQ-003・REQ-006、AC-3・AC-4・AC-8）**

Run: `dash scripts/count.test.sh; echo "exit=$?"`

Expected: 6行の`ok`と`exit=0`。

Run: `head -n 1 scripts/count.sh scripts/count.test.sh`

Expected: 両方のファイルの1行目が`#!/bin/sh`。

Run: `grep -nE '\[\[|\blocal\b|\$'"'"'|^function |<\(|\bdeclare\b|\breadonly -a\b' scripts/count.sh scripts/count.test.sh; echo "grep exit=$?"`

Expected: 一致する行が無く、`grep exit=1`だけが出る（bash固有の構文が無い）。

Run: `grep -n '#' scripts/count.sh scripts/count.test.sh`

Expected: シバンの行と英語のコメントの行だけ。日本語のコメントが無い（目視で確かめる）。

- [ ] **Step 8: 境界の例を確かめる（REQ-002）**

Run: `sh -c 'sh scripts/count.sh -h --help -n; sh scripts/count.sh "*" "a b" ""' </dev/null`

Expected:

```text
3
3
```

オプションのような引数も、glob文字・空白・空文字列の引数も、それぞれ1つと数える。標準入力は読まない。

- [ ] **Step 9: コミットし、modeと変更の範囲を確かめる（REQ-003・REQ-005、AC-4・AC-6）**

`git-spice-workflow` skillに従い、この計画のブランチで、英語のConventional Commitsのメッセージでコミットする。ブランチとベースはformulaの段が決めたものを使う。

```bash
git add scripts/count.test.sh scripts/count.sh
git-spice commit create -m "feat: add POSIX sh argument count script and its test"
```

Run: `git ls-files -s scripts/`

Expected:

```text
100755 <blob> 0 scripts/count.sh
100755 <blob> 0 scripts/count.test.sh
```

注意: 実際の出力では、`0`とパスの間はタブ1つ（markdownlintのMD010を避けるため、上では空白で書いた）。

Run: `git show --stat --format= HEAD`

Expected: 追加されたファイルが`scripts/count.sh`と`scripts/count.test.sh`の2つだけ。

Run: `git status --short`

Expected: 追跡されているファイルの変更（`M`・`D`の行）が無い。追跡されていない項目は、`docs/design/`などの作業の成果物と、実行環境のもの（`.beads/`、`.beads.gate.lock`、`.gc/`、`_bmad-output/`）だけ。

- [ ] **Step 10: CIの唯一の確認が通ることを確かめる（REQ-005、AC-7）**

Run: `npx --yes markdownlint-cli2@0.24.2 "**/*.md"; echo "exit=$?"`

Expected: `exit=0`。今回の変更は`.md`のファイルに触れないので、変更の前と結果は同じになる。ネットワークが無くて`npx`が動かない場合は、その旨を実装の要約に書く（変更に`.md`が含まれないことは、Step 9の`git show --stat`で示せる）。

## Non-Goals

- 位置引数以外のもの（行・単語・ファイル・標準入力）を数えること。
- `-h`・`--help`・`--version`などのオプションや、使い方の文言。
- `scripts/count.test.sh`を`.github/workflows/ci.yml`やlefthookで走らせること。CIの変更は「Nothing else changes」に反する。要件の段（brainstorming）で、mayorにrig `gct`のtech-debtとして提案済み。
- テストのフレームワークや共有のヘルパー（`scripts/lib/`など）。
- 既存のファイル（`README.md`、`.github/`、lefthook、設定）の変更。
- 要件を`docs/superpowers/specs/`に複写すること。
- ビルドのライフサイクルの段（plan-review・decompose・summarize-implementation・review・finalize・publish・PRの作成）を実装のタスクにすること。これらはformulaの後続の段が行う。

## Verification

実装の後、次をすべて満たすこと。どれもTask 1の手順に含まれている。

| 確かめる事 | コマンド | 期待する結果 |
| --- | --- | --- |
| テストが通る（リポジトリの根から） | `sh scripts/count.test.sh` | 6行の`ok`、終了ステータス0 |
| テストが通る（`scripts/`から） | `cd scripts && ./count.test.sh` | 6行の`ok`、終了ステータス0 |
| テストが赤になり得る | Task 1 Step 2（`count.sh`が無い）とStep 5（期待値を壊す） | どちらも終了ステータス1。落ちたケースに`FAIL`が出て、残りのケースも走る |
| 末尾の改行 | `sh scripts/count.sh a b \| od -c` | `2`と`\n`だけ |
| 標準エラー出力が空 | `sh -c 'sh scripts/count.sh a 2>&1 >/dev/null' \| wc -c` | `0` |
| POSIX `sh`での動作 | `dash scripts/count.test.sh` | 終了ステータス0 |
| 実行ビット | `git ls-files -s scripts/` | 両方とも`100755` |
| 変更の範囲 | `git show --stat --format= HEAD`、`git status --short` | `scripts/`の2つのファイルの追加だけ |
| CIの確認 | `npx --yes markdownlint-cli2@0.24.2 "**/*.md"` | 終了ステータス0 |

## Decision Log

| 決定 | 理由 |
| --- | --- |
| 実装のタスクを1つ（Task 1）にまとめる | TDDの1回の周回（テストを先に書いて赤、スクリプトを足して緑）で2つのファイルができる。テストだけのタスクは赤のまま終わり、単独で検証できる単位にならない |
| `count.sh`は`printf '%s\n' "$#"`だけにし、`set -eu`を付けない | 設計の案Aのとおり。失敗し得る所も未定義になり得る変数も無く、要件はどちらでもよいとしている。最小の形を選んだ |
| テストはケースごとに`ok <case-name>`/`FAIL <case-name>`を標準出力に出し、期待値と実際の値は標準エラー出力に出す | REQ-004（ケースごとに`ok`か`FAIL`の行を1つ、失敗のときは期待値と実際の値を標準エラー出力に）に合わせた。値を`[...]`で囲むので、空の出力でも読み取れる |
| テストの最後を`[ "$failures" -eq 0 ]`にする | その終了ステータスで「全部通れば0、それ以外は1」になり、`if`と`exit`を重ねずに済む |
| 標準エラー出力の確認を`sh -c '...'`で包む | zshの`MULTIOS`では`2>&1 >/dev/null \|`で標準出力もパイプに流れる。計画を書くときに、zshで`2`、`sh -c`で`0`になることを確かめた |
| 計画を`docs/design/plans/active/count-script.md`に置き、本文を日本語で書く | `.claude/rules/shared/plans-maintenance.md`の保存のルールが、writing-plans skillの既定の置き場所（`docs/superpowers/plans/`）より優先する |
| 入力のbeadの説明にある「`slugger.py` / `slugify()`」の例には従わない | それはビルドの試験用のfixtureの例。承認済みの要件（source bead `gct-91p`）は`scripts/count.sh`と`scripts/count.test.sh`を求めているので、要件を優先する |
| `Post-merge Checks`の節を作らない | mainへのマージの後でないと確かめられない項目が無い（CIへの組み込みは範囲外） |
| 埋め込んだスクリプトを、計画を書く前に一時ディレクトリで試した | 赤（ファイル無し: ステータス2）・緑・`scripts/`からの実行・否定の確認・`dash`・`od -c`・空の標準エラー出力・境界の例の結果が、この計画の期待値と一致することを確かめた |
