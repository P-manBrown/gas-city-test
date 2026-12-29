---
schema: gc.build.requirements.v1
workflow:
  id: gct-99j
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
    - path: docs/design/specs/greet-uppercase-option/brainstorming/design.md
      hash: sha256:c048d2d4028872d2fb0b28d92b531711ab7695c19f52b0111d7d8d9e18656575
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007]
    - path: docs/design/specs/greet-uppercase-option/brainstorming/approval.md
      hash: sha256:800e6316aec151482106492ed437d4ccf2e7eb11200e12395dc16d0b84a39d85
    - path: beads/gct-2k1
      hash: bead:gct-2k1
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
      status: out_of_scope
      rationale: Options other than -u, usage text, "--" handling and errors for unknown options are not requested by gct-2k1 and are not needed by design A.
    - id: REQ-006
      status: out_of_scope
      rationale: Upper-casing multibyte characters is not requested; GNU tr leaves them unchanged and the request and tests use ASCII names only.
    - id: REQ-007
      status: out_of_scope
      rationale: Running the tests in CI or lefthook is already recorded as tech debt on branch docs/tech-debt-greet-test-ci.
---

# greet-uppercase-option 要件

- 承認済みの設計: `docs/design/specs/greet-uppercase-option/brainstorming/design.md`（承認の要約は `brainstorming/approval.md`、承認の段 `gct-0dg`、autonomous）
- 依頼: `gct-2k1`（convoy `gct-bx3`、workflow root `gct-99j`）
- 土台の作業: `gct-5e2`（workflow root `gct-b1o`、ブランチ `feat/greet-script`）。この作業は `feat/greet-script` の上に積む。土台の承認済みの要件は `feat/greet-script` の `docs/design/specs/greet-script/requirements.md`
- 計画の置き場所: `docs/design/plans/active/greet-uppercase-option.md`
- 設計の写し: このリポジトリは設計を `docs/design/specs/<slug>/` に置く決まり（`.claude/rules/shared/plans-maintenance.md`）のため、`docs/superpowers/specs/` には写さない。この文書と `brainstorming/design.md` が設計の記録である

## Problem Statement

土台の作業（`gct-5e2`）で作る `scripts/greet.sh` は、挨拶の1行（`Hello, <name>!`）をそのままの大小で出すことしかできない。依頼 `gct-2k1` は、`scripts/greet.sh` に挨拶を大文字で出す option `-u` を足し、そのケースを `scripts/greet.test.sh` に足すこと（POSIX sh のまま）を求めている。土台の承認済みの振る舞い（`-n` 等の `-` で始まる名前もそのまま名前として出す等）は、`-u` を足すのに要る所の外では変えてはならない。

## W6H

| 問い | 答え |
| --- | --- |
| Who（誰が使う） | リポジトリで作業する開発者・エージェント |
| What（何を作る） | `scripts/greet.sh` の option `-u`（挨拶の1行の全体を大文字で出す）と、`scripts/greet.test.sh` の `-u` の2つのケース |
| When（いつ使う） | 大文字の挨拶が要るとき。テストは変更の後に手で走らせる（CI には入れない） |
| Where（どこを変える） | `feat/greet-script` の上の `scripts/greet.sh` と `scripts/greet.test.sh` の2つのファイルだけ |
| Why（なぜ） | 依頼 `gct-2k1` が求めている |
| How（どう作る） | 第1引数がちょうど `-u` のときだけ option とみなして `shift` し（案A）、名前を決める処理は土台のまま使う。出す1行を `tr '[:lower:]' '[:upper:]'` に通す。テストは今の `assert_output` の呼び出しを2行足す |
| How much（どれだけ） | ファイル2つ、option 1つ、テストのケース2つ（合わせて4つ） |

## User Stories

- 開発者として、`sh scripts/greet.sh -u Alice` を走らせて `HELLO, ALICE!` を得たい。名前を指定した挨拶を大文字で出せるようにするため
- 開発者として、`sh scripts/greet.sh -u` を走らせて `HELLO, WORLD!` を得たい。名前が無いときにも大文字の挨拶を出せるようにするため
- 開発者として、`-u` を付けないときは今までと同じ挨拶（`Hello, Alice!`・`Hello, -n!` 等）を得たい。今の使い方を壊さないため
- 開発者として、`sh scripts/greet.test.sh` を走らせて、`-u` を含む4つの場合で greet.sh が正しく動くかを終了コードで知りたい。変更で壊していないことを確かめるため

## Technical Stories

- 保守する者として、`-u` の処理が名前を決める処理の前の短い1か所にまとまり、名前を決める処理と出す処理は土台の形のままであってほしい。読みやすく、後で option を増やすとき（そのときに `getopts` へ移る等）に変えやすくするため
- 保守する者として、2つのスクリプトが dash（`/bin/sh`）で動き、bash 固有の書き方（`${var^^}` 等）や入っていない道具に頼らないでほしい。dev container の外でも同じに動かすため
- 保守する者として、`set -u` の下で未設定の `$1` を読まないよう、`$1` を見る前に `$#` を確かめてほしい（土台と同じ考え方）

