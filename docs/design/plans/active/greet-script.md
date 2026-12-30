---
schema: gc.build.plan.v1
workflow:
  id: gct-4rv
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
      hash: sha256:a6a9b41b6d907ab08585b9260492fd50e36ae3bf3e3222e4dcdb1bfd5e908f58
      ids:
        - REQ-001
        - REQ-002
        - REQ-003
        - REQ-004
  coverage:
    - id: REQ-001
      status: covered
    - id: REQ-002
      status: covered
    - id: REQ-003
      status: covered
    - id: REQ-004
      status: covered
---

# 計画: scripts/greet.sh（あいさつのスクリプト）とその POSIX sh のテスト

Spec: docs/design/specs/greet-script/

要件は `docs/design/specs/greet-script/requirements.md` にある。

## Summary

POSIX sh で動くあいさつのスクリプト `scripts/greet.sh` と、その振る舞いを確かめるテスト `scripts/greet.test.sh` の 2 つのファイルを足す。

- `sh scripts/greet.sh <name>` は `Hello, <name>!` を、引数なしの `sh scripts/greet.sh` は `Hello, world!` を、どちらも改行 1 つを付けた 1 行で標準出力に出し、終了コード 0 で終わる（REQ-001・REQ-002）
- `sh scripts/greet.test.sh` は名前ありと引数なしの 2 つの場合を、標準出力の中身（改行まで含めて）と終了コードで確かめ、どれか 1 つでも合わなければ 0 でない終了コードで終わる（REQ-003）
- 2 つのファイルは bash だけの書き方を使わず、この環境の `sh`（`dash`）で動く（REQ-004）

変更は新しいファイル 2 つだけで、既存のファイルは変えない。

## Current System

- リポジトリに `scripts/` のディレクトリは無く、あいさつのスクリプトもテストも無い
- この環境の `/bin/sh` は `dash` を指す（`/bin/sh -> dash`）。`dash` で動くことを POSIX sh で動くことの確かめ方とする（要件の Problem Statement の制約）
- CI（`.github/workflows/ci.yml`）は Markdown の lint（`markdownlint-cli2`）だけを走らせる。シェルのスクリプトのテストを走らせる仕組みは無く、今回も足さない（要件の Out Of Scope）
- `.claude/rules/shared/scripts-authoring.md` はスクリプトを bash で書く方針を定めるが、その対象は `.claude/` と lefthook の下のスクリプトで、`scripts/` は対象に入らない。今回は要件に従い POSIX sh で書く
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）。ユーザーに見せる文言（テストの失敗の文言等）はこの規則の対象外だが、今回は英語で書く

## Proposed Implementation

### 1. `scripts/greet.sh` を足す（REQ-001・REQ-002・REQ-004）

中身は次の形にする。

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when none is given.
name=${1:-world}
printf 'Hello, %s!\n' "$name"
```

- `${1:-world}` で、第 1 引数が無いときに `world` を使う。第 2 引数以降は使わない（要件の Example Mapping の `Alice Bob` の例）
- 出力には `echo` でなく `printf` を使う。`dash` の `echo` は引数の中の `\` を解釈するので、名前をそのまま出す（REQ-001 の「第 1 引数をそのまま使う」）には `printf` の `%s` が要る
- 終了コードは最後の `printf` の終了コード（成功すれば 0）になる。`exit` は書かない
- bash だけの書き方（配列・`[[ ]]`・`function`・`$'...'`・`local` 等）は使わない
- 実行は `sh scripts/greet.sh` の形で行うので、実行権限は付けなくてよい（要件の TS-5）。先頭の `#!/bin/sh` は読み手にシェルを示すためだけに置く

### 2. `scripts/greet.test.sh` を足す（REQ-003・REQ-004）

テストは次のことをする。

- `greet.sh` の場所を、テスト自身のパス `$0` の `dirname` から求める。リポジトリの根から `sh scripts/greet.test.sh` で実行したとき（要件の TS-4）に加え、ほかのディレクトリから実行しても同じ `greet.sh` を見つける
- 1 つの場合を確かめる関数（例: `check`）を持つ。引数は「場合の名前」「期待する標準出力」「`greet.sh` に渡す引数（0 個以上）」とする。POSIX sh の関数には `local` が無いので、関数の中で使う変数は名前が他とぶつからないようにする
- 標準出力を改行まで含めて比べる。コマンド置換 `$(...)` は末尾の改行を消すので、`actual=$(sh "$greet" "$@"; status=$?; printf x; exit "$status")` のように末尾に印の文字 `x` を足して取り、`${actual%x}` で印を外す。期待する値も `Hello, Alice!` の後に改行 1 つを付けた文字列として持つ。これで「1 行だけ」（期待する文字列と改行 1 つのほかに何も出さない）を確かめる
- 終了コードが 0 であることも確かめる。印を足すサブシェルの中で `greet.sh` の終了コードを `exit` で返し、`$?` から取る
- 合わなければ、場合の名前・期待した出力・実際の出力・終了コードを標準エラー出力に出し（要件の TS-3）、失敗の数を 1 つ増やす。1 つ合わなくても残りの場合を続けて確かめる
- 確かめる場合は次の 2 つとする
  - 名前あり: 引数 `Alice` → `Hello, Alice!` と改行 1 つ、終了コード 0
  - 引数なし: 引数なし → `Hello, world!` と改行 1 つ、終了コード 0
- 最後に、失敗が 0 なら終了コード 0 で、1 つ以上なら終了コード 1 で終わる。すべて合ったときは、合った数を標準出力に 1 行出す
- `set -e` は使わない。失敗を数えて最後に終了コードを決めるので、途中の失敗で止めない
- bash だけの書き方は使わない

### 作業

