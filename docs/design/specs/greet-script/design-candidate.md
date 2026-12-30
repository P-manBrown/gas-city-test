# Design candidate: greet-script

- ビルド対象: `gct-39t`（ワークフローの根: `gct-c97`）
- 承認の状態: 承認済み（自律。根拠は「Approval status」を参照）
- 試行: 1

## Requested outcome

`gct-39t`の依頼をそのまま写す。

- POSIX shのスクリプト`scripts/greet.sh`を加える。第1引数があれば`Hello, <name>!`を、引数がなければ`Hello, world!`を出す
- POSIX shのテスト`scripts/greet.test.sh`を加え、上の2つの場合を確かめる
- どちらのファイルもPOSIX shで書き、bashだけの機能を使わない

## Brainstorming checklist

| 項目 | 状態 | 記録 |
| --- | --- | --- |
| 1. プロジェクトの状況を調べた | 済み | 下の「Project context」 |
| 2. Visual Companionの要否 | 不要 | CLIの出力だけで、見た目で決める問いがない。申し出はしない |
| 3. 明確にする問い（1つずつ） | 問いなし | 依頼と状況から決まる。決めた解釈は「Decisions from the request」に記す |
| 4. 2〜3の案と比較・推奨 | 済み | 「Approach tradeoffs」 |
| 5. 推奨する設計を節に分けて示す | 済み | 「Design」 |

## Project context

- リポジトリはGas CityのPRの流れを試すためのもので、シェルスクリプトもテストもまだない。`scripts/`ディレクトリもない
- CI（`.github/workflows/ci.yml`）はmarkdownlintだけを走らせる。テストを走らせるジョブも、まとめ役の`checks`ジョブもない
- lefthookの設定（`lefthook.yml`）はない
- 開発環境はベースイメージ`mcr.microsoft.com/devcontainers/javascript-node:1-22-bookworm`とFeature `common-utils`。`/bin/sh`はdash（POSIX shに近い実装）で、bashも入っている。shellcheckは入っていない（VS Codeの拡張だけ）
- `.claude/rules/shared/scripts-authoring.md`は、環境で明示的に入れてある道具だけを使うよう定める。対象の道は`scripts/**`を含まないが、同じ考えに従い、`sh`とPOSIXの標準のコマンド（`printf`・`dirname`等）だけを使う
- `.claude/rules/shared/code-comments.md`により、コード中のコメントは英語で書く

## Decisions from the request

依頼の文言から決まる解釈を、あいまいさが残らないよう明記する。

- 「引数がない」は引数の数`$#`が0のことと読む。空の文字列`""`を渡したときは「引数がある」ので`Hello, !`を出す（`${1:-world}`のように空を`world`へ置き換えはしない）
- 第2引数より後は使わず、無視する。エラーにもしない
- 出力は標準出力へ1行で、末尾に改行を1つ付ける。終了の状態は常に0
- 名前はそのまま出す。`printf '%s'`で出し、`-n`や`\`を含む名前も文字どおりに出す（`echo`は実装ごとにこれらの扱いが違うので使わない）

## Approach tradeoffs

### 案A: `$#`で分けて`printf`で出す（推奨）

```sh
if [ "$#" -eq 0 ]; then
  name=world
else
  name=$1
fi
printf 'Hello, %s!\n' "$name"
```

- 利点: 「引数がない」を文字どおりに表す。どのPOSIX shでも同じに動く。読んで分かる
- 欠点: 案Bより数行長い

### 案B: `${1:-world}`の1行

- 利点: 最も短い
- 欠点: 空の文字列の引数も「引数がない」とみなす。依頼の文言（「引数がないとき」）と食い違う

### 案C: 関数にして、テストから`.`で読み込む

- 利点: テストがプロセスを起こさずに関数を呼べる
- 欠点: 読み込まれたときに出力しないための仕掛けが要り、2つの場合を確かめるだけには込み入りすぎる（YAGNI）

推奨は案A。依頼の文言どおりに動き、仕掛けが要らない。