## Behavior Requirements

| ID | 要件 |
| --- | --- |
| REQ-001 | `scripts/greet.sh` は、引数が1つ以上あり、第1引数 `$1` がちょうど `-u` のとき、大文字にする印を立ててその引数を `shift` で取り除く。その後の名前の決め方は土台の規則のまま（残りの引数が0なら `world`、そうでなければ残りの第1引数。残りの第2引数以降は無視する）。印があるとき、`printf 'Hello, %s!\n' "$name"` の出力の全体を `tr '[:lower:]' '[:upper:]'` に通して標準出力に出し、終了コード 0 で終わる。例: `-u` → `HELLO, WORLD!`、`-u Alice` → `HELLO, ALICE!`、`-u -u` → `HELLO, -U!` |
| REQ-002 | `scripts/greet.sh` は、第1引数が `-u` でないとき（引数無しを含む）、土台の承認済みの振る舞い（土台の REQ-001・REQ-002）をそのまま保つ。`-u` 以外の `-` で始まる引数（`-n`・`-U`・`--upper` 等）は option とみなさず名前として出す（`-n` → `Hello, -n!`）。`-u` が第2引数以降にあるとき（`Alice -u`）は、余分な引数として無視する（`Hello, Alice!`）。新しいエラーの経路は作らない |
| REQ-003 | `scripts/greet.test.sh` は、今の2つのケース（引数無し → `Hello, world!`、`Alice` → `Hello, Alice!`）を変えずに残し、`assert_output` の呼び出しを2行足す: 引数 `-u` → `HELLO, WORLD!`、引数 `-u Alice` → `HELLO, ALICE!`。比べる関数 `assert_output`・失敗の数え方・終了コードの決め方（失敗が1つでもあれば 1、無ければ 0）・走らせ方（`sh scripts/greet.test.sh`、別のディレクトリからも可）は土台のまま変えない |
| REQ-004 | 2つのスクリプトは、土台と同じく先頭を `#!/bin/sh` とし、`set -eu` を置き、POSIX sh の書き方と POSIX の基本の命令（`printf`・`tr`・`dirname`・`sh` 等）だけを使い、dash で動く。実行の権限は土台のまま。コードのコメントは英語で書き、greet.sh の先頭の説明のコメントに `-u` の働き（挨拶を大文字で出す）を足す |
| REQ-005 | （範囲外）`-u` 以外の option（`-h`・`--help`・`--upper` 等）、使い方の文（usage）、`--`（option の終わりの印）の扱い、知らない option をエラーにする仕組み |
| REQ-006 | （範囲外）多バイトの文字（`é` 等）を大文字にすること。GNU `tr` の `[:lower:]` は1バイトの文字だけを変え、多バイトの文字はそのまま出す。それでよい |
| REQ-007 | （範囲外）テストを CI・lefthook で走らせる仕組み。技術的負債として記録済み（ブランチ `docs/tech-debt-greet-test-ci` の `docs/tech-debt/active/run-greet-test-in-ci.md`） |

## Example Mapping

### 規則: 第1引数がちょうど `-u` のときだけ大文字にする（REQ-001・REQ-002）

| 例 | 実行 | 標準出力 | 終了コード | テストのケース |
| --- | --- | --- | --- | --- |
| `-u` だけ | `sh scripts/greet.sh -u` | `HELLO, WORLD!` | 0 | 足す |
| `-u` と名前 | `sh scripts/greet.sh -u Alice` | `HELLO, ALICE!` | 0 | 足す |
| 引数無し | `sh scripts/greet.sh` | `Hello, world!` | 0 | 今のまま |
| 名前だけ | `sh scripts/greet.sh Alice` | `Hello, Alice!` | 0 | 今のまま |
| `-u` と空白を含む名前 | `sh scripts/greet.sh -u "Mary Ann"` | `HELLO, MARY ANN!` | 0 | 足さない |
| `-u` と余分な引数 | `sh scripts/greet.sh -u Alice Bob` | `HELLO, ALICE!` | 0 | 足さない |
| `-u` を2つ | `sh scripts/greet.sh -u -u` | `HELLO, -U!` | 0 | 足さない |
| 後ろに置いた `-u` | `sh scripts/greet.sh Alice -u` | `Hello, Alice!` | 0 | 足さない |
| `-u` 以外の `-` で始まる引数 | `sh scripts/greet.sh -n` | `Hello, -n!` | 0 | 足さない |
| 大文字の `-U` | `sh scripts/greet.sh -U` | `Hello, -U!` | 0 | 足さない |
| 多バイトの文字 | `sh scripts/greet.sh -u José` | `HELLO, JOSé!` | 0 | 足さない |

