---
schema: gc.build.requirements.v1
workflow:
  id: gct-zxp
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
    - path: docs/design/specs/greet-uppercase-option/design-candidate.md
      hash: sha256:7b9ede744bae9b6e6d1099d0de00923c833d28393526010efe11a0da7a129498
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006]
    - path: beads/gct-4jw
      hash: bead:gct-4jw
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

# Requirements: greet-uppercase-option

- ビルド対象: `gct-4jw`（ワークフローの根: `gct-zxp`）
- 土台のブランチ: `feat/greet-script`（`scripts/greet.sh`と`scripts/greet.test.sh`を加えるブランチ。その上に積む）
- 承認済みの設計: `docs/design/specs/greet-uppercase-option/design-candidate.md`
- 設計の承認: `docs/design/specs/greet-uppercase-option/design-approval.md`（autonomous、判定はdone）

## Problem Statement

土台のブランチ`feat/greet-script`の`scripts/greet.sh`は、引数がなければ`Hello, world!`を、あれば`Hello, <第1引数>!`を出すだけで、オプションを何も解釈しない。依頼`gct-4jw`は、`greet.sh`に`-u`オプションを加えてあいさつを大文字で出すこと（名前の引数があるときも、ないときも）と、`scripts/greet.test.sh`に`-u`の場合を加えることを求める。どちらのファイルもPOSIX shのままにし、`-u`を付けないときの動きは変えない。

## W6H

| 問い | 答え |
| --- | --- |
| Who（誰が使う） | `greet.sh`を走らせる開発者と、`greet.test.sh`を走らせる開発者・レビュアー |
| What（何を変える） | `scripts/greet.sh`に`-u`（あいさつを大文字で出す）を加え、`scripts/greet.test.sh`に`-u`の2つの場合を加える |
| When（いつ走らせる） | 手で走らせる。CIやlefthookからは走らせない（Out Of Scopeを参照） |
| Where（どこを変える） | 土台のブランチ`feat/greet-script`の`scripts/greet.sh`と`scripts/greet.test.sh` |
| Why（なぜ） | あいさつを大文字で出す手段を足すため。`-u`なしの今の使い方を壊さずに足す |
| How（どう作る） | 第1引数がちょうど`-u`なら`shift`で取り除き、名前を今までどおり決め、あいさつの1行を`tr '[:lower:]' '[:upper:]'`に通す（設計の案A）。テストは今の`check`関数で場合を足す |
| How much（どれだけ） | 2つのファイルの変更。足すテストの場合は`-u`だけと`-u Alice`の2つ |

## User Stories

- US-1: 開発者として、`sh scripts/greet.sh -u`を走らせたら`HELLO, WORLD!`が出てほしい。名前を渡さなくても大文字のあいさつが得られるように
- US-2: 開発者として、`sh scripts/greet.sh -u Alice`を走らせたら`HELLO, ALICE!`が出てほしい。渡した名前で大文字のあいさつが得られるように
- US-3: 今の使い方をする開発者として、`-u`を付けないときは今までとまったく同じ出力と終了の状態を得たい。今の呼び出し方が壊れないように
- US-4: レビュアーとして、`sh scripts/greet.test.sh`を走らせて、今の2つの場合と`-u`の2つの場合が通るかを`ok`/`not ok`と終了の状態で知りたい。手で出力を見比べずに済むように

## Technical Stories

- TS-1: 2つのファイルはPOSIX shのまま書き、dash（開発環境の`/bin/sh`）で走って通る。bashだけの機能（`[[ ]]`・配列・`local`・`$'...'`・`function`・`${name^^}`等）を使わない
- TS-2: 使う道具は`sh`とPOSIXの標準のコマンド（`printf`・`tr`等）だけにする（`.claude/rules/shared/scripts-authoring.md`）。`getopts`は使わない（`-u`なしの動きが変わるため。設計の案Bを参照）。shellcheckは環境にないので使わない
- TS-3: `set -eu`のもとで落ちないよう、`$1`を読む前に`[ "$#" -gt 0 ]`で引数があるのを確かめる
- TS-4: `-u`のときの終了の状態はパイプ`printf ... | tr ...`の最後のコマンド`tr`のもので、この使い方では0になる。新しいエラーの道は作らない
- TS-5: コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）。変数名は`upper`のように何を表すかが分かる名にする

## Behavior Requirements

