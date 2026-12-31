---
schema: gc.build.requirements.v1
workflow:
  id: gct-c1g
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
    - path: docs/design/specs/greet-uppercase-option/design.md
      hash: sha256:2264c2d9c043069e21295b3d67435a24c6e4dd94b5e99e10ccb2743d432b78e5
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006]
    - path: beads/gct-uol
      hash: bead:gct-uol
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
---

# 要件: greet-uppercase-option

- 依頼: bead `gct-uol`「Add -u upper-case option to scripts/greet.sh」
- 承認済みの設計: `docs/design/specs/greet-uppercase-option/design.md`
- ワークフローの根: `gct-c1g`（superpowers-build）
- 基のブランチ: `feat/add-greet-script`（`scripts/greet.sh` と `scripts/greet.test.sh` を足すブランチ。この作業はその上に積む）

## Problem Statement

`feat/add-greet-script` の `scripts/greet.sh` は、第 1 引数があれば `Hello, <name>!` を、引数がなければ `Hello, world!` を出すが、挨拶を大文字で出す手段がない。オプションの解釈もしないので、`-u` を渡すと `Hello, -u!` が出る。依頼は、`-u` オプションを足して挨拶を大文字で出せるようにし（名前あり・名前なしの両方）、その場合を `scripts/greet.test.sh` で確かめることを求める。2 つのファイルとも POSIX sh のまま保ち、`-u` を付けないときの振る舞いを変えてはならない。

## W6H

| 問い | 答え |
| --- | --- |
| Who（誰が使うか） | リポジトリの開発者と、テストを走らせるエージェント |
| What（何を作るか） | `scripts/greet.sh` の `-u` オプションと、`scripts/greet.test.sh` の `-u` の 2 件 |
| When（いつ使うか） | 挨拶を大文字で出したいとき。テストは `greet.sh` を変えたときに走らせる |
| Where（どこを変えるか） | `scripts/greet.sh` と `scripts/greet.test.sh`（`feat/add-greet-script` の上に積むブランチ） |
| Why（なぜ要るか） | 依頼（bead `gct-uol`）が求めるため |
| How（どう作るか） | 第 1 引数がちょうど `-u` のときだけ `upper=1` として `shift` し、名前は今と同じ決め方で決め、`printf` の出力を `tr '[:lower:]' '[:upper:]'` に通す（設計の案 A）。テストを先に足す（TDD） |
| How much（どれだけ作るか） | 2 つのファイルの変更。テストに足す場合は `-u Alice` と `-u` の 2 件 |

## User Stories

- 開発者として、`scripts/greet.sh -u Alice` を走らせて `HELLO, ALICE!` を得たい。名前を指した挨拶を大文字で出せるようにするため
- 開発者として、`scripts/greet.sh -u` を走らせて `HELLO, WORLD!` を得たい。名前がなくても大文字の挨拶が出るようにするため
- 開発者として、`-u` を付けずに `scripts/greet.sh` を使う今の呼び方が、そのままの出力を返し続けてほしい
- 開発者として、`sh scripts/greet.test.sh` を走らせて、既存の 2 件と `-u` の 2 件が正しく動くかを `ok`／`FAIL` の行と終了コードで知りたい

## Technical Stories

- 保守する者として、2 つのファイルを POSIX sh だけで書き続けたい。`/bin/sh` が dash である環境（Debian 12 を基にした開発環境）でも、他の POSIX sh でも動かせるようにするため
- 保守する者として、`getopts` を使わず、第 1 引数がちょうど `-u` かどうかだけを見てほしい。`getopts` は `greet.sh -x` を `Hello, -x!` でなくエラーに、`greet.sh --` を `Hello, --!` でなく `Hello, world!` に変えてしまい、「`-u` なしの振る舞いを変えない」という条件に反するため
- 保守する者として、大文字にする道具は環境に入っている coreutils の `tr` と POSIX の文字クラス（`[:lower:]`・`[:upper:]`）にしたい。`${name^^}` は bashism で、`awk` は `tr` で足りる所に重いため
- 保守する者として、テストの足し方を既存の `check '<name>' '<expected>' "$(sh "$dir/greet.sh" ...)"` の形に揃えたい
- 保守する者として、環境に入っていない道具（`shellcheck`・`checkbashisms`）を前提にしない確かめ方にしたい

