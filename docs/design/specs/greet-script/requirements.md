---
schema: gc.build.requirements.v1
workflow:
  id: gct-1bk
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
    - path: docs/design/specs/greet-script/design.md
      hash: sha256:a1dd0989d1d6726f7538ba5bb0e36c02e887418c16fe5be458d4322c5743d026
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005]
    - path: beads/gct-m5s
      hash: bead:gct-m5s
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

# 要件: greet-script

- 依頼: bead `gct-m5s`「Add scripts/greet.sh greeting script with POSIX sh test」
- 承認済みの設計: `docs/design/specs/greet-script/design.md`
- ワークフローの根: `gct-1bk`（superpowers-build）

## Problem Statement

リポジトリには挨拶の文を出すスクリプトがなく、`scripts/` のディレクトリもまだない。依頼は、POSIX sh のスクリプト `scripts/greet.sh` を足し、第 1 引数があれば `Hello, <name>!` を、引数がなければ `Hello, world!` を標準出力へ出すことを求める。あわせて、この 2 つの場合を確かめる POSIX sh のテスト `scripts/greet.test.sh` を足すことを求める。2 つのファイルとも bash 固有の書き方（bashism）を使ってはならない。

## W6H

| 問い | 答え |
| --- | --- |
| Who（誰が使うか） | リポジトリの開発者と、テストを走らせるエージェント |
| What（何を作るか） | 挨拶のスクリプト `scripts/greet.sh` と、そのテスト `scripts/greet.test.sh` |
| When（いつ使うか） | 挨拶の文が要るとき。テストは `greet.sh` を変えたときに走らせる |
| Where（どこに置くか） | リポジトリの根の下の `scripts/`（新しく作る） |
| Why（なぜ要るか） | 依頼（bead `gct-m5s`）が求めるため |
| How（どう作るか） | `$#` で引数の有無を見て、`printf 'Hello, %s!\n'` で出す（設計の案 A）。テストを先に書く（TDD） |
| How much（どれだけ作るか） | 2 つのファイル。確かめる場合は引数あり・引数なしの 2 つ |

## User Stories

- 開発者として、`scripts/greet.sh Alice` を走らせて `Hello, Alice!` を得たい。名前を指して挨拶の文を作れるようにするため
- 開発者として、`scripts/greet.sh` を引数なしで走らせて `Hello, world!` を得たい。名前がなくても決まった挨拶の文が出るようにするため
- 開発者として、`sh scripts/greet.test.sh` を走らせて、2 つの場合が正しく動くかを `ok`／`FAIL` の行と終了コードで知りたい

## Technical Stories

- 保守する者として、2 つのファイルを POSIX sh だけで書きたい。`/bin/sh` が `dash` である環境（Debian 12 を基にした開発環境）でも、他の POSIX sh でも動かせるようにするため
- 保守する者として、テストが自分の置き場所から `greet.sh` を探して `sh` で動かしてほしい。どのディレクトリから走らせても、`greet.sh` に実行の権限があってもなくても、同じ結果になるようにするため
- 保守する者として、テストの出力の形を既存のシェルのテスト（`.claude/skills/plan-completion/scripts/tests/`）の形（`ok`・`FAIL` の行、失敗があれば 0 以外で終わる）に合わせたい
- 保守する者として、環境に入っていない道具（`shellcheck`・`checkbashisms`）を前提にしない確かめ方にしたい

## Behavior Requirements

| ID | 要件 |
| --- | --- |
| REQ-001 | `scripts/greet.sh` は、引数が 1 つ以上ある（`$#` が 1 以上の）とき、第 1 引数を `<name>` として `Hello, <name>!` の 1 行を `printf 'Hello, %s!\n'` で標準出力へ出し、終了コード 0 で終わる。2 つ目以降の引数は無視する。空文字の引数も「引数あり」として扱う |
| REQ-002 | `scripts/greet.sh` は、引数がない（`$#` が 0 の）とき、`Hello, world!` の 1 行を標準出力へ出し、終了コード 0 で終わる |
| REQ-003 | `scripts/greet.test.sh` は、自分の置き場所を `CDPATH= cd -- "$(dirname -- "$0")" && pwd` で求め、同じディレクトリの `greet.sh` を `sh "$dir/greet.sh"` で動かす。確かめの関数 `check <name> <expected> <actual>` で、引数 `Alice` のときの `Hello, Alice!` と、引数なしのときの `Hello, world!` の 2 つの場合を確かめる。合えば `ok   <name>` を、違えば `FAIL <name>` と期待値・実際の値を出す。失敗が 1 つでもあれば終了コード 1 で、なければ 0 で終わる |
| REQ-004 | 2 つのファイルとも 1 行目が `#!/bin/sh` で、実行の権限（`chmod +x`）を持つ。POSIX sh だけで書き、`[[ ]]`、配列、`local`、`$'...'`、`function` キーワード、`echo -e` 等の bashism を含まない。`sh`（dash）でも `dash` でも同じように動く |
| REQ-005 | 2 つのファイルのコメントは英語で書く。`scripts/greet.sh` の先頭には、使い方と出力を英語のコメントで書く |

## Example Mapping

