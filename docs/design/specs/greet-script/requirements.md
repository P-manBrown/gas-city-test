---
schema: gc.build.requirements.v1
workflow:
  id: gct-56r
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
    - path: beads/gct-rpe
      hash: bead:gct-rpe
      ids:
        - REQ-001
        - REQ-002
        - REQ-003
        - REQ-004
        - REQ-005
        - REQ-006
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

# 要件: scripts/greet.sh（POSIX sh の挨拶スクリプト）

入力: bead `gct-rpe`「Add scripts/greet.sh (POSIX sh greeting script) with test scripts/greet.test.sh」

## Problem Statement

このリポジトリには、名前を受け取って挨拶を出す小さなスクリプトがまだない。
POSIX sh だけで動く挨拶スクリプト `scripts/greet.sh` と、その振る舞いを確かめる
POSIX sh のテスト `scripts/greet.test.sh` を追加する。

- 目標: 引数に名前があれば `Hello, <name>!`、なければ `Hello, world!` を出すスクリプトと、
  両方の場合を確かめて結果を終了コードで返すテストをそろえる
- 制約: 2 つのファイルはどちらも POSIX sh で書き、bash だけの構文を使わない。
  この環境の `sh` は `dash`（`/usr/bin/dash`）であり、テストもこれで動かす

## W6H

- Who（誰が）: このリポジトリで作業する開発者と、変更を確かめる自動の流れ
- What（何を）: `scripts/greet.sh` と `scripts/greet.test.sh` の 2 ファイルを新しく追加する
- When（いつ）: スクリプトを呼ぶとき、およびテストを流してスクリプトを確かめるとき
- Where（どこで）: リポジトリの `scripts/` ディレクトリ（いまは存在しないので新しく作る）。
  コマンドはリポジトリのルートで実行する
- Why（なぜ）: 引数の有無で出力が変わる最小の振る舞いを、テスト付きで確かめられる形にするため
- How（どのように）: POSIX sh で書き、`sh scripts/greet.sh [<name>]` で呼ぶ。テストは
  `sh scripts/greet.test.sh` で流し、終了コードで合否を返す
- How much（どれだけ）: 2 ファイルだけ。外部の道具や依存は追加しない

## User Stories

- US-1: 開発者として、`sh scripts/greet.sh Alice` を実行して `Hello, Alice!` を得たい。
  それは、渡した名前に挨拶を出せるからだ
- US-2: 開発者として、引数なしで `sh scripts/greet.sh` を実行して `Hello, world!` を得たい。
  それは、名前がなくても既定の挨拶が出るからだ
- US-3: 開発者として、`sh scripts/greet.test.sh` を 1 回実行するだけで、両方の場合が正しいかを
  終了コードで知りたい。それは、変更のあとに振る舞いが壊れていないかをすぐ確かめられるからだ

## Technical Stories

- TS-1: 2 つのファイルは POSIX sh だけで書く。`[[ ]]`、配列、`local`、`function` キーワード、
  `$'...'`、`echo -e` などの bash だけの構文を使わない
- TS-2: 出力には `printf` を使い、渡された名前をそのまま（エスケープや解釈をせずに）出す
- TS-3: テストは `scripts/greet.sh` を `sh` で呼び、標準出力を期待値と完全に一致で比べる。
  1 つでも外れた場合は非 0 で終わり、どの場合が外れたかを標準エラー出力に出す
- TS-4: 新しい言語・コマンド・依存を追加しない（`sh` と POSIX の標準コマンドだけを使う）

## Behavior Requirements

- REQ-001: 第 1 引数 `<name>` を渡すと、`scripts/greet.sh` は標準出力に `Hello, <name>!` を
  1 行（末尾に改行 1 つ）だけ出し、終了コード 0 で終わる
- REQ-002: 引数を渡さないと、`scripts/greet.sh` は標準出力に `Hello, world!` を 1 行
  （末尾に改行 1 つ）だけ出し、終了コード 0 で終わる
- REQ-003: `scripts/greet.sh` と `scripts/greet.test.sh` はどちらも POSIX sh で書かれ、
  bash だけの構文を含まない。`dash` で `sh <file>` として実行して正しく動く
- REQ-004: `scripts/greet.test.sh` は、名前を渡す場合（例: `Alice`）と引数なしの場合の両方を
  確かめ、両方とも期待どおりなら終了コード 0 で終わる
- REQ-005: `scripts/greet.test.sh` は、どちらかの場合で `scripts/greet.sh` の出力が期待値と
  違うとき、非 0 の終了コードで終わる
- REQ-006: 名前は文字どおりに出す。`-n` やバックスラッシュを含む名前、空白を含む 1 つの引数
  （例: `"Ada Lovelace"`）でも、`Hello, <name>!` の `<name>` の部分は渡した文字列と同じになる

