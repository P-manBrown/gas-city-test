# 設計の候補: greet-uppercase-option

- 対象: gct-dt5「Add -u option to scripts/greet.sh for an upper-case greeting」
- ビルドの根: gct-v2r（superpowers-build）
- 土台のブランチ: `feat/greet-script`（gct-q3b・gct-mjuの作業。`scripts/greet.sh`と`scripts/greet.test.sh`を足す）。この作業はその上に積む
- 試行: attempt 1 / iteration 1（lane bead: gct-c0m）
- 承認の状態: 承認済み（autonomous。gct-9viで承認）

## 求められている結果

- `scripts/greet.sh`に`-u`のオプションを足す。`-u`を付けると、挨拶を大文字で出す
  - `./scripts/greet.sh -u` → `HELLO, WORLD!`
  - `./scripts/greet.sh -u Alice` → `HELLO, ALICE!`
- `scripts/greet.test.sh`に`-u`の場合を足す
- `-u`を付けないときの振る舞いは今のまま（`Hello, <name>!`、引数が無ければ`Hello, world!`）

## 今の状態（`feat/greet-script`）

- `scripts/greet.sh`: `set -eu`、`name=${1-world}`、`printf 'Hello, %s!\n' "$name"`。1つ目の引数が空の文字列でも名前とし、2つ目より後は無視する。`-n`等の`-`で始まる名前もそのまま出す（`echo`を使わない理由）
- `scripts/greet.test.sh`: `check NAME EXPECTED_STDOUT EXPECTED_STATUS [ARGS...]`の関数で、本体を直に実行して標準出力と終了コードを比べる。場合は「no argument」「argument Alice」の2つ。場合を足すときは`check`の呼び出しを1行足すだけで済む形になっている
- `/bin/sh`はdash。bats・shellcheckはdevcontainerで入れていない。CIはMarkdownのlintだけ

## 制約

- POSIX shだけを使う（bashの機能を使わない）。使うコマンドもPOSIXのもの（`tr`）に限る
- 外のテストの道具は使わない。テストは今の`check`の形に場合を足す
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）
- `-u`を付けないときの今の振る舞い（土台の作業の受け入れの基準）を壊さない
- 1つの計画を1つのPRにする。PRは`feat/greet-script`の上に積む（City rules 1）

## やらないこと

- `-u`のほかのオプション（`-h`・`--help`・`--upper`等）、使い方の表示
- 知らないオプションをエラーにすること（今は`-x`等も名前として出す。その振る舞いを変えない）
- `--`によるオプションの終わりの印（`-u`という名前で挨拶する手立て）
- 2つ目より後の位置での`-u`の解釈（`Alice -u`等）
- ASCIIのほかの文字（`é`・かな等）の大文字への変換
- CIへのシェルのテストのjobの追加、shellcheckの導入、README・ARCHITECTURE.mdの更新

## 進め方の案と比べた点

### 案A（推す）: 1つ目の引数が`-u`かを`case`で見て、出力を`tr`で大文字にする

- `case ${1-} in -u) upper=1; shift ;; esac`のように、1つ目の引数がちょうど`-u`のときだけ印を立てて`shift`する。そのあとは今の`name=${1-world}`のまま
- 挨拶の1行を作り、`-u`のときだけ`LC_ALL=C tr '[:lower:]' '[:upper:]'`に通して出す
- 良い点: 足す行が少ない。`-u`を付けないときの振る舞いがそのまま残る（`-x`・`-n`・空の文字列の名前も今と同じ）。POSIXの`tr`だけで済む
- 悪い点: `-u`という名前で挨拶する手立てが無くなる（今は`Hello, -u!`）。オプションを増やすときは形を見直すことになる

### 案B: `getopts`でオプションを読む

- 良い点: POSIXの決まった書き方。オプションを増やしやすく、`--`も扱える
- 悪い点: 知らないオプション（`-x`）がエラーになり、`-`で始まる名前（`-n`等）の今の振る舞いが変わる。エラーの文言・終了コード・使い方の表示を決める必要が出て、求めの範囲を超える

### 案C: 大文字への変換をシェルだけで行う（`tr`を使わない）

- 1文字ずつ`case`で`a`〜`z`を`A`〜`Z`に置き換える等
- 良い点: 外のコマンドを起こさない
- 悪い点: 行が大きく増え、読みにくい。`tr`はPOSIXのコマンドで、どの環境にもあるため得が無い

推すのは案A。求めを最も小さく満たし、今の振る舞いを壊さず、POSIXの範囲で済むため。

## 設計

### 構成

- 変えるファイルは`scripts/greet.sh`と`scripts/greet.test.sh`の2つだけ
- 新しいファイルは足さない。実行権・shebang（`#!/bin/sh`）は今のまま

### `scripts/greet.sh`の振る舞い

- 1つ目の引数がちょうど`-u`なら、大文字の印を立て、その引数を取り除く（`shift`）。そのあとの引数で今と同じく名前を決める
  - `-u`だけ: 名前は`world`
  - `-u Alice`: 名前は`Alice`
  - `-u ""`: 名前は空の文字列（`HELLO, !`）。今の「空の文字列も名前とする」に揃える
