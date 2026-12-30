---
schema: gc.build.requirements.v1
workflow:
  id: gct-79f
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
    - path: beads/gct-363
      hash: bead:gct-363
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

# 要件: `scripts/greet.sh` と POSIX sh のテスト

入力: bead `gct-363`（Add scripts/greet.sh greeting script with a POSIX sh test）。

## Problem Statement

このリポジトリには、引数で受け取った名前にあいさつを出す小さなスクリプトがない。
POSIX sh だけで書いたあいさつのスクリプト `scripts/greet.sh` と、その出力を確かめるテスト `scripts/greet.test.sh` を加える。

- 目的: `sh scripts/greet.sh <name>` で `Hello, <name>!` を、引数なしで `Hello, world!` を出す。テストを 1 本の `sh` の実行で回し、終了コードで合否が分かるようにする
- 制約: 2 本とも `#!/bin/sh` で始まる実行可能なファイルにし、POSIX sh の機能だけを使う（bash 固有の構文・組み込みコマンドを使わない）。外部の道具（`shellcheck`、`bats` 等）を新たに入れることは前提にしない

## W6H

- Who: このリポジトリで作業する開発者とエージェント。テストを実行するのも同じ人たち
- What: `scripts/greet.sh`（あいさつを出す）と `scripts/greet.test.sh`（その出力を確かめる）の 2 本の POSIX sh スクリプト
- When: 実装の段で作り、レビューの段で受け入れ条件とテストの証跡を確かめる
- Where: リポジトリ直下の `scripts/` ディレクトリ（いまは存在しないので新たに作る）
- Why: 引数の有無で出力が変わる小さなスクリプトと、その振る舞いを確かめるテストを、POSIX sh だけで用意するため
- How: `greet.sh` は第 1 引数を名前として `printf` 等で 1 行を出す。`greet.test.sh` は `greet.sh` を `sh` で動かし、出力を期待値と比べ、1 件でも食い違えば非 0 で終わる
- How much: スクリプト 2 本だけ。設計の文書と設計の承認は要らない（入力 bead が明示している）

## User Stories

- 開発者として、`sh scripts/greet.sh Alice` を実行して `Hello, Alice!` を得たい。名前を渡してあいさつを出せるようにするため
- 開発者として、引数なしの `sh scripts/greet.sh` で `Hello, world!` を得たい。名前がないときも既定のあいさつを出せるようにするため
- 開発者として、`sh scripts/greet.test.sh` の終了コードだけで `greet.sh` の振る舞いが正しいかを知りたい。手で出力を見比べずに済ませるため

## Technical Stories

- `scripts/greet.sh` は `#!/bin/sh` で始め、実行の権限（`chmod +x`）を付けてコミットする
- `scripts/greet.test.sh` も `#!/bin/sh` で始め、実行の権限を付けてコミットする
- 2 本とも POSIX sh の機能だけで書く。この環境の `/bin/sh` は `dash` なので、`sh` での実行がそのまま bash 固有の機能を使っていないことの確かめの 1 つになる
- `greet.test.sh` は、リポジトリの直下から `sh scripts/greet.test.sh` で実行したときに `scripts/greet.sh` を見つけて動かせること

## Behavior Requirements

| ID | 要件 |
| --- | --- |
| REQ-001 | `scripts/greet.sh` は第 1 引数 `<name>` を受け取ると、標準出力に `Hello, <name>!` と改行 1 つだけを出し、終了コード 0 で終わる |
| REQ-002 | `scripts/greet.sh` は引数がないとき、標準出力に `Hello, world!` と改行 1 つだけを出し、終了コード 0 で終わる |
| REQ-003 | `scripts/greet.sh` は `#!/bin/sh` で始まる実行可能なファイルである |
| REQ-004 | `scripts/greet.test.sh` は `#!/bin/sh` で始まる実行可能なファイルで、`scripts/greet.sh` を動かして REQ-001（`Alice` を渡す場合）と REQ-002（引数なしの場合）の出力を期待値と比べる |
| REQ-005 | `scripts/greet.test.sh` はすべての場合が合えば終了コード 0 で、1 件でも食い違えば非 0 の終了コードで終わる。食い違った場合は、どの場合が食い違ったかを標準エラー出力に出す |
| REQ-006 | 2 本のスクリプトは POSIX sh の機能だけを使う（`[[ ]]`、配列、`function` キーワード、`local`、`echo -e`、プロセス置換 `<( )` 等の bash 固有の機能を使わない） |

