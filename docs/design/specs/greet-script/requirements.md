---
schema: gc.build.requirements.v1
workflow:
  id: gct-8v8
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
    - path: beads/gct-pvr
      hash: bead:gct-pvr
      ids:
        - REQ-001
        - REQ-002
        - REQ-003
        - REQ-004
        - REQ-005
    - path: beads/gct-dwt
      hash: bead:gct-dwt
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

# 要件: scripts/greet.sh（POSIX sh の挨拶スクリプト）

入力の対象は bead `gct-pvr`（「Add scripts/greet.sh (POSIX sh greeting script) with scripts/greet.test.sh」）で、input convoy `gct-dwt` を通して渡された。この文書は、その bead の本文と受け入れ条件をそのまま要件に写したものである。

## Problem Statement

このリポジトリには、名前を受け取って挨拶を出すスクリプトがない。`scripts/greet.sh` を足し、第 1 引数の名前で `Hello, <name>!` を、引数がなければ `Hello, world!` を出すようにする。あわせて、その振る舞いを確かめるテスト `scripts/greet.test.sh` を足す。どちらも POSIX sh だけで書く。

- 目的: 上の 2 つのファイルを足し、テストが通る状態にする
- 制約: POSIX sh の機能だけを使う（bashism を使わない）。人の承認の関門は置かず、完全に自律で進める

## W6H

- Who（誰が）: このリポジトリで作業する開発者と、Gas City の自律ワーカー
- What（何を）: `scripts/greet.sh` と `scripts/greet.test.sh` の 2 つの新しいファイル
- When（いつ）: build-basic の流れ（計画 → 実装 → 受け入れ条件とテストの証拠の確認）の中で
- Where（どこに）: リポジトリ直下の `scripts/` ディレクトリ（いまは無いので新しく作る）
- Why（なぜ）: 名前つきの挨拶を出す小さなスクリプトと、その振る舞いを守るテストが欲しいため
- How（どう作るか）: 先頭行を `#!/bin/sh` にし、実行権限をつけ、POSIX sh の機能だけで書く
- How much（どれだけ）: ファイル 2 つ。テストのケースは、名前ありと名前なしの少なくとも 2 つ

## User Stories

- US-1: 開発者として、`sh scripts/greet.sh Alice` を実行して `Hello, Alice!` を見たい。渡した名前で挨拶が出ることを確かめたいからである
- US-2: 開発者として、`sh scripts/greet.sh` を引数なしで実行して `Hello, world!` を見たい。名前を渡さないときにも決まった挨拶が出てほしいからである
- US-3: 開発者として、`sh scripts/greet.test.sh` を 1 回実行して、2 つのケースがどちらも通るかを終了コードで知りたい。手で出力を見比べずに済ませたいからである

## Technical Stories

- TS-1: `scripts/greet.sh` は先頭行が `#!/bin/sh` で、実行権限（`chmod +x`）がついている
- TS-2: `scripts/greet.test.sh` は先頭行が `#!/bin/sh` で、実行権限がついている
- TS-3: 2 つのファイルは POSIX sh の機能だけを使う。`[[ ]]`・配列・`local`・`function` キーワード・`$'...'`・`echo -e`・`source` 等の bashism を使わない。出力には `printf` を使うのが望ましい
- TS-4: 2 つのファイルは `dash`（`/bin/sh`）で動く。devcontainer のベースイメージ（Debian bookworm）では `/bin/sh` は `dash` である

## Behavior Requirements

- REQ-001: `sh scripts/greet.sh <name>` は、標準出力にちょうど `Hello, <name>!` の 1 行（末尾は改行 1 つ）を出し、終了コード 0 で終わる。例: `sh scripts/greet.sh Alice` は `Hello, Alice!` を出す
- REQ-002: `sh scripts/greet.sh` を引数なしで実行すると、標準出力にちょうど `Hello, world!` の 1 行（末尾は改行 1 つ）を出し、終了コード 0 で終わる
- REQ-003: `scripts/greet.test.sh` は `scripts/greet.sh` を実行して、少なくとも名前ありのケース（REQ-001）と名前なしのケース（REQ-002）を確かめる。すべてのケースが通れば終了コード 0、1 つでも失敗すれば 0 以外で終わる。リポジトリ直下から `sh scripts/greet.test.sh` で実行できる
- REQ-004: 2 つのファイルは POSIX sh の機能だけを使い、bashism を含まない。`dash` で実行して REQ-001〜REQ-003 が成り立つ
- REQ-005: 2 つのファイルは先頭行が `#!/bin/sh` で、実行権限がついている（git 上のモードが `100755`）

