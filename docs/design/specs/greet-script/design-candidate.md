# 設計の候補: greet-script

- 対象: gct-q3b「Add scripts/greet.sh (POSIX sh greeting script) with scripts/greet.test.sh」
- ビルドの根: gct-mju（superpowers-build）
- 試行: attempt 1 / iteration 1
- 承認の状態: 承認済み（autonomous。gct-dvvで承認）

## 求められている結果

- `scripts/greet.sh`を足す。POSIX shで書く
  - 1つ目の引数があれば`Hello, <name>!`を出す
  - 引数が無ければ`Hello, world!`を出す
- `scripts/greet.test.sh`を足す。POSIX shで書き、上の2つの場合を確かめる

## 制約

- 2つのスクリプトはPOSIX shだけを使う（bashの機能を使わない）。このリポジトリの`/bin/sh`はdash
- 外のテストの道具（bats・shunit2等）は使わない。devcontainerで入れていないため
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）
- Markdownはmarkdownlint-cli2（`.markdownlint-cli2.jsonc`）を通す。CIはMarkdownのlintだけを走らせる
- 後の作業gct-dt5（`-u`のオプション）はこの作業のブランチに積まれる。この作業はその作業が足しやすい形にしておくが、`-u`は作らない

## やらないこと

- `-u`のオプションと大文字の出力（gct-dt5の範囲）
- オプションの解釈（`-h`・`--help`等）、2つ目より後の引数の扱いの工夫
- CIへのシェルのテストのjobの追加、shellcheckの導入
- ARCHITECTURE.md・READMEの更新

## 進め方の案と比べた点

### 案A（推す）: 小さな本体と、外から呼ぶテスト

- `greet.sh`は引数を1つ見て`printf`で1行を出すだけにする
- `greet.test.sh`は`greet.sh`を別のプロセスとして呼び、標準出力と終了コードを比べる
- 良い点: 道具が要らない。スクリプトの外から見た振る舞い（使う人が見るもの）をそのまま確かめる。gct-dt5は`greet.sh`の引数の扱いと`greet.test.sh`の場合を足すだけで済む
- 悪い点: 確かめ方の関数を自前で書く（数行）

### 案B: テストの枠組み（bats・shunit2）を使う

- 良い点: 確かめ方の書き方が揃い、出力が読みやすい
- 悪い点: devcontainerで入れていない道具が要る。「POSIX shのテスト」という求めから外れる（batsはbash）。この大きさには重すぎる

### 案C: `greet.sh`を関数にして、テストから`.`で読み込む

- 良い点: プロセスを起こさずに関数を直接確かめられる
- 悪い点: テストが本体の中の形に結びつく。読み込まれたときに走らないようにする仕掛けが本体に要る。実行権・shebangを確かめられない

推すのは案A。求めの範囲を最も小さく満たし、道具を足さず、gct-dt5が積みやすいため。

## 設計

### 構成

- `scripts/greet.sh`: 挨拶を出す本体。実行権を付ける。shebangは`#!/bin/sh`
- `scripts/greet.test.sh`: 本体のテスト。実行権を付ける。shebangは`#!/bin/sh`
- 2つのファイルのほかは変えない

### `scripts/greet.sh`の振る舞い

