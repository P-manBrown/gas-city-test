---
schema: gc.build.requirements.v1
workflow:
  id: gct-b1o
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
    - path: docs/design/specs/greet-script/brainstorming/design.md
      hash: sha256:80ffc4be84be2510e88d8b27022b822154a7067eee5a89fbea0d2bdce303aa0a
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007]
    - path: docs/design/specs/greet-script/brainstorming/approval.md
      hash: sha256:a8e89f9718d368b27b24f09e8855067fc17d15c0d78eecc78d8f84f3662bb0de
    - path: beads/gct-5e2
      hash: bead:gct-5e2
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
      rationale: Option parsing such as -u belongs to the follow-up request gct-2k1.
    - id: REQ-007
      status: out_of_scope
      rationale: Running the test in CI or lefthook is outside request gct-5e2; proposed to mayor for the gct tech-debt tracker.
---

# greet-script 要件

- 承認済みの設計: `docs/design/specs/greet-script/brainstorming/design.md`（承認の要約は `brainstorming/approval.md`、承認の段 `gct-k0e`、autonomous）
- 依頼: `gct-5e2`（convoy `gct-5mv`、workflow root `gct-b1o`）
- 計画の置き場所: `docs/design/plans/active/greet-script.md`
- 設計の写し: このリポジトリは設計を `docs/design/specs/<slug>/` に置く決まり（`.claude/rules/shared/plans-maintenance.md`）のため、`docs/superpowers/specs/` には写さない。この文書と `brainstorming/design.md` が設計の記録である

## Problem Statement

リポジトリに挨拶の文を出す小さなスクリプトが無い。依頼 `gct-5e2` は、POSIX sh のスクリプト `scripts/greet.sh` と、その2つの場合（引数あり・引数無し）を確かめる POSIX sh のテスト `scripts/greet.test.sh` を求めている。後続の依頼 `gct-2k1` がこの2つのファイルに `-u`（大文字で出す）とそのテストを足すため、足しやすい素直な形で作る必要がある。

## W6H

| 問い | 答え |
| --- | --- |
| Who（誰が使う） | リポジトリで作業する開発者・エージェント。後続の `gct-2k1` の実装者 |
| What（何を作る） | `scripts/greet.sh`（挨拶の1行を出す）と `scripts/greet.test.sh`（その2つの場合を確かめるテスト） |
| When（いつ使う） | 挨拶の文が要るとき。テストは変更の後に手で走らせる（CI には入れない） |
| Where（どこに置く） | リポジトリの根の下の `scripts/`（今は無いので新しく作る） |
| Why（なぜ） | 依頼 `gct-5e2` が求めている。後続の `gct-2k1` の土台になる |
| How（どう作る） | POSIX sh だけで書く。名前は `$#` で決め、`printf` で出す。テストは道具を使わず、比べる関数1つで確かめる |
| How much（どれだけ） | ファイル2つ、出力の文言2つ、テストのケース2つ |

## User Stories

- 開発者として、`sh scripts/greet.sh Alice` を走らせて `Hello, Alice!` を得たい。名前を指定した挨拶を出せるようにするため
- 開発者として、`sh scripts/greet.sh` を引数無しで走らせて `Hello, world!` を得たい。名前が無いときにも決まった挨拶を出せるようにするため
- 開発者として、`sh scripts/greet.test.sh` を走らせて、greet.sh が2つの場合で正しく動くかを終了コードで知りたい。変更で壊していないことを確かめるため

## Technical Stories

- 後続の `gct-2k1` の実装者として、greet.sh の「名前を決める処理」と「出す処理」が分かれた素直な形であってほしい。option の解析を足しやすくするため
- 後続の `gct-2k1` の実装者として、greet.test.sh に比べる関数の呼び出しを1行足すだけでケースを増やせてほしい。`-u` のテストを足しやすくするため
- 保守する者として、2つのスクリプトが dash（`/bin/sh`）で動き、bash 固有の書き方や入っていない道具に頼らないでほしい。dev container の外でも同じに動かすため

## Behavior Requirements

| ID | 要件 |
| --- | --- |
| REQ-001 | `scripts/greet.sh` は、引数の数 `$#` が 0 のとき、`Hello, world!` と改行1つを標準出力に出し、終了コード 0 で終わる |
| REQ-002 | `scripts/greet.sh` は、引数が1つ以上あるとき、第1引数 `$1` を名前として `Hello, <名前>!` と改行1つを標準出力に出し、終了コード 0 で終わる。第2引数以降は無視し、エラーにしない。空文字列の第1引数も渡された引数として扱い、`Hello, !` を出す。出力は `printf 'Hello, %s!\n'` で出し、`echo` を使わない |
| REQ-003 | `scripts/greet.test.sh` は、自分のディレクトリを `dirname "$0"` で求め、同じディレクトリの `greet.sh` を `sh` で実行し、引数無し（期待値 `Hello, world!`）と引数 `Alice`（期待値 `Hello, Alice!`）の2つの場合を確かめる。ケースごとに一致すれば `PASS: <説明>`、違えば `FAIL: <説明>` と期待値・実際の値を出す。greet.sh が 0 以外で終わった場合も `FAIL` として数え、途中で止まらずに残りのケースを続ける。すべてのケースの後、失敗が1つでもあれば終了コード 1、無ければ 0 で終わる |
| REQ-004 | 2つのスクリプトは先頭を `#!/bin/sh` とし、`set -eu` を置き、POSIX sh の書き方と POSIX の基本の命令（`printf`・`dirname`・`sh` 等）だけを使う。dash で動く。両方に実行の権限を付ける。コードのコメントは英語で書く |
| REQ-005 | greet.sh は名前を決める処理と出す処理を分けた素直な形にする（関数には分けない）。greet.test.sh は比べる関数1つ（説明・期待値・コマンドを受ける）を持ち、ケースはその関数の呼び出しで並べる。これにより `gct-2k1` が `-u` とそのケースを足しやすくする。`-u` 自体は作らない |
| REQ-006 | （範囲外）`-u` 等の option の解析。後続の依頼 `gct-2k1` の範囲 |
| REQ-007 | （範囲外）テストを CI・lefthook で走らせる仕組み。依頼の範囲外で、今の CI にはまとめ役の `checks` が無い。gct の tech-debt-tracker で記録する提案を mayor へ送る |

