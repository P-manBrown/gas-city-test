---
schema: gc.build.requirements.v1
workflow:
  id: gct-y4y
  formula: superpowers-build
methodology:
  pack: superpowers
  name: superpowers-brainstorming
producer:
  formula: superpowers-brainstorming
  stage: write-requirements-spec
  attempt: 2
status: approved
trace:
  upstream:
    - path: docs/design/specs/greet-script/design-candidate.md
      hash: sha256:2b2b022029ec7816cb7945d9ec7f8547281a38c7efc8c425416a91445018665f
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: beads/gct-5e9
      hash: bead:gct-5e9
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
      status: covered
    - id: REQ-008
      status: out_of_scope
      rationale: 今の CI はまとめ役のジョブ`checks`が無く、テストを必須のチェックにつなぐには CI の組み直しが要るため、この依頼の範囲の外の後の作業とする
---

# greet-script 要件

- 依頼: `gct-5e9`（Add scripts/greet.sh greeting script with POSIX sh test）
- 承認済みの設計: `docs/design/specs/greet-script/design-candidate.md`（案A: 素の sh のテストスクリプト）

## Problem Statement

このリポジトリには`scripts/`が無く、名前を受けて挨拶を出す小さなスクリプトも、それを確かめるテストも無い。依頼は、第1引数の名前に挨拶する POSIX sh のスクリプト`scripts/greet.sh`と、その振る舞いを確かめる POSIX sh のテスト`scripts/greet.test.sh`を足すことを求める。どちらも bash 固有の書き方を使わず、Debian の`/bin/sh`（dash）でそのまま動かなければならない。

## W6H

| 問い | 答え |
| --- | --- |
| Who | このリポジトリで Gas City の PR の流れを試す開発者・エージェント |
| What | `scripts/greet.sh`（挨拶を出す）と`scripts/greet.test.sh`（その2つの場合を確かめる）を足す |
| When | この依頼（`gct-5e9`）の1つの PR で足す |
| Where | リポジトリの`scripts/`の下。開発環境は Debian bookworm で、`/bin/sh`は dash |
| Why | 依頼が、POSIX sh の挨拶スクリプトとそのテストを求めているため |
| Which | 承認済みの案A。テストの枠組み・CI へのつなぎは選ばない |
| How | `greet.sh`は`set -eu`の下で`printf 'Hello, %s!\n' "${1:-world}"`を出す。`greet.test.sh`は同じディレクトリの`greet.sh`を`sh`で呼び、出力を期待値と文字列で比べ、落ちた数で終了コードを決める |

## User Stories

- 開発者として、`sh scripts/greet.sh Alice`を走らせて`Hello, Alice!`を受け取りたい。名前を渡して挨拶を出せるようにするため
- 開発者として、`sh scripts/greet.sh`を引数無しで走らせて`Hello, world!`を受け取りたい。名前が無くても決まった挨拶が出るようにするため
- 開発者として、`sh scripts/greet.test.sh`を1回走らせて、両方の場合の合否を行ごとに見て、終了コードで全体の合否を知りたい。スクリプトの振る舞いが壊れていないことを道具を足さずに確かめるため

## Technical Stories

- 保守する人として、両方のファイルが`#!/bin/sh`で始まり POSIX sh だけで書かれていてほしい。dash・bash のどちらの sh でも同じに動くようにするため
- 保守する人として、テストが`greet.sh`を`sh`で呼び、自分の置き場所を`dirname -- "$0"`で求めてほしい。実行の権限が落ちた checkout でも、どのディレクトリから走らせても動くようにするため
- 保守する人として、新しい道具（bats・shunit2・shellcheck 等）や設定を足さずに済ませたい。試し用のリポジトリに余分な依存を持ち込まないため
- 保守する人として、コード中のコメントが英語で書かれていてほしい（`.claude/rules/shared/code-comments.md`）

## Behavior Requirements

| ID | 要件 | Status |
| --- | --- | --- |
| REQ-001 | `scripts/greet.sh`は、引数が無いとき、標準出力に`Hello, world!`を1行（末尾に改行1つ）で出し、終了コード0で終わる | covered |
| REQ-002 | `scripts/greet.sh`は、第1引数`<name>`があるとき、標準出力に`Hello, <name>!`を1行で出し、終了コード0で終わる。出力には`echo`でなく`printf`を使い、名前の中の`\`や先頭の`-`をそのまま出す | covered |
| REQ-003 | `scripts/greet.sh`は、第1引数が空文字のとき`Hello, world!`を出す。2つ目以降の引数は無視する | covered |
| REQ-004 | `scripts/greet.test.sh`は、引数無し → `Hello, world!`と、引数`Alice` → `Hello, Alice!`の2つの場合を確かめる。場合ごとに、一致すれば`ok - <name>`を、違えば`not ok - <name>`と期待値・実際の値を標準出力に出す | covered |
| REQ-005 | `scripts/greet.test.sh`は、全部の場合が通れば終了コード0で、どれかが落ちれば`exit 1`で終わる。`set -eu`を置き、`greet.sh`が見つからない・0以外で終わるときも0以外で終わる | covered |
| REQ-006 | `scripts/greet.test.sh`は、自分の置き場所を`dirname -- "$0"`で求め、同じディレクトリの`greet.sh`を`sh`で呼ぶ。実行の権限・走らせるディレクトリに頼らない | covered |
| REQ-007 | 両方のファイルは`#!/bin/sh`で始まり、POSIX sh だけで書く（`[[ ]]`・配列・`local`・`function`・`echo -e`・`$'...'`等を使わない）。使うのは sh の組み込みと`dirname`、テストが`greet.sh`を呼ぶための`sh`だけ（REQ-006）。ファイルのモードは`755`。コード中のコメントは英語 | covered |
| REQ-008 | テストを CI・lefthook の必須のチェックにつなぐこと | out_of_scope |

