# Design candidate: greet-uppercase-option

- ビルド対象: `gct-4jw`（ワークフローの根: `gct-zxp`、入力のconvoy: `gct-cte`）
- 土台のブランチ: `feat/greet-script`（`scripts/greet.sh`と`scripts/greet.test.sh`を加えるブランチ。その上に積む）
- 承認の状態: 承認済み（autonomous。`design-approval.md`を参照）
- 試行: 1

## Requested outcome

`gct-4jw`の依頼をそのまま写す。

- `scripts/greet.sh`に`-u`オプションを加え、あいさつを大文字で出す。名前の引数があるときも、ないときも
- `scripts/greet.test.sh`に`-u`の場合を加える
- どちらのファイルもPOSIX shのままにし、bashだけの機能を使わない
- `-u`を付けないときの動きは変えない

## Brainstorming checklist

| 項目 | 状態 | 記録 |
| --- | --- | --- |
| 1. プロジェクトの状況を調べた | 済み | 下の「Project context」 |
| 2. Visual Companionの要否 | 不要 | CLIの出力だけで、見た目で決める問いがない。申し出はしない |
| 3. 明確にする問い（1つずつ） | 問いなし | 依頼と土台のブランチの実装から決まる。決めた解釈は「Decisions from the request」に記す |
| 4. 2〜3の案と比較・推奨 | 済み | 「Approach tradeoffs」 |
| 5. 推奨する設計を節に分けて示す | 済み | 「Design」 |

## Project context

- 土台のブランチ`feat/greet-script`の`scripts/greet.sh`は、`$#`が0なら`name=world`、そうでなければ`name=$1`とし、`printf 'Hello, %s!\n' "$name"`で出す。`set -eu`を付け、オプションは何も解釈しない。そのため今は`-u`・`-x`・`--`のような`-`で始まる引数も名前として出す（例: `sh scripts/greet.sh -x`は`Hello, -x!`）
- 土台のブランチの`scripts/greet.test.sh`は、`check <場合の名前> <期待する出力> [greet.shの引数...]`という関数で場合を確かめる。`greet.sh`を`sh`で走らせて出力と終了の状態を受け、`ok`/`not ok`を出し、1つでも落ちたら1で終わる。今の場合は「引数なし」と「引数Alice」の2つ。引数を`"$@"`でそのまま渡すので、`-u`の場合も同じ関数で足せる
- 土台のブランチの設計は`docs/design/specs/greet-script/design-candidate.md`と`docs/design/specs/greet-script/requirements.md`にある。空の文字列の引数は「引数がある」とみなす（`Hello, !`）、第2引数より後は無視する、`echo`ではなく`printf '%s'`で出す、と決めている
- 開発環境の`/bin/sh`はdash。`tr`は`/usr/bin/tr`（ベースイメージのDebianのcoreutils）にあり、POSIXの標準のコマンド。shellcheckは入っていない
- `.claude/rules/shared/scripts-authoring.md`は、環境で明示的に入れてある道具だけを使うよう定める。`sh`とPOSIXの標準のコマンド（`printf`・`tr`・`dirname`等）だけを使う
- `.claude/rules/shared/code-comments.md`により、コード中のコメントは英語で書く
- リモートに`feat/add-greet-upper-option`という別のブランチがあるが、これは以前の試しの流れのもので、土台は`feat/greet-script`。この設計はそのブランチに頼らない

## Decisions from the request

依頼の文言と「`-u`なしの動きを変えない」という縛りから決まる解釈を、あいまいさが残らないよう明記する。

- 「大文字で出す」は、あいさつの1行すべてを大文字にすることと読む。`sh scripts/greet.sh -u`は`HELLO, WORLD!`、`sh scripts/greet.sh -u Alice`は`HELLO, ALICE!`を出す
- `-u`と見なすのは、第1引数がちょうど`-u`という文字列のときだけ。そのときは`-u`を取り除き、残りの引数を今までどおりに扱う（残りが0個なら`world`、あればその第1引数）
- 第1引数が`-u`でないときは、今までとまったく同じに動く。`-x`・`--`・`-U`・`-uu`等も今までどおり名前として出す。`-u`を第2引数より後に置いたとき（例: `Alice -u`）も、今までどおり第2引数より後は無視するので大文字にしない
- `-u`のあとの引数は名前として扱う。`-u -u`は名前`-u`を大文字にして`HELLO, -U!`を出す。`-u ""`は`HELLO, !`を出す（空の文字列は「引数がある」とみなす今のきまりに合わせる）
- 大文字にするのは`tr '[:lower:]' '[:upper:]'`で行う。英字（ASCII）の小文字を大文字にする。ASCII以外の文字の扱いは`tr`の実装とロケールに任せ、この変更では決めない（Non-goalsを参照）
- 出力は今までどおり標準出力へ1行で、末尾に改行を1つ付ける。終了の状態は常に0

