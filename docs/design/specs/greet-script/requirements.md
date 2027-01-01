---
schema: gc.build.requirements.v1
workflow:
  id: gct-glv
  formula: superpowers-build
methodology:
  pack: superpowers
  name: superpowers-brainstorming
producer:
  formula: superpowers-brainstorming
  stage: write-requirements-spec
  attempt: 1
status: approved
trace:
  upstream:
    - path: docs/design/specs/greet-script/design-candidate.md
      hash: sha256:4cd6427dcb43b50ea33076869aba2f46cc144f3e8461da598a89547d5bcc313b
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006]
    - path: beads/gct-act
      hash: bead:gct-act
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
      status: out_of_scope
      rationale: CI の必須のチェックはまとめ役のジョブ checks を要するが、今の CI に checks は無く、その用意はこの依頼の範囲の外にある（Out Of Scope を参照）
---

# greet-script の要件

## Problem Statement

リポジトリには、名前を受けて挨拶の 1 行を出すスクリプトが無い。依頼（`gct-act`）は次の 2 つを足す事を求める。

- `scripts/greet.sh`: POSIX sh のスクリプト。1 つ目の引数を名前として `Hello, <name>!` を出す。引数なしで走らせたときは `Hello, world!` を出す
- `scripts/greet.test.sh`: POSIX sh のテスト。引数ありと引数なしの 2 つの場合を確かめる

リポジトリにはまだ `scripts/` が無い。既存のシェルのテスト（`.claude/skills/plan-completion/scripts/tests/`）は bash で書かれた共通ファイルなので使わず、直さない。

## W6H

| 問い | 答え |
| --- | --- |
| Who | このリポジトリで作業する開発者とエージェント |
| What | 挨拶の 1 行を出す `scripts/greet.sh` と、その 2 つの場合を確かめる `scripts/greet.test.sh` |
| When | 手元で `sh scripts/greet.sh [name]`・`sh scripts/greet.test.sh` を走らせるとき |
| Where | リポジトリの `scripts/` の下。dev container（`mcr.microsoft.com/devcontainers/javascript-node:1-22-bookworm`）の `/bin/sh`（`dash`） |
| Why | 依頼（`gct-act`）が、POSIX sh の挨拶のスクリプトとそのテストを求めている |
| How | 素の POSIX sh と POSIX の標準のコマンド（`printf`・`dirname` 等）だけで書く。テストの枠組みは使わない |
| How much | 2 つのファイルを足すだけ。既存のファイルは変えない |

## User Stories

- US-1: 開発者として、`sh scripts/greet.sh Alice` を走らせて `Hello, Alice!` を得たい。名前を渡して挨拶の 1 行を出せるようにするため（REQ-001）
- US-2: 開発者として、`sh scripts/greet.sh` を引数なしで走らせて `Hello, world!` を得たい。名前を渡さなくても決まった挨拶が出るようにするため（REQ-002）
- US-3: 開発者として、`scripts/greet.test.sh` を走らせて、上の 2 つの場合が通るかを終了コードで知りたい。`greet.sh` を変えたときに壊れていないかを確かめるため（REQ-003）

## Technical Stories

- TS-1: 2 つのファイルは `#!/bin/sh` で始め、bash の機能（`[[ ]]`・配列・`local` 等）を使わない。`dash` で走らせても同じように動く（REQ-004）
- TS-2: 使うのは `sh` と POSIX の標準のコマンドだけにする。bats・shunit2 等のテストの枠組みを入れない（REQ-004）
- TS-3: 2 つのファイルに実行の権限を付ける。`sh scripts/greet.test.sh` でも `./scripts/greet.test.sh` でも走る（REQ-004）
- TS-4: コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）（REQ-005）
- TS-5: 共通ファイル（`.claude/rules/shared/shared-files.md` の `paths` に当たるもの）は直さない

## Behavior Requirements

### REQ-001: 名前を渡したときの挨拶

- 引数が 1 つ以上あれば、1 つ目の引数を名前として `Hello, <name>!` と改行を標準出力へ出し、終了コード 0 で終わる
- 出力は `printf 'Hello, %s!\n' "$name"` で出す。`echo` は使わない。名前が `-n` で始まる・バックスラッシュを含む等のときに、`echo` は実装ごとに出力が変わるため
- 2 つ目以降の引数は無視する
- 空の文字列を 1 つ目の引数に渡したときは、1 つ目の引数を名前にする決まりをそのまま当て、`Hello, !` を出す

### REQ-002: 引数なしのときの挨拶

- 引数の数が 0（`$# -eq 0`）のときだけ、名前を `world` にして `Hello, world!` と改行を標準出力へ出し、終了コード 0 で終わる
- `greet.sh` には失敗の道が無い。引数の数によらず 1 行を出して 0 で終わる

### REQ-003: テストのスクリプト

- `scripts/greet.test.sh` は、自分のファイルの場所（`dirname -- "$0"`）から `greet.sh` を探す。どのディレクトリから走らせても同じ結果になる
- `greet.sh` は `sh` で走らせる。`greet.sh` の実行の権限の有無に結果が左右されないようにするため
- 次の 2 つの場合を確かめる。どちらも、標準出力が期待値と一致する事と、`greet.sh` の終了コードが 0 である事を確かめる
  - `sh greet.sh Alice` の標準出力が `Hello, Alice!` である
  - `sh greet.sh` の標準出力が `Hello, world!` である
