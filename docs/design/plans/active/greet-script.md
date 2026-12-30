---
schema: gc.build.plan.v1
workflow:
  id: gct-79f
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
    - path: docs/design/specs/greet-script/requirements.md
      hash: sha256:f39286bec55488fc8d19765e25c4287abe219dc70e24af6f25879c81e4403af7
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

# 計画: `scripts/greet.sh` と POSIX sh のテスト

Spec: docs/design/specs/greet-script

要件: `docs/design/specs/greet-script/requirements.md`。設計の文書は無い（入力 bead `gct-363` が、設計の文書と設計の承認を要らないと明示している）。

## Summary

POSIX sh だけで書いたあいさつのスクリプト `scripts/greet.sh` と、その出力を確かめるテスト `scripts/greet.test.sh` をリポジトリに加える。

- `sh scripts/greet.sh Alice` は `Hello, Alice!` と改行 1 つを、`sh scripts/greet.sh` は `Hello, world!` と改行 1 つを出し、終了コード 0 で終わる
- `sh scripts/greet.test.sh` は 2 つの場合（`Alice` を渡す場合、引数なしの場合）を確かめ、すべて合えば 0、1 件でも食い違えば非 0 で終わり、食い違った場合を標準エラー出力に出す
- 2 本とも `#!/bin/sh` で始め、git に `100755` のモードで記録する

## Current System

- リポジトリ直下に `scripts/` ディレクトリは無い。シェルのスクリプトもテストの仕組みも無い
- CI（`.github/workflows/ci.yml`）は Markdown の lint（`npx --yes markdownlint-cli2@0.24.2 "**/*.md"`）だけを走らせる。`lefthook.yml` は無い
- この環境の `/bin/sh` は `dash` を指す。`sh` で実行すれば、bash 固有の機能を使っていないことの確かめの 1 つになる
- `.claude/rules/shared/scripts-authoring.md` は `.claude/` と `.lefthook/` の下のスクリプトを対象にした決まりで、`scripts/` は対象外。今回は要件が POSIX sh を求めるので、bash ではなく `#!/bin/sh` で書く
- `.claude/rules/shared/code-comments.md` に従い、スクリプト中のコメントは英語で書く

## Proposed Implementation

### 1. `scripts/greet.sh`（REQ-001、REQ-002、REQ-003、REQ-006）

中身は次の形にする。

```sh
#!/bin/sh
# Print a greeting for the name given as the first argument (default: world).
name=${1:-world}
printf 'Hello, %s!\n' "$name"
```

