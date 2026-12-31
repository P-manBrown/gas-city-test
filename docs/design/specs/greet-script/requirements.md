---
schema: gc.build.requirements.v1
workflow:
  id: gct-dx4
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
    - path: beads/gct-co5
      hash: bead:gct-co5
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

# 要件: scripts/greet.sh 挨拶スクリプトとPOSIX shのテスト

入力: bead `gct-co5`「Add scripts/greet.sh greeting script with POSIX sh test」

## Problem Statement

このリポジトリには、引数で受け取った名前に挨拶を出すスクリプトが無い。POSIX shで書いた小さなスクリプト`scripts/greet.sh`と、その振る舞いを確かめるPOSIX shのテスト`scripts/greet.test.sh`を足す。

- 目的: `scripts/greet.sh`が、名前を渡せば`Hello, <name>!`を、渡さなければ`Hello, world!`を、末尾に改行を付けて標準出力に出す。`scripts/greet.test.sh`がその2つの場合を確かめ、結果を終了コードで返す
- 制約: どちらのファイルもPOSIX shで書く（`#!/bin/sh`、bashismを使わない）。依存はPOSIXのシェルと標準のユーティリティだけにする
- 進め方: 完全に自律で進める。設計の承認の段は置かない（build-basicの流れで、設計の文書は作らない）

## W6H

- Who: このリポジトリの開発者と、Gas Cityの実装・レビューのエージェント
- What: `scripts/greet.sh`（挨拶スクリプト）と`scripts/greet.test.sh`（そのテスト）の2ファイル
- When: このbuild-basicの流れ（workflow `gct-dx4`）の実装の段
- Where: リポジトリの根からの`scripts/`ディレクトリ（今は無いので新しく作る）
- Why: 名前への挨拶を出す最小のスクリプトと、それを自動で確かめる手段を持つため
- How: POSIX shで書き、`sh scripts/greet.sh ...`と`sh scripts/greet.test.sh`で動かして確かめる
- How much: 2ファイルの追加だけ。既存のファイルの振る舞いは変えない

## User Stories

- US-1: 開発者として、`sh scripts/greet.sh Alice`を実行して`Hello, Alice!`と出てほしい。名前に合わせた挨拶が得られるから
- US-2: 開発者として、`sh scripts/greet.sh`を引数無しで実行して`Hello, world!`と出てほしい。名前が無くても決まった挨拶が得られるから
- US-3: 開発者として、`sh scripts/greet.test.sh`を1回実行して、両方の場合が正しいかを終了コードで知りたい。手で出力を見比べずに済むから

## Technical Stories

- TS-1: `scripts/greet.sh`の1行目は`#!/bin/sh`にし、本体はPOSIX shの範囲で書く（`[[ ]]`、配列、`echo -e`、`local`、`$'...'`、`function`のキーワード等のbashismを使わない）。出力には`printf`を使い、`echo`の実装差に頼らない
- TS-2: `scripts/greet.test.sh`の1行目は`#!/bin/sh`にし、POSIX shの範囲で書く。`scripts/greet.sh`を`sh`で起動し、標準出力を期待値と比べる
- TS-3: `scripts/greet.test.sh`は、実行時のカレントディレクトリがリポジトリの根でなくても`scripts/greet.sh`を見つけられるよう、自分の置き場所（`$0`）から`scripts/greet.sh`のパスを決める
- TS-4: 比べ方は改行まで含めて正確に一致を見る。コマンド置換は末尾の改行を落とすので、末尾の改行も確かめる手段（例: 出力の後ろに番兵の文字を付けて比べる、`od`等でバイト列を比べる）を使う

## Behavior Requirements

- REQ-001: `scripts/greet.sh`はPOSIX shで書かれている。1行目が`#!/bin/sh`で、bashismを含まない
- REQ-002: `scripts/greet.sh`は、1つ目の引数`<name>`があるとき、標準出力にちょうど`Hello, <name>!`と改行1つを出し、終了コード0で終わる
- REQ-003: `scripts/greet.sh`は、引数が無いとき、標準出力にちょうど`Hello, world!`と改行1つを出し、終了コード0で終わる
- REQ-004: `scripts/greet.test.sh`はPOSIX shで書かれたテストで（1行目が`#!/bin/sh`、bashismを含まない）、`scripts/greet.sh`を実行して、名前を渡す場合と引数無しの場合の両方を確かめる
- REQ-005: `scripts/greet.test.sh`は、すべての場合が通れば終了コード0で、1つでも失敗すれば0でない終了コードで終わる。失敗したときは、どの場合が失敗したか（期待値と実際の出力）を標準エラー出力に出す

