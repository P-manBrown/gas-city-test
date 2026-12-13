---
schema: gc.build.requirements.v1
workflow:
  id: gct-g01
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
      hash: sha256:d0c3b45d0d00d8794c859068c3bee93f2ba83909636e6813b5e592fb4ca132ab
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007]
    - path: docs/design/specs/greet-script/design-approval.md
      hash: sha256:55a075b871866b1e6ff99ecae943b495b5e3ae0d76b86836b0fca6b5d4c90520
    - path: beads/gct-a0n
      hash: bead:gct-a0n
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
---

# 要求仕様: greet-script

- 元の作業: `gct-a0n`（入力のconvoy `gct-63m`）
- 承認済みの設計: `docs/design/specs/greet-script/design-candidate.md`（`gct-v55`で自律的に承認）
- この仕様の置き場所: `docs/design/specs/greet-script/requirements.md`（対象のリポジトリの中）。
  このリポジトリは設計の文書を`docs/design/specs/`に置くため、`docs/superpowers/specs/`への写しは作らない

## Problem Statement

このリポジトリには、名前を受け取って挨拶の1行を出す小さなシェルのスクリプトと、そのテストが無い。
`gct-a0n`は次を求めている。

> Add a POSIX sh script scripts/greet.sh that prints "Hello, <name>!" for its first argument, or "Hello, world!" when no argument is given. Add a POSIX sh test scripts/greet.test.sh covering both cases.

後続の`gct-1fv`（`-u`で大文字にする）がこの成果の上に作られるため、引数の扱いを足しやすい形にしておく必要がある。

## W6H

| 問い | 答え |
| --- | --- |
| Who（誰が使うか） | このリポジトリで作業する開発者・エージェント。後続の`gct-1fv`の実装者 |
| What（何を作るか） | `scripts/greet.sh`（挨拶の1行を出す）と`scripts/greet.test.sh`（その2つの場合を確かめる） |
| When（いつ使うか） | 手元で`sh scripts/greet.test.sh`を走らせて振る舞いを確かめるとき。CIでは走らせない |
| Where（どこに置くか） | リポジトリの根の下の`scripts/`（今は無く、新しく作る） |
| Why（なぜ） | `gct-a0n`の要求を満たし、`gct-1fv`の土台にするため |
| How（どう作るか） | 素のPOSIX sh（設計の案A）。`printf`で出力し、テストは自前の小さな比較の関数で書く |
| How much（どれだけ） | ファイル2つ。新しい道具・依存・CIのjobは足さない |

## User Stories

- 開発者として、`scripts/greet.sh Alice`を走らせて`Hello, Alice!`を得たい。名前を入れた挨拶を出せるようにするため
- 開発者として、`scripts/greet.sh`を引数無しで走らせて`Hello, world!`を得たい。名前が無くても決まった挨拶が出るようにするため
- 開発者として、`sh scripts/greet.test.sh`を1回走らせ、終了コードで成否を知りたい。振る舞いが壊れていないかを手早く確かめるため

## Technical Stories

- `gct-1fv`の実装者として、`greet.sh`の引数の扱いが1か所にまとまっていてほしい。`-u`を足すときに書き換える場所を少なくするため
- `gct-1fv`の実装者として、`greet.test.sh`に場合を1行で足せる比較の関数がほしい。`-u`の場合のテストを足しやすくするため
- 保守する人として、2つのファイルが環境の`sh`だけで走ってほしい。開発環境（`javascript-node:1-22-bookworm`）に`bats`・`shunit2`・`shellcheck`のCLIが無いため

## Behavior Requirements

