---
schema: gc.build.plan.v1
workflow:
  id: gct-8v8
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
      hash: sha256:da292b407d858856e8f2068fd701493f5b5f9c9c10fd228a0661e314c8278c92
      ids:
        - REQ-001
        - REQ-002
        - REQ-003
        - REQ-004
        - REQ-005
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
---

# 計画: scripts/greet.sh と scripts/greet.test.sh を足す

Spec: docs/design/specs/greet-script

## Summary

POSIX sh だけで書いた挨拶スクリプト `scripts/greet.sh` と、その振る舞いを確かめるテスト `scripts/greet.test.sh` を足す。`scripts/greet.sh` は第 1 引数の名前で `Hello, <name>!` を、引数がなければ `Hello, world!` を標準出力に 1 行出す。`scripts/greet.test.sh` は名前ありと名前なしのケースを確かめ、すべて通れば 0、1 つでも失敗すれば 0 以外で終わる。要件は `docs/design/specs/greet-script/requirements.md` の REQ-001〜REQ-005 である。

## Current System

- リポジトリ直下に `scripts/` ディレクトリは無い。新しく作る
- 今の CI（`.github/workflows/ci.yml`）は Markdown の lint だけを行う。シェルのテストを走らせる仕組みは無い
- `.claude/rules/shared/scripts-authoring.md` は「基本はシェル（bash）で書く」とするが、その `paths` は `.claude/`・`.lefthook/`・`lefthook.yml` 等に限られ、`scripts/` は当たらない。要件が POSIX sh を明示しているので、要件に従う
- devcontainer のベースイメージ（Debian bookworm）では `/bin/sh` は `dash` である
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）

## Proposed Implementation

### 1. `scripts/greet.sh` を作る（REQ-001・REQ-002・REQ-004・REQ-005）

- 先頭行を `#!/bin/sh` にする
- 名前は `${1:-world}` で決め、`printf 'Hello, %s!\n' "$name"` で出す。`echo` は使わない（`echo` は実装によって `\` や `-n` の扱いが違うため）
- 終了コードは 0（`printf` が成功すればそのまま 0 で終わる）
- 第 1 引数だけを使い、2 つ目以降の引数は無視する（Decision Log を参照）
- 空文字列の引数は、引数なしと同じく `Hello, world!` を出す（`${1:-world}` の自然な振る舞い。Decision Log を参照）

できあがりの形（目安）:

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when it is absent.
name=${1:-world}
printf 'Hello, %s!\n' "$name"
```

### 2. `scripts/greet.test.sh` を作る（REQ-003・REQ-004・REQ-005）

- 先頭行を `#!/bin/sh` にする
- `greet.sh` の場所は、テスト自身の置き場所から `$(dirname "$0")/greet.sh` で決める。リポジトリ直下からの `sh scripts/greet.test.sh` で動き、ほかの場所から実行しても動く
- `greet.sh` は `sh "<path>/greet.sh"` で呼ぶ（実行権限の有無に左右されないようにする）
- 各ケースで、コマンド置換で標準出力を受け、終了コードも確かめる。期待値と一致しなければ失敗として数え、標準エラー出力に期待値と実際の値を出す
- ケースは少なくとも次の 2 つ
  - 名前あり: 引数 `Alice` → `Hello, Alice!`、終了コード 0
  - 名前なし: 引数なし → `Hello, world!`、終了コード 0
- 最後に、失敗が 0 件なら `exit 0`、1 件以上なら `exit 1`
- 関数を使う場合は `name() { ... }` の形にし、`function` キーワード・`local` は使わない。配列・`[[ ]]`・`$'...'`・`echo -e`・`source` も使わない
- コメントは英語で書く
- コメントにも `function`・`local`・`source` の語を単語として書かない。Verification の手順 5 の `grep` はコメントの中の語にも当たり、bashism が無くても失敗するため（例: 「test function」ではなく「test case」と書く）

コマンド置換は末尾の改行を取り除くため、「末尾は改行 1 つ」を厳密に確かめるなら、出力を `od` 等で比べるか、`printf` で期待値を作ってファイル比較する方法がある。ただし AC-1・AC-2 は実装が `printf 'Hello, %s!\n'` 1 回だけであることで満たされ、Verification の手順でも確かめるので、テストではコマンド置換での文字列比較に留めてよい。