## Approach tradeoffs

### 案A: 第1引数が`-u`かを確かめて`shift`し、出力を`tr`に通す（推奨）

```sh
upper=false
if [ "$#" -gt 0 ] && [ "$1" = -u ]; then
  upper=true
  shift
fi
# (name is chosen as before)
if [ "$upper" = true ]; then
  printf 'Hello, %s!\n' "$name" | tr '[:lower:]' '[:upper:]'
else
  printf 'Hello, %s!\n' "$name"
fi
```

- 利点: 第1引数が`-u`でないときは、今のコードと同じ道を通る。`-u`なしの動きが変わらないことが、コードを読んで分かる。どのPOSIX shでも同じに動く
- 欠点: `-u`のほかにオプションを足すときは、別の仕組み（`getopts`等）へ書き直すことになる。今はオプションが1つなので問題にならない

### 案B: `getopts`でオプションを解釈する

- 利点: POSIXの標準のオプションの解釈で、`-u`の他にオプションを足すのが楽
- 欠点: `-u`なしの動きが変わる。今は名前として出す`-x`が「知らないオプション」のエラーになり、`--`は区切りとして取り除かれて`Hello, world!`になる。依頼の「`-u`なしの動きを変えない」に反する

### 案C: `tr`を使わず、shだけで1文字ずつ大文字にする

- 利点: 外のコマンドを起こさない
- 欠点: POSIX shには大文字にする組み込みの仕組みがなく（bashの`${name^^}`はbashだけの機能）、`case`で1文字ずつ変える長い繰り返しが要る。`tr`はPOSIXの標準のコマンドで環境にもあるので、込み入らせる理由がない（YAGNI）

推奨は案A。「`-u`なしの動きを変えない」をいちばん確かに守り、仕組みが小さい。

### テストの書き方

- 推奨: 今の`check`関数をそのまま使い、`-u`の場合を2つ足す。新しい仕組みは要らない
- 退けた案: `-u`の場合のために別の関数や枠組みを足すこと。今の`check`が引数をそのまま渡すので不要

## Design

### `scripts/greet.sh`

- 1行目の`#!/bin/sh`・`set -eu`・実行の権限（モード755）は今のまま
- 先頭のコメント（英語）に、`-u`を第1引数に付けるとあいさつを大文字で出すことを書き足す
- 名前を決める前に、案Aのとおり第1引数が`-u`かを確かめる。`[ "$#" -gt 0 ]`で引数があるのを確かめてから`$1`を読むので、`set -u`でも落ちない。`-u`なら`upper=true`にして`shift`する
- 名前の決め方（`$#`が0なら`world`、そうでなければ`$1`）は今のまま。`-u`を`shift`したあとの引数に当てる
- 出すときは、`upper`が`true`なら`printf 'Hello, %s!\n' "$name"`の出力を`tr '[:lower:]' '[:upper:]'`に通し、そうでなければ今と同じ`printf`だけで出す
- 変数名は`upper`のように、何を表すかが分かる名にする。コメントは英語

### `scripts/greet.test.sh`

- 今の`check`関数と、今の2つの場合（引数なし・引数`Alice`）はそのまま残す。これが「`-u`なしの動きが変わらない」ことの確かめになる
- 次の2つの場合を足す
  - `-u`だけ: 出力が`HELLO, WORLD!`
  - `-u`と引数`Alice`: 出力が`HELLO, ALICE!`
- 場合の名前は今の書き方に合わせ、`'-u without argument'`・`'-u with argument Alice'`のように何を確かめるかが分かる英語にする
- 1つでも落ちたら1、すべて通れば0で終わる仕組みは今のまま