- [ ] `scripts/greet.sh` を上の 1 の形で足す
- [ ] `scripts/greet.test.sh` を上の 2 の形で足す
- [ ] Verification の確かめをすべて行い、実行したコマンドと出力・終了コードを証拠として残す
- [ ] 2 つのファイルを 1 つのコミットにする（Conventional Commits の `feat`）

## Non-Goals

- `Hello` 以外の文言、他の言語へのあいさつ、オプション（`--help` 等）の追加
- 第 2 引数以降の扱いを決めること（第 1 引数だけを使い、ほかは使わない）
- ファイルに実行権限を付けて `./scripts/greet.sh` の形で実行できるようにすること
- CI（`.github/workflows/ci.yml`）や lefthook へテストの実行を足すこと
- bash・zsh 等の `sh` 以外のシェルで動くかを確かめること
- テストの枠組み（bats 等）を入れること
- 空の文字列を 1 つ渡した場合（`sh scripts/greet.sh ""`）をテストの場合に足すこと。振る舞いは Decision Log で決めるが、受け入れの条件ではない（要件の OQ-1）

## Verification

すべてリポジトリの根で実行する。各コマンドの出力と終了コードを、実装の後の確かめの証拠として示す。

1. AC-1（REQ-001）: `sh scripts/greet.sh Alice | od -c` が `H e l l o , sp A l i c e ! \n` だけを示し、`sh scripts/greet.sh Alice; echo "exit=$?"` が `Hello, Alice!` と `exit=0` を出す
2. AC-2（REQ-002）: `sh scripts/greet.sh | od -c` が `H e l l o , sp w o r l d ! \n` だけを示し、`sh scripts/greet.sh; echo "exit=$?"` が `Hello, world!` と `exit=0` を出す
3. AC-3（REQ-003）: `sh scripts/greet.test.sh; echo "exit=$?"` が `exit=0` を出す。`scripts/greet.test.sh` に名前ありと引数なしの 2 つの場合の確かめがあることを読んで確かめる
4. AC-4（REQ-003）: 作業のツリーの `greet.sh` を変えずに、写しで壊した場合を確かめる。テストは `greet.sh` を自身の隣から探すので、写しのディレクトリでは写しの `greet.sh` を使う

   ```sh
   before=$(cksum scripts/greet.sh)
   tmp=$(mktemp -d)
   cp scripts/greet.sh scripts/greet.test.sh "$tmp/"
   sed -i 's/!\\n/\\n/' "$tmp/greet.sh"
   sh "$tmp/greet.test.sh"; echo "exit=$?"
   cp scripts/greet.sh "$tmp/"
   sed -i '/printf/d' "$tmp/greet.sh"
   sh "$tmp/greet.test.sh"; echo "exit=$?"
   rm -rf "$tmp"
   [ "$(cksum scripts/greet.sh)" = "$before" ] && echo unchanged
   ```

   `!` を消した写しで 1 つめの `exit=` が 0 でない値になり、失敗の文言に場合の名前・期待した出力・実際の出力が出ることを確かめる。`printf` の行を消した写し（何も出さない場合）でも 2 つめの `exit=` が 0 でない値になることを確かめる。最後に `unchanged` が出て、作業のツリーの `greet.sh` が変わっていないことを確かめる
5. AC-5（REQ-004）: `dash scripts/greet.sh Alice`・`dash scripts/greet.sh`・`dash scripts/greet.test.sh` が 1〜3 と同じ出力と終了コードになる。`sh -n scripts/greet.sh` と `sh -n scripts/greet.test.sh` が何も出さずに終了コード 0 で終わる
6. ほかのディレクトリからの実行（要件の OQ-2 の確かめ。受け入れの条件ではない）: `cd scripts && sh greet.test.sh; echo "exit=$?"` が `exit=0` を出す
7. この計画と要件の Markdown: `npx --yes markdownlint-cli2@0.24.2 docs/design/plans/active/greet-script.md docs/design/specs/greet-script/requirements.md` が誤りを出さない（CI は `**/*.md` を lint し、どちらも同じ PR に入るため）

要件のカバレッジ:

| ID | Status |
| --- | --- |
| REQ-001 | covered |
| REQ-002 | covered |
| REQ-003 | covered |
| REQ-004 | covered |

## Decision Log

- 2026-12-30: 空の文字列を 1 つ渡した `sh scripts/greet.sh ""` は `Hello, world!` を出すことにした（要件の OQ-1）。理由: `${1:-world}` は引数が無い場合と空の場合を同じに扱う、いちばん短い POSIX sh の書き方で、`Hello, !` のような中身の無いあいさつを出さずに済むため。受け入れの条件ではないので、テストの場合には足さない
- 2026-12-30: テストは `greet.sh` を `$0` の `dirname` から探すことにした（要件の OQ-2）。理由: リポジトリの根からの実行（TS-4）を満たしたうえで、ほかのディレクトリからの実行でも動き、AC-4 の確かめを作業のツリーを変えずに写しで行えるため
- 2026-12-30: 出力に `echo` でなく `printf '%s'` を使うことにした。理由: `dash` の `echo` は引数の中の `\` を解釈し、名前をそのまま出せない場合があるため
- 2026-12-30: AC-4 の確かめで作業のツリーの `greet.sh` が変わっていないことは、`git status` でなく前後の `cksum` を比べて確かめることにした。理由: コミットの前は `scripts/` が git に追跡されておらず、`git status --short` は変わっていても変わっていなくても `??` を出すだけで、変わっていないことの証拠にならないため
- 2026-12-30: テストは標準出力を末尾の改行まで比べることにした。理由: 要件の「1 行だけ」（期待する文字列と改行 1 つだけ）を確かめるには、末尾の改行を消すコマンド置換の値をそのまま比べるのでは足りないため
