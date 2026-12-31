---
schema: gc.build.requirements.v1
workflow:
  id: gct-i3k
  formula: build-basic
methodology:
  pack: gascity
  name: build-basic
producer:
  formula: build-basic
  stage: requirements
  attempt: 1
status: approved
trace:
  upstream:
    - path: beads/gct-q3r
      hash: bead:gct-q3r
      ids:
        - REQ-001
        - REQ-002
        - REQ-003
        - REQ-004
        - REQ-005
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
---

# 要件: scripts/greet.sh（POSIX sh の挨拶スクリプト）と scripts/greet.test.sh

入力: bead `gct-q3r`「Add scripts/greet.sh (POSIX sh greeting script) with scripts/greet.test.sh」

## Problem Statement

このリポジトリには、引数で受け取った名前に挨拶を出す小さなスクリプトがない。`scripts/greet.sh` を足し、第 1 引数の名前へ `Hello, <name>!` を、引数がないときは `Hello, world!` を標準出力へ出せるようにする。あわせて、その振る舞いを確かめるテスト `scripts/greet.test.sh` を足し、全ケースが通れば終了コード 0、1 つでも落ちれば 0 以外で終わるようにする。

- ゴール: 上の 2 つのスクリプトを足し、受け入れ条件（後述の AC-001〜AC-007）をすべて満たす
- 制約: どちらも POSIX sh で書く（`#!/bin/sh`、bash だけの構文を使わない）。どちらも実行権限を付ける。このリポジトリは追加の道具（shellcheck 等）を入れていないため、新しい依存を足さない
- 設計の承認は要らない。作業は全自動で進める

## W6H

- Who（誰が）: このリポジトリで作業する開発者と、変更を確かめるエージェント
- What（何を）: `scripts/greet.sh`（挨拶スクリプト）と `scripts/greet.test.sh`（そのテスト）
- When（いつ）: 挨拶を出したいとき（`greet.sh`）と、`greet.sh` の振る舞いを確かめたいとき（`greet.test.sh`）
- Where（どこで）: リポジトリ直下の `scripts/` ディレクトリ（いまはないので新しく作る）。POSIX sh が動く環境（この環境では `/bin/sh` は `dash`）
- Why（なぜ）: 名前つきの挨拶を出す最小のスクリプトと、その振る舞いを自動で確かめる手段を用意するため
- How（どうやって）: `greet.sh` は第 1 引数があればそれを、なければ `world` を名前として `Hello, <name>!` を 1 行出す。`greet.test.sh` は `greet.sh` を `sh` で実行し、出力を期待値と比べる
- How much（どれだけ）: スクリプト 2 本だけ。ほかのファイルの変更、新しい道具や CI の追加はしない

## User Stories

- US-001: 開発者として、`sh scripts/greet.sh Alice` を実行して `Hello, Alice!` を得たい。名前を指定して挨拶を出せるようにするため
- US-002: 開発者として、`sh scripts/greet.sh` を引数なしで実行して `Hello, world!` を得たい。名前を渡さなくても既定の挨拶が出るようにするため
- US-003: 開発者として、`sh scripts/greet.test.sh` を実行し、その終了コードで `greet.sh` が正しく振る舞うかを知りたい。手で出力を見比べずに済ませるため

## Technical Stories

- TS-001: `scripts/greet.sh` と `scripts/greet.test.sh` は、1 行目が `#!/bin/sh` で、bash だけの構文（`[[ ]]`、配列、`local`、`function` キーワード、`$'...'`、`==` による `test` の比較、プロセス置換等）を使わない。`dash` で動く
- TS-002: どちらのファイルも実行権限を付けて commit する（git のファイルモード `100755`）
- TS-003: `greet.sh` は出力に `echo` ではなく `printf '%s\n'` 相当を使い、名前に `-n` やバックスラッシュが入っても文字どおり出す
- TS-004: `greet.test.sh` は `greet.sh` の場所を自分のファイルの場所から求め、どのカレントディレクトリから実行しても同じ `scripts/greet.sh` を試す

## Behavior Requirements

- REQ-001: `scripts/greet.sh` に引数を 1 つ以上渡すと、第 1 引数を `<name>` として `Hello, <name>!` を標準出力へ 1 行（末尾に改行 1 つ）出し、終了コード 0 で終わる。第 2 引数以降は使わない
- REQ-002: `scripts/greet.sh` を引数なし（`$#` が 0）で実行すると、`Hello, world!` を標準出力へ 1 行（末尾に改行 1 つ）出し、終了コード 0 で終わる
- REQ-003: `scripts/greet.sh` は POSIX sh のスクリプトである。1 行目が `#!/bin/sh` で、bash だけの構文を使わず、実行権限を持つ
- REQ-004: `scripts/greet.test.sh` は、引数ありのケース（例: `Alice` → `Hello, Alice!`）と引数なしのケース（→ `Hello, world!`）の両方を確かめる。全ケースが通れば終了コード 0、1 つでも落ちれば 0 以外で終わる。落ちたケースは、期待値と実際の出力が分かる文言を標準エラー出力へ出す
- REQ-005: `scripts/greet.test.sh` は POSIX sh のスクリプトである。1 行目が `#!/bin/sh` で、bash だけの構文を使わず、実行権限を持つ

