---
schema: gc.build.requirements.v1
workflow:
  id: gct-3jf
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
      hash: sha256:8329efc446cfb75f863fb9dfe378b0b855ac06d0d2186dbd262a80f0565108f3
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007]
    - path: beads/gct-c5u
      hash: bead:gct-c5u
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
      rationale: greet-script の作業と同じく、今の CI はまとめ役のジョブ`checks`が無く、テストを必須のチェックにつなぐには CI の組み直しが要るため、この依頼の範囲の外の後の作業とする。この作業で新しく増える物は無い
---

# greet-uppercase-option 要件

- 依頼: `gct-c5u`（Add -u upper-case option to scripts/greet.sh）
- 承認済みの設計: `docs/design/specs/greet-uppercase-option/design-candidate.md`（案A: 第1引数がちょうど`-u`のときだけを`-u`のオプションとして扱う）
- 土台のブランチ: `feat/greet-script`（`scripts/greet.sh`と`scripts/greet.test.sh`を足す作業）。この作業はその上に積む

## Problem Statement

`scripts/greet.sh`は第1引数の名前（無ければ`world`）に`Hello, <name>!`と挨拶するだけで、挨拶を大文字で出す手段が無い。依頼は、`-u`のオプションを足して挨拶を大文字で出せるようにし（名前の有無どちらでも）、その場合を`scripts/greet.test.sh`で確かめることを求める。どちらのファイルも POSIX sh のままにし、`-u`を付けないときの今の振る舞いは変えてはならない。

## W6H

| 問い | 答え |
| --- | --- |
| Who | このリポジトリで Gas City の PR の流れを試す開発者・エージェント |
| What | `scripts/greet.sh`に`-u`（挨拶を大文字で出す）を足し、`scripts/greet.test.sh`に`-u`の2つの場合を足す |
| When | この依頼（`gct-c5u`）の1つの PR で足す。PR は`feat/greet-script`の上に積む |
| Where | リポジトリの`scripts/greet.sh`と`scripts/greet.test.sh`。開発環境は Debian bookworm で、`/bin/sh`は dash |
| Why | 依頼が、挨拶を大文字で出す`-u`のオプションとそのテストを求めているため |
| Which | 承認済みの案A。`getopts`（案B）・どの位置の`-u`も効く形（案C）は、`-u`無しの振る舞いを変えるため選ばない |
| How | `greet.sh`の頭で`[ "${1-}" = '-u' ]`なら印を立てて`shift`する。挨拶は今と同じ`printf 'Hello, %s!\n' "${1:-world}"`で作り、印があれば`tr '[:lower:]' '[:upper:]'`に通す。`greet.test.sh`は今の`check`関数で2つの場合を足す |

## User Stories

- 開発者として、`sh scripts/greet.sh -u`を走らせて`HELLO, WORLD!`を受け取りたい。名前が無くても大文字の挨拶を出せるようにするため
- 開発者として、`sh scripts/greet.sh -u Alice`を走らせて`HELLO, ALICE!`を受け取りたい。名前を渡して大文字の挨拶を出せるようにするため
- 開発者として、`-u`を付けないときは今と同じ挨拶（`Hello, world!`・`Hello, Alice!`等）を受け取り続けたい。今の使い方が壊れないようにするため
- 開発者として、`sh scripts/greet.test.sh`を1回走らせて、`-u`の場合も含めた4つの場合の合否を行ごとに見て、終了コードで全体の合否を知りたい。道具を足さずに振る舞いを確かめるため

## Technical Stories

- 保守する人として、両方のファイルが`#!/bin/sh`で始まり POSIX sh だけで書かれていてほしい。dash・bash のどちらの sh でも同じに動くようにするため
- 保守する人として、大文字にするのに POSIX のコマンド`tr`だけを使い、新しい道具・設定を足さずに済ませたい。試し用のリポジトリに余分な依存を持ち込まないため
- 保守する人として、`-u`無しの道が今の`printf`の行そのままであることを読んで分かるようにしてほしい。`-u`無しの振る舞いが変わっていないことを確かめやすくするため
- 保守する人として、コード中のコメントが英語で書かれていてほしい（`.claude/rules/shared/code-comments.md`）

## Behavior Requirements