- 名前は書式の文字列に埋めず、`printf` の `%s` の引数として渡す。名前に `%` や `\` が含まれても書式として解釈されない
- `echo` は使わない（`-e` や `\` の扱いがシェルで異なるため）
- `${1:-world}` を使うので、空文字列の引数 `""` も引数なしと同じに扱い `Hello, world!` を出す（Decision Log を参照）
- 2 つ目以降の引数は使わず、無視する
- `set -eu` は付けない。`${1:-world}` は `-u` でも安全だが、1 行の出力だけのスクリプトなので付ける理由が無い

### 2. `scripts/greet.test.sh`（REQ-004、REQ-005、REQ-006）

方針:

- 自分の置き場所から `greet.sh` を探す: `script_dir=$(dirname "$0")`、`greet="$script_dir/greet.sh"` とし、`sh "$greet" ...` で動かす。リポジトリの直下から `sh scripts/greet.test.sh` で動くほか、`scripts/` の 2 本を一時的なディレクトリに写して `greet.sh` の写しを壊せば、AC-5 の確かめもリポジトリのファイルに触らずにできる
- 末尾の改行まで比べる: コマンド置換は末尾の改行を落とすので、`actual=$(sh "$greet" "$@"; printf x)` のように番兵の `x` を付けて取り、期待値も `expected=$(printf '%s\nx' "$want")` と同じ形にして比べる。これで「改行 1 つだけ」まで確かめる（`mktemp` 等の外部のコマンドに頼らない）
- 終了コードも確かめる: コマンド置換の中で設けた変数は外に残らないので、置換の中で `greet.sh` の終了コードを取って番兵を出した後にその値で抜け（`actual=$(sh "$greet" "$@"; rc=$?; printf x; exit "$rc")`）、置換の直後の `$?` を変数 `status` に取る。`status` が 0 でなければ失敗に数える
- 1 つの場合を確かめる関数 `check`（POSIX の `name() { ... }` の形。`local` は使わない）を作り、引数に「場合の名前」「期待する 1 行」「`greet.sh` に渡す引数」を取る。食い違えば、場合の名前・期待値・実際の値を `printf ... >&2` で標準エラー出力に出し、失敗の数 `failures` を 1 増やす
- 確かめる場合は 2 つ:
  - `check 'with name' 'Hello, Alice!' Alice`
  - `check 'without arguments' 'Hello, world!'`
- 最後に `failures` が 0 なら 0、そうでなければ失敗の数を標準エラー出力に出して `exit 1` で終わる
- 成功のときの出力は任意（1 行の要約を標準出力に出してよい）
- 使わない物: `[[ ]]`、配列、`function` キーワード、`local`、`echo -e`、`<( )`、`$'...'`、`==`（`[ ]` の中では `=` を使う）

### 3. 実行の権限とコミット（REQ-003、REQ-004）

- 2 本に `chmod +x` を付けてから `git add` する。`git ls-files -s scripts/` で 2 本とも `100755` であることを確かめる（`core.fileMode` が false の環境では `git update-index --chmod=+x` で付ける）
- コミットは 1 つでよい。Conventional Commits の type は `feat` とする（`git-spice-workflow` skill に従う）

### 作業の順序

- [ ] `scripts/greet.test.sh` を先に書き、`greet.sh` が無い状態で非 0 で終わることを確かめる
- [ ] `scripts/greet.sh` を書き、`sh scripts/greet.test.sh` が 0 で終わることを確かめる
- [ ] 2 本に実行の権限を付け、Verification の確かめをすべて流す
- [ ] コミットする

## Non-Goals

- `scripts/greet.test.sh` を CI（`.github/workflows/ci.yml`）や lefthook で自動実行すること
- `shellcheck`、`checkbashisms`、`bats` 等の道具を開発環境やパッケージの管理ファイルに加えること
- `Hello, <name>!` 以外の言語・書式、`--help` 等のオプションの追加
- 名前の文字種の検査や、改行を含む名前等の特殊な入力への対応
- 空文字列の引数と 2 つ目以降の引数の振る舞いをテストの受け入れ条件にすること（振る舞いは Decision Log で決めるが、テストの場合には加えない）
- `ARCHITECTURE.md`、`docs/decisions/` 等、ほかの文書の更新

## Verification

リポジトリの直下で実行する。

| ID | Status |
| --- | --- |
| REQ-001 | covered |
| REQ-002 | covered |
| REQ-003 | covered |
| REQ-004 | covered |
| REQ-005 | covered |
| REQ-006 | covered |

- AC-1（REQ-001）: `[ "$(sh scripts/greet.sh Alice)" = 'Hello, Alice!' ]` が真。`sh scripts/greet.sh Alice | od -c` の最後が `!` と `\n` で、`\n` は 1 つだけ。`sh scripts/greet.sh Alice; echo $?` の終了コードが 0
- AC-2（REQ-002）: `[ "$(sh scripts/greet.sh)" = 'Hello, world!' ]` が真。`sh scripts/greet.sh | od -c` の最後が `!` と `\n` 1 つ。終了コードが 0
- AC-3（REQ-003、REQ-004）: `head -n 1 scripts/greet.sh` と `head -n 1 scripts/greet.test.sh` がともに `#!/bin/sh`。`test -x scripts/greet.sh && test -x scripts/greet.test.sh` が真。`git ls-files -s scripts/` の 2 行のモードが `100755`
- AC-4（REQ-004、REQ-005）: `sh scripts/greet.test.sh; echo $?` が 0。テストに `Alice` の場合と引数なしの場合の 2 つの `check` がある
- AC-5（REQ-005）: 次の手順で、壊した `greet.sh` に対してテストが非 0 で終わり、食い違った場合を標準エラー出力に出すことを確かめ、その出力をレビューの証跡にする

  ```sh
  tmp=$(mktemp -d)
  cp scripts/greet.sh scripts/greet.test.sh "$tmp"/
  sed 's/Hello/Hi/' scripts/greet.sh > "$tmp/greet.sh"
  sh "$tmp/greet.test.sh"; echo "exit=$?"
  rm -rf "$tmp"
  ```

  期待: `exit=` が 0 以外で、標準エラー出力に `with name` と `without arguments` の両方の場合が食い違いとして出る
- AC-6（REQ-006）: 上の AC-1〜AC-4 を `sh`（`dash`）で満たす。加えて `grep -nE '\[\[|function |local |echo -e|<\(|\$'"'"'|==' scripts/greet.sh scripts/greet.test.sh` が何も出さない（出た場合は目視で bash 固有の構文でないことを確かめる）
- AC-7: `npx --yes markdownlint-cli2@0.24.2 "**/*.md"` が通る（この計画と要件の Markdown を含む）

## Decision Log

- 2026-12-30: 空文字列の引数 `""` は引数なしと同じに扱い `Hello, world!` を出す（`${1:-world}`）。理由: 名前の無いあいさつ `Hello, !` は意味を成さず、「名前がないときは既定のあいさつ」という要件の意図に合う。要件はこの場合を受け入れ条件にしていないので、テストの場合には加えない
- 2026-12-30: 2 つ目以降の引数は無視する。理由: 要件の既定の仮定に従う。エラーにすると振る舞いが要件より増える
- 2026-12-30: `greet.test.sh` は `dirname "$0"` で自分の置き場所から `greet.sh` を探す。理由: 作業ディレクトリに依らずに動き、AC-5 の確かめを一時的なディレクトリの写しで、リポジトリのファイルを壊さずにできる
- 2026-12-30: 出力の比べは番兵の文字を付けたコマンド置換で行う。理由: 末尾の改行が 1 つだけであることまで確かめられ、`mktemp` 等の外部のコマンドに頼らずに POSIX sh だけで済む
- 2026-12-30: 計画のレビューで、終了コードの取り方を `$(...; rc=$?; printf x; exit "$rc")` と置換の直後の `$?` に決めた。理由: 置換の中の変数は置換の外に残らず、「番兵を付ける前に変数に取る」だけでは実装の形が決まらない。dash で正しい場合・壊した場合・`greet.sh` が無い場合の 3 つを試し、意図どおりの終了コードになることを確かめた
- 2026-12-30: テストを CI に入れない。理由: 要件の Out Of Scope に入っている。`lefthook-ci-placement` の決まりではテストは CI に置く物なので、CI に入れることは後で別の作業として扱う
