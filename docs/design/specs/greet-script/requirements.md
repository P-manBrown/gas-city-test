---
schema: gc.build.requirements.v1
workflow:
  id: gct-3ac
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
    - path: beads/gct-5ap
      hash: bead:gct-5ap
    - path: docs/design/specs/greet-script/design-candidate.md
      hash: sha256:7231bf85a97683927666a8ff058f03f888550b9ef59837dc4dafe3481ad3ddfe
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007]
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

# greet-script の要件

## Problem Statement

入力のタスク `gct-5ap` は、POSIX sh の挨拶のスクリプト `scripts/greet.sh` と、そのテスト `scripts/greet.test.sh` を求める。`scripts/greet.sh` は第1引数があれば `Hello, <name>!`、引数が無ければ `Hello, world!` を出す。テストは少なくともこの2つの場合を確かめる。どちらのファイルも素の POSIX sh で動き、bash 固有の書き方を使わない。

リポジトリには `scripts/` もシェルのスクリプトの既存の型も無いため、2つのファイルを新しく足す。承認済みの設計は `docs/design/specs/greet-script/design-candidate.md`（iteration 2、判定は `docs/design/specs/greet-script/design-approval.md` の done）である。

## W6H

| 問い | 答え |
| --- | --- |
| Who（誰が） | リポジトリの開発者。`sh scripts/greet.sh [name]` で挨拶を出し、`sh scripts/greet.test.sh` で振る舞いを確かめる |
| What（何を） | `scripts/greet.sh`（挨拶を1行出す）と `scripts/greet.test.sh`（依存の無い POSIX sh のテスト） |
| When（いつ） | 開発者がスクリプトを走らせる時と、テストを手で走らせる時。CI と lefthook には組み込まない |
| Where（どこで） | リポジトリの `scripts/`。開発環境の `/bin/sh` は dash（Debian bookworm） |
| Why（なぜ） | `gct-5ap` の求めを満たし、引数の有無で出力が分かれる振る舞いをテストで固めるため |
| How（どう） | `greet.sh` は `name=${1-world}` と `printf 'Hello, %s!\n' "$name"`。`greet.test.sh` は自前の `assert_output` で `sh "$script_dir/greet.sh" ...` の出力を期待と比べ、失敗を数える |
| How much（どれだけ） | ファイルは2つ。テストの場合は4つ（引数なし・`Alice`・`"Ada Lovelace"`・`""`）。外の依存は無し |

## User Stories

- US1：開発者として、`sh scripts/greet.sh` を引数なしで走らせ、`Hello, world!` を得たい
- US2：開発者として、`sh scripts/greet.sh Alice` のように名前を渡し、`Hello, Alice!` を得たい。空白を含む名前も、1つの引数として渡せばそのまま出てほしい
- US3：開発者として、`sh scripts/greet.test.sh` だけで、追加の道具を入れずに振る舞いを確かめたい。1つでも合わなければ、終了コードと出力でそれが分かってほしい

## Technical Stories

### 受け入れた設計

推奨の案 A（1つのスクリプトと、自前の小さな確かめの関数を持つテスト）を採る。B（bats 等）は bash で動き開発環境にも無いため、C（場合ごとに直に比べる）は比べと報告の書き方が重なるため採らない。

- TS1：`scripts/greet.sh`
  - 先頭は `#!/bin/sh`。実行の権限（755）を付ける
  - 処理は次の2行だけにする

    ```sh
    name=${1-world}
    printf 'Hello, %s!\n' "$name"
    ```

  - `${1-world}` はコロン無しの形にし、第1引数が無い時だけ `world` にする
  - 出力に `echo` を使わず `printf` の書式 `'Hello, %s!\n'` を使い、名前は `%s` の引数として渡す。`-` で始まる名前や `%`・`\` を含む名前でも、解釈されずにそのまま出る
- TS2：`scripts/greet.test.sh`
  - 先頭は `#!/bin/sh`。実行の権限（755）を付ける
  - 自分の置き場から `greet.sh` を探す：`script_dir=$(cd "$(dirname "$0")" && pwd)`。どのディレクトリから走らせても同じ結果になる
  - `greet.sh` は `sh "$script_dir/greet.sh"` で呼ぶ。実行の権限や shebang に頼らない
  - 確かめの関数（例：`assert_output`）は、期待の出力と `greet.sh` に渡す引数を受け取り、出力を `$(...)` で取って期待と比べる。合えば `ok - <説明>`、違えば `not ok - <説明>` と期待・実際を出し、失敗を数える
  - 最後に、失敗が1つでもあれば終了コード 1、無ければ 0 で終わる

### 制約

- 2つのファイルは POSIX sh の範囲で書く。`[[ ]]`・配列・`local`・`$'...'`・`echo -e` 等の bash 固有の書き方を使わない
- 外のコマンドは POSIX で決まっている物（`printf`・`dirname`・`cd`・`pwd`）だけを使う
- テストは外の枠組み（bats 等）を使わず、`sh scripts/greet.test.sh` だけで走る
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）

### テストの期待

- TDD で進める。`scripts/greet.test.sh` の4つの場合を先に書き、`scripts/greet.sh` が無い・違う時に落ちる事を確かめてから `scripts/greet.sh` を書く
- 確かめのコマンド：
  - `sh scripts/greet.test.sh` が終了コード 0 で、4つの場合がすべて `ok` になる（この環境の `sh` は dash）
  - `sh scripts/greet.sh` が `Hello, world!`、`sh scripts/greet.sh Alice` が `Hello, Alice!` を出す
  - 別のディレクトリ（例：`scripts/`）から走らせても `sh greet.test.sh` が同じ結果になる
