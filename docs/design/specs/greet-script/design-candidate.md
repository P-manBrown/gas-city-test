# greet-script 設計候補（brainstorming）

- 対象: convoy `gct-5mv` の依頼 `gct-5e2`（workflow root `gct-b1o`）
- 承認モード: autonomous（`gc.var.brainstorming_approval_mode`）
- 試行: attempt 1 / iteration 1
- 承認状態: **承認済み**（承認の段 `gct-k0e`、autonomous。要約は `approval.md`）

## 求められている成果

依頼 `gct-5e2` の原文:

> Add a POSIX sh script scripts/greet.sh that prints "Hello, <name>!" for its
> first argument, or "Hello, world!" when no argument is given. Add a POSIX sh
> test scripts/greet.test.sh covering both cases.

- `scripts/greet.sh`: 第1引数を名前として `Hello, <name>!` を出す。引数が無いときは `Hello, world!` を出す
- `scripts/greet.test.sh`: 上の2つの場合を確かめる POSIX sh のテスト

## Superpowers チェックリスト 1〜5 の記録

| # | 項目 | 状態 | 記録 |
| --- | --- | --- | --- |
| 1 | プロジェクトの文脈を調べる | 済 | 下の「プロジェクトの文脈」を参照 |
| 2 | Visual Companion を勧めるかの判断 | 済（勧めない） | 見た目を問う問いが無い（CLI の文字の出力だけ）。Visual Companion は勧めず、使っていない |
| 3 | 確かめの問い（1つずつ） | 済（問い無し） | 依頼の文と後続の依頼 `gct-2k1` とリポジトリの決まりで結果が決まるため、人への問いは要らない。細かな選択は「決めた事」に理由と共に書いた |
| 4 | 2〜3案と利点・欠点・推し | 済 | 下の「案の比較」を参照 |
| 5 | 推す設計を節に分けて示す | 済 | 下の「設計」を参照 |

### autonomous で承認できる根拠

- 依頼は、ファイル2つ（`scripts/greet.sh`・`scripts/greet.test.sh`）、出力の文言2つ、テストで確かめる場合2つを、すべて名指ししている
- 言語は POSIX sh と決まっている。テストの道具はプロジェクトに入っていない（`.devcontainer.json` に bats・shunit2 等が無い）ため、sh だけで書く以外の道は無い
- 依頼が決めていない細部（空文字列の引数・余分な引数・出力の命令）は、依頼の文の字義と POSIX の可搬性から1つに決まる。決め方は「決めた事」に書いた
- 人の答えが要る未解決の問いは無い

## プロジェクトの文脈

- リポジトリは Gas City の PR の流れを試すための試し用のリポジトリ（`README.md`）。`scripts/` はまだ無い
- dev container は `mcr.microsoft.com/devcontainers/javascript-node:1-22-bookworm`。`/bin/sh` は dash で、POSIX sh の確かめに使える
- shellcheck は VS Code の拡張だけで、コマンドとしては入っていない。bats 等のテストの道具も入っていない
- CI（`.github/workflows/ci.yml`）は markdownlint のジョブだけ。まとめ役のジョブ `checks` は無い
- lefthook（`lefthook.yml`）は無い
- コードのコメントは英語で書く（`.claude/rules/shared/code-comments.md`）
- 設計・計画の文書は日本語で書く（`.claude/rules/shared/plans-maintenance.md`）
- 後続の依頼 `gct-2k1` が、この作業に依存して `-u`（大文字で出す）を足し、そのケースを `scripts/greet.test.sh` に足す

## 制約

- `scripts/greet.sh` と `scripts/greet.test.sh` は POSIX sh だけで書く（bash 固有の書き方を使わない）
- 使う命令は POSIX の基本の命令（`printf`・`dirname`・`sh` 等）だけにする
- コメントは英語
- 後続の `gct-2k1` が `-u` とそのテストを足しやすい形にする（ただし今は `-u` を作らない）

## 作らない物

- `-u` 等の option の解析（`gct-2k1` の範囲）
- 第2引数以降の扱い（無視する。エラーにもしない）
- テストを CI・lefthook で走らせる仕組み（依頼の範囲外。必要なら別に扱う。「未解決の問い・範囲外の事」を参照）
- テストの道具（bats 等）の導入
- shellcheck の導入

## 案の比較

### 案A（推し）: `$#` で引数の有無を見る greet.sh ＋ 小さな assert 関数のテスト

- greet.sh は `$#` で引数があるかを見て、名前を決め、`printf` で1行を出す
- テストは、出力を command substitution で受けて期待値と比べる関数を1つ持ち、ケースごとにその関数を呼ぶ
- 利点: 依頼の「no argument is given」の字義どおり。道具が要らない。`gct-2k1` は assert の呼び出しを1行足すだけでケースを増やせる
- 欠点: 期待値の末尾の改行を command substitution が落とすため、改行の有無までは確かめない（下の「決めた事」で扱う）

### 案B: `${1:-world}` で空文字列も「引数無し」とみなす