## Example Mapping

### 規則: 引数の有無は `$#` で決める（REQ-001・REQ-002）

| 例 | 実行 | 標準出力 | 終了コード |
| --- | --- | --- | --- |
| 引数無し | `sh scripts/greet.sh` | `Hello, world!` | 0 |
| 名前1つ | `sh scripts/greet.sh Alice` | `Hello, Alice!` | 0 |
| 空白を含む名前 | `sh scripts/greet.sh "Mary Ann"` | `Hello, Mary Ann!` | 0 |
| 余分な引数 | `sh scripts/greet.sh Alice Bob` | `Hello, Alice!` | 0 |
| 空文字列 | `sh scripts/greet.sh ""` | `Hello, !` | 0 |
| `-n` という名前 | `sh scripts/greet.sh -n` | `Hello, -n!` | 0 |

空白を含む名前・余分な引数・空文字列・`-n` の例は、振る舞いを明確にするための例であり、テストのケースにすることは求めない（依頼が求めるケースは引数無しと名前1つの2つだけ）。

### 規則: テストは失敗を数えて終了コードで返す（REQ-003）

| 例 | 状況 | 出力の例 | 終了コード |
| --- | --- | --- | --- |
| すべて一致 | greet.sh が正しい | `PASS:` の行が2つ | 0 |
| 文言が違う | greet.sh が `Hi, world!` を出す | 引数無しのケースが `FAIL:` と期待値・実際の値を出す | 1 |
| greet.sh が失敗で終わる | greet.sh が 0 以外で終わる | そのケースが `FAIL:`。残りのケースも走る | 1 |
| 別のディレクトリから走らせる | `cd /tmp && sh <リポジトリ>/scripts/greet.test.sh` | 根から走らせたときと同じ | 0 |

## Acceptance Criteria

| ID | Status | 受け入れの基準 |
| --- | --- | --- |
| REQ-001 | covered | `sh scripts/greet.sh` が `Hello, world!` と改行を出し、0 で終わる |
| REQ-002 | covered | `sh scripts/greet.sh Alice` が `Hello, Alice!` と改行を出し、0 で終わる |
| REQ-003 | covered | `sh scripts/greet.test.sh` が上の2つの場合を確かめ、すべて通れば 0 で終わる。greet.sh を壊す（例: 文言を変える）と 0 以外で終わる |
| REQ-004 | covered | 2つのファイルがあり、実行の権限が付いている。dash（`/bin/sh`）で動き、bash 固有の書き方を使っていない。コードのコメントは英語 |
| REQ-005 | covered | greet.sh は名前を決める処理と出す処理が分かれている。greet.test.sh のケースは比べる関数の呼び出しで並んでいる。`-u` は作っていない |
| REQ-006 | out_of_scope | `-u` 等の option の解析を足していない |
| REQ-007 | out_of_scope | CI（`.github/workflows/ci.yml`）・lefthook を変えていない |

### テストの期待

- `sh scripts/greet.test.sh` を、リポジトリの根と別のディレクトリの両方から走らせ、0 で終わることを確かめる
- greet.sh の文言を一時的に変え、`sh scripts/greet.test.sh` が 0 以外で終わることを確かめてから戻す（テストが本当に失敗を拾うことの確かめ）
- `/bin/sh`（dash）で走らせる。shellcheck は入っていないため求めない
- 末尾の改行の有無はテストで確かめない（command substitution が末尾の改行を落とすため）。REQ-001・REQ-002 の改行は手で確かめる（例: `sh scripts/greet.sh | od -c`）

## Out Of Scope

- `-u` 等の option の解析（`gct-2k1` の範囲、REQ-006）
- テストを CI・lefthook で走らせる仕組み（REQ-007）
- テストの道具（bats・shunit2 等）や shellcheck の導入
- 空文字列の引数・余分な引数・末尾の改行のテストのケース
- `scripts/` の他のスクリプト

### 危うい点

- 末尾の改行の欠けや二重はテストで拾えない。`printf` の書式で決まるため危うさは小さく、手での確かめで補う
- テストを CI で走らせないため、後の変更で壊れても自動では気付けない。REQ-007 の提案で扱う
- 後続の `gct-2k1` が `set -u` の下で option の解析を足すとき、`$1` を `$#` の確かめ無しで読むと失敗する。今の形（`$#` で先に確かめる）を保てば避けられる

## Open Questions

- 人の答えが要る未解決の問いは無い。依頼が決めていない細部（空文字列の引数・余分な引数・`printf`・改行の確かめ）は、承認済みの設計の「決めた事」で理由と共に決めてある
