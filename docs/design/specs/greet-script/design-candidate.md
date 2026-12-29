---
artifact: design-candidate
root_bead: gct-0xs
brainstorm_bead: gct-47w
target_bead: gct-7m4
iteration: 1
approval_mode: autonomous
approval_status: approved (gct-w69, autonomous)
---

# 設計候補: greet-script

## 要求された結果

対象の bead `gct-7m4` の記述から:

- POSIX sh のスクリプト `scripts/greet.sh` を足す。最初の引数を名前として `Hello, <name>!` を出し、引数が無いときは `Hello, world!` を出す
- POSIX sh のテスト `scripts/greet.test.sh` を足し、上の 2 つの場合を確かめる

## Superpowers checklist（項目 1〜5）の状態

| 項目 | 状態 | 記録 |
| --- | --- | --- |
| 1. プロジェクトの文脈を調べた | 済み | 下の「調べた文脈」を参照 |
| 2. 見た目の問いがあるか決め、Visual Companion を出すか | 済み（出さない） | CLI のスクリプトで、画面・図で決める問いが無い。Visual Companion は出していない |
| 3. 要るときは問いを 1 つずつ | 済み（問い無し） | 人の答えが要る問いは無い。細部は対象と文脈から決め、「自律での承認の根拠」に書いた |
| 4. 2〜3 の案と得失・推し | 済み | 「案と得失」を参照 |
| 5. 推す設計を節に分けて示す | 済み | 「設計」を参照 |

## 調べた文脈

- リポジトリは Gas City の PR の流れを確かめるための試し用のリポジトリ（`README.md`）。`scripts/` はまだ無い
- dev container のベースイメージは `mcr.microsoft.com/devcontainers/javascript-node:1-22-bookworm`。`/bin/sh` は dash で、POSIX sh の実行環境は明示的にある。`shellcheck` は VS Code の拡張だけで、コマンドとしては入れていない
- CI（`.github/workflows/ci.yml`）は `pull_request` で markdownlint だけを走らせる。`docs/` の下の Markdown も対象になる
- lefthook は入れていない（`lefthook.yml`・`.lefthook/` が無い）
- `.claude/rules/shared/lefthook-ci-placement.md`: テストが通るかのような中身の確かめは CI に入れる。中身を確かめる必須のチェックは 1 つのワークフローに置き、まとめ役のジョブ `checks` だけを必須のチェックにする
- `.claude/rules/shared/code-comments.md`: コード中のコメントは英語
- `.github/workflows/ci.yml` は共通ファイル（`shared-files.md` の `paths`）に入っていないので、このリポジトリで直してよい
- 後に続く bead `gct-lf6` が、このスクリプトへ `-u`（大文字で出す）を足す予定。今回の範囲ではない

## 制約

- `scripts/greet.sh` と `scripts/greet.test.sh` は POSIX sh で書く（bash の機能を使わない）
- コード中のコメントは英語
- 新しい道具を入れない。`/bin/sh` と POSIX の標準のコマンドだけを使う
- CI の markdownlint を通す（設計の文書も対象）

## 範囲外（Non-goals）

- `-u` などのオプションの解析（`gct-lf6` の範囲）
- 2 つ目より後の引数の扱い（無視する）
- `shellcheck`・lefthook の導入
- CI のまとめ役のジョブ `checks` を作ること、GitHub の必須のチェックの設定を変えること（このリポジトリの CI 全体の作り直しで、今回の作業の外。別に mayor へ提案する）
- `README.md` の更新

## 案と得失

### 案 A: スクリプトとテストだけを足す

- 得: bead の記述どおりで、変える物が最も少ない
- 失: テストを走らせる仕組みがどこにも無く、テストが壊れても気づけない。テストを CI に入れるという `lefthook-ci-placement.md` の決まりに合わない

### 案 B: スクリプトとテストを足し、CI にテストのジョブを 1 つ足す（推し）

- 得: PR ごとに Ubuntu の `/bin/sh`（dash）でテストが走り、POSIX sh で動くことも確かめられる。プロジェクトの決まりに沿う
- 失: `ci.yml` を変える。まとめ役の `checks` がまだ無いので、足したジョブはそのままでは必須のチェックにならない（もとからある不足で、範囲外として提案する）

### 案 C: 案 B に加えて、CI にまとめ役のジョブ `checks` を作る

- 得: CI の作りが決まりに完全に合う
- 失: markdownlint のジョブも巻き込む CI の作り直しで、GitHub の必須のチェックの設定（リポジトリの外）も変える要がある。今回の対象の範囲を越える

