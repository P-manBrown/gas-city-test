---
schema: gc.build.requirements.v1
workflow:
  id: gct-mik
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
      hash: sha256:45d1db95d4eb6b28cffb0430cbe465de50c6b31a1912579f6acf86afa9e3e69d
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: docs/design/specs/greet-uppercase-option/brainstorming/approval-summary.md
      hash: sha256:6f6a9ec81c01716c24d9b5a9f26309ea186e9c324e104e432ddac835a5076b50
    - path: beads/gct-1fv
      hash: bead:gct-1fv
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
---

# 要求仕様: greet-uppercase-option

- 元の作業: `gct-1fv`（入力のconvoy `gct-tpv`）
- 承認済みの設計: `docs/design/specs/greet-uppercase-option/brainstorming/design.md`（`gct-cxv`で自律的に承認。`approval-summary.md`を参照）
- 土台: ブランチ`feat/greet-script`（`e0f9e3c feat: add greet script and its test`）。まだ`main`にマージされていないため、この作業はその上にスタックで積む
- この仕様の置き場所: `docs/design/specs/greet-uppercase-option/requirements.md`（対象のリポジトリの中）。
  このリポジトリは設計の文書を`docs/design/specs/`に置くため、`docs/superpowers/specs/`への写しは作らない

## Problem Statement

`scripts/greet.sh`は`Hello, <name>!`（名前が無いか空なら`Hello, world!`）を出すだけで、挨拶を大文字で出す手段が無い。
`gct-1fv`は次を求めている。

> Depends on the work that adds scripts/greet.sh and scripts/greet.test.sh.
> Add a -u option to scripts/greet.sh that prints the greeting in upper case,
> and add its cases to scripts/greet.test.sh.

土台の`greet.sh`は引数の扱いを`name=${1:-world}`の1か所にまとめ、`-u`のような後のオプションはそこを変えるとコメントで明記している。この1か所を広げて`-u`を足し、`-u`を付けない時の振る舞いは変えない。

## W6H

| 問い | 答え |
| --- | --- |
| Who（誰が使うか） | このリポジトリで作業する開発者・エージェント |
| What（何を作るか） | `scripts/greet.sh`の`-u`オプション（挨拶の1行全体を大文字で出す）と、`scripts/greet.test.sh`の`-u`の2つの場合 |
| When（いつ使うか） | 大文字の挨拶がほしいとき。振る舞いは手元で`sh scripts/greet.test.sh`を走らせて確かめる。CIでは走らせない |
| Where（どこを変えるか） | `scripts/greet.sh`の引数の扱いと出力、`scripts/greet.test.sh`の場合の並び |
| Why（なぜ） | `gct-1fv`の要求を満たすため |
| How（どう作るか） | 設計の案A。第1引数がちょうど`-u`なら`shift`し、`printf`の出力を`LC_ALL=C tr '[:lower:]' '[:upper:]'`に通す |
| How much（どれだけ） | 既存のファイル2つの変更。新しい道具・依存・CIのjobは足さない |

## User Stories

- 開発者として、`scripts/greet.sh -u Alice`を走らせて`HELLO, ALICE!`を得たい。名前を入れた挨拶を大文字で出せるようにするため
- 開発者として、`scripts/greet.sh -u`を走らせて`HELLO, WORLD!`を得たい。名前が無くても大文字の挨拶が出るようにするため
- 開発者として、`-u`を付けない時は今までどおり`Hello, world!`・`Hello, Alice!`を得たい。既存の使い方が壊れないようにするため
- 開発者として、`sh scripts/greet.test.sh`を1回走らせ、`-u`の場合も含めて終了コードで成否を知りたい。振る舞いが壊れていないかを手早く確かめるため

## Technical Stories

- 保守する人として、引数の扱いが今までどおり1か所にまとまっていてほしい。後にオプションが増えたとき（その時は`getopts`へ移す）に書き換える場所を少なくするため
- 保守する人として、`-u`の場合を既存の`assert_output`に1行ずつ足すだけで確かめたい。テストの仕組みを変えずに済ませるため
- 保守する人として、大文字への変換がロケールに左右されないでほしい。どの環境でも同じ出力になるようにするため（`LC_ALL=C`）
- 保守する人として、2つのファイルが環境の`sh`（`dash`）と`tr`（coreutils）だけで走ってほしい。開発環境に新しい道具を入れずに済ませるため

## Behavior Requirements

