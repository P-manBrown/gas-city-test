---
schema: gc.build.plan.v1
workflow:
  id: gct-56r
  formula: build-basic
methodology:
  pack: gascity
  name: build-basic
producer:
  formula: build-basic
  stage: plan
  attempt: 1
status: approved
trace:
  upstream:
    - path: /private/tmp/gctest-6e7bbf/rigs/gct/docs/design/specs/greet-script/requirements.md
      hash: sha256:b68b864a4c8300a8b0829280844c629edfbcc8f6a1b20c011149198d826aaf03
      ids:
        - REQ-001
        - REQ-002
        - REQ-003
        - REQ-004
        - REQ-005
        - REQ-006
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

# 計画: scripts/greet.sh（POSIX sh の挨拶スクリプト）とそのテスト

Spec: docs/design/specs/greet-script

## Summary

POSIX sh だけで書いた挨拶スクリプト `scripts/greet.sh` と、その振る舞いを確かめる
テスト `scripts/greet.test.sh` を新しく追加する。要件は
`docs/design/specs/greet-script/requirements.md` に従う。

- `sh scripts/greet.sh <name>` は `Hello, <name>!`、引数なし（または空文字列）では
  `Hello, world!` を 1 行出し、終了コード 0 で終わる
- `sh scripts/greet.test.sh` は、名前あり・引数なしの 2 つの場合と、名前を文字どおりに出す場合
  （空白・`-n`・バックスラッシュ）を確かめ、すべて合えば 0、1 つでも外れれば非 0 で終わる

要件との対応:

| ID | Status |
| --- | --- |
| REQ-001 | covered |
| REQ-002 | covered |
| REQ-003 | covered |
| REQ-004 | covered |
| REQ-005 | covered |
| REQ-006 | covered |

| ID | 計画のどこで満たすか |
| --- | --- |
| REQ-001 | 作業 1（`printf 'Hello, %s!\n'`）、作業 2 の `Alice` の場合 |
| REQ-002 | 作業 1（`${1:-world}`）、作業 2 の引数なしの場合 |
| REQ-003 | 作業 1・2 を POSIX sh の構文だけで書く。Verification の構文の確認 |
| REQ-004 | 作業 2（名前あり・引数なしの 2 つの確認を必ず含める） |
| REQ-005 | 作業 2（外れたら記録して最後に `exit 1`）。Verification の壊した写しでの確認 |
| REQ-006 | 作業 1（`%s` で名前を解釈せずに出す）、作業 2 の空白・`-n`・`a\tb` の場合 |

## Current System

- リポジトリに `scripts/` ディレクトリはまだ無い。シェルスクリプトや、そのテストの仕組み
  （テストランナー・lefthook・CI のテストの job）も無い
- この環境の `sh` は `dash`（`/bin/sh -> dash`、`/usr/bin/dash`）。`shellcheck` は入っていない
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）
- 計画は `docs/design/plans/active/<slug>.md` に置き、`Spec:` 行と `Decision Log` の節を持つ
  （`.claude/rules/shared/plans-maintenance.md`）

## Proposed Implementation

### 作業 1: `scripts/greet.sh` を追加する

- `scripts/` ディレクトリを作り、`scripts/greet.sh` を置く
- 先頭に `#!/bin/sh` を置く（呼び方は `sh scripts/greet.sh` で、実行ビットは付けない）
- 中身は次の 2 行が要点になる

  ```sh
  name=${1:-world}
  printf 'Hello, %s!\n' "$name"
  ```

- 名前は `printf` の書式ではなく `%s` の引数として渡す。これで `-n`・`\t`・`%` を含む名前も
  解釈されずにそのまま出る（REQ-006）。`echo` は使わない
- 2 つ目以降の引数は使わない。オプションの解釈もしない
- スクリプトの目的を英語のコメントで 1〜2 行書く

### 作業 2: `scripts/greet.test.sh` を追加する

- テストは自分の場所から `greet.sh` を探す: `greet="$(dirname "$0")/greet.sh"`。
  リポジトリのルート以外から `sh path/to/scripts/greet.test.sh` と呼んでも動く
