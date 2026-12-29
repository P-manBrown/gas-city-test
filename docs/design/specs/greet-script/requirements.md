---
schema: gc.build.requirements.v1
workflow:
  id: gct-mju
  formula: superpowers-build
methodology:
  pack: superpowers
  name: superpowers-brainstorming
producer:
  formula: superpowers-brainstorming
  stage: write-requirements-spec
  attempt: 2
status: approved
trace:
  upstream:
    - path: /private/tmp/gctest-65fd00/rigs/gct/docs/design/specs/greet-script/brainstorming/design-candidate.md
      hash: sha256:a307ad2a6fad3275829b496c9d9b6dcda6e3285beaa7c454e2ee21c9f8157750
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009]
    - path: /private/tmp/gctest-65fd00/rigs/gct/docs/design/specs/greet-script/brainstorming/design-approval.md
      hash: sha256:fcb898c7811fbe734b891b78aac0f1fd251c7f78b5077320116101020ecb6b80
    - path: beads/gct-q3b
      hash: bead:gct-q3b
    - path: /private/tmp/gctest-65fd00/rigs/gct/docs/design/specs/greet-script/brainstorming/spec-feedback-apply-attempt-1.md
      hash: sha256:6a5412d259d2fe9b03685359265b88237431be0a5678a153727b5ac72703e30e
    - path: /private/tmp/gctest-65fd00/rigs/gct/docs/design/specs/greet-script/brainstorming/spec-approval-attempt-1.md
      hash: sha256:3c03ae0fa6e7e4fa1181a2a290451468478a41ca613c9deded114019b429a2cf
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

# 求めの仕様: greet-script

- 対象: gct-q3b「Add scripts/greet.sh (POSIX sh greeting script) with scripts/greet.test.sh」
- ビルドの根: gct-mju（superpowers-build）
- 元の設計: `docs/design/specs/greet-script/brainstorming/design-candidate.md`（承認済み。gct-dvv、autonomous）
- 承認の要約: `docs/design/specs/greet-script/brainstorming/design-approval.md`
- 書いた回: attempt 2 / iteration 2。attempt 1の確かめ（`brainstorming/spec-review-attempt-1.md`）の必須の直しは反映の回（`brainstorming/spec-feedback-apply-attempt-1.md`）で入っており、この回はその直しを保ったまま確かめ直した
- 写し: `docs/superpowers/specs/`への写しは作らない。このリポジトリの設計の置き場所は`docs/design/specs/`で、この成果物がすでにリポジトリの中にあるため。このレーンではコミットしない

## Problem Statement

このリポジトリには、名前を受け取って挨拶を出す小さなスクリプトと、そのテストが無い。gct-q3bは、POSIX shの`scripts/greet.sh`（1つ目の引数があれば`Hello, <name>!`、引数が無ければ`Hello, world!`を出す）と、その2つの場合を確かめるPOSIX shの`scripts/greet.test.sh`を求めている。後の作業gct-dt5（`-u`のオプション）がこの作業の上に積まれるため、足しやすい形にしておく。

### 制約

- 2つのスクリプトはPOSIX shだけを使う。bashの機能を使わない。このリポジトリの`/bin/sh`はdash
- 外のテストの道具（bats・shunit2等）は使わない。devcontainerで入れていないため
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）
- Markdownはmarkdownlint-cli2（`.markdownlint-cli2.jsonc`）を通す。CIはMarkdownのlintだけを走らせる
- コードとして足す・変えるファイルは`scripts/greet.sh`と`scripts/greet.test.sh`の2つだけ。このビルドの設計・planの文書（`docs/design/specs/greet-script/`・`docs/design/plans/active/greet-script.md`）はこの限りでない

## W6H

- Who（誰が）: このリポジトリで挨拶のスクリプトを走らせる人と、その振る舞いを確かめる開発者。後の作業gct-dt5の実装者
- What（何を）: `scripts/greet.sh`（挨拶を出す本体）と`scripts/greet.test.sh`（本体の外から見た振る舞いを確かめるテスト）
- When（いつ）: `greet.sh`は手で走らせたとき。`greet.test.sh`は変更の後に開発者が手で走らせたとき（CIには足さない）
- Where（どこで）: リポジトリの`scripts/`。dash（`/bin/sh`）のある環境（devcontainer）。テストはどの作業ディレクトリから走らせても動く
- Why（なぜ）: gct-q3bの求めを満たし、gct-dt5が引数の扱いとテストの場合を足すだけで済む土台を作るため
- How（どうやって）: 案A（小さな本体と、外から呼ぶテスト）。本体は`$#`と`$1`を見て`printf`で1行を出す。テストは本体を別のプロセスとして直に実行し、標準出力と終了コードを期待と比べる
- How much（どこまで）: 引数なしと`Alice`の2つの場合だけを確かめる。オプションの解釈・CIのjob・shellcheckは足さない

