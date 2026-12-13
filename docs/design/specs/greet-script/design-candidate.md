---
kind: design-candidate
build_root: gct-g01
brainstorm_bead: gct-6mo
iteration: 1
approval_mode: autonomous
approval_status: approved
---

# 設計候補: greet-script

## 求められている成果

入力のconvoy `gct-63m`が追う`gct-a0n`の内容:

> Add a POSIX sh script scripts/greet.sh that prints "Hello, <name>!" for its first argument, or "Hello, world!" when no argument is given. Add a POSIX sh test scripts/greet.test.sh covering both cases.

- `scripts/greet.sh`: 第1引数があれば`Hello, <name>!`を、無ければ`Hello, world!`を標準出力に出す
- `scripts/greet.test.sh`: 上の2つの場合を確かめるPOSIX shのテスト

## Superpowers checklistの進み具合（項目1-5）

| # | 項目 | 状態 | 記録 |
| --- | --- | --- | --- |
| 1 | project contextを調べた | 済 | 下の「プロジェクトの文脈」を参照 |
| 2 | Visual Companionの要否 | 済（不要） | 出力は1行のテキストで、画面・図の問いが無い。Visual Companionは出さない |
| 3 | 確かめる問い（1度に1つ） | 済（問い無し） | 対象の記述とリポジトリの文脈だけで決まる。人の答えが要る問いは無い |
| 4 | 2〜3の案と比較・推奨 | 済 | 下の「案の比較」を参照 |
| 5 | 推奨の設計を節に分けて示す | 済 | 下の「設計」を参照 |

## プロジェクトの文脈

- リポジトリはGas CityのPRの流れを確かめるための試し用。中身は`README.md`、`e2e/`、`.claude/`、`docs/`だけで、`scripts/`はまだ無い
- 開発環境は`.devcontainer.json`（`javascript-node:1-22-bookworm`）。`shellcheck`・`bats`・`shunit2`は入っていない（`shellcheck`はVS Codeの拡張だけ）
- CI（`.github/workflows/ci.yml`）はmarkdownlintだけ。シェルのテストを走らせるjobは無い
- `.claude/rules/shared/code-comments.md`: コード中のコメントは英語で書く
- `.claude/rules/shared/scripts-authoring.md`: 環境で明示的に入れた言語・コマンドだけを使う（対象パスは`.claude/`・`lefthook`系だが、考え方として従う）
- 後続の`gct-1fv`（`-u`で大文字にする）は、この成果に依存する別の作業

## 制約

- 2つのファイルともPOSIX shで書く（shebangは`#!/bin/sh`、bash固有の書き方を使わない）
- 外部のテストフレームワークや新しい道具を足さない
- コメントは英語
- 後続の`gct-1fv`が`-u`を足しやすい形にする（引数の扱いを1か所にまとめる）

## 非目標

- `-u`オプション（`gct-1fv`の範囲）
- CIにシェルのテストやshellcheckのjobを足すこと
- 複数の引数の連結、名前の検証やエスケープ
- `README.md`の更新

## 案の比較

### 案A: 素のPOSIX shで、テストは自前の小さな比較関数（推奨）

- `greet.sh`は`printf`で1行を出す。`greet.test.sh`は自分の置き場所から`greet.sh`を見つけ、出力を期待値と比べ、失敗があれば0以外で終わる
- 良い点: 依存が無い。環境の`sh`だけで走る。読みやすい。`gct-1fv`でテストの場合を足すのが容易
- 悪い点: テスト用の補助（比較・結果の報告）を自分で数行書く

### 案B: `bats`や`shunit2`を使う

- 良い点: アサーションや報告の形が揃う
- 悪い点: 環境に入っていない。道具を足すのは非目標で、`scripts-authoring`の考え方にも反する。`bats`はPOSIX shのテストという要求にも合わない

### 案C: `greet.sh`に自己テストのモード（例: `--self-test`）を持たせる

- 良い点: ファイルが1つで済む
- 悪い点: 要求は別ファイル`scripts/greet.test.sh`。本体とテストが混ざり、`-u`など引数の扱いと衝突する

推奨: 案A。要求をそのまま満たし、依存が無く、後続の作業も足しやすい。

## 設計

### `scripts/greet.sh`

- shebangは`#!/bin/sh`。実行の権限を付ける
- 名前は`name=${1:-world}`で決める。空文字の引数も「引数無し」と同じに扱い、`Hello, !`を出さない
- 出力は`printf 'Hello, %s!\n' "$name"`。`echo`は使わない（`-n`で始まる名前やバックスラッシュの扱いが実装で違うため）
- 2つ目以降の引数は無視する
- 終了コードは0

### `scripts/greet.test.sh`

- shebangは`#!/bin/sh`。実行の権限を付ける
- `greet.sh`の場所は`$(dirname "$0")`から求め、カレントディレクトリに依存しない
- `greet.sh`は`sh "$script_dir/greet.sh" ...`で呼ぶ（実行の権限の有無に左右されない）
- 比較の関数（例: `assert_output <説明> <期待値> [引数...]`）を1つ持ち、場合ごとに`ok`/`FAIL`を1行出し、失敗の数を数える
- 場合:
  1. 引数無し → `Hello, world!`
  2. 引数`Alice` → `Hello, Alice!`
- 失敗が1つでもあれば終了コード1、全部通れば0。最後に結果の要約を出す
- `gct-1fv`はこのファイルに場合を足す前提で、場合の並びを読みやすく保つ

### 検証の方法

- `sh scripts/greet.test.sh`が終了コード0で終わる
- `greet.sh`の出力を一時的に壊すと（例: `Hello`を`Hi`に変える）、テストが終了コード1で終わる（テストが実際に効くことの確認。確かめた後で元に戻す）

## 受け入れ基準

1. `scripts/greet.sh`が在り、引数無しで`Hello, world!`と改行だけを標準出力に出し、終了コード0で終わる
2. `scripts/greet.sh Alice`が`Hello, Alice!`と改行だけを出す
3. `scripts/greet.test.sh`が在り、上の2つの場合を確かめ、全部通れば終了コード0、1つでも失敗すれば0以外で終わる
4. 2つのファイルとも`#!/bin/sh`で始まり、bash固有の書き方（`[[ ]]`、配列、`local`、`$'...'`など）を使わない
5. 2つのファイルとも実行の権限を持つ
6. コード中のコメントは英語
7. 新しい道具・依存・CIのjobを足さない

## 未解決の問い

- 無し。空文字の引数の扱い（`world`にする）は要求に書かれていないため、`Hello, !`を避ける既定として自律的に決めた。受け入れ基準には入れず、後のレビューで変えてよい

## 承認の状態

- 状態: 承認済み（`gct-v55`、自律。`design-approval.md`を参照）
- 自律的な承認の根拠: `gc.var.brainstorming_approval_mode=autonomous`。求める成果は`gct-a0n`の記述で決まり、リポジトリの文脈（POSIX sh、道具を足さない、英語のコメント）と矛盾しない。人の答えが要る問いは無い
