---
schema: gc.build.requirements.v1
workflow:
  id: gct-v2r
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
    - path: /private/tmp/gctest-65fd00/rigs/gct/docs/design/specs/greet-uppercase-option/brainstorming/design.md
      hash: sha256:7c7db469814bc8a4ee5a7e2f33a3f4ded255c5e8db0218d71208c287576bc941
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: /private/tmp/gctest-65fd00/rigs/gct/docs/design/specs/greet-uppercase-option/brainstorming/design-approval.md
      hash: sha256:5f0ca0e07cf2c8f539b43c9d3c32d2672648ea0d701f1f594548fd59fcaf66c5
    - path: beads/gct-dt5
      hash: bead:gct-dt5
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

# 求めの仕様: greet-uppercase-option

- 対象: gct-dt5「Add -u option to scripts/greet.sh for an upper-case greeting」
- ビルドの根: gct-v2r（superpowers-build）
- 元の設計: `docs/design/specs/greet-uppercase-option/brainstorming/design.md`（承認済み。gct-9vi、autonomous）
- 承認の要約: `docs/design/specs/greet-uppercase-option/brainstorming/design-approval.md`
- 土台のブランチ: `feat/greet-script`（gct-q3b・gct-mjuの作業。`scripts/greet.sh`と`scripts/greet.test.sh`を足す）。この作業はその上に積む
- 書いた回: attempt 1 / iteration 1（lane bead: gct-99i）
- 写し: `docs/superpowers/specs/`への写しは作らない。このリポジトリの設計の置き場所は`docs/design/specs/`で、この成果物がすでにリポジトリの中にあるため。このレーンではコミットしない

## Problem Statement

`feat/greet-script`の`scripts/greet.sh`は、1つ目の引数があれば`Hello, <name>!`、引数が無ければ`Hello, world!`を出す。挨拶を大文字で出す手立てが無い。gct-dt5は、`scripts/greet.sh`に`-u`のオプションを足して挨拶を大文字で出すことと、その場合を`scripts/greet.test.sh`に足すことを求めている。

### 制約

- 2つのスクリプトはPOSIX shだけを使う。bashの機能を使わない。このリポジトリの`/bin/sh`はdash。使うコマンドもPOSIXのもの（`tr`）に限る
- 外のテストの道具（bats・shunit2等）は使わない。テストは今の`check`の関数の形に場合を足す
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）
- `-u`を付けないときの今の振る舞い（土台の作業の受け入れの基準）を壊さない
- 1つの計画を1つのPRにし、PRは`feat/greet-script`の上に積む（City rules 1）
- コードとして変えるファイルは`scripts/greet.sh`と`scripts/greet.test.sh`の2つだけ。このビルドの設計・計画の文書（`docs/design/specs/greet-uppercase-option/`・`docs/design/plans/active/greet-uppercase-option.md`）はこの限りでない

## W6H

- Who（誰が）: 挨拶のスクリプトを走らせる人と、その振る舞いを確かめる開発者
- What（何を）: `scripts/greet.sh`の`-u`のオプション（挨拶の1行を大文字で出す）と、`scripts/greet.test.sh`の`-u`の場合
- When（いつ）: `greet.sh`は手で走らせたとき。`greet.test.sh`は変更の後に開発者が手で走らせたとき（CIには足さない）
- Where（どこで）: リポジトリの`scripts/`。dash（`/bin/sh`）のある環境（devcontainer）。テストはどの作業ディレクトリから走らせても動く
- Why（なぜ）: gct-dt5の求め（「prints the greeting in upper case」）を満たすため
- How（どうやって）: 設計の案A。1つ目の引数がちょうど`-u`かを`case`で見て、そうなら印を立てて`shift`する。名前は今と同じく`${1-world}`で決め、挨拶の1行を`printf`で作り、`-u`のときだけ`LC_ALL=C tr '[:lower:]' '[:upper:]'`に通して出す
- How much（どこまで）: `-u`の1つだけ。1つ目の位置だけを見る。ASCIIの`a`〜`z`だけを大文字にする。ほかのオプション・`--`・エラーの扱いは足さない