- 1 つの場合を確かめる関数 `check`（`check <説明> <期待する出力> [greet.sh に渡す引数...]`）を作る
  - `function` キーワードと `local` は使わない（`check() { ... }` の形で、変数は関数専用の名前にする）
  - 出力は末尾の改行まで比べる。`$(...)` は末尾の改行を落とすので、目印の文字を足して比べる。
    目印のあとに `sh "$greet"` の終了コードを続け、出力と終了コード 0 を 1 回の比較で確かめる
    （`$(...)` の中の終了コードは外へ出ないため、目印に含めて取り出す）

    ```sh
    actual=$(sh "$greet" "$@"; printf 'x%s' "$?")
    expected=$(printf '%s\nx0' "$want")
    ```

  - 外れたら、場合の説明・期待した出力・実際の出力を標準エラー出力に出し、失敗の数を 1 増やす
- 確かめる場合（REQ-004 の 2 つは必ず含める）
  1. `Alice` → `Hello, Alice!`（REQ-001）
  2. 引数なし → `Hello, world!`（REQ-002）
  3. `"Ada Lovelace"` → `Hello, Ada Lovelace!`（REQ-006）
  4. `-n` → `Hello, -n!`（REQ-006）
  5. `'a\tb'` → `Hello, a\tb!`（REQ-006。期待値も `printf '%s'` で作り、タブにしない）
- すべて確かめたあと、失敗が 1 つでもあれば標準エラー出力に失敗の数を出して `exit 1`、
  無ければ標準出力に `ok: <確かめた数> cases` を出して `exit 0`
- 途中で止めずに全部の場合を流すため、`set -e` は使わない
- 2 ファイルとも、コメントにも `local`・`source`・`function` の語（後ろに空白が続くもの）を書かない
  （Verification 5 の `grep` がコメントにも当たるため）

### 作業 3: 確かめる

- Verification の手順をすべて流し、結果を確かめる

### リスクと戻し方

- 足すのは新しい 2 ファイルだけで、既存のファイル・公開の仕組み・移行は変えない。
  戻すときは 2 ファイル（と `scripts/` ディレクトリ）を消せば済む
- 崩れやすい所は、`echo` への書き換え（REQ-006 が壊れる）と、`$(...)` の末尾の改行・終了コードの
  取り落とし（REQ-001・REQ-002 の「改行 1 つ」と終了コード 0 を確かめられなくなる）。
  どちらも作業 2 のテストの場合で守る
- CI は `**/*.md` に markdownlint をかけるので、この計画と要件の文書もそれに通す（Verification 6）

## Non-Goals

- `sh`（`dash`）以外のシェル（bash・zsh 等）での動作の保証と確認
- 実行ビットの付与と、`./scripts/greet.sh` のような直接の実行の保証
- 2 つ目以降の引数の扱い、オプション（`--help` 等）、多言語化、挨拶の文言の変更
- テストを lefthook・CI・タスクランナーに組み込む事
- `shellcheck` などの静的解析の道具の追加
- README などほかのドキュメントの更新

## Verification

リポジトリのルートで、次をすべて満たす事を確かめる。

1. AC-1・AC-2（REQ-001・REQ-002）

   ```sh
   [ "$(sh scripts/greet.sh Alice)" = 'Hello, Alice!' ] && echo pass
   sh scripts/greet.sh Alice | wc -l          # 1
   sh scripts/greet.sh Alice | od -c          # H e l l o ,   A l i c e ! \n
   [ "$(sh scripts/greet.sh)" = 'Hello, world!' ] && echo pass
   sh scripts/greet.sh | od -c                # H e l l o ,   w o r l d ! \n
   sh scripts/greet.sh Alice; echo $?         # 0
   ```

2. AC-6（REQ-006）

   ```sh
   sh scripts/greet.sh "Ada Lovelace"         # Hello, Ada Lovelace!
   sh scripts/greet.sh -n                     # Hello, -n!
   sh scripts/greet.sh 'a\tb' | od -c         # ... a \ t b ! \n（タブではない）
   ```

