# 設計候補: greet-script

- ワークフローの根: `gct-wzk`（superpowers-build）
- 対象: `gct-d2k`（Add scripts/greet.sh greeting script with POSIX sh test）
- 承認モード: autonomous
- 試行: attempt 1 / iteration 1
- 承認状態: 承認済み（承認レーン`gct-di4`、autonomous、2026-12-12）。記録は`approval-summary.md`

## 求められている結果

`gct-d2k`の記述のとおり、次の 2 つのファイルを足す。

- `scripts/greet.sh`: POSIX sh のスクリプト。第 1 引数を名前として`Hello, <name>!`を出す。引数が無いときは`Hello, world!`を出す
- `scripts/greet.test.sh`: POSIX sh のテスト。上の 2 つの場合を確かめる

## Superpowers のチェックリストの記録

| 項目 | 状態 | 記録 |
| --- | --- | --- |
| 1. プロジェクトの文脈を調べる | 済 | 下の「プロジェクトの文脈」を参照 |
| 2. Visual Companion を勧めるか決める | 済（勧めない） | 見た目の問いが無い（CLI の出力文字列だけ）。そのため勧めない |
| 3. 確かめる問いを 1 つずつ尋ねる | 済（問い無し） | 対象と文脈で結果が決まる。人に尋ねる問いは無い。細かい挙動は「設計判断」に、決めた事と理由を書いた |
| 4. 2〜3 の案と得失・推す案 | 済 | 「案の比較」を参照 |
| 5. 推す設計を節に分けて示す | 済 | 「設計」を参照 |

## プロジェクトの文脈

- リポジトリは Gas City の PR の流れを試すためのもの。中身は Markdown（`e2e/`）と設定だけで、`scripts/`のディレクトリはまだ無い
- CI（`.github/workflows/ci.yml`）は markdownlint-cli2 だけを走らせる。シェルのテストを走らせる CI は無い
- 開発環境は`mcr.microsoft.com/devcontainers/javascript-node:1-22-bookworm`（Debian bookworm）。`/bin/sh`は dash。shellcheck は入っていない（VS Code の拡張だけ）
- `.claude/rules/shared/code-comments.md`: コード中のコメントは英語で書く
- `.claude/rules/shared/scripts-authoring.md`: 環境で明示的に入れてある言語・コマンドだけを使う。対象のパスは`.claude/`と`.lefthook/`の下だけだが、同じ考えに従う。POSIX sh と coreutils だけを使う
- 後続の`gct-57h`は、`-u`（大文字にする）オプションを`scripts/greet.sh`に、その場合を`scripts/greet.test.sh`に足す。このワークフローの完了に依存する

## 制約

- 2 つのスクリプトは POSIX sh で書く。bash 固有の書き方（`[[ ]]`、配列、`local`、`$'...'`等）は使わない
- テストの道具（bats、shunit2 等）は入れない。テストは素の`sh`で走る
- コメントは英語で書く
- 設計の文書は markdownlint（`.markdownlint-cli2.jsonc`）を通す

## やらない事

- `-u`オプション（`gct-57h`の範囲）。ただし、後でオプションを足しやすい形は保つ
- 引数の検証、`--help`、そのほかのオプション
- CI にシェルのテストや shellcheck を足すこと
- 名前の前後の空白を除く、大文字・小文字を変える等の名前の加工

## 案の比較

### 案 A: 1 つのスクリプト＋外から呼ぶテスト（推す）

`greet.sh`は引数の数で分けて`printf`で出す。`greet.test.sh`は`sh`で`greet.sh`を子のプロセスとして走らせ、標準出力を期待値と比べる。

- 利点: いちばん小さい。テストは使う人と同じ入り口（コマンドとして呼ぶ）を確かめる。`gct-57h`で`getopts`を足すときも、テストに場合を足すだけで済む
- 欠点: 場合ごとにプロセスを起こす（数件なので問題にならない）

### 案 B: 関数を定義するスクリプトをテストから source する

`greet.sh`に`greet()`の関数を置き、テストは`.`で読み込んで関数を呼ぶ。

- 利点: プロセスを起こさない
- 欠点: source されたときに本体を走らせない仕掛けが要る。POSIX sh には`BASH_SOURCE`の類いが無いので、仕掛けが込み入る。コマンドとしての入り口を確かめられない

### 案 C: テストの道具（bats / shunit2）を使う

- 利点: 失敗の報告が見やすい
- 欠点: 環境に入っていない。入れるには devcontainer を変える必要がある。「POSIX sh test」の要件からも外れる

### 推す案

案 A。要件をいちばん小さく満たす。環境に何も足さない。後続の`gct-57h`も変更が小さくて済む。

## 設計

### 構成

| ファイル | 役割 | 依存 |
| --- | --- | --- |
| `scripts/greet.sh` | 挨拶の文を 1 行、標準出力に出す | POSIX sh、`printf`（組み込み） |
| `scripts/greet.test.sh` | `greet.sh`を走らせ、出力を期待値と比べる | POSIX sh、`dirname`、`pwd`、`greet.sh` |

2 つとも先頭は`#!/bin/sh`にし、実行の権限（`chmod +x`）を付ける。