| ID | 要件 | Status |
| --- | --- | --- |
| REQ-001 | `scripts/greet.sh`は、引数が`-u`だけのとき、標準出力に`HELLO, WORLD!`を1行（末尾に改行1つ）で出し、終了コード0で終わる | covered |
| REQ-002 | `scripts/greet.sh`は、第1引数が`-u`で第2引数`<name>`があるとき、今の`-u`無しの挨拶`Hello, <name>!`の全体（`Hello`・名前・記号）を大文字にした1行を標準出力に出し、終了コード0で終わる。大文字にするのは`tr '[:lower:]' '[:upper:]'`で、保証するのは ASCII の`a`〜`z`を`A`〜`Z`にすることだけ。ASCII でない文字の扱いは保証しない | covered |
| REQ-003 | `-u`は第1引数がちょうど`-u`のときだけオプションとして効く。そのときは第1引数を取り除いた残りの引数に、今と同じ名前の決め方（第1引数、空文字か無ければ`world`、2つ目以降は無視）を当てる。第1引数が`-u`でないときは、後ろの位置の`-u`も含めて今と同じに扱う（`-u`を2度並べた`-u -u`は2つ目を名前とする） | covered |
| REQ-004 | 第1引数が`-u`でないとき、`scripts/greet.sh`の標準出力・終了コードは今の`greet.sh`と1バイトも変わらない。引数無し・名前・空文字・余分な引数・`-n`等の`-`で始まる名前（`-u`以外）・`\`を含む名前の扱いもそのまま残す。知らないオプション（`-x`等）は誤りにせず、今と同じに名前として扱う | covered |
| REQ-005 | `scripts/greet.test.sh`は、今の2つの場合（引数無し → `Hello, world!`、`Alice` → `Hello, Alice!`）・`check`関数・終わり方を変えずに残し、`-u` → `HELLO, WORLD!`と`-u Alice` → `HELLO, ALICE!`の2つの場合を足す。全部通れば終了コード0、どれかが落ちれば0以外で終わる。頭のコメントを、`-u`の場合も確かめることが分かる英語に直す | covered |
| REQ-006 | 両方のファイルは`#!/bin/sh`で始まり、POSIX sh だけで書く（`[[ ]]`・配列・`local`・`function`・`echo`・`$'...'`・`declare`・`typeset`・`source`等を使わない）。外のコマンドは今の`dirname`・`sh`に`tr`を足すだけ。ファイルのモードは`755`のまま。コード中のコメントは英語 | covered |
| REQ-007 | テストを CI・lefthook の必須のチェックにつなぐこと | out_of_scope |

## Example Mapping

### 規則: `-u`だけなら world に大文字で挨拶する（REQ-001）

- 例: `sh scripts/greet.sh -u` → `HELLO, WORLD!`、終了コード0
- 例: `sh scripts/greet.sh -u | od -c` → 末尾の改行が1つだけ

### 規則: `-u`と名前なら挨拶の全体を大文字にする（REQ-002）

- 例: `sh scripts/greet.sh -u Alice` → `HELLO, ALICE!`、終了コード0
- 例: `sh scripts/greet.sh -u 'Mary Ann'` → `HELLO, MARY ANN!`（空白を含む名前も1つの引数として扱う）
- 例: `sh scripts/greet.sh -u -n` → `HELLO, -N!`（`-u`の後ろの`-`で始まる名前も名前として扱う）

### 規則: `-u`は第1引数のときだけ効き、その後は今と同じ名前の決め方（REQ-003）

- 例: `sh scripts/greet.sh -u ''` → `HELLO, WORLD!`（`-u`の後の空文字は`world`）
- 例: `sh scripts/greet.sh -u Alice Bob` → `HELLO, ALICE!`（`-u`の後の2つ目以降は無視）
- 例: `sh scripts/greet.sh -u -u` → `HELLO, -U!`（2つ目の`-u`は名前）
- 例: `sh scripts/greet.sh Alice -u` → `Hello, Alice!`（第1引数でない`-u`は今と同じく無視）

### 規則: `-u`無しの振る舞いは変わらない（REQ-004）

- 例: `sh scripts/greet.sh` → `Hello, world!`
- 例: `sh scripts/greet.sh Alice` → `Hello, Alice!`
- 例: `sh scripts/greet.sh ''` → `Hello, world!`
- 例: `sh scripts/greet.sh Alice Bob` → `Hello, Alice!`
- 例: `sh scripts/greet.sh '-n'` → `Hello, -n!`
- 例: `sh scripts/greet.sh '-x'` → `Hello, -x!`（知らないオプションは誤りにしない）
- 例: `sh scripts/greet.sh 'a\nb'` → `Hello, a\nb!`
- 注: 今の`sh scripts/greet.sh -u`は`Hello, -u!`を出すが、これは`HELLO, WORLD!`に変わる。`-u`という名前に`-u`無しで挨拶する道は無くなる。依頼が`-u`をオプションとして求める以上避けられない変化で、REQ-004 の「第1引数が`-u`でないとき」の外にあたる。`--`での逃げ道は足さない

### 規則: テストの報告と終了コード（REQ-005）

