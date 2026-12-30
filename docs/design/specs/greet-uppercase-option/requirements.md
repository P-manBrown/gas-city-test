---
schema: gc.build.requirements.v1
workflow:
  id: gct-ikj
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
    - path: beads/gct-d4a
      hash: bead:gct-d4a
    - path: docs/design/specs/greet-uppercase-option/design-candidate.md
      hash: sha256:e6fdb17ba69496ed57696dcca3f428dffa66c1cf558178f59035c803cd077c17
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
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

# greet-uppercase-option の要件

## Problem Statement

入力のタスク `gct-d4a` は、`scripts/greet.sh` に `-u` のオプションを足す事を求める。`-u` を付けると挨拶を大文字で出す（名前が無ければ `HELLO, WORLD!`、名前があれば `HELLO, <NAME>!`）。あわせて `scripts/greet.test.sh` に `-u` の場合を足す。どちらのファイルも素の POSIX sh のままにし、bash 固有の書き方を使わない。

`scripts/greet.sh` と `scripts/greet.test.sh` は先の作業（`gct-5ap`）で足してあり、その振る舞いは `docs/design/specs/greet-script/requirements.md` が決めている。今の `scripts/greet.sh` は `name=${1-world}` と `printf 'Hello, %s!\n' "$name"` の2行で、引数が無い時だけ `world` にし、空の引数は空の名前にし、2つ目以降の引数は無視し、`-` で始まる引数も名前としてそのまま出す。この振る舞いは `-u` を付けない時には変えない。

承認済みの設計は `docs/design/specs/greet-uppercase-option/design-candidate.md`（iteration 1、推奨の案 A）である。

## W6H

| 問い | 答え |
| --- | --- |
| Who（誰が） | リポジトリの開発者。`sh scripts/greet.sh [-u] [name]` で挨拶を出し、`sh scripts/greet.test.sh` で振る舞いを確かめる |
| What（何を） | `scripts/greet.sh` に第1引数の `-u` を足し、挨拶の行の全体を大文字で出す。`scripts/greet.test.sh` に `-u` の4つの場合を足す |
| When（いつ） | 開発者がスクリプトを走らせる時と、テストを手で走らせる時。CI と lefthook には組み込まない |
| Where（どこで） | リポジトリの `scripts/greet.sh` と `scripts/greet.test.sh`。開発環境の `/bin/sh` は dash（Debian bookworm）、`tr` は GNU coreutils の物 |
| Why（なぜ） | `gct-d4a` の求めを満たし、`-u` の有無で出力が分かれる振る舞いと、`-u` を付けない時の今の振る舞いをテストで固めるため |
| How（どう） | 第1引数がちょうど `-u` なら印を立てて `shift` し、その後は今の `name=${1-world}` のまま。印があれば `printf` の出力を `tr '[:lower:]' '[:upper:]'` に通す |
| How much（どれだけ） | 変えるファイルは2つ。テストの場合は今の4つに `-u` の4つを足して8つ。足す外のコマンドは `tr` だけ |

## User Stories

- US1：開発者として、`sh scripts/greet.sh -u` を走らせ、`HELLO, WORLD!` を得たい
- US2：開発者として、`sh scripts/greet.sh -u Alice` のように `-u` の後に名前を渡し、`HELLO, ALICE!` を得たい。空白を含む名前や空の名前も、`-u` を付けない時と同じく1つの引数として扱ってほしい
- US3：開発者として、`-u` を付けない時は今と同じ出力を得たい
- US4：開発者として、`sh scripts/greet.test.sh` だけで、追加の道具を入れずに `-u` の有無の両方の振る舞いを確かめたい。1つでも合わなければ、終了コードと出力でそれが分かってほしい

## Technical Stories

### 受け入れた設計

推奨の案 A（第1引数を見て `-u` を取り除き、`tr` で大文字にする）を採る。B（`getopts`）は今は名前として出している `-x` や `--` の扱いが変わり、エラーの文言・終了コード・使い方の表示という求めに無い要件を作るため採らない。C（シェルだけで1文字ずつ置き換える）は長く読みにくく、`tr` が POSIX で決まっていて入っているため避ける理由が弱いので採らない。

- TS1：`scripts/greet.sh`
  - 先頭の `#!/bin/sh` と実行の権限（755）はそのまま
  - 処理は次の形にする

    ```sh
    upper=
    if [ "${1-}" = -u ]; then
      upper=1
      shift
    fi

    name=${1-world}
    if [ -n "$upper" ]; then
      printf 'Hello, %s!\n' "$name" | tr '[:lower:]' '[:upper:]'
    else
      printf 'Hello, %s!\n' "$name"
    fi
    ```

  - `-u` と見るのは第1引数がちょうど `-u` の時だけ。`-u` は1つだけ取り除く
  - `-u` を取り除いた後の `${1-world}` はコロン無しの形のままにし、空の引数は空の名前にする
  - 大文字にするのは `printf` の出力の行の全体。書式の文字列は1つだけ持ち、大文字の文を別に持たない
  - 先頭のコメント（英語）に `-u` の意味を足す（例：`With -u as the first argument, print the greeting in upper case.`）
  - 終了コードは常に 0。標準エラー出力には何も出さない