## User Stories

- US-1: スクリプトを使う人として、`./scripts/greet.sh -u Alice`を走らせて`HELLO, ALICE!`を見たい。大文字の挨拶を得るため
- US-2: スクリプトを使う人として、`./scripts/greet.sh -u`を走らせて`HELLO, WORLD!`を見たい。名前が無いときにも大文字の挨拶を得るため
- US-3: スクリプトを使う人として、`-u`を付けないときは今と同じ挨拶（`Hello, Alice!`・`Hello, world!`）を見たい。今の使い方が崩れないため

## Technical Stories

- TS-1: 開発者として、`sh scripts/greet.test.sh`を走らせて、`-u`の振る舞いと今の振る舞いの両方が正しいかを終了コードで知りたい。変更で振る舞いが壊れていないことを確かめるため
- TS-2: 開発者として、`-u`の場合を`check`の呼び出しを足すだけで加えたい。テストの関数と終わり方を変えずに済ませるため
- TS-3: 開発者として、大文字への変換が地域の設定（locale）で変わらないことを望む。どの環境でも同じ出力を得るため（`LC_ALL=C`）

## Behavior Requirements

### 本体: `scripts/greet.sh`

- REQ-001: 1つ目の引数がちょうど`-u`なら、大文字の印を立て、その引数を取り除く（`shift`）。そのあとの引数から、今と同じ規則（`${1-world}`）で名前を決める
  - `-u`だけ: 名前は`world`
  - `-u Alice`: 名前は`Alice`
  - `-u ""`: 名前は空の文字列（出力は`HELLO, !`）。今の「空の文字列も名前とする」に揃える
  - `-u Alice Bob`: 名前は`Alice`（2つ目より後は今と同じく無視する）
- REQ-002: 大文字の印が立っているとき、挨拶の1行全体（`Hello`も名前も）を大文字にして標準出力に出し、終了コード0で終わる
  - 大文字への変換は`LC_ALL=C tr '[:lower:]' '[:upper:]'`で行う。ASCIIの`a`〜`z`だけを`A`〜`Z`にし、ほかのバイトはそのまま通す
  - 末尾の改行は1つだけ
- REQ-003: 1つ目の引数が`-u`でない（引数が無いときを含む）とき、振る舞いは今と全く同じ
  - 引数なし: `Hello, world!`
  - `Alice`: `Hello, Alice!`
  - `Alice -u`: `Hello, Alice!`（`-u`は1つ目の位置だけで見る）
  - `-x`: `Hello, -x!`（知らないオプションはエラーにせず、今と同じく名前として出す）
  - `""`: `Hello, !`
  - どれも終了コード0
- REQ-004: 出力は今と同じく`printf`で作り、`echo`は使わない。`set -eu`・shebang（`#!/bin/sh`）・実行権は今のまま。新しい失敗の道（エラーで終わる場合）は足さない。頭のコメント（英語）を`-u`のことも書く形に直す

### テスト: `scripts/greet.test.sh`

- REQ-005: 今の2つの場合（「no argument」・「argument Alice」）はそのまま残し、`check`の呼び出しを次の3つ足す
  - 「option -u without name」: 引数`-u` → 標準出力`HELLO, WORLD!`、終了コード0
  - 「option -u with Alice」: 引数`-u Alice` → 標準出力`HELLO, ALICE!`、終了コード0
  - 「-u after name is ignored」: 引数`Alice -u` → 標準出力`Hello, Alice!`、終了コード0
  - `check`の関数と全体の終わり方（すべて合えば0、1つでも合わなければ1）は変えない

### 2つのスクリプトに共通