### 規則: 引数があれば第 1 引数で挨拶する（REQ-001）

- 例: `scripts/greet.sh Alice` → 標準出力 `Hello, Alice!`、終了コード 0
- 例: `scripts/greet.sh Alice Bob` → 標準出力 `Hello, Alice!`（2 つ目の引数は無視する）、終了コード 0
- 例: `scripts/greet.sh ''` → 標準出力 `Hello, !`、終了コード 0。依頼の「引数がないとき」を字義どおりに読み、空文字の引数は「引数あり」とする。この振る舞いは設計で決めたものだが、テストの対象には含めない（Out Of Scope を見よ）
- 例: `scripts/greet.sh '-n'` → 標準出力 `Hello, -n!`。`echo` ではなく `printf` を使うので、名前の中身で出力が変わらない

### 規則: 引数がなければ world で挨拶する（REQ-002）

- 例: `scripts/greet.sh` → 標準出力 `Hello, world!`、終了コード 0

### 規則: テストは 2 つの場合を確かめ、結果を終了コードで返す（REQ-003）

- 例: `greet.sh` が正しいとき、`sh scripts/greet.test.sh` → `ok` の行が 2 つ、終了コード 0
- 例: `greet.sh` の出力が違うとき（例えば `Hi, Alice!` を出すとき）→ その場合について `FAIL` の行と期待値・実際の値を出し、終了コード 1
- 例: `greet.sh` がまだないとき（TDD で先にテストを書いた状態）→ `FAIL` の行を出し、終了コード 1
- 例: リポジトリの根以外のディレクトリから `sh /path/to/scripts/greet.test.sh` を走らせても、同じ結果になる

### 規則: POSIX sh だけで書く（REQ-004）

- 例: `sh scripts/greet.test.sh`（`/bin/sh` は dash）と `dash scripts/greet.test.sh` が同じ結果になる
- 例: 2 つのファイルを Constraints の bashism の一覧に照らして読み、どれも含まない

### 規則: コメントは英語で書く（REQ-005）

- 例: `scripts/greet.sh` の先頭のコメントが、英語で使い方（`greet.sh [name]`）と出力（`Hello, <name>!` か `Hello, world!`）を述べる

### 問い

- なし。人の答えが要る問いは残っていない

## Acceptance Criteria

| ID | Status | 受け入れの基準 |
| --- | --- | --- |
| REQ-001 | covered | `scripts/greet.sh Alice` が `Hello, Alice!` を出し、0 で終わる |
| REQ-002 | covered | `scripts/greet.sh`（引数なし）が `Hello, world!` を出し、0 で終わる |
| REQ-003 | covered | `sh scripts/greet.test.sh` が 2 件の `ok` を出し、0 で終わる。`greet.sh` の出力が違えば `FAIL` を出し、0 以外で終わる |
| REQ-004 | covered | 2 つのファイルとも `#!/bin/sh` で始まり、実行の権限を持ち、bashism を含まず、`sh`（dash）と `dash` で同じ結果になる |
| REQ-005 | covered | 2 つのファイルのコメントが英語で書かれている |

### テストの期待

- TDD で進める。`scripts/greet.test.sh` を先に書き、`greet.sh` がない状態で `FAIL` を出して 0 以外で終わることを見てから、`scripts/greet.sh` を書く
- `sh scripts/greet.test.sh` と `dash scripts/greet.test.sh` で、2 件とも `ok` になり、終了コードが 0 になることを確かめる
- `shellcheck`・`checkbashisms` は環境にないので使わない。bashism がないことは、REQ-004 の一覧に照らして読んで確かめる

### 制約

- POSIX sh だけで書く
- 環境に明示的に入れてある道具（`sh`、coreutils 等）だけを使う
- `.claude/rules/shared/scripts-authoring.md` は「基本は bash」と定めるが、その `paths` は `.claude/` と lefthook の下に限られ、`scripts/` には当たらない。依頼が POSIX sh を求めるので、それに従う

### リスク

- 将来、別の者が `greet.sh` を `${1:-world}` に書き換えると、空文字の引数の振る舞いが `Hello, world!` に変わる。今回のテストは空文字の場合を確かめないので、この変化を捕まえない。依頼が求めるのは 2 つの場合だけなので、受け入れる
- CI（`.github/workflows/ci.yml`）は Markdown の lint だけを走らせ、lefthook もない。`scripts/greet.test.sh` は手で走らせない限り走らず、後の変更で壊れても自動では気づけない

## Out Of Scope

- CI やフックにテストを組み込むこと
- 2 つ目以降の引数の利用、オプション（`--help` 等）、挨拶の文言の切り替え
- 空文字の引数や余分な引数の場合のテスト（振る舞いは REQ-001 で決めるが、確かめるのは依頼が求める 2 つの場合だけ）
- `shellcheck`・`checkbashisms` 等、環境にない道具を入れること

## Open Questions

- なし。依頼（bead `gct-m5s`）がファイルの道・出力の文言・2 つの場合・POSIX sh という条件を決めており、依頼にない細部（空文字の引数、余分な引数、`echo` と `printf` の別）は承認済みの設計 `docs/design/specs/greet-script/design.md` で決めてある
