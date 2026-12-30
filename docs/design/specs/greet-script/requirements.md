---
schema: gc.build.requirements.v1
workflow:
  id: gct-c97
  formula: superpowers-build
methodology:
  pack: superpowers
  name: superpowers-brainstorming
producer:
  formula: superpowers-brainstorming
  stage: write-requirements-spec
  attempt: 1
status: approved
trace:
  upstream:
    - path: docs/design/specs/greet-script/design-candidate.md
      hash: sha256:a3ee0219a75a776c9395f1aa3301e726575bc493e73f27068d8225a3bad82973
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006]
    - path: beads/gct-39t
      hash: bead:gct-39t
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

# Requirements: greet-script

- ビルド対象: `gct-39t`（ワークフローの根: `gct-c97`）
- 承認済みの設計: `docs/design/specs/greet-script/design-candidate.md`
- 設計の承認: `docs/design/specs/greet-script/design-approval.md`（autonomous、判定はdone）

## Problem Statement

リポジトリにはシェルスクリプトもテストもまだない。依頼`gct-39t`は、POSIX shで書いたあいさつのスクリプト`scripts/greet.sh`と、それを確かめるPOSIX shのテスト`scripts/greet.test.sh`を求める。`greet.sh`は第1引数があれば`Hello, <name>!`を、引数がなければ`Hello, world!`を出す。どちらのファイルもbashだけの機能を使わない。

## W6H

| 問い | 答え |
| --- | --- |
| Who（誰が使う） | スクリプトを走らせる開発者と、テストを走らせる開発者・レビュアー |
| What（何を作る） | `scripts/greet.sh`（あいさつを出す）と`scripts/greet.test.sh`（その2つの場合を確かめる） |
| When（いつ走らせる） | 手で走らせる。CIやlefthookからは走らせない（Out Of Scopeを参照） |
| Where（どこに置く） | リポジトリの`scripts/`ディレクトリ（新しく作る） |
| Why（なぜ） | Gas CityのPRの流れを、小さく確かめられる変更で試すため |
| How（どう作る） | `$#`で引数の有無を分け、`printf`で出す（設計の案A）。テストは素のPOSIX shでスクリプトを`sh`で走らせ、出力を比べる |
| How much（どれだけ） | 2つのファイル。テストする場合は引数なしと引数`Alice`の2つ |

## User Stories

- US-1: 開発者として、`sh scripts/greet.sh`を引数なしで走らせたら`Hello, world!`が出てほしい。名前を渡さなくても決まったあいさつが得られるように
- US-2: 開発者として、`sh scripts/greet.sh Alice`を走らせたら`Hello, Alice!`が出てほしい。渡した名前であいさつが得られるように
- US-3: レビュアーとして、`sh scripts/greet.test.sh`を走らせて、2つの場合が通るかを`ok`/`not ok`と終了の状態で知りたい。手で出力を見比べずに済むように

## Technical Stories

- TS-1: 2つのファイルはPOSIX shで書き、dash（開発環境の`/bin/sh`）で走って通る。bashだけの機能（`[[ ]]`・配列・`local`・`$'...'`・`function`等）を使わない
- TS-2: 使う道具は`sh`とPOSIXの標準のコマンド（`printf`・`dirname`等）だけにする。batsやshunit2等のテストの枠組み、shellcheckは使わない（環境に入っていない）
- TS-3: `greet.test.sh`は自分の場所を`dirname -- "$0"`で求め、同じディレクトリの`greet.sh`を`sh`で走らせる。どのディレクトリから走らせても動き、`greet.sh`の実行の権限に頼らない
- TS-4: コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）

## Behavior Requirements

| ID | 要求 |
| --- | --- |
| REQ-001 | `scripts/greet.sh`は、引数の数`$#`が0のとき、標準出力へ`Hello, world!`と改行1つを出し、終了の状態0で終わる |
| REQ-002 | `scripts/greet.sh`は、引数が1つ以上あるとき、標準出力へ`Hello, <第1引数>!`と改行1つを出し、終了の状態0で終わる。第1引数は`printf '%s'`で文字どおりに出す（`-n`や`\`を含んでもそのまま）。`echo`は使わない |
| REQ-003 | 空の文字列`""`を第1引数に渡したときは「引数がある」とみなし、`Hello, !`を出す（`${1:-world}`のように`world`へ置き換えない）。第2引数より後は使わず、エラーにもしない。入力は引数だけで、標準入力・環境変数・ファイルは読まない |
| REQ-004 | `scripts/greet.test.sh`は、引数なし（期待`Hello, world!`）と引数`Alice`（期待`Hello, Alice!`）の2つの場合を確かめる。出力を`$(...)`で受け、`[ "$actual" = "$expected" ]`で比べる。通った場合は`ok - <場合の名前>`を、落ちた場合は`not ok - <場合の名前>`と期待・実際の出力を標準出力へ出す。1つでも落ちたら終了の状態1、すべて通れば0で終わる。落ちても残りの場合は走らせる。`greet.sh`が見つからない・0以外で終わったときもその場合を`not ok`として数え、`set -e`で途中で止まらない |
| REQ-005 | 2つのファイルは1行目が`#!/bin/sh`で、実行の権限を持つ（モード755）。`set -eu`を付ける。POSIX shだけで書き、bashだけの機能を使わない |
| REQ-006 | 2つのファイルのコード中のコメントは英語で書く。`greet.sh`には何をするスクリプトかを1〜2行のコメントで書く |