### テストの書き方

- 推奨: 素のPOSIX shで、スクリプトを走らせて出力を比べる。環境に入っている道具だけで済む
- 退けた案: bats・shunit2等のテストの枠組み。環境に入っておらず、入れるのは依頼の範囲を超える

## Design

### `scripts/greet.sh`

- 1行目は`#!/bin/sh`。実行の権限を付ける（モード755）
- 本体は案Aのとおり。`set -eu`を付ける（`$#`で分けてから`$1`を読むので`-u`でも落ちない）
- 何をするスクリプトかを英語のコメントで1〜2行書く

### `scripts/greet.test.sh`

- 1行目は`#!/bin/sh`。実行の権限を付ける（モード755）。`set -eu`を付ける
- 自分の場所を`dirname -- "$0"`で求め、同じディレクトリの`greet.sh`を`sh`で走らせる。どのディレクトリから走らせても動く。`sh`で走らせるので、`greet.sh`の実行の権限に頼らない
- 確かめる場合は次の2つ
  - 引数なし: 出力が`Hello, world!`
  - 引数`Alice`: 出力が`Hello, Alice!`
- 出力は`$(...)`で受けて、期待する文字列と`[ "$actual" = "$expected" ]`で比べる
- 場合ごとに、通れば`ok - <場合の名前>`を、落ちれば`not ok - <場合の名前>`と期待と実際の出力を標準出力へ出す
- 1つでも落ちたら終了の状態を1に、すべて通れば0にする。落ちても残りの場合は走らせる

### データの流れとエラーの扱い

- 入力は引数だけで、標準入力・環境変数・ファイルは読まない
- `greet.sh`が失敗する道はない。`greet.test.sh`は`greet.sh`が見つからない・0以外で終わったときも、その場合を`not ok`として数える（`set -e`で途中で止まらないよう、比べる前に終了の状態を受ける）

### 確かめ方

- `sh scripts/greet.test.sh`（dash）が0で終わり、2つの`ok`を出す
- bashだけの機能を使っていないことを、dashで走らせて通ることで確かめる。shellcheckは環境にないので使わない

## Constraints

- POSIX shだけで書き、bashだけの機能（`[[ ]]`・配列・`local`・`$'...'`・`function`等）を使わない
- 環境で明示的に入れてある道具だけを使う
- コード中のコメントは英語で書く

## Non-goals

- 3つ目より後の場合（空の文字列・空白を含む名前・複数の引数）のテスト。動きは「Decisions from the request」で決めるが、依頼は2つの場合を求めるだけなので、テストはその2つに絞る
- CIやlefthookへテストを加えること。依頼の範囲を超えるため、この変更では扱わない
- READMEへの使い方の追記
- オプション（`--help`等）・多言語のあいさつ

## Acceptance criteria

- AC1: `sh scripts/greet.sh`が`Hello, world!`と改行を出し、0で終わる
- AC2: `sh scripts/greet.sh Alice`が`Hello, Alice!`と改行を出し、0で終わる
- AC3: `sh scripts/greet.test.sh`が引数なしと引数ありの2つの場合を確かめ、どちらも通って0で終わる
- AC4: `greet.sh`の出力を変えて壊すと、`greet.test.sh`が0以外で終わる
- AC5: 2つのファイルは`#!/bin/sh`で始まり、実行の権限を持ち、bashだけの機能を使わない（dashで走って通る）
- AC6: コード中のコメントは英語

## Unresolved questions

なし。人の答えが要る問いはない。

## Approval status

承認済み（自律）。設計の承認の関門で確かめた。

根拠: ワークフローの`brainstorming_approval_mode`と`interaction_mode`はどちらも`autonomous`で、依頼`gct-39t`はファイルの道・出力の文言・2つの場合・POSIX shの縛りを決めている。残る解釈（空の文字列の引数、余分な引数、出力の仕方）は依頼の文言と環境から1つに決まり、「Decisions from the request」に記した。人の答えを要する問いはない。