### `scripts/greet.sh`の挙動

- `$#`が 0 のとき: `Hello, world!`と改行を出し、終了コード 0
- `$#`が 1 以上のとき: `$1`を名前として`Hello, <name>!`と改行を出し、終了コード 0。2 つ目より後の引数は無視する
- 出力は`printf 'Hello, %s!\n' "$name"`で行う。名前が`-n`で始まる場合やバックスラッシュを含む場合も、そのまま出る
- `set -eu`を付ける。`$1`は`$#`を確かめた後でだけ参照するので、`-u`で落ちることはない

形の例（実装の時に細部は変えてよい）:

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when none is given.
set -eu

if [ "$#" -eq 0 ]; then
  name=world
else
  name=$1
fi

printf 'Hello, %s!\n' "$name"
```

### `scripts/greet.test.sh`の挙動

- 自分の置き場所から`greet.sh`の絶対パスを求める（`CDPATH= cd -- "$(dirname -- "$0")" && pwd`）。そのため、どのディレクトリから走らせても動く
- `greet.sh`は`sh "$dir/greet.sh" ...`で呼ぶ。実行の権限の有無に左右されない
- 場合ごとに`PASS: <説明>`または`FAIL: <説明>`と、期待値・実際の値を出す
- 失敗が 1 件でもあれば終了コード 1、全件が通れば終了コード 0
- 場合を足しやすいよう、「説明・期待値・引数」を受け取る小さな関数（例: `check`）に比較をまとめる。`gct-57h`は`check`の呼び出しを足すだけで済む

確かめる場合:

| 説明 | 引数 | 期待する出力 |
| --- | --- | --- |
| 引数なし | （なし） | `Hello, world!` |
| 名前あり | `Alice` | `Hello, Alice!` |

コマンド置換は末尾の改行を落とすので、比べるのは改行を除いた文字列とする。

### エラー処理

- `greet.sh`は失敗する道が無い（引数の検証をしない）。`printf`が失敗したときは`set -e`でその終了コードのまま終わる
- `greet.test.sh`では、`greet.sh`が 0 以外で終わった場合も FAIL として数える（`set -e`で比較の前にテストが止まらないようにする）

### 確かめ方

- `sh scripts/greet.test.sh`が終了コード 0 で終わり、2 件の PASS を出す
- 別のディレクトリから`sh /path/to/scripts/greet.test.sh`を走らせても同じ結果になる
- `dash scripts/greet.test.sh`でも通る（bash 固有の書き方が無いことを確かめる）
- `greet.sh`の期待値をわざと変えたとき、テストが FAIL を出して終了コード 1 になる（実装の時に一度確かめ、変更は戻す）

## 設計判断

| 判断 | 決めた事 | 理由 |
| --- | --- | --- |
| 空の文字列の引数（`greet.sh ""`） | 引数として扱い、`Hello, !`を出す | 要件は「引数が無いとき」に world を出すと言っている。空の文字列でも引数は渡されている。`${1:-world}`で world に寄せる案もあるが、要件に無い加工は足さない（YAGNI）。テストの対象にはしない |
| 2 つ目より後の引数 | 無視する | 要件は「第 1 引数」とだけ言う。エラーにすると、要件に無い失敗の道が増える |
| 出力の手段 | `echo`ではなく`printf` | `echo`は名前が`-n`やバックスラッシュを含むとき、sh の実装によって挙動が変わる |
| テストからの呼び方 | `sh greet.sh` | 実行の権限が落ちた checkout でもテストが動く |
| テストの場合の数 | 要件の 2 件だけ | 要件が「both cases」と決めている。後続の`gct-57h`が`-u`の場合を足す |
| ファイルの置き場所 | `scripts/` | `gct-d2k`と`gct-57h`がパスを指定している |

## 受け入れの基準

1. `scripts/greet.sh`があり、`#!/bin/sh`で始まり、実行の権限がある
2. `sh scripts/greet.sh`が`Hello, world!`を出し、終了コード 0
3. `sh scripts/greet.sh Alice`が`Hello, Alice!`を出し、終了コード 0
4. `scripts/greet.test.sh`があり、`#!/bin/sh`で始まり、実行の権限がある
5. `sh scripts/greet.test.sh`が上の 2 つの場合を確かめ、全件が通れば終了コード 0、1 件でも失敗すれば終了コード 1
6. 2 つのスクリプトは bash 固有の書き方を使わず、`dash`で走らせても 5 が成り立つ
7. コード中のコメントは英語
8. 追加・変更した Markdown が markdownlint-cli2 を通る

## 未解決の問い

なし。人の答えが要る問いは無い。細かい挙動は「設計判断」に、決めた事と理由を書いた。

## 自律承認の根拠

- `gct-d2k`の記述が、ファイルのパス、言語（POSIX sh）、2 つの出力、テストで確かめる場合を決めている
- 残る細かい挙動（空の文字列、余分な引数、出力の手段）は、要件の文言をそのまま読むか、POSIX sh の移植性の常識で決まる。人の好みに左右される選択ではない
- やらない事（`-u`）は、後続のビーズ`gct-57h`が範囲を持っている