- 場合ごとに `ok` か `not ok` と、その場合の名前を 1 行で出す
- 落ちた場合は、期待値と実際の出力（と終了コード）を標準エラー出力へ出す
- `greet.sh` が見つからない・走らないときも、その場合を `not ok` として数える
- すべての場合が通れば終了コード 0、1 つでも落ちれば終了コード 1 で終わる

### REQ-004: POSIX sh と環境

- 2 つのファイルは `#!/bin/sh` で始まり、bash の機能を使わない
- `dash` で走らせても REQ-001〜REQ-003 が成り立つ
- 使う道具は `sh` と POSIX の標準のコマンドだけにする
- 2 つのファイルに実行の権限を付ける

### REQ-005: コメントの言語

- 2 つのファイルのコード中のコメントは英語で書く

### REQ-006: CI と lefthook への組み込み（範囲の外）

- `scripts/greet.test.sh` を CI や lefthook へ入れる事は、この仕事の範囲の外にする。理由は Out Of Scope に書く

## Example Mapping

| 規則 | 例（入力） | 期待する標準出力 | 期待する終了コード |
| --- | --- | --- | --- |
| REQ-001 | `sh scripts/greet.sh Alice` | `Hello, Alice!` | 0 |
| REQ-001 | `sh scripts/greet.sh Alice Bob` | `Hello, Alice!` | 0 |
| REQ-001 | `sh scripts/greet.sh -n` | `Hello, -n!` | 0 |
| REQ-001 | `sh scripts/greet.sh ''` | `Hello, !` | 0 |
| REQ-002 | `sh scripts/greet.sh` | `Hello, world!` | 0 |
| REQ-003 | `sh scripts/greet.test.sh`（`greet.sh` が正しい） | 2 つの場合の `ok` の行 | 0 |
| REQ-003 | `sh scripts/greet.test.sh`（`greet.sh` の出力が違う） | 落ちた場合の `not ok` の行（期待値と実際の出力は標準エラー出力） | 1 |
| REQ-003 | 別のディレクトリから `cd /tmp && sh "$OLDPWD/scripts/greet.test.sh"` | 2 つの場合の `ok` の行 | 0 |
| REQ-004 | `dash scripts/greet.sh Alice` | `Hello, Alice!` | 0 |

`greet.test.sh` が確かめるのは、依頼が求める 2 つの場合（`Alice` と引数なし）だけにする。2 つ目以降の引数・`-n`・空の文字列の例は、実装の決まりを示すもので、テストには足さない。

## Acceptance Criteria

| AC | 内容 | 要件 |
| --- | --- | --- |
| AC1 | `sh scripts/greet.sh Alice` が標準出力に `Hello, Alice!` と改行だけを出し、終了コード 0 で終わる | REQ-001 |
| AC2 | `sh scripts/greet.sh` が標準出力に `Hello, world!` と改行だけを出し、終了コード 0 で終わる | REQ-002 |
| AC3 | `scripts/greet.test.sh` が AC1 と AC2 の 2 つの場合を確かめ、どちらも通れば 0、どちらかが落ちれば 1 で終わる。どのディレクトリから走らせても同じ結果になる | REQ-003 |
| AC4 | 2 つのファイルは `#!/bin/sh` で始まり、bash の機能を使わず、実行の権限が付いている。`dash` で走らせても AC1〜AC3 が成り立つ | REQ-004 |
| AC5 | 2 つのファイルのコメントは英語で書かれている | REQ-005 |

### Testing Expectations

- 実装は TDD で進める。先に `scripts/greet.test.sh` を書いて落ちる事を確かめ、次に `scripts/greet.sh` を書いて通す
- 確かめのコマンド: `sh scripts/greet.test.sh`・`dash scripts/greet.test.sh`・`./scripts/greet.test.sh`、別のディレクトリからの `cd /tmp && sh "$OLDPWD/scripts/greet.test.sh"`
- AC3 の「落ちれば 1」は、`greet.sh` の出力を一時的に変えて `greet.test.sh` が 1 で終わる事を確かめる。確かめた後は元に戻す

### Coverage

| ID | Status | 扱い |
| --- | --- | --- |
| REQ-001 | covered | AC1 |
| REQ-002 | covered | AC2 |
| REQ-003 | covered | AC3 |
| REQ-004 | covered | AC4 |
| REQ-005 | covered | AC5 |
| REQ-006 | out_of_scope | Out Of Scope を参照 |

## Out Of Scope

- `scripts/greet.test.sh` を CI や lefthook へ入れる事（REQ-006）。`.claude/rules/shared/lefthook-ci-placement.md` はテストを CI の必須のチェックに入れ、まとめ役のジョブ `checks` だけを必須のチェックにすると定める。今の CI（`.github/workflows/ci.yml`）には markdownlint のジョブしか無く、`checks` の用意はこの依頼の範囲の外にある。別の仕事として mayor へ提案する
- 2 つ目以降の引数を使う事、オプション（`--help` 等）、挨拶の言葉を変える事
- テストの枠組み（bats・shunit2 等）を入れる事
- 既存の `.claude/skills/plan-completion/scripts/tests/helpers.sh` を使う・直す事

### Risks

- CI に入らないので、`greet.sh` が壊れても PR で自動では見つからない。CI への組み込みを別の仕事にする事で扱う
- `dash` と他の POSIX sh とで細かな振る舞いが違う事がある。`printf` と `$#` 等、POSIX が定める物だけを使う事で抑える

## Open Questions

- なし
