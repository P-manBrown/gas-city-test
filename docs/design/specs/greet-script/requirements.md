---
schema: gc.build.requirements.v1
workflow:
  id: gct-wzk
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
    - path: docs/design/specs/greet-script/brainstorming/design-candidate.md
      hash: sha256:b867a9c35f2564306139c5d35d00970621d146bfb39dd463819707b4f3b2212c
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009]
    - path: docs/design/specs/greet-script/brainstorming/approval-summary.md
      hash: sha256:ee2c303ea6c2f551c45df99207bbb08e347095ecbbacbc60a30c741a79c4c02b
    - path: beads/gct-d2k
      hash: bead:gct-d2k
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
      status: covered
    - id: REQ-009
      status: covered
---

# 要件: greet-script

- ワークフローの根: `gct-wzk`（superpowers-build）
- 対象: `gct-d2k`（Add scripts/greet.sh greeting script with POSIX sh test）
- 承認済みの設計: `docs/design/specs/greet-script/brainstorming/design-candidate.md`（承認の記録は`approval-summary.md`、承認レーン`gct-di4`、autonomous）
- 書いたレーン: `gct-kst`（write-requirements-spec、attempt 1 / iteration 1）
- 設計の文書の写し: 置かない。この文書と設計候補が、すでにリポジトリの`docs/design/specs/greet-script/`の下にあるため、`docs/superpowers/specs/`へは写さない

## Problem Statement

リポジトリには、名前を受け取って挨拶の文を出すスクリプトが無い。`gct-d2k`は、POSIX sh のスクリプト`scripts/greet.sh`と、その挙動を確かめる POSIX sh のテスト`scripts/greet.test.sh`を求めている。

- `scripts/greet.sh`は、第 1 引数を名前として`Hello, <name>!`を出す。引数が無いときは`Hello, world!`を出す
- `scripts/greet.test.sh`は、上の 2 つの場合を確かめる

後続の`gct-57h`は、このスクリプトに`-u`（大文字にする）オプションを足す。そのため、この作業では、オプションや場合を後から足しやすい形を保つ。

## W6H

| 問い | 答え |
| --- | --- |
| Who（誰が使う） | リポジトリで作業する開発者とエージェント。後続の`gct-57h`の実装者 |
| What（何を作る） | `scripts/greet.sh`（挨拶のスクリプト）と`scripts/greet.test.sh`（そのテスト） |
| When（いつ使う） | 挨拶の文が要るとき。テストは、変更の後に手で走らせる |
| Where（どこに置く） | リポジトリの`scripts/`のディレクトリ（まだ無いので新しく作る） |
| Why（なぜ） | `gct-d2k`の要求を満たし、`gct-57h`の土台を作るため |
| How（どう作る） | POSIX sh だけで書く。出力は`printf`で行う。テストは`greet.sh`を`sh`で子のプロセスとして走らせ、出力を期待値と比べる |
| How much（どこまで） | 2 つの場合（引数なし、名前あり）だけを実装・テストする。オプション、引数の検証、CI の変更はしない |

## User Stories

- 開発者として、`sh scripts/greet.sh`を走らせて`Hello, world!`を得たい。名前を渡さなくても挨拶が出るように
- 開発者として、`sh scripts/greet.sh Alice`を走らせて`Hello, Alice!`を得たい。渡した名前で挨拶が出るように
- 開発者として、`sh scripts/greet.test.sh`を走らせ、その終了コードで挨拶のスクリプトが正しく動くかを知りたい。変更の後に壊れていないことを確かめられるように

## Technical Stories

- 後続の`gct-57h`の実装者として、`greet.test.sh`の`check`の呼び出しを 1 行足すだけで、新しい場合を確かめたい。`-u`の場合を足す変更が小さくて済むように
- 保守する人として、2 つのスクリプトが POSIX sh と coreutils だけで動いてほしい。開発環境（Debian bookworm、`/bin/sh`は dash）に何も足さずに走らせられるように
- 保守する人として、テストがどのディレクトリから走らせても、実行の権限が落ちた checkout でも動いてほしい。走らせ方で結果が変わらないように

## Behavior Requirements