| ID | 要求 |
| --- | --- |
| REQ-001 | `scripts/greet.sh -u`を走らせると、標準出力に`HELLO, WORLD!`と改行だけを出し、終了コード0で終わる |
| REQ-002 | `scripts/greet.sh -u Alice`を走らせると、標準出力に`HELLO, ALICE!`と改行だけを出し、終了コード0で終わる |
| REQ-003 | `-u`を付けない時の振る舞いを変えない。`scripts/greet.sh`は`Hello, world!`、`scripts/greet.sh Alice`は`Hello, Alice!`と改行だけを出し、終了コード0で終わる |
| REQ-004 | `scripts/greet.test.sh`は既存の2つの場合（REQ-003）と足した2つの場合（REQ-001・REQ-002）の計4つを確かめ、全部通れば終了コード0、1つでも失敗すれば終了コード1で終わる。大文字の処理を一時的に壊すと`-u`の場合が失敗する |
| REQ-005 | 2つのファイルとも1行目が`#!/bin/sh`で、bash固有の書き方（`[[ ]]`、配列、`local`、`$'...'`、`${var^^}`など）を使わない。`dash`でもテストが通る |
| REQ-006 | 2つのファイルとも実行の権限を保つ（gitのモードが`100755`） |
| REQ-007 | コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`） |
| REQ-008 | 新しい道具・依存・CIのjobを足さない。差分は`scripts/greet.sh`・`scripts/greet.test.sh`と`docs/design/`の下の文書だけ |

振る舞いの細部（設計で決めた既定）:

- 引数の扱い: `upper=0`とし、第1引数がちょうど`-u`の時だけ`upper=1`にして`shift`する（例えば`case ${1-} in -u) upper=1; shift ;; esac`）。その後の名前は既存の`name=${1:-world}`のまま
- `-u`は第1引数の時だけ効く。`greet.sh Alice -u`は今までどおり2つ目の引数を無視し、`Hello, Alice!`を出す
- `-u`以外の`-`で始まる第1引数（例: `-x`）はエラーにせず、今までどおり名前として扱う（`Hello, -x!`）
- 出力: `upper=1`なら`printf 'Hello, %s!\n' "$name" | LC_ALL=C tr '[:lower:]' '[:upper:]'`、`upper=0`なら今の`printf 'Hello, %s!\n' "$name"`のまま。`echo`は使わない
- 大文字にする範囲は挨拶の1行全体（`Hello`と名前の両方）。`LC_ALL=C`のため変わるのはASCIIの`a-z`だけ
- `-u`の後の名前が無いか空（`greet.sh -u ""`）なら`world`を使い、`HELLO, WORLD!`を出す
- 新しいエラーの道は作らない。パイプの終了コードは最後の`tr`のものになる
- `greet.sh`の頭のコメントと引数の扱いのコメントを、`-u`の振る舞いに合わせて英語で直す
- `greet.test.sh`の既存の`assert_output`と2つの場合は変えない。頭のコメントも変える必要は無い

## Example Mapping

規則1: 第1引数がちょうど`-u`なら、挨拶の1行全体を大文字にする（REQ-001・REQ-002）

| 例 | 入力 | 期待する標準出力 | 終了コード |
| --- | --- | --- | --- |
| `-u`だけ | `sh scripts/greet.sh -u` | `HELLO, WORLD!` | 0 |
| `-u`と名前 | `sh scripts/greet.sh -u Alice` | `HELLO, ALICE!` | 0 |
| `-u`と空の名前（既定の振る舞い） | `sh scripts/greet.sh -u ""` | `HELLO, WORLD!` | 0 |

規則2: 第1引数が`-u`でなければ、今までどおりの挨拶を出す（REQ-003）

| 例 | 入力 | 期待する標準出力 | 終了コード |
| --- | --- | --- | --- |
| 引数無し | `sh scripts/greet.sh` | `Hello, world!` | 0 |
| 名前を1つ渡す | `sh scripts/greet.sh Alice` | `Hello, Alice!` | 0 |
| 名前の後ろの`-u`は無視する（既定の振る舞い） | `sh scripts/greet.sh Alice -u` | `Hello, Alice!` | 0 |
| 知らないオプションは名前として扱う（既定の振る舞い） | `sh scripts/greet.sh -x` | `Hello, -x!` | 0 |

規則3: テストは4つの場合の成否を終了コードで返す（REQ-004）

| 例 | 状態 | 期待する結果 |
| --- | --- | --- |
| 正しい実装 | `greet.sh`が上の規則どおり | `sh scripts/greet.test.sh`が4つとも`ok`で、終了コード0 |
| 大文字の処理を壊した実装 | `upper=1`の分岐を一時的に`upper=0`と同じ出力にする（`tr`を外す） | `-u`の2つの場合が`FAIL`になり、終了コード1。確かめた後で元に戻す |
| `dash`で走らせる | `dash scripts/greet.test.sh` | 4つとも`ok`で、終了コード0 |

規則1・2の表のうち、受け入れ基準として必ず確かめるのは「`-u`だけ」「`-u`と名前」「引数無し」「名前を1つ渡す」の4つ。「既定の振る舞い」と書いた行は設計で決めた既定の説明で、受け入れ基準ではない。テストに入れるかは実装者が決めてよい。

## Acceptance Criteria

| ID | 受け入れ基準 | 確かめ方 |
| --- | --- | --- |
| REQ-001 | `-u`で`HELLO, WORLD!`と改行だけを出し、終了コード0 | `sh scripts/greet.sh -u`の出力と`$?`を見る。`greet.test.sh`の足した場合1 |
| REQ-002 | `-u Alice`で`HELLO, ALICE!`と改行だけを出し、終了コード0 | `sh scripts/greet.sh -u Alice \| od -c`が`H E L L O ,   A L I C E ! \n`だけ。`greet.test.sh`の足した場合2 |
| REQ-003 | `-u`無しの振る舞いが変わらない | `sh scripts/greet.sh`が`Hello, world!`、`sh scripts/greet.sh Alice`が`Hello, Alice!`。`greet.test.sh`の既存の2つの場合 |
| REQ-004 | テストが4つの場合を確かめ、全部通れば0、失敗があれば1 | `sh scripts/greet.test.sh; echo $?`が4つとも`ok`で`0`。大文字の処理を一時的に壊すと`-u`の2つが`FAIL`で`1`になることを確かめ、元に戻す |
| REQ-005 | `#!/bin/sh`で始まり、bash固有の書き方が無い。`dash`でも通る | 1行目を見る。`[[`・配列・`local`・`$'`・`${var^^}`が無いことを目で確かめる。`dash scripts/greet.test.sh`が終了コード0 |
| REQ-006 | 実行の権限を保つ | `git ls-files -s scripts/`で2つとも`100755` |
| REQ-007 | コメントが英語 | 2つのファイルのコメントを目で確かめる |
| REQ-008 | 道具・依存・CIのjobを足さない | `git diff --stat feat/greet-script`の差分が`scripts/greet.sh`・`scripts/greet.test.sh`と`docs/design/`の下の文書だけ |