- REQ-006: 2つのスクリプトはbashの機能を使わず、dash（`/bin/sh`）で動く。使うコマンドはPOSIXのもの（`tr`）だけ。外のテストの道具を使わない
- REQ-007: コード中のコメントは英語で書く
- REQ-008: コードとして変えるファイルは`scripts/greet.sh`と`scripts/greet.test.sh`の2つだけ（このビルドの設計・計画の文書は除く）。新しいファイルは足さない。「Out Of Scope」のもの（ほかのオプション・`--`・エラーの扱い・CIのjob等）は足さない

### 受け入れた設計

- 案A（`case`で1つ目の引数が`-u`かを見て`shift`し、出力を`tr`で大文字にする）を採る
- 案B（`getopts`）は採らない。知らないオプション（`-x`）がエラーになり、`-`で始まる名前（`-n`等）の今の振る舞いが変わり、エラーの文言・終了コード・使い方の表示を決める必要が出て、求めの範囲を超えるため
- 案C（`tr`を使わず、シェルだけで1文字ずつ置き換える）は採らない。行が大きく増えて読みにくく、`tr`はPOSIXのコマンドで得が無いため
- 避けられない変化: `-u`という名前での挨拶（今の`Hello, -u!`）はできなくなる。`-u`をオプションにする求めから避けられず、`--`は求めに無いため足さない

## Example Mapping

### 規則: 1つ目の引数がちょうど`-u`なら、挨拶を大文字で出す（REQ-001・REQ-002）

- 例: `./scripts/greet.sh -u` → 標準出力`HELLO, WORLD!`（改行1つ）、終了コード0
- 例: `./scripts/greet.sh -u Alice` → 標準出力`HELLO, ALICE!`（改行1つ）、終了コード0
- 例: `./scripts/greet.sh -u ''` → 標準出力`HELLO, !`、終了コード0
- 例: `./scripts/greet.sh -u Alice Bob` → 標準出力`HELLO, ALICE!`、終了コード0
- 例: `./scripts/greet.sh -u -u` → 標準出力`HELLO, -U!`、終了コード0（1つ目だけをオプションとし、2つ目の`-u`は名前）

### 規則: 1つ目の引数が`-u`でなければ、今と同じ（REQ-003）

- 例: `./scripts/greet.sh` → `Hello, world!`、終了コード0
- 例: `./scripts/greet.sh Alice` → `Hello, Alice!`、終了コード0
- 例: `./scripts/greet.sh Alice -u` → `Hello, Alice!`、終了コード0
- 例: `./scripts/greet.sh -x` → `Hello, -x!`、終了コード0
- 例: `./scripts/greet.sh -U` → `Hello, -U!`、終了コード0（ちょうど`-u`だけをオプションとする）

### 規則: テストは`-u`の振る舞いの誤りを終了コードで知らせる（REQ-005）

- 例: `greet.sh`を変える前に`-u`の場合を足して走らせる → 「option -u without name」・「option -u with Alice」が失敗し（今は`Hello, -u!`を出す）、終了コード1
- 例: `greet.sh`を変えたあと → すべての場合が合い、終了コード0

### 問い（決めた事）

- 大文字にする範囲は挨拶の1行全体。求めの「prints the greeting in upper case」は名前だけとは言わないため
- `-u`は1つ目の引数のときだけオプションとする。オプションを名前より前に置くのが慣わしで、今の「2つ目より後の引数は無視する」を変えずに済むため
- 知らないオプションはエラーにしない。求めは`-u`を足すことだけで、今の振る舞いを変える求めは無いため
- 大文字への変換はASCIIだけ（`LC_ALL=C`）。地域の設定で結果が変わらないようにするため。ASCIIのほかの文字の扱いは求めに無い
- テストで確かめる場合は「REQ-005」の3つとし、上のそのほかの例（`-u ''`・`-u -u`・`-x`・`-U`等）は実装の手の確かめに使う

## Acceptance Criteria