| ID | 要件 |
| --- | --- |
| REQ-001 | `scripts/greet.sh`を置く。先頭の行は`#!/bin/sh`で、実行の権限（`chmod +x`）を付ける |
| REQ-002 | `scripts/greet.sh`は、引数が無い（`$#`が 0）とき、`Hello, world!`と改行を標準出力に出し、終了コード 0 で終わる |
| REQ-003 | `scripts/greet.sh`は、引数が 1 つ以上あるとき、`$1`を名前として`Hello, <name>!`と改行を標準出力に出し、終了コード 0 で終わる。2 つ目より後の引数は無視する |
| REQ-004 | `scripts/greet.sh`は、出力を`printf 'Hello, %s!\n' "$name"`の形で行い、名前を加工しない。名前が`-n`で始まる場合やバックスラッシュを含む場合も、そのまま出す。空の文字列の引数は引数として扱い、`Hello, !`を出す。`set -eu`を付ける |
| REQ-005 | `scripts/greet.test.sh`を置く。先頭の行は`#!/bin/sh`で、実行の権限を付ける。自分の置き場所から`greet.sh`の絶対パスを求め（`CDPATH= cd -- "$(dirname -- "$0")" && pwd`の形）、`sh "$dir/greet.sh" ...`で呼ぶ。そのため、どのディレクトリから走らせても、`greet.sh`に実行の権限が無くても動く |
| REQ-006 | `scripts/greet.test.sh`は、「説明・期待値・引数」を受け取る関数（`check`）で、引数なし（期待値`Hello, world!`）と名前`Alice`（期待値`Hello, Alice!`）の 2 件を確かめる。場合ごとに`PASS: <説明>`または`FAIL: <説明>`を出し、FAIL のときは期待値と実際の値も出す。`greet.sh`が 0 以外で終わった場合も FAIL として数える。失敗が 1 件でもあれば終了コード 1、全件が通れば終了コード 0 で終わる |
| REQ-007 | 2 つのスクリプトは POSIX sh で書く。bash 固有の書き方（`[[ ]]`、配列、`local`、`$'...'`等）を使わない。テストの道具（bats、shunit2 等）を入れない。`dash`で走らせても REQ-002 から REQ-006 が成り立つ |
| REQ-008 | 2 つのスクリプトの中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`） |
| REQ-009 | 追加・変更した Markdown は markdownlint-cli2（`.markdownlint-cli2.jsonc`）を通る |

## Example Mapping

### 規則: 引数が無ければ world に挨拶する（REQ-002）

| 例 | コマンド | 標準出力 | 終了コード |
| --- | --- | --- | --- |
| 引数なし | `sh scripts/greet.sh` | `Hello, world!` | 0 |

### 規則: 第 1 引数の名前に挨拶する（REQ-003、REQ-004）

| 例 | コマンド | 標準出力 | 終了コード |
| --- | --- | --- | --- |
| 名前あり | `sh scripts/greet.sh Alice` | `Hello, Alice!` | 0 |
| 余分な引数 | `sh scripts/greet.sh Alice Bob` | `Hello, Alice!` | 0 |
| 空白を含む名前 | `sh scripts/greet.sh 'Mary Ann'` | `Hello, Mary Ann!` | 0 |
| `-n`で始まる名前 | `sh scripts/greet.sh -n` | `Hello, -n!` | 0 |
| バックスラッシュを含む名前 | `sh scripts/greet.sh 'a\tb'` | `Hello, a\tb!`（`\t`は 2 文字のまま） | 0 |
| 空の文字列 | `sh scripts/greet.sh ''` | `Hello, !` | 0 |

テストの対象は「引数なし」と「名前あり」の 2 件だけとする（REQ-006）。ほかの例は挙動の決め事で、テストには足さない。

### 規則: テストは結果を終了コードで伝える（REQ-005、REQ-006）

| 例 | 状況 | 出力 | 終了コード |
| --- | --- | --- | --- |
| 全件が通る | `sh scripts/greet.test.sh`（リポジトリの根から） | `PASS:`の行が 2 つ | 0 |
| 別の場所から走らせる | `cd /tmp && sh /path/to/scripts/greet.test.sh` | `PASS:`の行が 2 つ | 0 |
| 出力が違う | `greet.sh`の文言をわざと変える | `FAIL:`の行と、期待値・実際の値 | 1 |
| `greet.sh`が失敗する | `greet.sh`が 0 以外で終わる | `FAIL:`の行 | 1 |

## Acceptance Criteria

| ID | 基準 | 確かめ方 |
| --- | --- | --- |
| REQ-001 | `scripts/greet.sh`があり、`#!/bin/sh`で始まり、実行の権限がある | `head -n 1 scripts/greet.sh`が`#!/bin/sh`。`test -x scripts/greet.sh`が成り立つ |
| REQ-002 | `sh scripts/greet.sh`が`Hello, world!`を出し、終了コード 0 | コマンドを走らせて出力と`$?`を見る。`greet.test.sh`の「引数なし」が PASS |
| REQ-003 | `sh scripts/greet.sh Alice`が`Hello, Alice!`を出し、終了コード 0。`sh scripts/greet.sh Alice Bob`も`Hello, Alice!`を出す | コマンドを走らせて出力と`$?`を見る。`greet.test.sh`の「名前あり」が PASS |
| REQ-004 | 出力が`printf`で行われ、`sh scripts/greet.sh -n`が`Hello, -n!`を、`sh scripts/greet.sh ''`が`Hello, !`を出す。`set -eu`がある | スクリプトを読む。上の 2 つのコマンドを手で走らせる |
| REQ-005 | `scripts/greet.test.sh`があり、`#!/bin/sh`で始まり、実行の権限がある。別のディレクトリから走らせても、`greet.sh`の実行の権限を外しても、結果が変わらない | `head -n 1`と`test -x`。`/tmp`から絶対パスで走らせる。`chmod -x scripts/greet.sh`の後に走らせ、権限を戻す |
| REQ-006 | `sh scripts/greet.test.sh`が 2 件を確かめ、全件が通れば終了コード 0。`greet.sh`の文言をわざと変えると FAIL を出して終了コード 1 | テストを走らせる。実装の時に一度、文言を変えて FAIL と終了コード 1 を確かめ、変更を戻す |
| REQ-007 | `dash scripts/greet.test.sh`が終了コード 0 で終わる。bash 固有の書き方とテストの道具が無い | `dash`で走らせる。スクリプトを読む |
| REQ-008 | 2 つのスクリプトの中のコメントが英語 | スクリプトを読む |
| REQ-009 | 追加・変更した Markdown が markdownlint-cli2 を通る | `npx markdownlint-cli2 <変えたファイル>`が終了コード 0 |