テストの期待:

- 自動のテストは`scripts/greet.test.sh`だけ。既存の2つの場合に、`-u`→`HELLO, WORLD!`と`-u Alice`→`HELLO, ALICE!`の2つを既存の`assert_output`で足す
- 実装の前に`-u`の2つの場合を足し、今の`greet.sh`でそれらが`FAIL`になる（`Hello, -u!`などが出る）ことを確かめてから実装する（TDD）
- CIでは走らせない（REQ-008）。確かめるのは手元の`sh scripts/greet.test.sh`と`dash scripts/greet.test.sh`

### カバレッジ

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

## Out Of Scope

- `-u`以外のオプション（`-h`・`--help`・`--upper`などの長いオプション）
- 知らないオプション（例: `-x`）をエラーにすること。今と同じく名前として扱う
- `--`（オプションの終わり）の対応。`-u`という名前そのものに挨拶する手段は作らない
- `getopts`への移行（オプションが増えた時に行う）
- ASCII以外の文字（例: `é`）を大文字にすること
- `-u`を名前の後ろに置く書き方（`greet.sh Alice -u`）を大文字にすること
- CIにシェルのテストやshellcheckのjobを足すこと
- `README.md`の更新

リスク:

- CIで走らないため、後の変更でテストが壊れても気付きにくい。CIのjobを足すのは非目標のため、この作業では扱わない
- shellcheckのCLIが無いため、POSIXに合うかは目での確認と`dash`での実行に頼る
- 土台の`feat/greet-script`が未マージのため、土台が変わればこの作業を積み直す必要がある

## Open Questions

- 無し。`gct-1fv`に書かれていない細部（大文字にする範囲、`-u`の位置、知らないオプションの扱い、ロケール）は、既存の振る舞いを変えない側に倒して設計で自律的に決めた（設計の「自律的に決めた既定」を参照）。受け入れ基準に入れたのは`gct-1fv`から直接読める振る舞いだけで、既定の細部は後のレビューで変えてよい