## Example Mapping

### 規則: 引数が無いときは world に挨拶する（REQ-001）

- 例: `sh scripts/greet.sh` → `Hello, world!`、終了コード0

### 規則: 第1引数の名前に挨拶する（REQ-002）

- 例: `sh scripts/greet.sh Alice` → `Hello, Alice!`、終了コード0
- 例: `sh scripts/greet.sh 'Mary Ann'` → `Hello, Mary Ann!`（空白を含む名前も1つの引数として扱う）
- 例: `sh scripts/greet.sh '-n'` → `Hello, -n!`（`printf`の書式の外に置くため、名前は解釈されない）

### 規則: 空文字・余分な引数（REQ-003）

- 例: `sh scripts/greet.sh ''` → `Hello, world!`
- 例: `sh scripts/greet.sh Alice Bob` → `Hello, Alice!`

### 規則: テストの報告と終了コード（REQ-004・REQ-005）

- 例: `greet.sh`が正しいとき、`sh scripts/greet.test.sh` → `ok - ...`の行が2つ出て、終了コード0
- 例: `greet.sh`が無いとき → 0以外で終わる（TDD で最初に見る落ち方）
- 例: `greet.sh`が`Hi, world!`を出すように壊れたとき → `not ok - ...`の行と期待値・実際の値が出て、終了コード1

### 規則: どこからでも、権限が無くても動く（REQ-006）

- 例: リポジトリの根から`sh scripts/greet.test.sh` → 通る
- 例: `scripts/`の中から`sh greet.test.sh` → 通る
- 例: `greet.sh`の実行の権限が落ちていても → 通る（`sh`で呼ぶため）

## Acceptance Criteria

- AC-1（REQ-001・REQ-002）: `sh scripts/greet.sh`が`Hello, world!`を、`sh scripts/greet.sh Alice`が`Hello, Alice!`を1行で出し、どちらも0で終わる
- AC-2（REQ-003）: `sh scripts/greet.sh ''`が`Hello, world!`を出す。これは手で確かめ、テストの場合には足さない（依頼は2つの場合を求めるだけ）
- AC-3（REQ-004・REQ-005）: `scripts/greet.test.sh`が2つの場合を確かめ、全部通れば0、どれかが落ちれば0以外で終わる。`greet.sh`が無い状態で落ちることを、`greet.sh`を書く前に確かめる（TDD の順）
- AC-4（REQ-006・REQ-007）: `sh scripts/greet.test.sh`と`dash scripts/greet.test.sh`の両方が、リポジトリの根から走らせて通る
- AC-5（REQ-007）: `sh -n scripts/greet.sh scripts/greet.test.sh`が構文の誤り無しで通る
- AC-6（REQ-007）: 両方のファイルが`#!/bin/sh`で始まり、bash固有の書き方を含まない。モードが`755`で、コード中のコメントが英語

### テストの期待

- 自動のテストは`scripts/greet.test.sh`の2つの場合（引数無し・`Alice`）だけ
- POSIX への合いは、bash でない sh（dash）で走らせることと`sh -n`で確かめる。`shellcheck`・`checkbashisms`は開発環境に入っていないため使わない
- 実装は TDD の順で進める: 先に`greet.test.sh`を書いて落ちるのを見て、それから`greet.sh`を書く

## Out Of Scope

- 2つ目以降の引数を使うこと（無視する）
- オプション（`-h`等）・多言語・名前の検証
- テストの枠組み（bats・shunit2等）を入れること
- `shellcheck`・`checkbashisms`を入れること
- テストを CI・lefthook の必須のチェックにつなぐこと（REQ-008）。今の CI（`.github/workflows/ci.yml`）は markdownlint だけを走らせ、まとめ役のジョブ`checks`が無い。`.claude/rules/shared/lefthook-ci-placement.md`に従ってつなぐには CI の組み直しが要るため、この依頼の範囲の外の後の作業とする

## Open Questions

- 無し。依頼文が出力の形・ファイルの道・テストの場合・POSIX sh の制約を決めており、残る細部（空文字・余分な引数・テストの報告の形）は承認済みの設計の「Decisions」で理由と共に決めてある

### リスク

- `/bin/sh`が bash の環境では bash 固有の書き方が紛れても通ってしまう。AC-4 で dash でも走らせることで抑える
- テストが CI で走らないため、後の変更で`greet.sh`が壊れても PR で気付けない。REQ-008 の後の作業で解く
