# greet-script の設計候補

## Requested Outcome

入力のタスク `gct-5ap` の求め：

- POSIX sh のスクリプト `scripts/greet.sh` を足す。第1引数があれば `Hello, <name>!`、引数が無ければ `Hello, world!` を出す
- POSIX sh のテスト `scripts/greet.test.sh` を足し、上の2つの場合を確かめる
- どちらのファイルも素の POSIX sh で動く（bash 固有の書き方を使わない）

## Brainstorming Checklist

| # | 項目 | 状態 | 記録 |
| --- | --- | --- | --- |
| 1 | project context inspected | done | 下の「Project Context」 |
| 2 | Visual Companion の要否 | done（不要） | 出力が1行のテキストの CLI で、見て決める問いが無いため申し出ない |
| 3 | clarifying questions（1つずつ） | done（人への問い無し） | 下の「Clarifying Questions」。求めと文脈で決まらない点は、求めの字義に従って決めた |
| 4 | 2〜3 の案と得失・推奨 | done | 下の「Approaches」 |
| 5 | 推奨の設計を節に分けて示す | done | 下の「Design」 |

## Project Context

- リポジトリは Gas City の PR の流れを試すための物で、`scripts/` はまだ無い。シェルのスクリプトの既存の型も無い
- 開発環境は `mcr.microsoft.com/devcontainers/javascript-node:1-22-bookworm`（Debian bookworm）。`/bin/sh` は dash なので、`sh` で走らせれば bash 固有の書き方は落ちる
- `shellcheck` は VS Code の拡張だけで、コマンドとしては入れていない。確かめに使う前提にしない
- CI（`.github/workflows/ci.yml`）は markdownlint だけで、シェルのテストを走らせるジョブは無い。lefthook の設定（`lefthook.yml`）も無い
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）

## Constraints

- 2つのファイルは `#!/bin/sh` で始め、POSIX sh の範囲で書く（`[[ ]]`・配列・`local`・`$'...'`・`echo -e` 等を使わない）
- 外のコマンドは POSIX で決まっている物（`printf`・`dirname`・`cd`・`pwd`）だけを使う
- テストは外の枠組み（bats 等）を使わず、`sh scripts/greet.test.sh` だけで走る

## Non-goals

- 引数の数の検査やエラーの扱い（2つ目以降の引数は無視する）
- 名前の整形（前後の空白の除去・大文字への変換等）や多言語の挨拶
- CI や lefthook へのテストの組み込み（求めに無い。要るなら別の作業として扱う）
- `shellcheck` 等の静的な検査の道具を入れる事

## Clarifying Questions

自律の実行（`brainstorming_approval_mode=autonomous`）のため、人への問いは出していない。求めで決まらない点は次のように決め、理由を残す。

1. 空の文字列の引数（`greet.sh ""`）をどう扱うか
   - 決定：求めの字義に従い、引数の有無で分ける。`greet.sh ""` は引数が1つある場合なので、その空の名前で挨拶して `Hello, !` を出す（`${1-world}`、コロン無し）
   - 理由：求め（`gct-5ap`）は「第1引数の名前で挨拶し、引数が無い時（no argument is given）に `Hello, world!`」とだけ言う。空の引数を `world` に置き換えるのは求めに無い振る舞いを作る事になるため、しない（iteration 1 の承認の判定 `design-approval.md` の指摘による）
2. 名前に空白や `-` で始まる文字列、`%` や `\` が含まれる時
   - 決定：受け取った第1引数をそのまま1つの名前として出す
   - 理由：`printf 'Hello, %s!\n' "$name"` で書けば、`echo` の移植性の問題（`-n` や `\` の解釈が sh ごとに違う）も、書式の文字列への注入も起きない
3. 2つ目以降の引数
   - 決定：無視する（Non-goals の通り）

人の答えが要る問いは残っていない。

## Approaches

### A. 1つのスクリプトと、自前の小さな確かめの関数を持つテスト（推奨）

- `greet.sh` は `${1-world}` と `printf` の数行
- `greet.test.sh` は `assert_output <期待> [引数...]` のような関数を1つ持ち、`sh "$script" ...` の出力を期待と比べる。失敗を数え、1つでも落ちれば終了コード 1
- 得：依存が無く、`sh` だけで走る。読んで分かる長さに収まる
- 失：テストの枠組みの機能（報告の形式等）は無い。この規模では要らない

### B. bats 等のテストの枠組みを使う

- 得：書き方が整い、報告も見やすい
- 失：開発環境に入っておらず、足す必要がある。bats は bash で動くので「素の POSIX sh で動くテスト」という求めに合わない

### C. テストを関数に分けず、場合ごとに直に比べて書く

- 得：最も短い
- 失：場合が増えると比べと報告の書き方が重なる。失敗の時に何が違ったかを出す書き方が場合ごとに要る

推奨は A。求めの「POSIX sh のテスト」をそのまま満たし、失敗の時の報告を1か所にまとめられる。

## Design

### 1. `scripts/greet.sh`

- 先頭は `#!/bin/sh`。実行の権限（755）を付ける
- 処理は次の2行だけにする

  ```sh
  name=${1-world}
  printf 'Hello, %s!\n' "$name"
  ```