## Behavior Requirements

| ID | 要件 |
| --- | --- |
| REQ-001 | `scripts/greet.sh` は、第 1 引数がちょうど `-u` のとき、それをオプションとして取り除き（`shift`）、残りの引数で今と同じ決め方（`$#` が 1 以上なら第 1 引数、0 なら `world`）で名前を決め、`printf 'Hello, %s!\n'` の出力を `tr '[:lower:]' '[:upper:]'` に通して、挨拶の行全体を大文字で標準出力へ出し、終了コード 0 で終わる。`-u` のあとに名前があれば、`greet.sh -u Alice` は `HELLO, ALICE!` を出す。`-u` のあとの空文字の引数も名前として扱い、`-u` のあとの 2 つ目の `-u` はオプションでなく名前として扱う。名前のあとの引数は今と同じく無視する |
| REQ-002 | `scripts/greet.sh` は、引数が `-u` だけのとき（`shift` のあとの `$#` が 0 のとき）、名前を `world` とし、`HELLO, WORLD!` の 1 行を標準出力へ出し、終了コード 0 で終わる |
| REQ-003 | `scripts/greet.sh` は、第 1 引数がちょうど `-u` でないとき（引数がない場合を含む）、どの引数の並びでも、出力と終了コードを `feat/add-greet-script` の `greet.sh` と同じに保つ。`-u` 以外の `-` で始まる引数（`-x`、`--`、`-U`、`-ux` 等）はオプションとして解釈せず、名前として扱う。第 2 引数以降の `-u` は今と同じく無視する |
| REQ-004 | `scripts/greet.test.sh` は、既存の 2 件（引数 `Alice` で `Hello, Alice!`、引数なしで `Hello, world!`）をそのまま残し、既存と同じ `check` の形で 2 件を足す: 引数 `-u Alice` で `HELLO, ALICE!`、引数 `-u` だけで `HELLO, WORLD!`。4 件とも合えば 4 つの `ok` の行を出して終了コード 0 で、1 件でも違えば `FAIL` の行と期待値・実際の値を出して終了コード 1 で終わる |
| REQ-005 | 2 つのファイルとも 1 行目が `#!/bin/sh` のまま、実行の権限を持ったままである。POSIX sh だけで書き、`[[ ]]`、配列、`local`、`$'...'`、`function` キーワード、`echo -e`、`${var^^}` 等の bashism を含まない。使う道具は環境に明示的に入れてあるもの（`sh`、coreutils の `tr` 等）に限る。`sh`（dash）でも `dash` でも同じ結果になる |
| REQ-006 | `scripts/greet.sh` の先頭のコメントは、使い方を `Usage: greet.sh [-u] [name]` とし、`-u` が挨拶全体を大文字で出すこと、`-u` は第 1 引数のときだけオプションとして扱うことを述べる。2 つのファイルのコメントは英語で書く |

## Example Mapping

### 規則: 第 1 引数の `-u` で、名前のある挨拶を大文字で出す（REQ-001）

- 例: `scripts/greet.sh -u Alice` → 標準出力 `HELLO, ALICE!`、終了コード 0
- 例: `scripts/greet.sh -u Alice Bob` → 標準出力 `HELLO, ALICE!`（名前のあとの引数は無視する）、終了コード 0
- 例: `scripts/greet.sh -u ''` → 標準出力 `HELLO, !`（空文字も名前として扱う）、終了コード 0。設計で決めた振る舞いだが、テストの対象には含めない（Out Of Scope を見よ）
- 例: `scripts/greet.sh -u -u` → 標準出力 `HELLO, -U!`（2 つ目の `-u` は名前として扱う）、終了コード 0。テストの対象には含めない