## User Stories

- US-1: スクリプトを使う人として、`./scripts/greet.sh Alice`を走らせて`Hello, Alice!`を見たい。名前に向けた挨拶を得るため
- US-2: スクリプトを使う人として、引数なしで`./scripts/greet.sh`を走らせて`Hello, world!`を見たい。名前が無いときにも決まった挨拶を得るため
- US-3: 開発者として、`sh scripts/greet.test.sh`を走らせて、挨拶の振る舞いが正しいかを終了コードで知りたい。変更で振る舞いが壊れていないことを確かめるため

## Technical Stories

- TS-1: gct-dt5の実装者として、`greet.test.sh`に確かめる関数の呼び出しを1行足すだけで新しい場合を足したい。`-u`のテストを足しやすくするため
- TS-2: 開発者として、外の道具を入れずにテストを走らせたい。devcontainerにbats・shunit2が無いため
- TS-3: 開発者として、テストが本体を直に実行することで、実行権とshebangの誤りも拾いたい。`sh greet.sh`で呼ぶとそれらを見落とすため

## Behavior Requirements

### 本体: `scripts/greet.sh`

- REQ-001: `scripts/greet.sh`があり、実行権が付き、1行目のshebangが`#!/bin/sh`である。`set -eu`を付ける
- REQ-002: 引数の数（`$#`）が0なら、標準出力に`Hello, world!`と改行を出し、終了コード0で終わる
- REQ-003: 引数が1つ以上あれば、1つ目の引数（`$1`）を名前として、標準出力に`Hello, <name>!`と改行を出し、終了コード0で終わる
  - 2つ目より後の引数は無視する（求めは「its first argument」だけを言うため）
  - 1つ目の引数が空の文字列でも「引数がある」として扱い、`Hello, !`を出す（求めの「when no argument is given」を引数の数で読むため。`${1-world}`の形）
- REQ-004: 出力は`printf 'Hello, %s!\n' "$name"`の形で出し、`echo`は使わない。名前が`-n`で始まる・`\`を含む等のときにも、名前をそのまま出す

### テスト: `scripts/greet.test.sh`

- REQ-005: `scripts/greet.test.sh`があり、実行権が付き、1行目のshebangが`#!/bin/sh`である。自分の置き場所（`dirname -- "$0"`）から`greet.sh`の道を決め、`greet.sh`を直に実行する（`sh greet.sh`の形で呼ばない）。どの作業ディレクトリから走らせても同じ結果になる
- REQ-006: 次の2つの場合を確かめ、すべて合えば終了コード0、1つでも合わなければ終了コード1で終わる
  - 引数なし: 標準出力が`Hello, world!`、終了コードが0
  - 引数`Alice`: 標準出力が`Hello, Alice!`、終了コードが0
  - 場合ごとに、得た標準出力・終了コードを期待と比べる小さな関数を持つ。合わなければ、場合の名前・期待・実際を標準エラー出力に出し、失敗を数える
  - 標準出力は`$(...)`で受けて比べてよい。このとき末尾の改行は比べる対象にならない。REQ-002・REQ-003の改行は「テストの期待」の手の確かめで見る
  - `greet.sh`が無い・実行できないときも、その場合の失敗として数え、途中で黙って止まらずに1で終わる
  - 場合を足すときは、確かめる関数の呼び出しを1行足すだけで済む

### 2つのスクリプトに共通

- REQ-007: 2つのスクリプトはbashの機能を使わず、dash（`/bin/sh`）で動く。外のテストの道具を使わない
- REQ-008: コード中のコメントは英語で書く
- REQ-009: `-u`のオプション（大文字の出力）は足さない。コードとして足す・変えるファイルは`scripts/greet.sh`と`scripts/greet.test.sh`の2つだけ。このビルドの設計・planの文書（`docs/design/specs/greet-script/`・`docs/design/plans/active/greet-script.md`）はこの限りでない

### 受け入れた設計

- 案A（小さな本体と、外から呼ぶテスト）を採る。案B（bats・shunit2）は入れていない道具が要り、batsはbashのため採らない。案C（本体を関数にして`.`で読み込む）は、テストが本体の中の形に結びつき、実行権・shebangを確かめられないため採らない
- `greet.sh`には失敗の道が無い（引数の中身を問わず1行を出して0で終わる）

## Example Mapping

### 規則: 引数の数が0なら`world`に挨拶する（REQ-002）

- 例: `./scripts/greet.sh` → 標準出力`Hello, world!`（改行つき）、終了コード0