- 引数の数（`$#`）が0なら、名前を`world`とする
- 引数が1つ以上あれば、1つ目の引数（`$1`）を名前とする。2つ目より後は無視する
- 1つ目の引数が空の文字列でも「引数がある」として扱い、`Hello, !`を出す（求めの「引数が無いとき」を引数の数で読むため。`${1-world}`の形）
- 出力は`printf 'Hello, %s!\n' "$name"`で出す。`echo`は使わない（名前が`-n`で始まる、`\`を含む等のときに処理系で結果が変わるため）
- 終了コードは0
- `set -eu`を付ける

### `scripts/greet.test.sh`の振る舞い

- 自分の置き場所（`dirname -- "$0"`）から`greet.sh`の道を決める。どの作業ディレクトリから走らせても動く
- `greet.sh`を直に実行する（`sh greet.sh`ではなく）。実行権とshebangも確かめるため
- 場合ごとに、得た標準出力・終了コードを期待と比べる小さな関数を持つ。合わなければ、場合の名前・期待・実際を標準エラー出力に出し、失敗を数える
- 確かめる場合
  - 引数なし: 出力が`Hello, world!`、終了コードが0
  - 引数`Alice`: 出力が`Hello, Alice!`、終了コードが0
- すべて合えば終了コード0、1つでも合わなければ終了コード1で終わる
- 場合を足すとき（gct-dt5）は、確かめる関数の呼び出しを1行足すだけで済む形にする

### 失敗の扱い

- `greet.sh`には失敗の道が無い（引数の中身を問わず1行を出して0で終わる）
- `greet.test.sh`は、`greet.sh`が無い・実行できないときも、その場合の失敗として数えて1で終わる（途中で黙って止まらない）

### テストの仕方

- `sh scripts/greet.test.sh`と`./scripts/greet.test.sh`が、リポジトリの根から終了コード0で終わる
- 別の作業ディレクトリ（例: `scripts/`の中）から走らせても0で終わる
- `greet.sh`の出力をわざと変えると、`greet.test.sh`が1で終わる（テストが本当に失敗を拾うことの確かめ。変えた物は戻す）

## 受け入れの基準

1. `scripts/greet.sh`があり、実行権が付き、shebangが`#!/bin/sh`
2. `./scripts/greet.sh`が`Hello, world!`と改行を出し、0で終わる
3. `./scripts/greet.sh Alice`が`Hello, Alice!`と改行を出し、0で終わる
4. `scripts/greet.test.sh`があり、実行権が付き、shebangが`#!/bin/sh`で、上の2つの場合を確かめる
5. `sh scripts/greet.test.sh`が、リポジトリの根からも別の作業ディレクトリからも0で終わる
6. `greet.sh`の出力が期待と違うとき、`greet.test.sh`が0以外で終わる
7. 2つのスクリプトがbashの機能を使わず、dash（`/bin/sh`）で動く
8. コード中のコメントが英語
9. `-u`のオプションは足していない

## 確かめた項目（Superpowersの確認の項目 1〜5）

1. プロジェクトの文脈を調べた: README（e2eの試し用のリポジトリ）、`.claude/rules/shared/`の決まり、CI（Markdownのlintだけ）、`.devcontainer.json`（bats・shellcheckは入れていない）、`/bin/sh`がdashであること、`scripts/`がまだ無いこと、gct-q3b・gct-dt5の本文
2. 目で見る問いの有無: 無い（シェルのスクリプトで、画面・図の問いが無い）。Visual Companionは出さない
3. 確かめの問い: 人の答えが要る問いは無い。曖昧な点（空の文字列の引数、2つ目より後の引数）は求めの文言から決めた（下の「決めた事」）
4. 進め方の案: 3つ（A・B・C）を比べ、案Aを推した
5. 設計を節に分けて示した: 構成・本体の振る舞い・テストの振る舞い・失敗の扱い・テストの仕方

## 決めた事（自律）

- 空の文字列の引数は「引数がある」とする。根拠: 求めは「when no argument is given」で、引数の数で決まる
- 2つ目より後の引数は無視する。根拠: 求めは「its first argument」だけを言う
- 出力は`printf`で出す。根拠: POSIXで結果が揃う
- テストは本体を直に実行する。根拠: 実行権とshebangも受け入れの基準に入るため

## 残っている問い

- 無い

## 承認の状態

- 承認の型: autonomous（`gc.var.brainstorming_approval_mode`）
- 自律の承認の根拠: 求め（gct-q3b）とリポジトリの文脈で結果が決まる。人の答えが要る問いは無く、曖昧な点は求めの文言から決めて「決めた事」に記録した
- 判定: 承認済み（gct-dvv、`design_review.verdict=done`）。承認の要約: `docs/design/specs/greet-script/brainstorming/design-approval.md`