### 規則: `-u` だけなら world の挨拶を大文字で出す（REQ-002）

- 例: `scripts/greet.sh -u` → 標準出力 `HELLO, WORLD!`、終了コード 0

### 規則: 第 1 引数が `-u` でなければ振る舞いを変えない（REQ-003）

- 例: `scripts/greet.sh Alice` → 標準出力 `Hello, Alice!`、終了コード 0
- 例: `scripts/greet.sh` → 標準出力 `Hello, world!`、終了コード 0
- 例: `scripts/greet.sh -x` → 標準出力 `Hello, -x!`、終了コード 0（`-u` 以外の `-` で始まる引数は名前として扱う）
- 例: `scripts/greet.sh --` → 標準出力 `Hello, --!`、終了コード 0
- 例: `scripts/greet.sh Alice -u` → 標準出力 `Hello, Alice!`、終了コード 0（第 2 引数の `-u` は無視する）
- 例: `scripts/greet.sh ''` → 標準出力 `Hello, !`、終了コード 0

### 規則: テストは 4 件を確かめ、結果を終了コードで返す（REQ-004）

- 例: `greet.sh` が正しいとき、`sh scripts/greet.test.sh` → `ok` の行が 4 つ、終了コード 0
- 例: `-u` を足す前の `greet.sh`（TDD で先にテストを足した状態）のとき → `-u` の 2 件について `FAIL` の行と、期待値（`HELLO, ALICE!`・`HELLO, WORLD!`）と実際の値（`Hello, -u!` 等）を出し、終了コード 1。既存の 2 件は `ok` のまま
- 例: `greet.sh` が名前だけを大文字にして `Hello, ALICE!` を出すとき → `-u Alice` の件について `FAIL` を出し、終了コード 1

### 規則: POSIX sh だけで書く（REQ-005）

- 例: `sh scripts/greet.test.sh`（`/bin/sh` は dash）と `dash scripts/greet.test.sh` が同じ結果（4 件の `ok`、終了コード 0）になる
- 例: 2 つのファイルを REQ-005 の bashism の一覧に照らして読み、どれも含まない

### 規則: コメントは英語で `-u` を説明する（REQ-006）

- 例: `scripts/greet.sh` の先頭のコメントが、英語で `Usage: greet.sh [-u] [name]` と、`-u` の効果（挨拶全体を大文字で出す）と、`-u` を第 1 引数のときだけオプションとして扱うことを述べる

### 問い

- なし。人の答えが要る問いは残っていない

## Acceptance Criteria

| ID | Status | 受け入れの基準 |
| --- | --- | --- |
| REQ-001 | covered | `scripts/greet.sh -u Alice` が `HELLO, ALICE!` を出し、0 で終わる |
| REQ-002 | covered | `scripts/greet.sh -u`（名前なし）が `HELLO, WORLD!` を出し、0 で終わる |
| REQ-003 | covered | 第 1 引数に `-u` を付けないとき、`greet.sh Alice` → `Hello, Alice!`、`greet.sh` → `Hello, world!`、`greet.sh -x` → `Hello, -x!`、`greet.sh --` → `Hello, --!`、`greet.sh Alice -u` → `Hello, Alice!`、`greet.sh ''` → `Hello, !` を出し、どれも 0 で終わる（`feat/add-greet-script` の `greet.sh` と同じ） |
| REQ-004 | covered | `sh scripts/greet.test.sh` が既存の 2 件と `-u` の 2 件、合わせて 4 件の `ok` を出し、0 で終わる。`greet.sh` の出力が違えば `FAIL` を出し、0 以外で終わる |
| REQ-005 | covered | 2 つのファイルとも `#!/bin/sh` で始まり、実行の権限を持ち、bashism を含まず、`sh`（dash）と `dash` で同じ結果になる |
| REQ-006 | covered | `scripts/greet.sh` の先頭のコメントが `Usage: greet.sh [-u] [name]` と `-u` の効果・認める位置を英語で述べ、2 つのファイルのコメントが英語で書かれている |