| ID | 要求 |
| --- | --- |
| REQ-001 | `scripts/greet.sh`は、引数がちょうど1つでそれが`-u`のとき、標準出力へ`HELLO, WORLD!`と改行1つを出し、終了の状態0で終わる |
| REQ-002 | `scripts/greet.sh`は、第1引数がちょうど`-u`で、そのあとに引数が1つ以上あるとき、`-u`を取り除いた残りの引数へ今までの名前の決め方を当て（第1引数を名前とし、第2引数より後は無視する）、`Hello, <名前>!`の1行全体を大文字にして標準出力へ改行1つとともに出し、終了の状態0で終わる。`-u`のあとの引数は、`-`で始まっても空の文字列でも名前として扱う（`-u -u`は`HELLO, -U!`、`-u ""`は`HELLO, !`） |
| REQ-003 | `scripts/greet.sh`は、第1引数がちょうど`-u`という文字列でないとき（引数なしを含む）、今までとまったく同じ出力と終了の状態を返す。`-x`・`--`・`-U`・`-uu`等の`-`で始まる第1引数は今までどおり名前として出し、エラーにしない。`-u`を第2引数より後に置いたとき（例: `Alice -u`）も今までどおり無視し、大文字にしない |
| REQ-004 | 大文字にするのは`tr '[:lower:]' '[:upper:]'`で行い、英字（ASCII）の小文字を大文字にする。英字でない文字（`,`・`!`・空白・`-`等）は変えない。ASCII以外の文字の扱いは`tr`の実装とロケールに任せ、この変更では決めない。出力は`-u`のときも標準出力へ1行で、末尾に改行を1つ付ける |
| REQ-005 | `scripts/greet.test.sh`は、今の`check`関数と今の2つの場合（引数なし・引数`Alice`）をそのまま残し、`check`関数で次の2つの場合を足す: `-u`だけ（期待`HELLO, WORLD!`、場合の名前は`'-u without argument'`）と`-u`と引数`Alice`（期待`HELLO, ALICE!`、場合の名前は`'-u with argument Alice'`）。1つでも落ちたら終了の状態1、すべて通れば0で終わる仕組みは今のまま |
| REQ-006 | 2つのファイルは1行目が`#!/bin/sh`で、`set -eu`を付け、実行の権限（モード755）を持つまま保つ。POSIX shだけで書く。コード中のコメントは英語で、`greet.sh`の先頭のコメントに、第1引数に`-u`を付けるとあいさつを大文字で出すことを書き足す |

## Example Mapping

| ルール | 例 | 期待 |
| --- | --- | --- |
| REQ-001: `-u`だけなら`world`を大文字で | `sh scripts/greet.sh -u` | `HELLO, WORLD!`、終了の状態0 |
| REQ-002: `-u`のあとの第1引数を名前にして大文字で | `sh scripts/greet.sh -u Alice` | `HELLO, ALICE!`、終了の状態0 |
| REQ-002: `-u`のあとの`-u`は名前 | `sh scripts/greet.sh -u -u` | `HELLO, -U!`、終了の状態0 |
| REQ-002: `-u`のあとの空の文字列も名前 | `sh scripts/greet.sh -u ""` | `HELLO, !`、終了の状態0 |
| REQ-002: `-u`のあとの第2引数より後は無視 | `sh scripts/greet.sh -u Alice Bob` | `HELLO, ALICE!`、終了の状態0 |
| REQ-003: `-u`なしの引数なしは今のまま | `sh scripts/greet.sh` | `Hello, world!`、終了の状態0 |
| REQ-003: `-u`なしの名前は今のまま | `sh scripts/greet.sh Alice` | `Hello, Alice!`、終了の状態0 |
| REQ-003: `-u`でない`-`で始まる引数は名前 | `sh scripts/greet.sh -x` | `Hello, -x!`、終了の状態0 |
| REQ-003: `-U`は`-u`ではない | `sh scripts/greet.sh -U` | `Hello, -U!`、終了の状態0 |
| REQ-003: 第2引数より後の`-u`は無視 | `sh scripts/greet.sh Alice -u` | `Hello, Alice!`、終了の状態0 |
| REQ-004: 英字だけを大文字に | `sh scripts/greet.sh -u bob-2` | `HELLO, BOB-2!`、終了の状態0 |
| REQ-005: 4つの場合がすべて通れば0 | `sh scripts/greet.test.sh`（`greet.sh`が正しい） | `ok`の行が4つ、終了の状態0 |
| REQ-005: `-u`の動きを壊すと落ちる | `greet.sh`の大文字にする処理を外して`sh scripts/greet.test.sh` | `-u`の2つの場合が`not ok`、終了の状態1 |