## Example Mapping

- ルール: 名前を渡すとその名前にあいさつする（REQ-001）
  - 例: `sh scripts/greet.sh Alice` → `Hello, Alice!`（改行 1 つ）、終了コード 0
  - 例: `sh scripts/greet.sh Bob` → `Hello, Bob!`
- ルール: 引数がなければ `world` にあいさつする（REQ-002）
  - 例: `sh scripts/greet.sh` → `Hello, world!`（改行 1 つ）、終了コード 0
- ルール: テストは食い違いを終了コードで知らせる（REQ-004、REQ-005）
  - 例: `greet.sh` が正しく実装されているとき、`sh scripts/greet.test.sh` は終了コード 0
  - 例: `greet.sh` が `Hello, Alice!` の代わりに `Hi, Alice!` を出すように壊されたとき、`sh scripts/greet.test.sh` は非 0 で終わり、食い違った場合を標準エラー出力に出す
- 質問（未決）: 空文字列の引数 `""` や 2 つ目以降の引数の扱い → Open Questions を参照

## Acceptance Criteria

| ID | Status |
| --- | --- |
| REQ-001 | covered |
| REQ-002 | covered |
| REQ-003 | covered |
| REQ-004 | covered |
| REQ-005 | covered |
| REQ-006 | covered |

各要件の受け入れ条件（リポジトリの直下で実行する）:

- AC-1（REQ-001）: `sh scripts/greet.sh Alice` の標準出力が、ちょうど `Hello, Alice!` と改行 1 つである（例: `[ "$(sh scripts/greet.sh Alice)" = 'Hello, Alice!' ]` が真で、`sh scripts/greet.sh Alice | od -c` の最後の 2 文字が `!` と `\n` である）。終了コードは 0
- AC-2（REQ-002）: `sh scripts/greet.sh` の標準出力が、ちょうど `Hello, world!` と改行 1 つである。終了コードは 0
- AC-3（REQ-003、REQ-004）: `head -n 1 scripts/greet.sh` と `head -n 1 scripts/greet.test.sh` がともに `#!/bin/sh` で、`test -x` が 2 本とも真である。git でも実行の権限付きで記録されている（`git ls-files -s scripts/` のモードが `100755`）
- AC-4（REQ-004、REQ-005）: `sh scripts/greet.test.sh` が終了コード 0 で終わる。テストの中に `Alice` を渡す場合と引数なしの場合の 2 つの確かめがある
- AC-5（REQ-005）: `greet.sh` を一時的に壊した場合（例: 出力の `Hello` を別の語に変えた写し）に、`greet.test.sh` が非 0 で終わり、食い違った場合を標準エラー出力に出す。レビューでこの確かめの証跡を示す
- AC-6（REQ-006）: 2 本とも `dash`（この環境の `/bin/sh`）で上の AC-1〜AC-4 を満たし、REQ-006 に挙げた bash 固有の構文がスクリプトに含まれない（レビューで目視とキーワードの検索で確かめる）
- AC-7: 追加した Markdown がある場合、リポジトリの CI と同じ `npx --yes markdownlint-cli2@0.24.2 "**/*.md"` が通る

## Out Of Scope

- `scripts/greet.sh` を CI（`.github/workflows/ci.yml`）で自動実行するようにすること
- `shellcheck`、`checkbashisms`、`bats` 等の道具を開発環境やパッケージの管理ファイルに加えること
- `Hello, <name>!` 以外の言語・書式でのあいさつ、オプション（`--help` 等）の追加
- 名前の文字種の検査や、改行を含む名前等の特殊な入力への対応
- `ARCHITECTURE.md`、`docs/decisions/` 等、ほかの文書の更新

## Open Questions

- 空文字列の引数（`sh scripts/greet.sh ""`）を「引数なし」と同じに扱うか（`Hello, world!`）、そのまま名前として扱うか（`Hello, !`）。入力 bead は「引数がないとき」だけを決めている。既定の仮定: 受け入れ条件の対象にしない。どちらにするかは計画で決め、決めた振る舞いを計画に書く
- 2 つ目以降の引数の扱い。既定の仮定: 第 1 引数だけを使い、残りは無視する。受け入れ条件の対象にはしない
- `greet.test.sh` を `scripts/` 以外の作業ディレクトリから実行したときにも動くようにするか。既定の仮定: 受け入れ条件はリポジトリの直下からの実行だけとし、テストが自分の置き場所から `greet.sh` を探すかどうかは計画で決める
