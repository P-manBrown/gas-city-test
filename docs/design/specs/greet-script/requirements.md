---
schema: gc.build.requirements.v1
workflow:
  id: gct-4rv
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
    - path: beads/gct-rot
      hash: bead:gct-rot
      ids:
        - REQ-001
        - REQ-002
        - REQ-003
        - REQ-004
  coverage:
    - id: REQ-001
      status: covered
    - id: REQ-002
      status: covered
    - id: REQ-003
      status: covered
    - id: REQ-004
      status: covered
---

# 要件: scripts/greet.sh（あいさつのスクリプト）とその POSIX sh のテスト

入力の対象: bead `gct-rot`「Add scripts/greet.sh greeting script with POSIX sh test」

## Problem Statement

このリポジトリには、引数の名前にあいさつを出すスクリプトが無い。POSIX sh で動く小さなスクリプト `scripts/greet.sh` と、その振る舞いを確かめるテスト `scripts/greet.test.sh` を足す。

- 目標: `sh scripts/greet.sh <name>` が `Hello, <name>!` を、引数なしの `sh scripts/greet.sh` が `Hello, world!` を出す。テスト `sh scripts/greet.test.sh` がこの 2 つの場合を確かめ、どちらかが違えば 0 でない終了コードで終わる
- 制約: 2 つのファイルはどちらも POSIX sh で動く（bash だけの書き方を使わない）。このプロジェクトの環境の `sh` は `dash`（`/bin/sh -> dash`）なので、`dash` で動くことを POSIX sh で動くことの確かめ方とする

## W6H

- Who（誰が）: このリポジトリで作業する開発者とエージェント。テストは人の手でも CI 等の自動の実行でも走らせる
- What（何を）: あいさつのスクリプト `scripts/greet.sh` と、そのテスト `scripts/greet.test.sh` の 2 つのファイルを足す
- When（いつ）: あいさつを出したいときに `greet.sh` を、`greet.sh` を変えたときや確かめたいときに `greet.test.sh` を実行する
- Where（どこで）: リポジトリの根から見た `scripts/` の下。実行はリポジトリの根から `sh scripts/...` の形で行う
- Why（なぜ）: 引数の有る場合と無い場合で決まった文言を出す振る舞いを、テストで守られた形で持つため
- How（どうやって）: POSIX sh のスクリプトとして書き、`sh` に渡して実行する。テストは `greet.sh` を `sh` で実行し、標準出力を期待する文字列と比べる
- How much（どれだけ）: スクリプト 1 つとテスト 1 つ。テストの場合は、名前ありと引数なしの 2 つを少なくとも含む

## User Stories

- US-1: 開発者として、`sh scripts/greet.sh Alice` を実行して `Hello, Alice!` と出してほしい。名前を指定してあいさつしたいから
- US-2: 開発者として、引数を付けずに `sh scripts/greet.sh` を実行して `Hello, world!` と出してほしい。名前が無いときにも決まったあいさつがほしいから
- US-3: 開発者として、`sh scripts/greet.test.sh` を実行して、2 つの場合が正しいかを終了コードで知りたい。変更で振る舞いが壊れたことにすぐ気づきたいから

## Technical Stories

- TS-1: `scripts/greet.sh` は POSIX sh のスクリプトとして書き、`dash` で実行できる。配列・`[[ ]]`・`function` のキーワード・`$'...'`・`local` 等の bash だけ、または POSIX に無い書き方を使わない
- TS-2: `scripts/greet.test.sh` は POSIX sh のスクリプトとして書き、`greet.sh` を `sh` で実行して標準出力を期待する文字列と比べる。どれか 1 つの場合でも合わなければ 0 でない終了コードで終わり、すべて合えば終了コード 0 で終わる
- TS-3: テストは、失敗した場合が分かる文言（どの場合が、何を期待して、何が出たか）を出す
- TS-4: テストは、少なくともリポジトリの根から `sh scripts/greet.test.sh` として実行したときに `scripts/greet.sh` を見つけられる
- TS-5: 実行は `sh <file>` の形で行うので、ファイルの実行権限は受け入れの条件にしない

## Behavior Requirements

| ID | Requirement |
| --- | --- |
| REQ-001 | 第 1 引数を付けて `sh scripts/greet.sh <name>` を実行すると、標準出力に `Hello, <name>!` の 1 行だけを出し、終了コード 0 で終わる。`<name>` は第 1 引数をそのまま使う |
| REQ-002 | 引数を付けずに `sh scripts/greet.sh` を実行すると、標準出力に `Hello, world!` の 1 行だけを出し、終了コード 0 で終わる |
| REQ-003 | `sh scripts/greet.test.sh` は、REQ-001 の場合（名前あり）と REQ-002 の場合（引数なし）の両方を確かめる。両方が合えば終了コード 0 で、どちらかが合わなければ 0 でない終了コードで終わる |
| REQ-004 | `scripts/greet.sh` と `scripts/greet.test.sh` はどちらも POSIX sh で動き、bash だけの書き方を含まない。この環境の `sh`（`dash`）で REQ-001〜REQ-003 を満たす |