## Example Mapping

| 規則 | 例（入力） | 期待する標準出力 | 終了コード |
| --- | --- | --- | --- |
| REQ-001 第 1 引数に挨拶する | `sh scripts/greet.sh Alice` | `Hello, Alice!` | 0 |
| REQ-001 第 2 引数以降は使わない | `sh scripts/greet.sh Alice Bob` | `Hello, Alice!` | 0 |
| REQ-001 空白を含む名前は 1 つの引数として扱う | `sh scripts/greet.sh 'Mary Ann'` | `Hello, Mary Ann!` | 0 |
| REQ-001 / TS-003 名前を文字どおり出す | `sh scripts/greet.sh -n` | `Hello, -n!` | 0 |
| REQ-002 引数なしは world | `sh scripts/greet.sh` | `Hello, world!` | 0 |
| REQ-004 全ケースが通る | `sh scripts/greet.test.sh`（`greet.sh` が正しい） | （任意） | 0 |
| REQ-004 1 つでも落ちる | `sh scripts/greet.test.sh`（`greet.sh` が `Hi, Alice!` を出すように壊した場合） | （任意。標準エラー出力に期待値と実際の値） | 0 以外 |

空文字列の引数（`sh scripts/greet.sh ''`）の扱いは Open Questions の Q-001 に置く。

## Acceptance Criteria

- AC-001（REQ-001）: `sh scripts/greet.sh Alice` の標準出力が、ちょうど `Hello, Alice!` と改行 1 つだけであり、終了コードが 0 である。確かめ方: `[ "$(sh scripts/greet.sh Alice)" = 'Hello, Alice!' ]` が真で、`sh scripts/greet.sh Alice | wc -l` が `1`
- AC-002（REQ-002）: `sh scripts/greet.sh` の標準出力が、ちょうど `Hello, world!` と改行 1 つだけであり、終了コードが 0 である。確かめ方: `[ "$(sh scripts/greet.sh)" = 'Hello, world!' ]` が真で、`sh scripts/greet.sh | wc -l` が `1`
- AC-003（REQ-003）: `head -n 1 scripts/greet.sh` が `#!/bin/sh` である。`git ls-files -s scripts/greet.sh` のモードが `100755` である。`dash -n scripts/greet.sh` が終了コード 0 で終わり、AC-001・AC-002 が `dash scripts/greet.sh` でも同じ結果になる
- AC-004（REQ-004）: `sh scripts/greet.test.sh` が終了コード 0 で終わる。リポジトリ直下からでも、別のディレクトリ（例: `cd /tmp && sh <リポジトリ>/scripts/greet.test.sh`）からでも同じ結果になる
- AC-005（REQ-004）: `scripts/greet.test.sh` の中に、引数ありのケースと引数なしのケースの両方の確認がある
- AC-006（REQ-004）: `scripts/greet.sh` を一時的に壊す（例: 出力を `Hi, <name>!` に変える）と、`sh scripts/greet.test.sh` が 0 以外の終了コードで終わり、標準エラー出力に期待値と実際の出力が出る。確かめたら壊した変更は戻し、commit しない
- AC-007（REQ-005）: `head -n 1 scripts/greet.test.sh` が `#!/bin/sh` である。`git ls-files -s scripts/greet.test.sh` のモードが `100755` である。`dash -n scripts/greet.test.sh` が終了コード 0 で終わり、`dash scripts/greet.test.sh` も終了コード 0 で終わる

## Out Of Scope

- `scripts/greet.sh` の多言語化、挨拶の文言の切り替え、オプション（`--help` 等）の追加
- shellcheck・checkbashisms 等の新しい道具の導入（この環境には入っていない）
- テストを CI・lefthook・Git のフックへ組み込むこと（このリポジトリにはまだその仕組みがない）
- bash・zsh 等、POSIX sh 以外のシェルでの動作保証（POSIX sh として書けば動くはずだが、受け入れ条件では確かめない）
- 第 2 引数以降を使う振る舞い（連結して名前にする等）

## Open Questions

- Q-001: 空文字列の引数（`sh scripts/greet.sh ''`）を渡したとき、`Hello, !` を出すか `Hello, world!` を出すか。入力の bead は「引数なしのとき `Hello, world!`」とだけ言っている。全自動の流れのため、ここでは止まらず、次の仮定で進める: 引数が 1 つ以上あれば（空文字列でも）第 1 引数をそのまま使い、`Hello, !` を出す（判定は `$#` で行う）。受け入れ条件ではこのケースを確かめず、`greet.test.sh` にも必須のケースとしては入れない
- Q-002: `scripts/greet.test.sh` が `greet.sh` を呼ぶ方法を `sh scripts/greet.sh` とするか、実行権限を使って `scripts/greet.sh` と直接呼ぶか。受け入れ条件が `sh scripts/greet.sh` の形で書かれているため、ここでは `sh` 経由で呼ぶ前提にする。実行権限は AC-003 で別に確かめる

## Coverage

| ID | Status |
| --- | --- |
| REQ-001 | covered |
| REQ-002 | covered |
| REQ-003 | covered |
| REQ-004 | covered |
| REQ-005 | covered |