推し: **案 B**。対象の bead の範囲を守りつつ、足したテストが実際に走るようにする最小の形。

## 設計

### `scripts/greet.sh`

- 先頭は `#!/bin/sh`、`set -eu`
- 名前は `${1:-world}` で決める。引数が無いとき、また最初の引数が空の文字列のときは `world`
- 出力は `printf 'Hello, %s!\n' "$name"`。`echo` は名前の `\` や `-n` の扱いがシェルで違うので使わない
- 2 つ目より後の引数は無視する
- 終了コードは 0
- 実行のビットを付けてコミットする（mode `100755`）

形の目安:

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when none is given.
set -eu

name=${1:-world}
printf 'Hello, %s!\n' "$name"
```

### `scripts/greet.test.sh`

- 先頭は `#!/bin/sh`、`set -eu`。テストの道具は使わず、POSIX sh だけで書く
- 自分の置き場所から `greet.sh` を探す: `script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)`。どのディレクトリから走らせても動く
- `greet.sh` は `sh "$script_dir/greet.sh" ...` で呼ぶ。実行のビットやシバンに頼らず、`/bin/sh` で動くことを確かめる
- 1 つの場合ごとに、得た出力と期待する出力を比べる関数を 1 つ持つ。合えば `ok - <場合の名前>`、違えば `not ok - <場合の名前>` と期待と実際を標準エラー出力へ出し、失敗を数える
- 最後に、失敗が 1 つでもあれば終了コード 1、無ければ 0
- 確かめる場合:
  1. 引数無し → `Hello, world!`
  2. 名前 `Alice` → `Hello, Alice!`
  3. 空白を含む名前 `Mary Ann` → `Hello, Mary Ann!`（引数のクォートが正しいこと）
  4. 空の文字列 `""` → `Hello, world!`（下の決定を固める）
- 実行のビットを付けてコミットする（mode `100755`）

### CI（`.github/workflows/ci.yml`）

- ジョブ `greet-test`（name: `Test greet script`）を足す
- 手順は、既存のジョブと同じピン留めの `actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1`（`persist-credentials: false`）の後に `sh scripts/greet.test.sh`
- 既存の `markdownlint` のジョブは変えない

### 決定（自律で決めた細部）

- 空の文字列の引数は「名前が無い」とみなして `Hello, world!` を出す。理由: `Hello, !` は挨拶として意味を持たず、`${1:-world}` は POSIX sh で最も素直な書き方。対象の bead はこの場合を決めていないので、テストの場合 4 で決めた振る舞いを固める
- テストは `sh` 経由で `greet.sh` を呼ぶ。理由: 実行のビットの有無に左右されず、`/bin/sh`（dash）で動くことを直接確かめられる

## 受け入れの基準

- `sh scripts/greet.sh` が `Hello, world!` を出し、終了コード 0
- `sh scripts/greet.sh Alice` が `Hello, Alice!` を出し、終了コード 0
- `sh scripts/greet.sh 'Mary Ann'` が `Hello, Mary Ann!` を出す
- `sh scripts/greet.sh ''` が `Hello, world!` を出す
- `sh scripts/greet.test.sh` が 4 つの場合すべてで `ok` を出し、終了コード 0。`greet.sh` の出力を壊すと終了コード 1 になる
- リポジトリの根以外のディレクトリから `sh /path/to/scripts/greet.test.sh` を走らせても通る
- `dash` で走らせても通る（`/bin/sh` が dash）
- 2 つのスクリプトのコメントは英語
- 2 つのスクリプトは git の mode `100755`
- `ci.yml` の `greet-test` のジョブが PR で走り、通る
- markdownlint（`npx --yes markdownlint-cli2@0.24.2 "**/*.md"`）が通る

## 未解決の問い

- 無し（人の答えが要る問いは無い）

## 自律での承認の根拠

- 承認の型は `autonomous`（root bead の `gc.var.brainstorming_approval_mode`）
- 要求の中身（2 つのファイル、出力の文言、引数無しの振る舞い、POSIX sh）は対象の bead `gct-7m4` が決めている
- CI へテストを足すことは、プロジェクトの決まり `lefthook-ci-placement.md` が決めている
- 対象と文脈が決めない細部（空の文字列の引数、テストの呼び方）は、上の「決定」に理由とともに書いた。どちらも後から変えやすく、人の判断を要するほどの重みは無い

## 承認の状態

- 承認済み（iteration 1、`gct-w69`、autonomous）。承認の記録は `approval-summary.md`