入力の bead `gct-rpe` に対する要件の対応:

| ID | Status |
| --- | --- |
| REQ-001 | covered |
| REQ-002 | covered |
| REQ-003 | covered |
| REQ-004 | covered |
| REQ-005 | covered |
| REQ-006 | covered |

## Example Mapping

| 規則 | 例（入力） | 期待する出力 | 終了コード |
| --- | --- | --- | --- |
| REQ-001 名前あり | `sh scripts/greet.sh Alice` | `Hello, Alice!` | 0 |
| REQ-002 引数なし | `sh scripts/greet.sh` | `Hello, world!` | 0 |
| REQ-006 空白を含む名前 | `sh scripts/greet.sh "Ada Lovelace"` | `Hello, Ada Lovelace!` | 0 |
| REQ-006 オプションに見える名前 | `sh scripts/greet.sh -n` | `Hello, -n!` | 0 |
| REQ-006 バックスラッシュを含む名前 | `sh scripts/greet.sh 'a\tb'` | `Hello, a\tb!`（`\t` はタブにしない） | 0 |
| REQ-004 テスト成功 | `sh scripts/greet.test.sh`（スクリプトが正しい） | 合否の表示は任意 | 0 |
| REQ-005 テスト失敗 | `sh scripts/greet.test.sh`（例: スクリプトが `Hi, Alice!` を出すように壊した状態） | 外れた場合を標準エラー出力に出す | 非 0 |

## Acceptance Criteria

リポジトリのルートで、次をすべて満たす。

- AC-1（REQ-001）: `sh scripts/greet.sh Alice` の標準出力が、バイト単位で `Hello, Alice!` と
  改行 1 つだけである（例: `[ "$(sh scripts/greet.sh Alice)" = 'Hello, Alice!' ]` が真で、
  `sh scripts/greet.sh Alice | wc -l` が `1`）。終了コードは 0
- AC-2（REQ-002）: `sh scripts/greet.sh` の標準出力が、バイト単位で `Hello, world!` と改行 1 つだけである。
  終了コードは 0
- AC-3（REQ-003）: 2 ファイルとも `dash` で `sh <file>` として実行して AC-1・AC-2・AC-4 を満たす。
  かつ、`[[`、`function` キーワード、`local`、配列（`=(`）、`$'`、`echo -e`、`source` を含まない
  （`grep -nE '\[\[|^\s*function |\blocal |=\(|\$'"'"'|echo -e|\bsource ' scripts/greet.sh scripts/greet.test.sh`
  の出力が空）
- AC-4（REQ-004）: `sh scripts/greet.test.sh` が終了コード 0 で終わり、テストの中に
  名前を渡す場合と引数なしの場合の 2 つの確認がある
- AC-5（REQ-005）: `scripts/greet.sh` の出力を一時的に壊した状態（例: `Hello` を `Hi` に変える）で
  `sh scripts/greet.test.sh` を実行すると、終了コードが非 0 になる。確かめたあとは元に戻す
- AC-6（REQ-006）: `sh scripts/greet.sh "Ada Lovelace"` が `Hello, Ada Lovelace!`、
  `sh scripts/greet.sh -n` が `Hello, -n!`、`sh scripts/greet.sh 'a\tb'` が `Hello, a\tb!`
  （バックスラッシュと `t` のまま）を出す

## Out Of Scope

- `sh` 以外のシェル（bash・zsh 等）での動作の保証と、それらでの確認
- 実行ビット（`chmod +x`）や shebang だけでの直接実行（`./scripts/greet.sh`）の保証。
  呼び方は `sh scripts/greet.sh` とする
- 2 つ目以降の引数の扱い（第 1 引数だけを使い、残りは使わない）
- 多言語化、挨拶の文言の変更、オプション（`--help` 等）の追加
- テストを lefthook・CI・タスクランナーに組み込むこと
- `shellcheck` などの静的解析の道具の追加（この環境には入っていない）
- README などほかのドキュメントの更新

## Open Questions

- OQ-1: 空文字列の引数（`sh scripts/greet.sh ""`）を「名前あり」として `Hello, !` を出すか、
  「引数なし」として `Hello, world!` を出すかは、入力の bead に書かれていない。
  受け入れ条件には含めない。計画では `Hello, world!` を出す（`${1:-world}` の扱い）を仮の方針とし、
  決めた振る舞いを計画に書く
- OQ-2: テストをリポジトリのルート以外のディレクトリから実行したときに動くこと
  （テスト自身の場所から `greet.sh` を探すこと）は求められていない。受け入れ条件はルートで
  実行する場合だけとし、ほかのディレクトリからの実行に対応するかは計画で決める
- OQ-3: テストの成功時の表示（何も出さないか、`ok` 等を出すか）は求められていない。
  合否は終了コードだけで判定し、表示の形は計画で決める