1. `./scripts/greet.sh -u`が`HELLO, WORLD!`と改行を出し、0で終わる（REQ-001・REQ-002）
2. `./scripts/greet.sh -u Alice`が`HELLO, ALICE!`と改行を出し、0で終わる（REQ-001・REQ-002）
3. `-u`を付けないときの振る舞いが今のまま: `./scripts/greet.sh`は`Hello, world!`、`./scripts/greet.sh Alice`は`Hello, Alice!`、`./scripts/greet.sh Alice -u`は`Hello, Alice!`を出し、どれも0で終わる（REQ-003・REQ-004）
4. `scripts/greet.test.sh`が、今の2つの場合に加えて、`-u`・`-u Alice`・`Alice -u`の3つの場合を確かめる（REQ-005）
5. `sh scripts/greet.test.sh`が、リポジトリの根からも別の作業ディレクトリ（例: `scripts/`の中）からも0で終わる。`greet.sh`の`-u`の出力が期待と違うときは0以外（1）で終わる（REQ-005）
6. 2つのスクリプトがbashの機能を使わず、dash（`/bin/sh`）で動く。使うコマンドはPOSIXのもの（REQ-006）
7. コード中のコメントが英語（REQ-007）
8. 変えたファイルは`scripts/greet.sh`と`scripts/greet.test.sh`だけ（このビルドの設計・計画の文書は除く）（REQ-008）

### テストの期待

- TDD: 先に`greet.test.sh`に`-u`の場合を足し、`greet.sh`を変える前に走らせて、「option -u without name」・「option -u with Alice」が失敗し、終了コード1になることを確かめる
- `greet.sh`を変えたあと、リポジトリの根から`sh scripts/greet.test.sh`と`./scripts/greet.test.sh`を走らせ、0で終わることを確かめる
- `scripts/`の中から`./greet.test.sh`を走らせ、0で終わることを確かめる
- `dash scripts/greet.test.sh`で走らせ、dashで動くことを確かめる
- `./scripts/greet.sh -u | od -c`と`./scripts/greet.sh -u Alice | od -c`の末尾が`\n`で、改行が1つだけ付くことを手で確かめる（`check`は`$(...)`で出力を受けるため、末尾の改行を比べない。AC 1・2）
- 「Example Mapping」のそのほかの例（`-u ''`・`-u -u`・`-x`・`-U`・`-u Alice Bob`）を手で走らせ、期待どおりの出力になることを確かめる
- `git diff --name-only feat/greet-script`で、変えたコードのファイルが2つだけであることを確かめる（AC 8）

### 危うい点

- `set -eu`と`${1-}`: `set -u`のもとで引数が無いときに`$1`をそのまま見ると止まる。`case`では`${1-}`の形で見る
- パイプと終了コード: `printf ... | tr ...`の終了コードは`tr`のものだけになり、`set -e`は`printf`の失敗を拾わない（`pipefail`はPOSIXの範囲で使わない）。`printf`にも`tr`にも考える失敗の道は無いため、この形で許す
- 地域の設定: `LC_ALL=C`を付けないと、環境によって`[:lower:]`の範囲が変わりうる。`tr`の呼び出しに`LC_ALL=C`を付ける
- 実行権: 本体を書き換えるときに実行権が落ちると、テスト（本体を直に実行する）が崩れる。コミットの前に`git ls-files -s scripts/`でモードが`100755`のままであることを確かめる

### 網羅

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

- `-u`のほかのオプション（`-h`・`--help`・`--upper`等）、使い方の表示
- 知らないオプションをエラーにすること
- `--`によるオプションの終わりの印（`-u`という名前で挨拶する手立て）
- 2つ目より後の位置での`-u`の解釈（`Alice -u`で大文字にすること）
- ASCIIのほかの文字（`é`・かな等）の大文字への変換
- CIへのシェルのテストのjobの追加、shellcheckの導入
- README・ARCHITECTURE.mdの更新
- `docs/superpowers/specs/`への設計の写し

## Open Questions

- 無い。人の答えが要る問いは無く、曖昧な点（大文字にする範囲・`-u`の位置・知らないオプション・ASCIIのほかの文字）は求めの文言と今の振る舞いから決め、「Example Mapping」の「問い（決めた事）」に記録した
