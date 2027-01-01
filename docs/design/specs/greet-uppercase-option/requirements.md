---
schema: gc.build.requirements.v1
workflow:
  id: gct-sce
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
    - path: docs/design/specs/greet-uppercase-option/design-candidate.md
      hash: sha256:ecdd3b73736a4835a3527e18ac6c84e5dc95e603bf3d5f8b2d0115fe480d9d30
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007]
    - path: beads/gct-1pw
      hash: bead:gct-1pw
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
    - id: REQ-007
      status: out_of_scope
      rationale: CI の必須のチェックはまとめ役のジョブ checks を要するが、今の CI に checks は無く、その用意はこの依頼の範囲の外にある（Out Of Scope を参照）
---

# greet-uppercase-option の要件

## Problem Statement

`scripts/greet.sh`（ブランチ `feat/greet-script` の土台の仕事で足したもの）は、名前を受けて `Hello, <name>!` の 1 行を出すが、オプションを 1 つも持たない。依頼（`gct-1pw`）は次の 2 つを求める。

- `scripts/greet.sh`: `-u` のオプションを足す。`-u` を付けたときは挨拶の 1 行を大文字で出す
- `scripts/greet.test.sh`: `-u` の場合を足す

今の `greet.sh` は、引数が 0 個なら `world`、そうでなければ 1 つ目の引数を名前にして `printf 'Hello, %s!\n'` で 1 行を出し、2 つ目以降の引数は無視する。`-n` のような `-` で始まる引数も名前として扱う（`Hello, -n!`）。`-u` を付けないときのこの振る舞いは変えない。

設計の元は `docs/design/specs/greet-uppercase-option/design-candidate.md`（Approaches の A を採る）。

## W6H

| 問い | 答え |
| --- | --- |
| Who | このリポジトリで作業する開発者とエージェント |
| What | `scripts/greet.sh` の `-u` のオプション（挨拶の 1 行全体を大文字で出す）と、`scripts/greet.test.sh` の `-u` の 2 つの場合 |
| When | 手元で `sh scripts/greet.sh [-u] [name]`・`sh scripts/greet.test.sh` を走らせるとき |
| Where | リポジトリの `scripts/` の下。dev container（`mcr.microsoft.com/devcontainers/javascript-node:1-22-bookworm`）の `/bin/sh`（`dash`） |
| Why | 依頼（`gct-1pw`）が、大文字の挨拶を出す `-u` のオプションと、そのテストの場合を求めている |
| How | 1 つ目の引数がちょうど `-u` なら `shift` し、今までどおり作った 1 行を `tr '[:lower:]' '[:upper:]'` に通して出す。素の POSIX sh と POSIX の標準のコマンド（`printf`・`tr`・`dirname`）だけで書く |
| How much | 既存の 2 つのファイルを直すだけ。新しいファイルは足さない |

## User Stories

- US-1: 開発者として、`sh scripts/greet.sh -u Alice` を走らせて `HELLO, ALICE!` を得たい。名前を渡して大文字の挨拶を出せるようにするため（REQ-001）
- US-2: 開発者として、`sh scripts/greet.sh -u` を走らせて `HELLO, WORLD!` を得たい。名前を渡さなくても大文字の決まった挨拶が出るようにするため（REQ-002）
- US-3: 開発者として、`-u` を付けないときは今までどおりの挨拶を得たい。既存の使い方が壊れないようにするため（REQ-003）
- US-4: 開発者として、`scripts/greet.test.sh` を走らせて、今の 2 つの場合と `-u` の 2 つの場合が通るかを終了コードで知りたい。`greet.sh` を変えたときに壊れていないかを確かめるため（REQ-004）

## Technical Stories