`-u -u`・`-u ""`・`-u Alice Bob`・`-x`・`-U`・`Alice -u`・`-u bob-2`の例は動きを決めるための例で、`greet.test.sh`のテストする場合には含めない（Out Of Scopeを参照）。

## Acceptance Criteria

| ID | Status | 受け入れの基準 |
| --- | --- | --- |
| REQ-001 | covered | AC1: `sh scripts/greet.sh -u`が`HELLO, WORLD!`と改行を出し、0で終わる |
| REQ-002 | covered | AC2: `sh scripts/greet.sh -u Alice`が`HELLO, ALICE!`と改行を出し、0で終わる。`sh scripts/greet.sh -u -u`が`HELLO, -U!`を、`sh scripts/greet.sh -u ""`が`HELLO, !`を出し、どちらも0で終わる（手で確かめる） |
| REQ-003 | covered | AC3: `sh scripts/greet.sh`は`Hello, world!`、`sh scripts/greet.sh Alice`は`Hello, Alice!`、`sh scripts/greet.sh -x`は`Hello, -x!`を出し、どれも0で終わる。`sh scripts/greet.sh Alice -u`は`Hello, Alice!`を出す（手で確かめる） |
| REQ-004 | covered | `sh scripts/greet.sh -u bob-2`が`HELLO, BOB-2!`を出し、0で終わる（手で確かめる）。`greet.sh`が`tr '[:lower:]' '[:upper:]'`で大文字にしている |
| REQ-005 | covered | AC4: `sh scripts/greet.test.sh`が今の2つの場合と`-u`の2つの場合を確かめ、4つすべて通って0で終わる。AC5: `greet.sh`の`-u`の動きを壊すと（例: 大文字にしない）、`greet.test.sh`が`-u`の場合を`not ok`として0以外で終わる |
| REQ-006 | covered | AC6: 2つのファイルは`#!/bin/sh`で始まり、モード755を持ち、bashだけの機能を使わない（dashで走って通る）。AC7: コード中のコメントは英語で、`greet.sh`の先頭のコメントは`-u`のことを書いている |

### Testing expectations

- TDDの順で進める。先に`greet.test.sh`へ`-u`の2つの場合を足し、`greet.sh`を変える前に`sh scripts/greet.test.sh`が`-u`の2つの場合で`not ok`を出して1で終わるのを見る。そのあと`greet.sh`を変え、4つの場合がすべて`ok`で0で終わるのを見る
- `greet.sh`の大文字にする処理を一時的に外して`greet.test.sh`が0以外で終わることを確かめ（AC5）、元へ戻す
- Example Mappingのうちテストに含めない例（`-u -u`・`-u ""`・`-x`・`Alice -u`・`-u bob-2`等）は手で走らせて確かめる
- POSIX shだけで書いたことは、dashで走って通ることで確かめる。shellcheckは環境にないので使わない
- `ls -l scripts/`でモード755を、`head -n 1`で`#!/bin/sh`を確かめる

### Risks

- 確かめるのはdashだけなので、dashが受け付けるがPOSIXにない書き方を見落とすおそれがある。使う構文を`if`・`[ ]`・`shift`・パイプ・`printf`・`tr`に絞って減らす
- `tr '[:lower:]' '[:upper:]'`のASCII以外の文字の扱いは実装とロケールで変わる。この変更では決めず、テストもしない（Out Of Scopeを参照）
- `-u`を第1引数でだけ認めるため、`Alice -u`のような置き方では大文字にならない。これは「`-u`なしの動きを変えない」を守るための意図した動きで、REQ-003に記す
- テストはCIで走らないため、後の変更で壊れても自動では気付かない。CIへ加えることはこの変更の範囲外とする

## Out Of Scope

- `-u`の他のオプション（`--upper`・`--help`・`-l`等）を足すこと
- `getopts`等による一般的なオプションの解釈。`-u`を第2引数より後に置いたときに大文字にすること。知らないオプションをエラーにすること
- ASCII以外の文字（例: `é`）を大文字にする動きを決めること・テストすること
- `greet.test.sh`で依頼の2つの`-u`の場合の他（`-u -u`・`-u ""`・`-x`等）をテストすること。動きはREQ-002〜REQ-004で決めるが、依頼は`-u`の場合を名前の引数のあり・なしで求めるだけ
- CIやlefthookへテストを加えること。READMEへの使い方の追記

## Open Questions

なし。依頼`gct-4jw`と承認済みの設計から、すべての動きが1つに決まる。