- `shellcheck` はコマンドとして入っていないため、確かめに使わない。bash 固有の書き方が無い事は dash で走らせて確かめる

## Behavior Requirements

| ID | 要件 |
| --- | --- |
| REQ-001 | `scripts/greet.sh` を引数なしで走らせると、標準出力に `Hello, world!` と改行だけを出し、終了コード 0 で終わる |
| REQ-002 | `scripts/greet.sh Alice` は標準出力に `Hello, Alice!` と改行だけを出し、終了コード 0 で終わる |
| REQ-003 | 空白を含む1つの引数（`"Ada Lovelace"`）は、そのまま1つの名前として出す（`Hello, Ada Lovelace!` と改行） |
| REQ-004 | 空の文字列の引数（`""`）は引数が1つある場合として扱い、`Hello, !` と改行を出す。`Hello, world!` にしない |
| REQ-005 | `scripts/greet.test.sh` は REQ-001〜REQ-004 の場合を確かめ、すべて合えば終了コード 0、1つでも違えば 0 以外で終わる |
| REQ-006 | 2つのファイルは `#!/bin/sh` で始まり、dash（`/bin/sh`）で走らせて REQ-001〜REQ-005 を満たす |
| REQ-007 | 2つのファイルのコード中のコメントは英語で書く |

すべての場合で、`scripts/greet.sh` は標準エラー出力に何も出さず、終了コードは 0 である。2つ目以降の引数は無視する。

## Example Mapping

| 規則 | 例（コマンド） | 期待の標準出力 | 終了コード |
| --- | --- | --- | --- |
| 引数が無ければ `world` | `sh scripts/greet.sh` | `Hello, world!` | 0 |
| 第1引数の名前で挨拶する | `sh scripts/greet.sh Alice` | `Hello, Alice!` | 0 |
| 1つの引数はそのまま1つの名前 | `sh scripts/greet.sh "Ada Lovelace"` | `Hello, Ada Lovelace!` | 0 |
| 空の引数も引数が1つある場合 | `sh scripts/greet.sh ""` | `Hello, !` | 0 |
| 2つ目以降の引数は無視する | `sh scripts/greet.sh Alice Bob` | `Hello, Alice!` | 0 |
| テストはすべて合えば成功 | `sh scripts/greet.test.sh` | 4行の `ok - ...` | 0 |
| テストは1つでも違えば失敗 | `greet.sh` の出力を変えて `sh scripts/greet.test.sh` | 違う場合の `not ok - ...` と期待・実際 | 0 以外 |

2つ目以降の引数を無視する例は振る舞いの説明であり、テストの4つの場合には含めない。

## Acceptance Criteria

- [ ] AC1（REQ-001）：`sh scripts/greet.sh` の標準出力が `Hello, world!` と改行だけで、終了コードが 0
- [ ] AC2（REQ-002）：`sh scripts/greet.sh Alice` の標準出力が `Hello, Alice!` と改行だけで、終了コードが 0
- [ ] AC3（REQ-003）：`sh scripts/greet.sh "Ada Lovelace"` の標準出力が `Hello, Ada Lovelace!` と改行
- [ ] AC4（REQ-004）：`sh scripts/greet.sh ""` の標準出力が `Hello, !` と改行
- [ ] AC5（REQ-005）：`sh scripts/greet.test.sh` が AC1〜AC4 の4つの場合を確かめ、すべて合えば終了コード 0、`greet.sh` の出力が1つでも違えば 0 以外で終わる
- [ ] AC6（REQ-006）：2つのファイルの1行目が `#!/bin/sh` で、dash（`/bin/sh`）で走らせて AC1〜AC5 を満たす
- [ ] AC7（REQ-007）：2つのファイルのコード中のコメントが英語である

### Coverage

| ID | Status | 満たす所 |
| --- | --- | --- |
| REQ-001 | covered | TS1、AC1、テストの場合 1 |
| REQ-002 | covered | TS1、AC2、テストの場合 2 |
| REQ-003 | covered | TS1、AC3、テストの場合 3 |
| REQ-004 | covered | TS1（`${1-world}`）、AC4、テストの場合 4 |
| REQ-005 | covered | TS2、AC5 |
| REQ-006 | covered | TS1・TS2 の shebang と制約、AC6 |
| REQ-007 | covered | 制約、AC7 |

## Out Of Scope

- 引数の数の検査やエラーの扱い（2つ目以降の引数は無視する）
- 名前の整形（前後の空白の除去・大文字への変換等）や多言語の挨拶
- CI（`.github/workflows/ci.yml`）や lefthook へのテストの組み込み。求めに無く、要るなら別の作業として扱う
- `shellcheck` 等の静的な検査の道具を入れる事
- テストの枠組み（bats 等）を入れる事

## Open Questions

人の答えが要る問いは無い。求めで決まらなかった点（空の引数・空白や `-`・`%`・`\` を含む名前・余る引数）は、`docs/design/specs/greet-script/design-candidate.md` の `Clarifying Questions` で求めの字義に従って決め、REQ-003・REQ-004 と Example Mapping に書いた。

### Risks

- テストの確かめの関数は出力を `$(...)` で取るため、終わりの改行の有無と数は比べられない。AC1・AC2 の「改行だけ」は `printf` の書式 `'Hello, %s!\n'` で満たす。実装と確かめの段では、`greet.sh` の書式を見るか、`sh scripts/greet.sh | od -c` 等で終わりが改行1つである事を確かめる
- `$0` から置き場を探すため、`sh scripts/greet.test.sh` のようにファイルの道筋を渡して走らせる前提である（`sh < scripts/greet.test.sh` のような標準入力からの実行は扱わない）