### Coverage

| ID | Status |
| --- | --- |
| REQ-001 | covered |
| REQ-002 | covered |
| REQ-003 | covered |
| REQ-004 | covered |
| REQ-005 | covered |

## Example Mapping

規則: 第 1 引数があれば、その名前で挨拶する（REQ-001）

- 例: `sh scripts/greet.sh Alice` → 標準出力 `Hello, Alice!`、終了コード 0
- 例: `sh scripts/greet.sh Bob` → 標準出力 `Hello, Bob!`、終了コード 0

規則: 引数がなければ `world` で挨拶する（REQ-002）

- 例: `sh scripts/greet.sh` → 標準出力 `Hello, world!`、終了コード 0

規則: テストは全ケースが通るときだけ 0 で終わる（REQ-003）

- 例: `scripts/greet.sh` が正しいとき、`sh scripts/greet.test.sh` → 終了コード 0
- 例: `scripts/greet.sh` が `Hello, Alice!` 以外を出すように壊れているとき、`sh scripts/greet.test.sh` → 終了コード 0 以外

問い（Open Questions に記録）:

- 空文字列の引数（`sh scripts/greet.sh ""`）や 2 つ以上の引数のときの出力は、入力で決まっていない

## Acceptance Criteria

- AC-1（REQ-001）: リポジトリ直下で `sh scripts/greet.sh Alice` を実行すると、標準出力がちょうど `Hello, Alice!` と改行 1 つで、終了コードが 0 である
- AC-2（REQ-002）: リポジトリ直下で `sh scripts/greet.sh` を実行すると、標準出力がちょうど `Hello, world!` と改行 1 つで、終了コードが 0 である
- AC-3（REQ-003）: リポジトリ直下で `sh scripts/greet.test.sh` を実行すると終了コードが 0 で、テストの中に名前ありと名前なしの 2 つのケースがある
- AC-4（REQ-003）: `scripts/greet.sh` の出力を一時的に壊す（例: `Hello` を `Hi` にする）と、`sh scripts/greet.test.sh` の終了コードが 0 以外になる。確かめたあとは元に戻す
- AC-5（REQ-004）: `dash scripts/greet.sh Alice`・`dash scripts/greet.sh`・`dash scripts/greet.test.sh` がそれぞれ AC-1〜AC-3 と同じ結果になる。ファイルの中に bashism（`[[`・配列・`local`・`function`・`$'...'`・`echo -e`・`source`）がない
- AC-6（REQ-005）: 2 つのファイルの先頭行が `#!/bin/sh` で、`git ls-files -s scripts/greet.sh scripts/greet.test.sh` のモードがどちらも `100755` である

## Out Of Scope

- `scripts/greet.sh` の多言語化、オプション（`--help` 等）、挨拶の文言を変える設定
- 空文字列の引数・2 つ以上の引数のときの振る舞いを決めること（Open Questions に記録する）
- テストを CI（`.github/workflows/ci.yml`）や lefthook に組み込むこと。今の CI は Markdown の lint だけを行う
- shellcheck 等の静的解析の道具を新しく入れること
- 既存のファイル・ルール・共通ファイル（`.claude/rules/shared/` 等）を直すこと

## Open Questions

- OQ-1: 空文字列の引数（`sh scripts/greet.sh ""`）のとき、`Hello, !` を出すのか `Hello, world!` を出すのかが入力で決まっていない。受け入れ条件には関わらないため、計画の段で決めてよい（決めなければ実装の自然な振る舞いに任せる）
- OQ-2: 2 つ以上の引数（`sh scripts/greet.sh Alice Bob`）のとき、第 1 引数だけを使うのか全部をつなげるのかが入力で決まっていない。入力は「first argument」と書いているので、第 1 引数だけを使うのが素直な読みである
- OQ-3: `scripts/greet.test.sh` をリポジトリ直下以外の場所から実行しても動くようにするか（自分の置き場所から `greet.sh` を探すか）が入力で決まっていない。受け入れ条件はリポジトリ直下からの実行だけを求める
- OQ-4: プロジェクトのルール `.claude/rules/shared/scripts-authoring.md` は「基本はシェル（bash）で書く」としているが、その `paths` は `.claude/`・`.lefthook/` 等に限られ、`scripts/` は当たらない。入力が POSIX sh を明示しているので、入力に従う