### データの流れとエラーの扱い

- 入力は今までどおり引数だけで、標準入力・環境変数・ファイルは読まない
- `-u`のときはパイプ`printf ... | tr ...`の終了の状態が`tr`のものになる。`tr`はこの使い方では失敗しないので、終了の状態は0。`set -e`はパイプの最後のコマンドの終了の状態を見る
- 新しいエラーの道は作らない。知らないオプションをエラーにはしない（今の動きを変えないため）

### 確かめ方

- 先に`greet.test.sh`へ`-u`の場合を足し、`greet.sh`を変える前に`sh scripts/greet.test.sh`が`-u`の2つの場合で`not ok`を出して1で終わるのを見る。そのあと`greet.sh`を変え、4つの場合がすべて`ok`で0で終わるのを見る
- `sh scripts/greet.sh -x`が`Hello, -x!`を出すことを手で確かめ、`-u`でない`-`で始まる引数の動きが変わっていないことを見る
- bashだけの機能を使っていないことを、dashで走らせて通ることで確かめる。shellcheckは環境にないので使わない

## Constraints

- POSIX shだけで書き、bashだけの機能（`[[ ]]`・配列・`local`・`$'...'`・`function`・`${name^^}`等）を使わない
- `-u`を付けないときの`greet.sh`の動き（出力と終了の状態）を、どの引数に対しても変えない
- 環境で明示的に入れてある道具（`sh`とPOSIXの標準のコマンド）だけを使う
- コード中のコメントは英語で書く

## Non-goals

- `-u`の他のオプション（`--upper`・`--help`・`-l`等）を足すこと
- `getopts`等による一般的なオプションの解釈。`-u`を第2引数より後に置いたときに大文字にすること
- ASCII以外の文字（例: `é`）を大文字にする動きを決めること・テストすること
- 依頼の2つの`-u`の場合の他のテスト（`-u -u`・`-u ""`・`-x`等）。動きは「Decisions from the request」で決めるが、依頼は`-u`の場合を名前の引数のあり・なしで求めるだけなので、足すテストはその2つに絞る
- CIやlefthookへテストを加えること。READMEへの使い方の追記

## Acceptance criteria

- AC1: `sh scripts/greet.sh -u`が`HELLO, WORLD!`と改行を出し、0で終わる
- AC2: `sh scripts/greet.sh -u Alice`が`HELLO, ALICE!`と改行を出し、0で終わる
- AC3: `-u`を付けないときの動きは変わらない。`sh scripts/greet.sh`は`Hello, world!`、`sh scripts/greet.sh Alice`は`Hello, Alice!`、`sh scripts/greet.sh -x`は`Hello, -x!`を出し、どれも0で終わる
- AC4: `sh scripts/greet.test.sh`が今の2つの場合と`-u`の2つの場合（`-u`だけ・`-u Alice`）を確かめ、4つすべて通って0で終わる
- AC5: `greet.sh`の`-u`の動きを壊すと（例: 大文字にしない）、`greet.test.sh`が`-u`の場合を`not ok`として0以外で終わる
- AC6: 2つのファイルは`#!/bin/sh`で始まり、実行の権限を持ち、bashだけの機能を使わない（dashで走って通る）
- AC7: コード中のコメントは英語で、`greet.sh`の先頭のコメントは`-u`のことを書いている

## Unresolved questions

なし。人の答えが要る問いはない。

## Approval status

承認済み（autonomous）。関門のビーズ`gct-j3f`で確かめた。確かめたことは`design-approval.md`にある。

自律での承認の根拠: ワークフローの`brainstorming_approval_mode`と`interaction_mode`はどちらも`autonomous`で、依頼`gct-4jw`はオプションの名（`-u`）・動き（あいさつを大文字で出す。名前のあり・なしの両方）・テストを足すファイル・POSIX shの縛り・「`-u`なしの動きを変えない」という縛りを決めている。残る解釈（大文字にする範囲、`-u`と見なす位置、`-`で始まる他の引数、ASCII以外の文字）は、依頼の文言と土台のブランチの実装・設計から1つに決まり、「Decisions from the request」に記した。人の答えを要する問いはない。