### Coverage

| ID | Status |
| --- | --- |
| REQ-001 | covered |
| REQ-002 | covered |
| REQ-003 | covered |
| REQ-004 | covered |
| REQ-005 | covered |
| REQ-006 | covered |
| REQ-007 | covered |
| REQ-008 | covered |
| REQ-009 | covered |

### テストの期待

- 自動のテストは`scripts/greet.test.sh`の 2 件（引数なし、名前あり）とする。`sh`と`dash`の両方で終了コード 0 になること
- テストが失敗を見つけられることを、実装の時に一度確かめる（文言をわざと変えて FAIL と終了コード 1 を見て、戻す）。TDD で進めるなら、`greet.sh`を書く前にテストを走らせて失敗を見ることでこれに代えてよい
- REQ-004 の`-n`・空の文字列・余分な引数の例と、REQ-005 の走らせ方（別のディレクトリ、実行の権限なし）は、手で確かめる。テストの場合には足さない
- CI はシェルのテストを走らせない。テストは手で走らせる

### リスク

| リスク | 影響 | 対応 |
| --- | --- | --- |
| `echo`で出すと、`-n`やバックスラッシュを含む名前で sh の実装によって出力が変わる | 環境によって出力が違う | `printf`の書式に名前を`%s`で渡す（REQ-004） |
| `set -e`の下で`greet.sh`が失敗すると、比較の前にテストが止まる | 失敗が FAIL として報告されない | テストでは`greet.sh`の終了コードを受けて FAIL として数える（REQ-006） |
| bash でだけ動く書き方が混じる | dash の環境で動かない。shellcheck は環境に無い | `dash`で走らせて確かめる（REQ-007） |
| コマンド置換が末尾の改行を落とす | 改行の有無をテストで確かめられない | 比べるのは改行を除いた文字列とする。改行を出すことは`printf`の書式（`\n`）で保つ |

## Out Of Scope

- `-u`（大文字にする）オプション。後続の`gct-57h`の範囲。ただし、`check`の関数と引数の扱いは、後でオプションを足しやすい形に保つ
- 引数の検証、`--help`、そのほかのオプション
- 名前の加工（前後の空白を除く、大文字・小文字を変える、空の文字列を world に寄せる等）
- CI（`.github/workflows/ci.yml`）にシェルのテストや shellcheck を足すこと
- テストの道具（bats、shunit2 等）や devcontainer の変更
- `docs/superpowers/specs/`への設計の文書の写し

## Open Questions

なし。人の答えが要る問いは無い。細かい挙動（空の文字列、余分な引数、出力の手段、テストからの呼び方）は、承認済みの設計の「設計判断」で決まっており、この文書の REQ-003 から REQ-006 に書いた。