- TS2：`scripts/greet.test.sh`
  - 今の `assert_output <説明> <期待> [引数...]` の形と、今の4つの場合（引数なし・`Alice`・`'Ada Lovelace'`・`''`）はそのまま残す
  - `-u` の場合を4つ足す
    5. `-u` → `HELLO, WORLD!`
    6. `-u Alice` → `HELLO, ALICE!`
    7. `-u 'Ada Lovelace'` → `HELLO, ADA LOVELACE!`
    8. `-u ''` → `HELLO, !`
  - 失敗が1つでもあれば終了コード 1、無ければ 0 で終わる今の作りは変えない

### 制約

- 2つのファイルは `#!/bin/sh` のまま、POSIX sh の範囲で書く。`[[ ]]`・配列・`local`・`$'...'`・`echo -e`・`${var^^}` 等の bash 固有の書き方を使わない
- 外のコマンドは POSIX で決まっている物（`printf`・`tr`・`dirname`・`cd`・`pwd`）だけを使う
- `-u` を付けない時の振る舞い（今の4つの場合を含む）は変えない
- テストは外の枠組みを使わず、`sh scripts/greet.test.sh` だけで走る
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）

### テストの期待

- TDD で進める。`scripts/greet.test.sh` に `-u` の4つの場合を先に足し、今の `scripts/greet.sh` でその4つが落ち、今の4つは通る事を確かめてから `scripts/greet.sh` を変える
- 確かめのコマンド：
  - `sh scripts/greet.test.sh` が終了コード 0 で、8つの場合がすべて `ok` になる（この環境の `sh` は dash）
  - `sh scripts/greet.sh -u` が `HELLO, WORLD!`、`sh scripts/greet.sh -u Alice` が `HELLO, ALICE!` を出す
  - `sh scripts/greet.sh` と `sh scripts/greet.sh Alice` が今と同じく `Hello, world!`・`Hello, Alice!` を出す
- `shellcheck` はコマンドとして入っていないため、確かめに使わない。bash 固有の書き方が無い事は dash で走らせて確かめる

## Behavior Requirements

| ID | 要件 |
| --- | --- |
| REQ-001 | `scripts/greet.sh -u` は標準出力に `HELLO, WORLD!` と改行を出し、終了コード 0 で終わる |
| REQ-002 | `scripts/greet.sh -u Alice` は標準出力に `HELLO, ALICE!` と改行を出し、終了コード 0 で終わる |
| REQ-003 | `-u` の後の空白を含む1つの引数（`'Ada Lovelace'`）は、そのまま1つの名前として大文字で出す（`HELLO, ADA LOVELACE!` と改行） |
| REQ-004 | `-u` の後の空の文字列の引数（`''`）は空の名前として扱い、`HELLO, !` と改行を出す。`HELLO, WORLD!` にしない |
| REQ-005 | 第1引数がちょうど `-u` でない時の出力は今と同じ（引数なしで `Hello, world!`、`Alice` で `Hello, Alice!`、`'Ada Lovelace'` で `Hello, Ada Lovelace!`、`''` で `Hello, !`、名前の後ろの `-u` や `-u` 以外の `-` で始まる第1引数は今の通り） |
| REQ-006 | `scripts/greet.test.sh` は REQ-005 の今の4つの場合と REQ-001〜REQ-004 の場合を確かめ、すべて合えば終了コード 0、1つでも違えば 0 以外で終わる |
| REQ-007 | 2つのファイルは `#!/bin/sh` で始まり、dash（`/bin/sh`）で走らせて REQ-001〜REQ-006 を満たす。外のコマンドは POSIX で決まっている物（`printf`・`tr`・`dirname`・`cd`・`pwd`）だけを使う |
| REQ-008 | 2つのファイルのコード中のコメントは英語で書く |

すべての場合で、`scripts/greet.sh` は標準エラー出力に何も出さず、終了コードは 0 である。

## Example Mapping

| 規則 | 例（コマンド） | 期待の標準出力 | 終了コード |
| --- | --- | --- | --- |
| `-u` だけなら `WORLD` を大文字で | `sh scripts/greet.sh -u` | `HELLO, WORLD!` | 0 |
| `-u` の後の名前を大文字で挨拶する | `sh scripts/greet.sh -u Alice` | `HELLO, ALICE!` | 0 |
| `-u` の後の1つの引数はそのまま1つの名前 | `sh scripts/greet.sh -u "Ada Lovelace"` | `HELLO, ADA LOVELACE!` | 0 |
| `-u` の後の空の引数は空の名前 | `sh scripts/greet.sh -u ""` | `HELLO, !` | 0 |
| `-u` が無ければ今と同じ | `sh scripts/greet.sh Alice` | `Hello, Alice!` | 0 |
| 名前の後ろの `-u` は2つ目の引数として無視する | `sh scripts/greet.sh Alice -u` | `Hello, Alice!` | 0 |
| `-u` 以外の `-` で始まる第1引数は名前 | `sh scripts/greet.sh -x` | `Hello, -x!` | 0 |
| `-u` は第1引数の1つだけ取り除く | `sh scripts/greet.sh -u -u` | `HELLO, -U!` | 0 |
| テストはすべて合えば成功 | `sh scripts/greet.test.sh` | 8行の `ok - ...` | 0 |
| テストは1つでも違えば失敗 | `greet.sh` の出力を変えて `sh scripts/greet.test.sh` | 違う場合の `not ok - ...` と期待・実際 | 0 以外 |