- TS-1: 2 つのファイルは `#!/bin/sh` で始まるまま保ち、bash の機能（`[[ ]]`・配列・`local` 等）を使わない。`dash` で走らせても同じように動く（REQ-005）
- TS-2: 使うのは `sh` と、ベースイメージにある POSIX の標準のコマンド（`printf`・`tr`・`dirname`）だけにする。`getopts` は使わない（Approaches の B を採らない。`-n` 等の `-` で始まる名前の今の振る舞いを保つため）。テストの枠組みを入れない（REQ-005）
- TS-3: 2 つのファイルの実行の権限を保つ（REQ-005）
- TS-4: コード中のコメントは英語で書く。2 つのファイルの先頭のコメントを、`-u` の振る舞い・場合を含むように書き直す（`.claude/rules/shared/code-comments.md`）（REQ-006）
- TS-5: 共通ファイル（`.claude/rules/shared/shared-files.md` の `paths` に当たるもの）は直さない

## Behavior Requirements

### REQ-001: `-u` と名前を渡したときの大文字の挨拶

- 1 つ目の引数がちょうど `-u` で、その後ろに引数が 1 つ以上あれば、`-u` の後ろの 1 つ目の引数を名前にする
- 挨拶の 1 行は今までどおり `printf 'Hello, %s!\n' "$name"` で作り、その 1 行を `tr '[:lower:]' '[:upper:]'` に通して標準出力へ出す
- 大文字にするのは名前の部分だけでなく、`Hello` を含む行全体とする（`HELLO, ALICE!`）
- `-u` の後ろの 2 つ目以降の引数は無視する
- `-u` の後ろの名前が空の文字列のときは、その空の文字列を名前にして `HELLO, !` を出す
- 終了コード 0 で終わる

### REQ-002: `-u` だけを渡したときの大文字の挨拶

- 引数が `-u` の 1 つだけのときは、名前を `world` にして `HELLO, WORLD!` と改行を標準出力へ出し、終了コード 0 で終わる
- 「名前が無いとき」の判断は、`-u` を `shift` で除いた後の引数の数が 0 である事で行う

### REQ-003: `-u` を受ける位置と、`-u` を付けないときの振る舞い

- `-u` は、1 つ目の引数がちょうど `-u` のときだけオプションとして受ける。受けた `-u` は `shift` で除き、その 1 つだけを受ける
- 2 つ目以降の位置の `-u` は、オプションとして受けない。`-u` の後ろの 1 つ目の引数が `-u` なら、それは名前になる（`-u -u` は `HELLO, -U!`）
- 1 つ目の引数が `-u` でないときの振る舞いは今と全く同じにする
  - 引数が 0 個なら `Hello, world!`
  - そうでなければ 1 つ目の引数を名前にして `Hello, <name>!`。2 つ目以降の引数（`-u` を含む）は無視する
  - `-n` 等の `-` で始まる名前もそのまま名前として扱う（`Hello, -n!`）
  - 空の文字列の名前は `Hello, !`
- `-u` の外のオプションは足さない。`-u` でない `-` で始まる引数を、知らないオプションの誤りとして扱わない
- 名前がちょうど `-u` の人へ大文字でない挨拶をする方法は無い事を受け入れる（1 つ目の引数の `-u` はオプションとして受けるため）
- `greet.sh` には、今までどおり失敗の道が無い。`-u` の有無によらず 1 行を出して終了コード 0 で終わる。大文字にするときの終了コードはパイプの最後の `tr` のものになり、`printf` と `tr` は失敗しない前提でこれを受け入れる

### REQ-004: テストのスクリプトへの `-u` の場合の追加

- 今の `check` の関数と、今の 2 つの場合（`Alice`・引数なし）は変えない
- 次の 2 つの場合を足す。どちらも、標準出力が期待の行と改行だけである事と、`greet.sh` の終了コードが 0 である事を確かめる
  - `-u Alice` の標準出力が `HELLO, ALICE!` である
  - `-u` だけの標準出力が `HELLO, WORLD!` である