要件の対応表:

| ID | Status |
| --- | --- |
| REQ-001 | covered |
| REQ-002 | covered |
| REQ-003 | covered |
| REQ-004 | covered |
| REQ-005 | covered |

## Example Mapping

規則ごとの例:

- 規則: 名前があれば、その名前に挨拶する（REQ-002）
  - 例: `sh scripts/greet.sh Alice` → 標準出力`Hello, Alice!\n`、終了コード0
  - 例: `sh scripts/greet.sh Bob` → 標準出力`Hello, Bob!\n`、終了コード0
- 規則: 名前が無ければ、worldに挨拶する（REQ-003）
  - 例: `sh scripts/greet.sh` → 標準出力`Hello, world!\n`、終了コード0
- 規則: テストは結果を終了コードで返す（REQ-004、REQ-005）
  - 例: `scripts/greet.sh`が正しい → `sh scripts/greet.test.sh`の終了コードは0
  - 例: `scripts/greet.sh`が`Hello Alice`（カンマや`!`が無い）を出す → `sh scripts/greet.test.sh`の終了コードは0でない
  - 例: `scripts/greet.sh`が末尾の改行を出さない → `sh scripts/greet.test.sh`の終了コードは0でない

未解決の例（Open Questionsへ）:

- `sh scripts/greet.sh ""`（空文字の引数）の出力
- `sh scripts/greet.sh Alice Bob`（引数が2つ以上）の出力

## Acceptance Criteria

- AC-1（REQ-002）: リポジトリの根で`sh scripts/greet.sh Alice`を実行すると、標準出力がちょうど`Hello, Alice!`と改行1つ（バイト列`Hello, Alice!\n`）で、終了コードが0になる
- AC-2（REQ-003）: リポジトリの根で`sh scripts/greet.sh`を実行すると、標準出力がちょうど`Hello, world!`と改行1つ（バイト列`Hello, world!\n`）で、終了コードが0になる
- AC-3（REQ-004、REQ-005）: リポジトリの根で`sh scripts/greet.test.sh`を実行すると、終了コードが0になる
- AC-4（REQ-001、REQ-004）: 両ファイルの1行目が`#!/bin/sh`である。両ファイルをbashでないPOSIXのシェル（例: `dash`が入っていれば`dash scripts/greet.test.sh`）で動かしてもAC-1〜AC-3が成り立つ。入っていない場合は、bashism（`[[`、配列、`local`、`echo -e`、`$'...'`、`function`等）が無いことをコードを読んで確かめる
- AC-5（REQ-005）: `scripts/greet.sh`の出力を一時的に誤った文言に変えると（例: `Hello Alice`）、`sh scripts/greet.test.sh`が0でない終了コードで終わり、失敗した場合を標準エラー出力に出す。この確認は作業中の手元で行い、誤った変更はコミットしない

## Out Of Scope

- CI（GitHub Actions）やlefthookへの`scripts/greet.test.sh`の組み込み
- 名前以外のオプション（`--help`、言語の切り替え等）や、引数の検証・エスケープ
- 2つ目以降の引数の扱いを仕様として決めること（下のOpen Questionsを参照）
- `README.md`・`ARCHITECTURE.md`等のドキュメントへの使い方の追記
- shellcheck等の静的解析の道具を新しく入れること

## Open Questions

自律の流れのため、次の不明点は止まらずにここへ記録し、既定の扱いを置く。

- OQ-1: 空文字の引数（`sh scripts/greet.sh ""`）のとき、`Hello, !`を出すか`Hello, world!`を出すか。入力は「1つ目の引数があるとき」と書くだけで決めていない。既定の扱い: 引数の個数（`$#`）で分け、空文字でも引数として渡されたなら`Hello, !`を出す。テストでは確かめない
- OQ-2: 引数が2つ以上のとき。既定の扱い: 1つ目だけを使い、残りは無視する。テストでは確かめない
- OQ-3: 両ファイルに実行の権限（`chmod +x`）を付けるか。受け入れの条件は`sh`経由で動かすので必須ではない。既定の扱い: `#!/bin/sh`を持つので実行の権限を付ける
- OQ-4: このリポジトリにはテストを一括で動かす仕組みが無い。`scripts/greet.test.sh`をどこから呼ぶかは、この作業では決めない（Out Of Scope）