| ID | 要求 |
| --- | --- |
| REQ-001 | `scripts/greet.sh`を引数無しで走らせると、標準出力に`Hello, world!`と改行だけを出し、終了コード0で終わる |
| REQ-002 | `scripts/greet.sh Alice`を走らせると、標準出力に`Hello, Alice!`と改行だけを出し、終了コード0で終わる |
| REQ-003 | `scripts/greet.test.sh`は REQ-001とREQ-002の2つの場合を確かめ、全部通れば終了コード0、1つでも失敗すれば終了コード1で終わる |
| REQ-004 | 2つのファイルとも1行目が`#!/bin/sh`で、bash固有の書き方（`[[ ]]`、配列、`local`、`$'...'`など）を使わない |
| REQ-005 | 2つのファイルとも実行の権限を持つ（gitのモードが`100755`） |
| REQ-006 | コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`） |
| REQ-007 | 新しい道具・依存・CIのjobを足さない。`.github/workflows/ci.yml`・`.devcontainer.json`・`package.json`の類は変えない |

振る舞いの細部（設計で決めた既定）:

- 名前は`name=${1:-world}`で決める。引数の扱いはこの1か所にまとめる
- 出力は`printf 'Hello, %s!\n' "$name"`で出す。`echo`は使わない（`-n`で始まる名前やバックスラッシュの扱いが実装で違うため）
- 2つ目以降の引数は無視する
- 空文字の引数（`greet.sh ""`）は引数無しと同じに扱い、`Hello, world!`を出す。`Hello, !`を避けるための既定で、受け入れ基準には入れない（Open Questionsを参照）
- `greet.test.sh`は`greet.sh`の場所を`$(dirname "$0")`から求め、カレントディレクトリに依存しない
- `greet.test.sh`は`greet.sh`を`sh "$script_dir/greet.sh" ...`で呼び、実行の権限の有無に左右されない
- `greet.test.sh`は比較の関数を1つ持つ（形は例えば`assert_output <説明> <期待値> [引数...]`）。場合ごとに`ok`か`FAIL`で始まる1行を出し、失敗の数を数え、最後に結果の要約を1行出す

## Example Mapping

規則1: 第1引数があれば、それを名前にする（REQ-002）

| 例 | 入力 | 期待する標準出力 | 終了コード |
| --- | --- | --- | --- |
| 名前を1つ渡す | `sh scripts/greet.sh Alice` | `Hello, Alice!` | 0 |
| 2つ目以降の引数は無視する | `sh scripts/greet.sh Alice Bob` | `Hello, Alice!` | 0 |
| 空白を含む名前を引用して渡す | `sh scripts/greet.sh "Mary Ann"` | `Hello, Mary Ann!` | 0 |

規則2: 第1引数が無ければ`world`を名前にする（REQ-001）

| 例 | 入力 | 期待する標準出力 | 終了コード |
| --- | --- | --- | --- |
| 引数無し | `sh scripts/greet.sh` | `Hello, world!` | 0 |
| 空文字の引数（既定の判断） | `sh scripts/greet.sh ""` | `Hello, world!` | 0 |

規則3: テストは2つの場合の成否を終了コードで返す（REQ-003）

| 例 | 状態 | 期待する結果 |
| --- | --- | --- |
| 正しい実装 | `greet.sh`が上の規則どおり | `sh scripts/greet.test.sh`が終了コード0 |
| 壊した実装 | `greet.sh`の`Hello`を一時的に`Hi`に変える | `sh scripts/greet.test.sh`が終了コード1。確かめた後で元に戻す |
| 別の場所から走らせる | リポジトリの根以外（例: `/tmp`）から`sh <リポジトリ>/scripts/greet.test.sh` | 終了コード0 |

規則1・2の表のうち、受け入れ基準として必ず確かめるのは「名前を1つ渡す」と「引数無し」だけ。ほかの行は設計の既定の振る舞いの説明で、テストに入れるかは実装者が決めてよい。

## Acceptance Criteria

| ID | 受け入れ基準 | 確かめ方 |
| --- | --- | --- |
| REQ-001 | 引数無しで`Hello, world!`と改行だけを出し、終了コード0 | `sh scripts/greet.sh`の出力と`$?`を見る。`greet.test.sh`の場合1 |
| REQ-002 | `Alice`で`Hello, Alice!`と改行だけを出し、終了コード0 | `sh scripts/greet.sh Alice`の出力と`$?`を見る。`greet.test.sh`の場合2 |
| REQ-003 | テストが全部通れば終了コード0、失敗があれば1 | `sh scripts/greet.test.sh; echo $?`が`0`。`greet.sh`を一時的に壊すと`1`になることを確かめ、元に戻す |
| REQ-004 | `#!/bin/sh`で始まり、bash固有の書き方が無い | 1行目を見る。`[[`・配列・`local`・`$'`が無いことを目で確かめる。`dash`があれば`dash scripts/greet.test.sh`でも0で終わる |
| REQ-005 | 実行の権限を持つ | `git ls-files -s scripts/`で2つとも`100755` |
| REQ-006 | コメントが英語 | 2つのファイルのコメントを目で確かめる |
| REQ-007 | 道具・依存・CIのjobを足さない | 差分が`scripts/greet.sh`・`scripts/greet.test.sh`と`docs/design/`の下の文書だけ |

テストの期待:

- 自動のテストは`scripts/greet.test.sh`だけ。REQ-001・REQ-002の2つの場合を必ず含む
- 実装の前にテストを書き、`greet.sh`が無い・壊れた状態でテストが失敗することを確かめてから実装する（TDD）
- CIでは走らせない（REQ-007）。確かめるのは手元の`sh scripts/greet.test.sh`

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

## Out Of Scope

- `-u`オプション（大文字にする）。`gct-1fv`の範囲
- CIにシェルのテストやshellcheckのjobを足すこと
- 複数の引数の連結、名前の検証やエスケープ
- `README.md`の更新
- `bats`・`shunit2`など外部のテストフレームワークを入れること

リスク:

- CIで走らないため、後の変更でテストが壊れても気付きにくい。CIのjobを足すのは非目標のため、この作業では扱わない
- shellcheckのCLIが無いため、POSIXに合うかは目での確認と、あれば`dash`での実行に頼る

## Open Questions

- 無し。空文字の引数を`world`として扱う点は`gct-a0n`に書かれていないため、`Hello, !`を避ける既定として設計で自律的に決めた。受け入れ基準には入れておらず、後のレビューで変えてよい