- すべての場合が通れば終了コード 0、1 つでも落ちれば終了コード 1 で終わる振る舞いは今のまま
- `greet.sh` が見つからない・走らない・出力が違うときに、その場合を `not ok` として数える振る舞いは今のまま

### REQ-005: POSIX sh と環境

- 2 つのファイルは `#!/bin/sh` で始まり、bash の機能を使わない
- `dash` で走らせても REQ-001〜REQ-004 が成り立つ
- 使う道具は `sh` と、ベースイメージにある POSIX の標準のコマンド（`printf`・`tr`・`dirname`）だけにする
- 2 つのファイルの実行の権限を保つ

### REQ-006: コメントの言語

- 2 つのファイルのコード中のコメントは英語で書く
- 2 つのファイルの先頭のコメントは、`-u` の振る舞い（`greet.sh`）と `-u` の場合を確かめる事（`greet.test.sh`）を含むように書き直す

### REQ-007: CI と lefthook への組み込み（範囲の外）

- `scripts/greet.test.sh` を CI や lefthook へ入れる事は、この仕事の範囲の外にする。理由は Out Of Scope に書く

## Example Mapping

| 規則 | 例（入力） | 期待する標準出力 | 期待する終了コード |
| --- | --- | --- | --- |
| REQ-001 | `sh scripts/greet.sh -u Alice` | `HELLO, ALICE!` | 0 |
| REQ-001 | `sh scripts/greet.sh -u Alice Bob` | `HELLO, ALICE!` | 0 |
| REQ-001 | `sh scripts/greet.sh -u ''` | `HELLO, !` | 0 |
| REQ-002 | `sh scripts/greet.sh -u` | `HELLO, WORLD!` | 0 |
| REQ-003 | `sh scripts/greet.sh -u -u` | `HELLO, -U!` | 0 |
| REQ-003 | `sh scripts/greet.sh Alice` | `Hello, Alice!` | 0 |
| REQ-003 | `sh scripts/greet.sh` | `Hello, world!` | 0 |
| REQ-003 | `sh scripts/greet.sh Alice -u` | `Hello, Alice!` | 0 |
| REQ-003 | `sh scripts/greet.sh -n` | `Hello, -n!` | 0 |
| REQ-003 | `sh scripts/greet.sh -U` | `Hello, -U!` | 0 |
| REQ-004 | `sh scripts/greet.test.sh`（`greet.sh` が正しい） | 4 つの場合の `ok` の行 | 0 |
| REQ-004 | `sh scripts/greet.test.sh`（`-u` の場合の出力が違う） | 落ちた場合の `not ok` の行（期待値と実際の出力は標準エラー出力） | 1 |
| REQ-005 | `dash scripts/greet.sh -u Alice` | `HELLO, ALICE!` | 0 |

`greet.test.sh` に足すのは、依頼が求める `-u` の 2 つの場合（`-u Alice` と `-u` だけ）だけにする。`-u Alice Bob`・`-u ''`・`-u -u`・`Alice -u`・`-n`・`-U` の例は、実装の決まりを示すもので、テストには足さず、実装の後に手で確かめる。

## Acceptance Criteria

| AC | 内容 | 要件 |
| --- | --- | --- |
| AC1 | `sh scripts/greet.sh -u Alice` が標準出力に `HELLO, ALICE!` と改行だけを出し、終了コード 0 で終わる | REQ-001 |
| AC2 | `sh scripts/greet.sh -u` が標準出力に `HELLO, WORLD!` と改行だけを出し、終了コード 0 で終わる | REQ-002 |
| AC3 | `-u` を付けないときの振る舞いが変わらない。`sh scripts/greet.sh Alice` は `Hello, Alice!`、`sh scripts/greet.sh` は `Hello, world!`、`sh scripts/greet.sh Alice -u` は `Hello, Alice!`、`sh scripts/greet.sh -n` は `Hello, -n!` を出し、どれも終了コード 0 で終わる。`sh scripts/greet.sh -u -u` は `HELLO, -U!` を出す | REQ-003 |
| AC4 | `scripts/greet.test.sh` が今の 2 つの場合と AC1・AC2 の 2 つの場合を確かめ、すべて通れば 0、1 つでも落ちれば 1 で終わる | REQ-004 |
| AC5 | 2 つのファイルは `#!/bin/sh` で始まり、bash の機能を使わず、実行の権限を保つ。`dash` で走らせても AC1〜AC4 が成り立つ | REQ-005 |
| AC6 | 2 つのファイルのコード中のコメントは英語で書かれ、先頭のコメントが `-u` の振る舞い・場合を含む | REQ-006 |