3. AC-4（REQ-004）: `sh scripts/greet.test.sh; echo $?` が `0` を出す。
   `(cd /tmp && sh "$OLDPWD/scripts/greet.test.sh"); echo $?` のように別のディレクトリから呼んでも `0`
4. AC-5（REQ-005）: リポジトリのファイルは変えず、一時ディレクトリの写しを壊して確かめる

   ```sh
   tmp=$(mktemp -d)
   cp scripts/greet.sh scripts/greet.test.sh "$tmp"/
   sed -i 's/Hello/Hi/' "$tmp/greet.sh"
   sh "$tmp/greet.test.sh"; echo $?           # 非 0。外れた場合が標準エラー出力に出る
   rm -rf "$tmp"
   ```

5. AC-3（REQ-003）: 2 ファイルとも `sh`（`dash`）で上の 1〜4 が通る事に加え、次の出力が空

   ```sh
   grep -nE '\[\[|^\s*function |\blocal |=\(|\$'"'"'|echo -e|\bsource ' scripts/greet.sh scripts/greet.test.sh
   ```

   あわせて `sh -n scripts/greet.sh` と `sh -n scripts/greet.test.sh` が構文の誤り無しで終わる

6. CI の markdownlint: 次が誤り無しで終わる

   ```sh
   npx --yes markdownlint-cli2@0.24.2 docs/design/plans/active/greet-script.md docs/design/specs/greet-script/requirements.md
   ```

## Decision Log

- 2026-12-30: 空文字列の引数（`sh scripts/greet.sh ""`）は引数なしと同じに扱い、`Hello, world!` を出す
  （要件の OQ-1）。理由: `${1:-world}` の 1 つの式で両方を扱えて最も単純で、`Hello, !` という
  意味の無い出力を避けられるため。受け入れ条件には含まれないので、テストの場合にも足さない
- 2026-12-30: テストは `dirname "$0"` で自分の場所から `greet.sh` を探す（要件の OQ-2）。
  理由: 追加の手間がほぼ無く、ルート以外からも動き、REQ-005 の確認をリポジトリのファイルを
  書き換えずに一時ディレクトリの写しで行えるため
- 2026-12-30: テストは成功時に標準出力へ `ok: <数> cases` を 1 行出し、失敗時は外れた場合ごとに
  標準エラー出力へ詳しく出す（要件の OQ-3）。合否は終了コードだけで判定する。理由: 人が流したときに
  結果がすぐ分かり、終了コードでの判定も妨げないため
- 2026-12-30: テストには要件の Example Mapping にある REQ-006 の 3 つの場合（空白・`-n`・
  バックスラッシュ）も含める。理由: 名前を文字どおりに出す振る舞いは `echo` に書き換えると
  すぐ壊れるので、テストで守る価値があるため
- 2026-12-30: 出力の比較は目印の文字を足して末尾の改行まで比べる。理由: `$(...)` は末尾の改行を
  落とすので、そのままでは「改行 1 つだけ」（REQ-001・REQ-002）を確かめられないため
- 2026-12-30: 終了コードは目印の文字のあとに続けて取り出し（`printf 'x%s' "$?"`）、出力と一緒に
  比べる。理由: `$(...)` の中の終了コードは外から見えず、目印の `printf x` だけでは終了コード 0 を
  確かめられないため（計画の見直しで見つけた）
- 2026-12-30: 要件の AC-3 の文の、末尾に空白のあるコードの範囲（`function`・`local`・`source` の後ろに空白を置いたもの）を
  空白の無い書き方に直した。意味は同じ `grep` の式で決まるので変わらない。理由: CI の markdownlint が
  MD038 で落とすため（計画の見直しで見つけた）
- 2026-12-30: 2 ファイルのコメントに `local`・`source`・`function` の語（後ろに空白が続くもの）を書かない。理由: AC-3 の
  `grep` はコメントも対象にするので、英語のコメントの語に当たって誤って落ちるため