## Example Mapping

| ルール | 例 | 期待 |
| --- | --- | --- |
| REQ-001: 引数がなければ`world` | `sh scripts/greet.sh` | `Hello, world!`、終了の状態0 |
| REQ-002: 第1引数をそのまま出す | `sh scripts/greet.sh Alice` | `Hello, Alice!`、終了の状態0 |
| REQ-002: 名前を文字どおりに出す | `sh scripts/greet.sh -n` | `Hello, -n!`、終了の状態0 |
| REQ-003: 空の文字列も引数とみなす | `sh scripts/greet.sh ""` | `Hello, !`、終了の状態0 |
| REQ-003: 第2引数より後は無視する | `sh scripts/greet.sh Alice Bob` | `Hello, Alice!`、終了の状態0 |
| REQ-004: すべて通れば0 | `sh scripts/greet.test.sh`（`greet.sh`が正しい） | `ok`の行が2つ、終了の状態0 |
| REQ-004: 1つでも落ちれば1 | `greet.sh`の出力の文言を変えて`sh scripts/greet.test.sh` | `not ok`の行と期待・実際の出力、終了の状態1 |

空の文字列・`-n`・複数の引数の例は動きを決めるための例で、`greet.test.sh`のテストする場合には含めない（Out Of Scopeを参照）。

## Acceptance Criteria

| ID | Status | 受け入れの基準 |
| --- | --- | --- |
| REQ-001 | covered | AC1: `sh scripts/greet.sh`が`Hello, world!`と改行を出し、0で終わる |
| REQ-002 | covered | AC2: `sh scripts/greet.sh Alice`が`Hello, Alice!`と改行を出し、0で終わる |
| REQ-003 | covered | `sh scripts/greet.sh ""`が`Hello, !`を、`sh scripts/greet.sh Alice Bob`が`Hello, Alice!`を出し、どちらも0で終わる（手で確かめる） |
| REQ-004 | covered | AC3: `sh scripts/greet.test.sh`が2つの場合を確かめ、どちらも通って0で終わる。AC4: `greet.sh`の出力を変えて壊すと、`greet.test.sh`が0以外で終わる |
| REQ-005 | covered | AC5: 2つのファイルは`#!/bin/sh`で始まり、モード755を持ち、bashだけの機能を使わない（dashで走って通る） |
| REQ-006 | covered | AC6: コード中のコメントは英語 |

### Testing expectations

- `sh scripts/greet.test.sh`（dash）を走らせ、`ok`の行が2つ出て0で終わることを確かめる
- `greet.sh`の出力を一時的に壊して`greet.test.sh`が0以外で終わることを確かめ（AC4）、元へ戻す
- POSIX shだけで書いたことは、dashで走って通ることで確かめる。shellcheckは環境にないので使わない
- `ls -l scripts/`でモード755を、`head -n 1`で`#!/bin/sh`を確かめる

### Risks

- 確かめるのはdashだけなので、dashが受け付けるがPOSIXにない書き方を見落とすおそれがある。Behavior Requirementsで使う構文を`if`・`[ ]`・`$(...)`・`printf`・`dirname`に絞って減らす
- テストはCIで走らないため、後の変更で壊れても自動では気付かない。CIへ加えることはこの変更の範囲外とする

## Out Of Scope

- `greet.test.sh`で引数なしと`Alice`より後の場合（空の文字列・空白を含む名前・複数の引数）をテストすること。動きはREQ-003で決めるが、依頼は2つの場合を求めるだけ
- CIやlefthookへテストを加えること
- READMEへの使い方の追記
- オプション（`--help`等）・多言語のあいさつ
- テストの枠組み（bats・shunit2等）やshellcheckを入れること

## Open Questions

なし。依頼`gct-39t`と承認済みの設計から、すべての動きが1つに決まる。