「足さない」の例は、振る舞いを明確にするための例であり、テストのケースにすることは求めない（依頼が求めるのは `-u` のケースで、承認済みの設計はそれを `-u` だけと `-u Alice` の2つに決めた）。

### 規則: テストは失敗を数えて終了コードで返す（REQ-003）

| 例 | 状況 | 出力の例 | 終了コード |
| --- | --- | --- | --- |
| すべて一致 | greet.sh が正しい | `PASS:` の行が4つ | 0 |
| 大文字にしない | greet.sh の `tr` を外す | `-u` の2つのケースが `FAIL:` と期待値・実際の値を出す | 1 |
| `-u` を取り除かない | greet.sh が `shift` しない | `-u` だけのケースが `FAIL:`（実際の値 `HELLO, -U!`） | 1 |
| 別のディレクトリから走らせる | `cd /tmp && sh <リポジトリ>/scripts/greet.test.sh` | 根から走らせたときと同じ | 0 |

## Acceptance Criteria

| ID | Status | 受け入れの基準 |
| --- | --- | --- |
| REQ-001 | covered | `sh scripts/greet.sh -u` が `HELLO, WORLD!` と改行を出し、0 で終わる。`sh scripts/greet.sh -u Alice` が `HELLO, ALICE!` と改行を出し、0 で終わる |
| REQ-002 | covered | `sh scripts/greet.sh` が `Hello, world!`、`sh scripts/greet.sh Alice` が `Hello, Alice!` を出し、0 で終わる（土台のまま）。`sh scripts/greet.sh -n` が `Hello, -n!` を出す |
| REQ-003 | covered | `sh scripts/greet.test.sh` が今の2つと `-u` の2つ、合わせて4つのケースを確かめ、すべて通れば 0 で終わる。greet.sh の `-u` の処理を壊す（例: `tr` を外す）と 0 以外で終わる |
| REQ-004 | covered | 2つのスクリプトが dash（`/bin/sh`）で動き、bash 固有の書き方を使っていない。実行の権限は土台のまま。コードのコメントは英語で、greet.sh の先頭のコメントが `-u` を説明している |
| REQ-005 | out_of_scope | `-u` 以外の option・usage・`--` の扱い・知らない option のエラーを足していない |
| REQ-006 | out_of_scope | 多バイトの文字を大文字にする処理を足していない（`tr '[:lower:]' '[:upper:]'` の外の仕組みを使っていない） |
| REQ-007 | out_of_scope | CI（`.github/workflows/ci.yml`）・lefthook を変えていない |

### テストの期待

- `sh scripts/greet.test.sh` を、リポジトリの根と別のディレクトリの両方から走らせ、4つのケースが `PASS:` で 0 で終わることを確かめる
- greet.sh の `tr` を一時的に外し、`sh scripts/greet.test.sh` が 0 以外で終わることを確かめてから戻す（テストが `-u` の失敗を本当に拾うことの確かめ）
- `/bin/sh`（dash）で走らせる。shellcheck は入っていないため求めない
- `sh scripts/greet.sh -n` が `Hello, -n!` を出すこと（REQ-002）は、テストのケースにせず手で確かめる
- 末尾の改行の有無はテストで確かめない（command substitution が末尾の改行を落とすため）。`-u` のときも改行が1つ出ることは手で確かめる（例: `sh scripts/greet.sh -u | od -c`）

## Out Of Scope

- `-u` 以外の option・usage・`--` の扱い・知らない option のエラー（REQ-005）
- 多バイトの文字の大文字化（REQ-006）
- テストを CI・lefthook で走らせる仕組み（REQ-007、記録済みの技術的負債）
- テストの道具（bats 等）や shellcheck の導入
- Example Mapping で「足さない」とした例のテストのケース
- `scripts/` の他のスクリプト、`scripts/greet.sh`・`scripts/greet.test.sh` の `-u` に関わらない書き換え

### 危うい点

- 土台の `feat/greet-script` がまだ `main` にマージされていない。この作業はその上に積むため、土台が直されたら積み直しが要る
- `-u` を `$#` の確かめ無しで `$1` と比べると、引数無しのとき `set -u` で失敗する。`[ "$#" -gt 0 ] && [ "$1" = "-u" ]` の順で確かめれば避けられる（REQ-003 の引数無しのケースで拾える）
- `tr` を通す経路では、`printf` が失敗しても pipe の終了コードは `tr` のものになる（POSIX sh に `pipefail` は無い）。`printf` が失敗する場面は実際には無く、危うさは小さい
- テストを CI で走らせないため、後の変更で壊れても自動では気付けない（REQ-007）

## Open Questions

- 人の答えが要る未解決の問いは無い。依頼が決めていない細部（`-u` を置ける位置・`-u -u` の扱い・知らない option・大文字にする範囲・`tr` の使い方・多バイトの文字・足すケース）は、承認済みの設計の「決めた事」で理由と共に決めてあり、この文書の REQ-001〜REQ-006 と Example Mapping に1つの読み方で書いた