### テストの期待

- TDD で進める。`scripts/greet.test.sh` に `-u` の 2 件を先に足し、今の `greet.sh` で 2 件が `FAIL` になり（`Hello, -u!` 等が出る）、0 以外で終わることを見てから、`scripts/greet.sh` を変える
- `sh scripts/greet.test.sh` と `dash scripts/greet.test.sh` で、4 件とも `ok` になり、終了コードが 0 になることを確かめる
- REQ-003 のうちテストにない場合（`-x`、`--`、`Alice -u`、`''`）は、手で走らせて出力と終了コードを確かめる
- `shellcheck`・`checkbashisms` は環境にないので使わない。bashism がないことは、REQ-005 の一覧に照らして読んで確かめる

### 制約

- POSIX sh だけで書く
- 環境に明示的に入れてある道具（`sh`、coreutils の `tr` 等）だけを使う
- 第 1 引数に `-u` を付けないときの出力と終了コードを、どの引数の並びでも変えない
- コメントは英語で書く（`.claude/rules/shared/code-comments.md`）
- `.claude/rules/shared/scripts-authoring.md` は「基本は bash」と定めるが、その `paths` は `.claude/` と lefthook の下に限られ、`scripts/` には当たらない。依頼が POSIX sh を求めるので、それに従う

### リスク

- `getopts` の慣習（`--` でオプションの終わりを示す、`-ux` のようなまとめ書き）を扱わないので、後でオプションを足すときは解釈の仕方を見直す必要がある。今回のオプションは `-u` だけで、`getopts` に移ると `-u` なしの振る舞いが変わるため、受け入れる
- `-u` のときの終了コードはパイプの最後の `tr` のものになり、`printf` が失敗しても 0 で終わりうる。標準出力へ 1 行を出すだけの `printf` が失敗する場面はまれなので、受け入れる
- ASCII 以外の文字（例: `é`）の大文字への変換は `tr` とロケールの扱いに任せ、保証しない
- REQ-003 のうち `-x`・`--`・`Alice -u`・`''` の場合はテストにないので、後の変更でこの振る舞いが変わっても自動では気づけない。依頼がテストに求めるのは `-u` の 2 件なので、受け入れる
- CI（`.github/workflows/ci.yml`）は Markdown の lint だけを走らせるので、`scripts/greet.test.sh` は手で走らせない限り走らない

## Out Of Scope

- `-u` 以外のオプション（`--help`、`--upper` 等の長い名前、`-l` 等）
- 不明なオプションをエラーにすること（`-u` なしの振る舞いを変えてしまうため）
- `-u` を第 2 引数以降の位置でオプションとして認めること
- `getopts` によるオプションの解釈（`--` の扱い、`-ux` のようなまとめ書き）
- ASCII 以外の文字を大文字にすることの保証
- `-u ''`・`-u -u`・`-u Alice Bob`、および REQ-003 の `-x`・`--`・`Alice -u`・`''` の場合のテスト（振る舞いは REQ-001・REQ-003 で決めるが、テストに足すのは依頼が求める `-u` の 2 件だけ）
- CI やフックにテストを組み込むこと
- `shellcheck`・`checkbashisms` 等、環境にない道具を入れること
- 別のテストの実行で作られたリモートのブランチ `feat/add-greet-upper-option` を使うこと（履歴が `feat/add-greet-script` と別で、今回の基ではない）

## Open Questions

- なし。依頼（bead `gct-uol`）がオプションの名前（`-u`）・効果（挨拶を大文字で出す）・効く場合（名前あり・名前なし）・テストに足す場合・POSIX sh という条件・「`-u` なしの振る舞いを変えない」という条件を決めており、依頼にない細部（`-u` を認める位置、`getopts` を使わないこと、大文字にする範囲と道具）は承認済みの設計 `docs/design/specs/greet-uppercase-option/design.md` で決めてある