- `${1-world}` はコロン無しの形で、第1引数が無い時だけ `world` にする。空の文字列の引数はそのまま空の名前として使う
- 終了コードは常に 0。標準エラー出力には何も出さない

### 2. `scripts/greet.test.sh`

- 先頭は `#!/bin/sh`。実行の権限（755）を付ける
- 自分の置き場から `greet.sh` を探す：`script_dir=$(cd "$(dirname "$0")" && pwd)`。どのディレクトリから走らせても同じ結果になる
- `greet.sh` は `sh "$script_dir/greet.sh"` で呼ぶ。実行の権限や shebang に頼らず、POSIX sh で動く事を確かめる
- 確かめの関数（例：`assert_output`）は、期待の出力と引数を受け取り、出力を `$(...)` で取って比べる。合えば `ok - <説明>`、違えば `not ok - <説明>` と期待・実際を出し、失敗を数える
- 場合：
  1. 引数なし → `Hello, world!`
  2. `Alice` → `Hello, Alice!`
  3. `"Ada Lovelace"`（空白を含む1つの引数） → `Hello, Ada Lovelace!`
  4. `""`（空の文字列の引数） → `Hello, !`
- 最後に、失敗が1つでもあれば終了コード 1、無ければ 0 で終わる
- 求めの2つの場合は 1 と 2。3 と 4 は「Clarifying Questions」で決めた振る舞いを固める

### 3. 確かめ方

- `sh scripts/greet.test.sh` が終了コード 0 で、すべての場合が `ok` になる（この環境の `sh` は dash）
- `sh scripts/greet.sh` が `Hello, world!`、`sh scripts/greet.sh Alice` が `Hello, Alice!` を出す
- 2つのファイルに bash 固有の書き方が無い事を、dash で走らせる事で確かめる

## Acceptance Criteria

- AC1: `scripts/greet.sh` を引数なしで走らせると、標準出力に `Hello, world!` と改行だけを出し、終了コード 0 で終わる
- AC2: `scripts/greet.sh Alice` は `Hello, Alice!` と改行を出し、終了コード 0 で終わる
- AC3: 空白を含む1つの引数は、そのまま1つの名前として出す（`Hello, Ada Lovelace!`）
- AC4: 空の文字列の引数は、引数が1つある場合として扱い、`Hello, !` と改行を出す（`Hello, world!` にしない）
- AC5: `scripts/greet.test.sh` は AC1〜AC4 の場合を確かめ、すべて合えば終了コード 0、1つでも違えば 0 以外で終わる
- AC6: 2つのファイルは `#!/bin/sh` で始まり、dash（`/bin/sh`）で走らせて AC1〜AC5 を満たす
- AC7: コード中のコメントは英語で書く

## Unresolved Questions

無し。

## Approval Status

- 状態：approved（autonomous、iteration 2 の承認の段の判定 `design-approval.md`）
- autonomous の根拠：`brainstorming_approval_mode=autonomous`。求め（`gct-5ap`）が出力の文言・2つの場合・POSIX sh の制約を決めており、残る点（空の引数・空白を含む名前・余る引数）は求めの字義に従って上の通り決めた。人の答えが要る問いは無い

## Revision History

- iteration 1：初めの候補。承認の段の判定は iterate（`design-approval.md`）
- iteration 2：判定の「直す事」の2点を直した
  1. 空の文字列の引数を求めの字義に従う振る舞いに変えた（`Design` と `Approaches` の A で `${1:-world}` → `${1-world}`、場合 4 と AC4 の期待を `Hello, !` に、`Clarifying Questions` の1の決定と理由を書き直し）
  2. `Approval Status` を「承認の段の判定待ち」にし、autonomous の根拠だけを残した
  - 判定の「そのまま残す事」（`Approaches` の A の推奨と B・C の得失、Visual Companion を申し出ない判断、`printf` と `sh "$script_dir/greet.sh"` の判断、場合 1〜3、AC1〜AC3・AC5〜AC7、`Non-goals`）は変えていない