### Testing Expectations

- 実装は TDD で進める。先に `scripts/greet.test.sh` に `-u` の 2 つの場合を足し、`-u` の場合が落ちる事（今の `greet.sh` は `-u` を名前として `Hello, -u!` を出す）を確かめ、次に `scripts/greet.sh` を直して通す
- 確かめのコマンド: `sh scripts/greet.test.sh`・`dash scripts/greet.test.sh`・`./scripts/greet.test.sh`、別のディレクトリからの `cd /tmp && sh "$OLDPWD/scripts/greet.test.sh"`
- Example Mapping のうちテストに入れない例（`-u Alice Bob`・`-u ''`・`-u -u`・`Alice -u`・`-n`・`-U`）は、実装の後に `sh scripts/greet.sh ...` で手で確かめる
- AC4 の「落ちれば 1」は、`greet.sh` の出力を一時的に変えて `greet.test.sh` が 1 で終わる事を確かめる。確かめた後は元に戻す
- 実行の権限は `test -x scripts/greet.sh && test -x scripts/greet.test.sh` で確かめる

### Coverage

| ID | Status | 扱い |
| --- | --- | --- |
| REQ-001 | covered | AC1 |
| REQ-002 | covered | AC2 |
| REQ-003 | covered | AC3 |
| REQ-004 | covered | AC4 |
| REQ-005 | covered | AC5 |
| REQ-006 | covered | AC6 |
| REQ-007 | out_of_scope | Out Of Scope を参照 |

## Out Of Scope

- `scripts/greet.test.sh` を CI や lefthook へ入れる事（REQ-007）。`.claude/rules/shared/lefthook-ci-placement.md` はテストを CI の必須のチェックに入れ、まとめ役のジョブ `checks` だけを必須のチェックにすると定める。今の CI には markdownlint のジョブしか無く、`checks` の用意はこの依頼の範囲の外にある（土台の仕事の要件 `docs/design/specs/greet-script/requirements.md` の REQ-006 と同じ扱い）
- `-u` の外のオプション（`--help`・長い形の `--upper`・`--` での区切り等）を足す事
- 知らないオプションを誤りとして扱う事（使い方の表示・0 でない終了コード）
- 2 つ目以降の位置の `-u` を受ける事
- ASCII の外の文字（`é` 等）を確実に大文字にする事。`tr` とロケールに任せる
- テストの枠組み（bats・shunit2 等）を入れる事

### Risks

- CI に入らないので、`greet.sh` が壊れても PR で自動では見つからない。CI への組み込みを範囲の外とする事で、土台の仕事と同じく扱う
- 名前がちょうど `-u` の人へ大文字でない挨拶をする方法が無い。依頼は `-u` を名前として渡す事を求めておらず、`--` での区切りを足さない事でこれを受け入れる
- 大文字にするときの終了コードはパイプの最後の `tr` のものになり、`printf` が失敗しても見えない。`printf` は標準出力へ 1 行を書くだけで失敗しない前提で受け入れる
- ASCII の外の文字の大文字の扱いは `tr` の実装とロケールで変わる。範囲の外とし、テストは ASCII の名前だけで確かめる

## Open Questions

- なし