### 3. 実行権限をつけて commit する（REQ-005）

- `chmod +x scripts/greet.sh scripts/greet.test.sh` を行ってから `git add` する。git 上のモードが `100755` になる事を `git ls-files -s` で確かめる
- commit は `git-spice-workflow` skill に従う。Conventional Commits の type は `feat`

## Non-Goals

- `scripts/greet.sh` の多言語化・オプション（`--help` 等）・挨拶の文言を変える設定
- テストを CI（`.github/workflows/ci.yml`）や lefthook に組み込むこと
- shellcheck 等の静的解析の道具を新しく入れること
- 既存のファイル・ルール・共通ファイル（`.claude/rules/shared/` 等）を直すこと
- 空文字列の引数・2 つ以上の引数のときの振る舞いをテストで固定すること（振る舞いは Decision Log で決めるが、受け入れ条件には含めない）

## Verification

リポジトリ直下で次を行う。

1. AC-1: `sh scripts/greet.sh Alice | od -c` の出力が `H e l l o , A l i c e ! \n` だけで、`sh scripts/greet.sh Alice; echo $?` の終了コードが 0
2. AC-2: `sh scripts/greet.sh | od -c` の出力が `H e l l o , w o r l d ! \n` だけで、終了コードが 0
3. AC-3: `sh scripts/greet.test.sh; echo $?` が 0。テストの中に名前ありと名前なしの 2 つのケースがある
4. AC-4: `scripts/greet.sh` の `Hello` を一時的に `Hi` に変えて `sh scripts/greet.test.sh; echo $?` が 0 以外になる事を確かめ、`git checkout -- scripts/greet.sh`（commit 前なら手で戻す）で元に戻す。戻した後に `git diff --quiet scripts/greet.sh` が通る
5. AC-5: `dash scripts/greet.sh Alice`・`dash scripts/greet.sh`・`dash scripts/greet.test.sh` が 1〜3 と同じ結果になる。`grep -nE '\[\[|\blocal\b|\bfunction\b|\$'"'"'|echo -e|\bsource\b|=\(' scripts/greet.sh scripts/greet.test.sh` が何も出さない（配列の宣言も含めて bashism が無い）
6. AC-6: `head -n 1 scripts/greet.sh scripts/greet.test.sh` がどちらも `#!/bin/sh` で、commit 後に `git ls-files -s scripts/greet.sh scripts/greet.test.sh` のモードがどちらも `100755`

### Coverage

| ID | Status |
| --- | --- |
| REQ-001 | covered |
| REQ-002 | covered |
| REQ-003 | covered |
| REQ-004 | covered |
| REQ-005 | covered |

## Decision Log

- 2027-01-01: 空文字列の引数（要件の OQ-1）は `Hello, world!` を出す。`${1:-world}` は空文字列も未指定と同じに扱うので、実装が最も単純になり、`Hello, !` という意味の無い出力も避けられるため
- 2027-01-01: 2 つ以上の引数（要件の OQ-2）は第 1 引数だけを使う。入力が「first argument」と書いており、それが素直な読みであるため
- 2027-01-01: `scripts/greet.test.sh` は自分の置き場所から `greet.sh` を探す（要件の OQ-3）。`$(dirname "$0")` だけで足り、リポジトリ直下以外から実行しても壊れないため
- 2027-01-01: 要件が POSIX sh を明示しているので、`.claude/rules/shared/scripts-authoring.md` の「基本は bash」には従わない（要件の OQ-4）。そのルールの `paths` は `scripts/` に当たらないため
- 2027-01-01: テストは `greet.sh` を `sh` 経由で呼ぶ。実行権限の確認は AC-6 で別に行い、テストの合否を実行権限に左右させないため
- 2027-01-01: 計画のレビューで、Verification の手順 5 の `grep` がコメントの中の `function`・`local`・`source` の語にも当たる事が分かった。`grep` を緩めるとチェックが弱くなるので、`grep` はそのままにし、2 つのファイルのコメントにそれらの語を書かないことにした