名前の後ろの `-u`・`-x`・`-u -u` の例は振る舞いの説明であり、テストの8つの場合には含めない。

## Acceptance Criteria

- [ ] AC1（REQ-001）：`sh scripts/greet.sh -u` の標準出力が `HELLO, WORLD!` と改行で、終了コードが 0
- [ ] AC2（REQ-002）：`sh scripts/greet.sh -u Alice` の標準出力が `HELLO, ALICE!` と改行で、終了コードが 0
- [ ] AC3（REQ-003）：`sh scripts/greet.sh -u "Ada Lovelace"` の標準出力が `HELLO, ADA LOVELACE!` と改行
- [ ] AC4（REQ-004）：`sh scripts/greet.sh -u ""` の標準出力が `HELLO, !` と改行
- [ ] AC5（REQ-005）：`-u` を第1引数に置かない時、`sh scripts/greet.sh`・`Alice`・`"Ada Lovelace"`・`""` の出力が `Hello, world!`・`Hello, Alice!`・`Hello, Ada Lovelace!`・`Hello, !` で今と同じ
- [ ] AC6（REQ-006）：`sh scripts/greet.test.sh` が AC1〜AC5 の8つの場合を確かめ、すべて合えば終了コード 0、`greet.sh` の出力が1つでも違えば 0 以外で終わる
- [ ] AC7（REQ-007）：2つのファイルの1行目が `#!/bin/sh` で、dash（`/bin/sh`）で走らせて AC1〜AC6 を満たす。外のコマンドは `printf`・`tr`・`dirname`・`cd`・`pwd` だけ
- [ ] AC8（REQ-008）：2つのファイルのコード中のコメントが英語である

### Coverage

| ID | Status | 満たす所 |
| --- | --- | --- |
| REQ-001 | covered | TS1、AC1、テストの場合 5 |
| REQ-002 | covered | TS1、AC2、テストの場合 6 |
| REQ-003 | covered | TS1、AC3、テストの場合 7 |
| REQ-004 | covered | TS1（`${1-world}`）、AC4、テストの場合 8 |
| REQ-005 | covered | TS1（第1引数がちょうど `-u` の時だけ取り除く）、AC5、テストの場合 1〜4 |
| REQ-006 | covered | TS2、AC6 |
| REQ-007 | covered | TS1・TS2 の shebang と制約、AC7 |
| REQ-008 | covered | 制約、AC8 |

## Out Of Scope

- `-u` 以外のオプション（`-h`・`--help`・小文字にするオプション等）
- `getopts` による一般的なオプションの解釈：`--` での区切り、知らないオプションへのエラーと使い方の表示、`-u` の重ね書き（`-uu`）
- 名前の後ろに置いた `-u`（`greet.sh Alice -u`）を `-u` として扱う事。今の通り2つ目の引数として無視する
- `-u` という名前の人への挨拶（`--` で区切る手段は作らない）
- ASCII 以外の文字の大文字への変換を確かめる事（`tr` とロケールに任せ、AC にしない）
- CI（`.github/workflows/ci.yml`）や lefthook へのテストの組み込み

## Open Questions

人の答えが要る問いは無い。求めで決まらなかった点（`-u` の置き場・大文字にする範囲・`-u` と空の引数・`-u` 以外の `-` で始まる第1引数・ASCII 以外の文字）は、`docs/design/specs/greet-uppercase-option/design-candidate.md` の `Clarifying Questions` で、求めの字義と `-u` を付けない時の今の振る舞いを変えない事に従って決め、REQ-003〜REQ-005 と Example Mapping に書いた。

### Risks

- テストの確かめの関数は出力を `$(...)` で取るため、終わりの改行の有無と数は比べられない。AC1・AC2 の「改行」は `printf` の書式 `'Hello, %s!\n'` を `tr` に通しても保たれる。実装と確かめの段では、`sh scripts/greet.sh -u | od -c` 等で終わりが改行1つである事を確かめる
- `-u` の時の終了コードはパイプの最後の `tr` の物になる。`printf` が失敗しても終了コードに出ないが、`printf` の失敗は今の作りでも扱っておらず、通常は `tr` も 0 で終わる
- `tr '[:lower:]' '[:upper:]'` の振る舞いはロケールに依る。GNU の `tr` はマルチバイトの文字を変えないため、ASCII 以外の文字はそのまま出る事がある。テストは ASCII の文字だけを確かめる