「1 行だけ」は、期待する文字列の後に改行が 1 つ付き、それ以外の文字を出さないことを指す。

## Example Mapping

規則 REQ-001（名前あり）:

- 例: `sh scripts/greet.sh Alice` → 標準出力 `Hello, Alice!`、終了コード 0
- 例: `sh scripts/greet.sh Bob` → 標準出力 `Hello, Bob!`、終了コード 0
- 例: `sh scripts/greet.sh Alice Bob` → 第 1 引数だけを使い `Hello, Alice!`（第 2 引数以降は使わない）

規則 REQ-002（引数なし）:

- 例: `sh scripts/greet.sh` → 標準出力 `Hello, world!`、終了コード 0

規則 REQ-003（テスト）:

- 例: `greet.sh` が正しいとき、`sh scripts/greet.test.sh` → 終了コード 0
- 例: `greet.sh` が名前ありの場合に `Hello, Alice` （`!` が無い）を出すように壊れているとき、`sh scripts/greet.test.sh` → 0 でない終了コード
- 例: `greet.sh` が引数なしの場合に何も出さないように壊れているとき、`sh scripts/greet.test.sh` → 0 でない終了コード

規則 REQ-004（POSIX sh）:

- 例: `dash scripts/greet.sh Alice` と `dash scripts/greet.test.sh` が、`sh` で実行したときと同じ結果になる

質問（Open Questions に記す）:

- `sh scripts/greet.sh ""`（空の文字列を 1 つ渡す）は `Hello, !` と `Hello, world!` のどちらにするか

## Acceptance Criteria

| AC | Requirement | Criterion |
| --- | --- | --- |
| AC-1 | REQ-001 | リポジトリの根で `sh scripts/greet.sh Alice` を実行すると、標準出力が正確に `Hello, Alice!` と改行 1 つで、終了コードが 0 |
| AC-2 | REQ-002 | リポジトリの根で `sh scripts/greet.sh` を実行すると、標準出力が正確に `Hello, world!` と改行 1 つで、終了コードが 0 |
| AC-3 | REQ-003 | リポジトリの根で `sh scripts/greet.test.sh` を実行すると終了コードが 0 で、テストの中に名前ありの場合と引数なしの場合の両方の確かめがある |
| AC-4 | REQ-003 | `greet.sh` の出力をわざと変えた（例: `!` を消した）状態で `sh scripts/greet.test.sh` を実行すると、終了コードが 0 でない。確かめた後に `greet.sh` を元に戻す |
| AC-5 | REQ-004 | `dash scripts/greet.sh Alice`・`dash scripts/greet.sh`・`dash scripts/greet.test.sh` が AC-1〜AC-3 と同じ結果になり、`sh -n scripts/greet.sh` と `sh -n scripts/greet.test.sh` が構文の誤りを出さない |

確かめた結果（実行したコマンドと出力・終了コード）は、実装の後の確かめでテストの証拠として示す。

要件のカバレッジ:

| ID | Status |
| --- | --- |
| REQ-001 | covered |
| REQ-002 | covered |
| REQ-003 | covered |
| REQ-004 | covered |

## Out Of Scope

- `Hello` 以外の文言、他の言語へのあいさつ、オプション（`--help` 等）の追加
- 第 2 引数以降の扱いを決めること（第 1 引数だけを使い、ほかは使わない）
- ファイルに実行権限を付けて `./scripts/greet.sh` の形で実行できるようにすること
- CI（`.github/workflows/ci.yml`）や lefthook へテストの実行を足すこと
- bash・zsh 等の `sh` 以外のシェルで動くかを確かめること
- テストの枠組み（bats 等）を入れること

## Open Questions

- OQ-1: 空の文字列を 1 つ渡した `sh scripts/greet.sh ""` の出力は決まっていない。入力の bead は「引数なしで実行したとき」に `Hello, world!` とするので、要件では引数の個数が 0 のときだけを `Hello, world!` の場合とし、空の文字列の場合は受け入れの条件に含めない。どちらにするかは計画で決めてよい
- OQ-2: リポジトリの根以外のディレクトリから `sh scripts/greet.test.sh` 以外の形（例: `cd scripts && sh greet.test.sh`）で実行したときにも動くべきかは決まっていない。受け入れの条件はリポジトリの根からの実行だけとする
- OQ-3: このテストを CI で走らせるかは入力に無いため、範囲の外とした（Out Of Scope）。必要なら別の作業とする