- 例: `greet.sh`が正しいとき、`sh scripts/greet.test.sh` → `ok - ...`の行が4つ出て、終了コード0
- 例: 今の（`-u`を知らない）`greet.sh`に対して → `-u`の2つの場合が`not ok`になり（`expected: HELLO, WORLD!` / `actual: Hello, -u!`等）、終了コード1（TDD で最初に見る落ち方）

## Acceptance Criteria

- AC-1（REQ-001・REQ-002）: `sh scripts/greet.sh -u`が`HELLO, WORLD!`を、`sh scripts/greet.sh -u Alice`が`HELLO, ALICE!`を1行で出し、どちらも0で終わる
- AC-2（REQ-003）: `sh scripts/greet.sh -u ''`が`HELLO, WORLD!`を、`sh scripts/greet.sh -u 'Mary Ann'`が`HELLO, MARY ANN!`を、`sh scripts/greet.sh Alice -u`が`Hello, Alice!`を出す。`sh scripts/greet.sh -u | od -c`で末尾の改行が1つだけ。これらは手で確かめ、テストの場合には足さない
- AC-3（REQ-004）: `sh scripts/greet.sh`が`Hello, world!`を、`sh scripts/greet.sh Alice`が`Hello, Alice!`を出す（テストの今の2つの場合で確かめる）。`sh scripts/greet.sh ''` → `Hello, world!`、`sh scripts/greet.sh Alice Bob` → `Hello, Alice!`、`sh scripts/greet.sh '-n'` → `Hello, -n!`、`sh scripts/greet.sh 'a\nb'` → `Hello, a\nb!`を手で確かめる
- AC-4（REQ-005）: `scripts/greet.test.sh`が今の2つの場合に加えて`-u`の2つの場合（名前無し・名前有り）を確かめ、全部通れば0、どれかが落ちれば0以外で終わる。`-u`の2つの場合を足した後、`greet.sh`を変える前に、その2つが落ちることを確かめる（TDD の順）
- AC-5（REQ-005・REQ-006）: `sh scripts/greet.test.sh`と`dash scripts/greet.test.sh`の両方が、リポジトリの根から走らせて4つの場合とも通る
- AC-6（REQ-006）: `sh -n scripts/greet.sh scripts/greet.test.sh`が構文の誤り無しで通る
- AC-7（REQ-006）: 両方のファイルが`#!/bin/sh`で始まり、bash 固有の書き方を含まない。モードが`755`のままで、コード中のコメントが英語

### テストの期待

- 自動のテストは`scripts/greet.test.sh`の4つの場合（今の2つ＋`-u`・`-u Alice`）だけ。依頼が求める`-u`の2つの場合だけを足し、細部（AC-2・AC-3 の手で確かめる物）は足さない
- POSIX への合いは、bash でない sh（dash）で走らせることと`sh -n`で確かめる。`shellcheck`・`checkbashisms`は開発環境に入っていないため使わない
- 実装は TDD の順で進める: 先に`greet.test.sh`に`-u`の2つの場合を足して落ちるのを見て、それから`greet.sh`を変える

## Out Of Scope

- `-u`のほかのオプション（`-h`・`--help`・`--upper`等の長い形）を足すこと
- オプションの解析の一般化（`getopts`・`--`での打ち切り・`-uX`のようにまとめた形・名前の後ろの`-u`）
- ASCII でない文字（`é`等）を大文字にすること。`tr`はロケールにより振る舞いが変わり、Debian の GNU `tr`はマルチバイトの文字を変えないため保証しない
- 知らないオプションを誤りにすること（REQ-004 で今と同じに名前として扱う）
- テストの枠組み（bats・shunit2等）・`shellcheck`・`checkbashisms`を入れること
- テストを CI・lefthook の必須のチェックにつなぐこと（REQ-007）。greet-script の作業で範囲の外とし、後の作業として扱われているものと同じで、この作業で新しく増える物は無い

## Open Questions

- 無し。依頼文がオプションの名前・効き目・効く場合・テストに足す物・制約を決めており、残る細部（`-u`の位置・知らないオプション・`-u -u`・ASCII だけの保証・`tr`の使用）は承認済みの設計の「Decisions」で理由と共に決めてある

### リスク

- `/bin/sh`が bash の環境では bash 固有の書き方が紛れても通ってしまう。AC-5 で dash でも走らせることで抑える
- パイプの終了コードは`tr`のものになり、`printf`の失敗は`set -e`で拾えない。`printf`は通常落ちないため、この作業では手当てしない
- `tr '[:lower:]' '[:upper:]'`はロケールに頼る。ASCII の`a`〜`z`だけを保証し、テストの場合も ASCII だけにすることで、テストが環境で揺れないようにする
- テストが CI で走らないため、後の変更で`greet.sh`が壊れても PR で気付けない。REQ-007 の後の作業で解く