### 規則: 1つ目の引数に挨拶する（REQ-003・REQ-004）

- 例: `./scripts/greet.sh Alice` → 標準出力`Hello, Alice!`、終了コード0
- 例: `./scripts/greet.sh Alice Bob` → 標準出力`Hello, Alice!`、終了コード0（2つ目は無視）
- 例: `./scripts/greet.sh ''` → 標準出力`Hello, !`、終了コード0（空の文字列も引数として扱う）
- 例: `./scripts/greet.sh -n` → 標準出力`Hello, -n!`、終了コード0（`printf`のため名前をそのまま出す）

### 規則: テストは振る舞いの誤りを終了コードで知らせる（REQ-005・REQ-006）

- 例: 本体が正しいとき、リポジトリの根で`sh scripts/greet.test.sh` → 終了コード0
- 例: 本体が正しいとき、`scripts/`の中で`./greet.test.sh` → 終了コード0
- 例: 本体の出力をわざと変えたとき（例: `Hi, %s!`）→ 標準エラー出力に場合の名前・期待・実際が出て、終了コード1
- 例: 本体に実行権が無いとき → その場合の失敗として数えられ、終了コード1

### 問い（決めた事）

- 空の文字列の引数は「引数がある」とする。2つ目より後の引数は無視する。どちらも求めの文言から決めた。テストで確かめる場合は求めの2つ（引数なし・`Alice`）だけとし、上のそのほかの例は実装の確かめに使う

## Acceptance Criteria

1. `scripts/greet.sh`があり、実行権が付き、shebangが`#!/bin/sh`（REQ-001）
2. `./scripts/greet.sh`が`Hello, world!`と改行を出し、0で終わる（REQ-002）
3. `./scripts/greet.sh Alice`が`Hello, Alice!`と改行を出し、0で終わる（REQ-003・REQ-004）
4. `scripts/greet.test.sh`があり、実行権が付き、shebangが`#!/bin/sh`で、上の2つの場合を確かめる（REQ-005・REQ-006）
5. `sh scripts/greet.test.sh`と`./scripts/greet.test.sh`が、リポジトリの根からも別の作業ディレクトリ（例: `scripts/`の中）からも0で終わる（REQ-005）
6. `greet.sh`の出力が期待と違うとき、`greet.test.sh`が0以外（1）で終わる（REQ-006）
7. 2つのスクリプトがbashの機能を使わず、dash（`/bin/sh`）で動く（REQ-007）
8. コード中のコメントが英語（REQ-008）
9. `-u`のオプションは足しておらず、コードとして足した・変えたファイルは2つのスクリプトだけ（このビルドの設計・planの文書は除く）（REQ-009）

### テストの期待

- 実装の後に、リポジトリの根から`sh scripts/greet.test.sh`と`./scripts/greet.test.sh`を走らせ、0で終わることを確かめる
- `scripts/`の中から`./greet.test.sh`を走らせ、0で終わることを確かめる
- `dash scripts/greet.test.sh`で走らせ、dashで動くことを確かめる
- `greet.sh`の出力をわざと変えて`greet.test.sh`が1で終わることを確かめ、変えた物を戻す
- `ls -l`で2つのファイルの実行権を確かめ、`head -n 1`でshebangを確かめる
- `./scripts/greet.sh | od -c`と`./scripts/greet.sh Alice | od -c`の末尾が`\n`で、改行が1つだけ付くことを手で確かめる（`greet.test.sh`は末尾の改行を比べないため。AC 2・3）

### 危うい点

- 実行権がgitに載らない: 実行権を付けずにコミットすると、AC 1・4・5が崩れる。コミットの前に`git ls-files -s scripts/`でモードが`100755`であることを確かめる
- bashの機能が紛れ込む: devcontainerのシェルで走らせるとbashの機能でも動いてしまうことがある。`dash`で明示的に走らせて確かめる
- `set -eu`とテストの中の失敗: テストで`set -e`を使うと、本体の失敗で途中で止まり、REQ-006（黙って止まらない）に反しうる。本体の終了コードは`if`・`||`等で受け取り、止まらない形にする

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
| REQ-009 | covered |

## Out Of Scope

- `-u`のオプションと大文字の出力（gct-dt5の範囲）
- オプションの解釈（`-h`・`--help`等）、2つ目より後の引数の扱いの工夫
- CIへのシェルのテストのjobの追加、shellcheckの導入
- ARCHITECTURE.md・READMEの更新
- `docs/superpowers/specs/`への設計の写し

## Open Questions

- 無い。人の答えが要る問いは無く、曖昧な点（空の文字列の引数、2つ目より後の引数）は求めの文言から決め、「Example Mapping」の「問い（決めた事）」に記録した