- 1つ目の引数が`-u`でなければ、今と全く同じ（`Alice -u`は`Hello, Alice!`。`-x`は`Hello, -x!`）
- 大文字にするのは挨拶の1行全体（`Hello`も名前も）。求めの「prints the greeting in upper case」による
- 大文字への変換は`LC_ALL=C tr '[:lower:]' '[:upper:]'`で行う。ASCIIの`a`〜`z`だけを`A`〜`Z`にし、ほかのバイトはそのまま通す（地域の設定で結果が変わらないようにするため）
- 出力は今と同じく`printf`で作る（`echo`は使わない）。末尾の改行は1つ
- 終了コードは0。`set -eu`は今のまま
- 頭のコメント（英語）を`-u`のことも書く形に直す

### `scripts/greet.test.sh`の振る舞い

- 今の2つの場合はそのまま残す
- `check`の呼び出しを足す
  - 「option -u without name」: `-u` → `HELLO, WORLD!`、0
  - 「option -u with Alice」: `-u Alice` → `HELLO, ALICE!`、0
  - 「-u after name is ignored」: `Alice -u` → `Hello, Alice!`、0（1つ目の位置だけを見る決めを固める）
- `check`の関数・全体の終わり方（すべて合えば0、1つでも合わなければ1）は変えない

### 失敗の扱い

- `greet.sh`には新しい失敗の道を足さない（知らないオプションもエラーにしない）
- `tr`が無い・失敗する環境は考えない（POSIXのコマンドのため）

### テストの仕方

- TDD: 先に`greet.test.sh`に`-u`の場合を足し、`greet.sh`を変える前に走らせて、`-u`の2つの場合が失敗する（今は`Hello, -u!`・`Hello, -u!`を出す）ことを確かめる
- `greet.sh`を変えたあと、`sh scripts/greet.test.sh`と`./scripts/greet.test.sh`がリポジトリの根から0で終わる。`scripts/`の中からも0で終わる
- `dash scripts/greet.test.sh`で走らせる（POSIX shで動くことの確かめ）
- `./scripts/greet.sh -u Alice | od -c`で、末尾の改行が1つであることを確かめる

## 受け入れの基準

1. `./scripts/greet.sh -u`が`HELLO, WORLD!`と改行を出し、0で終わる
2. `./scripts/greet.sh -u Alice`が`HELLO, ALICE!`と改行を出し、0で終わる
3. `-u`を付けないときの振る舞いが今のまま: `./scripts/greet.sh`は`Hello, world!`、`./scripts/greet.sh Alice`は`Hello, Alice!`、`./scripts/greet.sh Alice -u`は`Hello, Alice!`を出し、どれも0で終わる
4. `scripts/greet.test.sh`が、今の2つの場合に加えて、少なくとも上の1・2の場合を確かめる
5. `sh scripts/greet.test.sh`が、リポジトリの根からも別の作業ディレクトリからも0で終わる。`greet.sh`の`-u`の出力が期待と違うときは0以外で終わる
6. 2つのスクリプトがbashの機能を使わず、dash（`/bin/sh`）で動く。使うコマンドはPOSIXのもの
7. コード中のコメントが英語
8. 変えたファイルは`scripts/greet.sh`と`scripts/greet.test.sh`だけ（計画・設計等の文書は除く）

## 確かめた項目（Superpowersの確認の項目 1〜5）

1. プロジェクトの文脈を調べた: gct-dt5の本文、土台の`feat/greet-script`の`scripts/greet.sh`・`scripts/greet.test.sh`・計画（`docs/design/plans/active/greet-script.md`）・前の設計の候補、`.claude/rules/shared/`の決まり、`.devcontainer.json`（bats・shellcheckは無い）、`/bin/sh`がdashであること、brainstormingのcontext（`brainstorming/context.md`）
2. 目で見る問いの有無: 無い（シェルのスクリプトで、画面・図の問いが無い）。Visual Companionは出さない
3. 確かめの問い: 人の答えが要る問いは無い。曖昧な点（大文字にする範囲・`-u`の位置・知らないオプション・ASCIIのほかの文字）は、求めの文言と今の振る舞いから決めた（下の「決めた事」）
4. 進め方の案: 3つ（A・B・C）を比べ、案Aを推した
5. 設計を節に分けて示した: 構成・本体の振る舞い・テストの振る舞い・失敗の扱い・テストの仕方

## 決めた事（自律）

- 大文字にするのは挨拶の1行全体。根拠: 求めは「prints the greeting in upper case」で、名前だけとは言わない
- `-u`は1つ目の引数のときだけオプションとする。根拠: オプションを名前より前に置くのが慣わしで、今の「2つ目より後の引数は無視する」を変えずに済む
- 知らないオプションはエラーにせず、今と同じく名前として出す。根拠: 求めは`-u`を足すことだけで、今の振る舞い（`-`で始まる名前もそのまま出す）を変える求めは無い
- `-u`という名前での挨拶（今の`Hello, -u!`）はできなくなる。根拠: `-u`をオプションにする求めから避けられない。`--`は求めに無いため足さない
- 大文字への変換はASCIIだけ（`LC_ALL=C`）。根拠: 地域の設定で結果が変わらないようにするため。ASCIIのほかの文字の扱いは求めに無い

## 残っている問い

- 無い

## 承認の状態

- 承認の型: autonomous（`gc.var.brainstorming_approval_mode`）
- 自律の承認の根拠: 求め（gct-dt5）と土台の作業（`feat/greet-script`）の文脈で結果が決まる。人の答えが要る問いは無く、曖昧な点は求めの文言と今の振る舞いから決めて「決めた事」に記録した
- 判定: 承認済み（gct-9vi、`design_review.verdict=done`）。承認の要約: `docs/design/specs/greet-uppercase-option/brainstorming/design-approval.md`