- 利点: 1行で書ける。よく見る書き方
- 欠点: `greet.sh ""` が `Hello, world!` になり、依頼の「引数が無いとき」の字義から外れる。引数を渡したのに無視される

### 案C: テストを期待値のファイルと `diff` で比べる

- 利点: 改行まで含めて正確に比べられる
- 欠点: 期待値のファイルが増え、ケースを足す手間が増える。1行の出力の確かめには重すぎる

### 推しと理由

案Aを推す。依頼の字義に合い、道具も要らず、後続の `gct-2k1` がケースを足しやすい。

## 設計

### 1. `scripts/greet.sh`

- 先頭は `#!/bin/sh`。`set -eu` を置く
- 引数の数 `$#` が 0 なら名前を `world`、そうでなければ `$1` にする
- `printf 'Hello, %s!\n' "$name"` で1行を標準出力に出す（`echo` は名前に `\` や `-n` があると環境で結果が変わるため使わない）
- 終了コードは 0
- 実行の権限（`chmod +x`）を付ける
- 後で `gct-2k1` が option の解析を足せるよう、名前を決める処理と出す処理を分けた素直な形にする（関数に分けるまではしない）

### 2. `scripts/greet.test.sh`

- 先頭は `#!/bin/sh`。`set -eu` を置く
- 自分のディレクトリを `dirname "$0"` で求め、同じディレクトリの `greet.sh` を `sh` で実行する（実行の権限やカレントディレクトリに頼らない）
- 比べる関数を1つ持つ: 説明・期待値・コマンドを受け、出力が期待値と同じなら `PASS: <説明>`、違えば `FAIL: <説明>` と期待値・実際の値を出し、失敗の数を数える
- ケース:
  - 引数無し → `Hello, world!`
  - 引数 `Alice` → `Hello, Alice!`
- すべてのケースの後、失敗が1つでもあれば終了コード 1、無ければ 0 で終わる
- 実行の権限を付ける。走らせ方は `sh scripts/greet.test.sh`（リポジトリの根から。他のディレクトリからでも動く）

### 3. データの流れ

`greet.test.sh` → `sh <dir>/greet.sh [args]` → 標準出力の1行 → command substitution で受けて期待値と比べる → PASS/FAIL を出し、終了コードで全体の結果を返す

### 4. エラーの扱い

- greet.sh には失敗する場合が無い（引数の数に関わらず1行を出して 0 で終わる）
- greet.test.sh は、greet.sh が 0 以外で終わった場合も `FAIL` として数える（`set -e` で途中で止まらないよう、比べる関数の中でコマンドの失敗を受け止める）

## 決めた事

| 決めた事 | 理由 |
| --- | --- |
| 引数の有無は `$#` で見る。`greet.sh ""` は `Hello, !` を出す | 依頼は「引数が無いとき」に `world` を使うと言っている。空文字列も渡された引数なので、字義どおりに扱う。この場合のテストは依頼が求めていないため作らない |
| 第2引数以降は無視する | 依頼は第1引数だけを名前に使うと言っている。エラーにする根拠は無い |
| 出力は `printf` を使う | `echo` は POSIX でも `\` や `-n` の扱いが環境で違うため |
| テストは道具を使わず sh だけで書く | プロジェクトにテストの道具が入っていない。scripts-authoring の決まりの趣旨（明示的に入れた物だけを使う）にも合う |
| テストは greet.sh を `sh` で実行する | 実行の権限の有無で結果が変わらないようにするため |
| 末尾の改行の有無はテストで確かめない | command substitution が末尾の改行を落とすため。1行の出力の確かめには十分で、案Cの重さに見合わない |
| テストを CI に入れることは、この作業に含めない | 依頼の範囲外。必要かどうかは mayor へ提案する |

## 受け入れの基準

1. `scripts/greet.sh` があり、実行の権限が付いている
2. `sh scripts/greet.sh` が `Hello, world!` と改行を出し、0 で終わる
3. `sh scripts/greet.sh Alice` が `Hello, Alice!` と改行を出し、0 で終わる
4. `scripts/greet.test.sh` があり、実行の権限が付いている
5. `sh scripts/greet.test.sh` が上の2つの場合を確かめ、すべて通れば 0、1つでも違えば 0 以外で終わる
6. greet.sh を壊す（例: 文言を変える）と `sh scripts/greet.test.sh` が 0 以外で終わる
7. 2つのスクリプトは dash（`/bin/sh`）で動き、bash 固有の書き方を使っていない
8. コードのコメントは英語

## 未解決の問い・範囲外の事

- 人の答えが要る未解決の問いは無い
- 範囲外: テスト（`scripts/greet.test.sh`）を CI で必須のチェックとして走らせること。`lefthook-ci-placement` の決まりは「テストが通るか」は CI に入れるとしているが、今の CI にはまとめ役の `checks` が無く、依頼の範囲外。mayor へ、gct の tech-debt-tracker で記録する提案を送る

## 承認の状態

- 状態: 承認済み（`gct-k0e`、autonomous、iteration 1）
- 承認の要約: `docs/design/specs/greet-script/brainstorming/approval.md`
- 直しの要求: 無し
