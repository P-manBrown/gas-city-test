---
schema: gc.build.plan.v1
workflow:
  id: gct-sce
  formula: superpowers-build
methodology:
  pack: superpowers
  name: superpowers-writing-plans
producer:
  formula: superpowers-build
  stage: plan
  attempt: 1
status: approved
trace:
  upstream:
    - path: docs/design/specs/greet-uppercase-option/requirements.md
      hash: sha256:8e05c87369a72ac88c6af11ca9a55f872093c37f3e3032f7348da9db1e3dbc16
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007]
    - path: docs/design/specs/greet-uppercase-option/design-candidate.md
      hash: sha256:ecdd3b73736a4835a3527e18ac6c84e5dc95e603bf3d5f8b2d0115fe480d9d30
    - path: beads/gct-1pw
      hash: bead:gct-1pw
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
      status: out_of_scope
      rationale: 要件（docs/design/specs/greet-uppercase-option/requirements.md）が CI と lefthook への組み込みを範囲の外とした。今の CI にまとめ役のジョブ checks が無く、その用意はこの依頼の範囲の外にある
---

# greet-uppercase-option の実装計画

Spec: docs/design/specs/greet-uppercase-option

> **エージェントの作業者へ:** この計画は `### Task N` の節ごとに実装の仕事へ分けられる。手順はチェックボックス（`- [ ]`）で進み具合を追う。

**Goal:** `scripts/greet.sh` に、挨拶の 1 行全体を大文字で出す `-u` のオプションを足し、`scripts/greet.test.sh` に `-u` の 2 つの場合を足す。

**Architecture:** `greet.sh` は、1 つ目の引数がちょうど `-u` のときだけ大文字の印を立てて `shift` し、残りの引数で今までどおり名前を決める。印が立っていれば、今までどおり `printf` で作った 1 行を `tr '[:lower:]' '[:upper:]'` に通して出す。`greet.test.sh` は今の `check` の関数をそのまま使い、場合を 2 つ足すだけにする。

**Tech Stack:** POSIX sh（dev container の `/bin/sh` は `dash`）と、POSIX の標準のコマンド（`printf`・`tr`・`dirname`）だけ。テストの枠組みは使わない。

---

## Summary

要件 `docs/design/specs/greet-uppercase-option/requirements.md` の REQ-001〜REQ-006 を、1 つの実装の仕事（Task 1）で満たす。設計は `docs/design/specs/greet-uppercase-option/design-candidate.md` の Approaches の A（1 つ目の引数がちょうど `-u` のときだけオプションとして受ける）を採る。新しいファイルは足さず、既存の 2 つのファイルを直す。

| ファイル | 変える事 |
| --- | --- |
| `scripts/greet.sh` | 1 つ目の引数がちょうど `-u` なら `shift` し、挨拶の 1 行全体を大文字で出す（`HELLO, ALICE!`・`HELLO, WORLD!`）。`-u` を付けないときの振る舞いは変えない。先頭のコメントに `-u` の振る舞いを足す |
| `scripts/greet.test.sh` | `-u Alice` と `-u` だけの 2 つの場合を足す。今の `check` の関数と 2 つの場合は変えない。先頭のコメントに `-u` の場合を足す |

2 つのファイルは一緒に変わる（テストとその対象）ので、同じ仕事の同じコミットに入れる。REQ-007（CI と lefthook への組み込み）は範囲の外にする。

この計画の後の流れ（計画のレビュー・仕事への分割・実装・レビュー・公開）は、このワークフロー（`superpowers-build`）の段が受け持つ。ここでの `### Task N` は、実装の段が行うソースの仕事だけを書く。

## Current System

- 土台はブランチ `feat/greet-script`（コミット `0be9434 feat: add POSIX sh greeting script with its test`）。この仕事のブランチは、その上に積む
- `scripts/greet.sh`（実行の権限あり）の今の中身:

  ```sh
  #!/bin/sh
  # Prints "Hello, <name>!" for the first argument, or "Hello, world!" without arguments.

  if [ "$#" -eq 0 ]; then
    name=world
  else
    name=$1
  fi
  printf 'Hello, %s!\n' "$name"
  ```

  オプションは 1 つも無く、`-u`・`-n` 等の `-` で始まる引数も名前として扱う（今は `sh scripts/greet.sh -u Alice` が `Hello, -u!` を出す）。2 つ目以降の引数は無視する

- `scripts/greet.test.sh`（実行の権限あり）は、`check <場合の名前> <期待の行> [greet.sh の引数...]` の関数で、自分の場所（`dirname -- "$0"`）の `greet.sh` を `sh` で走らせ、標準出力（末尾の改行を含む）と終了コード 0 を比べる。場合は次の 2 つで、1 つでも落ちれば 1 で終わる

  ```sh
  check 'greets the given name' 'Hello, Alice!' Alice
  check 'greets world without arguments' 'Hello, world!'
  ```

- 2 つのファイルの先頭のコメントは英語で、`-u` には触れていない
- CI（`.github/workflows/ci.yml`）は markdownlint のジョブだけを走らせる。シェルのテストを走らせるジョブも、まとめ役のジョブ `checks` も無い
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）
- コミットは `git-spice-workflow` skill に従い、`git-spice commit create` で、英語の Conventional Commits の文で作る

## Proposed Implementation

### Task 1: `scripts/greet.sh` の `-u` のオプションと、`scripts/greet.test.sh` の `-u` の場合

**Files:**

- Modify: `scripts/greet.test.sh`（2 行目の先頭のコメントと、末尾の `check` の並び）
- Modify: `scripts/greet.sh`（ファイル全体）

**満たす要件:** REQ-001・REQ-002・REQ-003・REQ-004・REQ-005・REQ-006（AC1〜AC6）

**Acceptance Criteria:**

- AC1: `sh scripts/greet.sh -u Alice` が標準出力に `HELLO, ALICE!` と改行だけを出し、終了コード 0 で終わる
- AC2: `sh scripts/greet.sh -u` が標準出力に `HELLO, WORLD!` と改行だけを出し、終了コード 0 で終わる
- AC3: `-u` を付けないときの振る舞いが変わらない。`sh scripts/greet.sh Alice` は `Hello, Alice!`、`sh scripts/greet.sh` は `Hello, world!`、`sh scripts/greet.sh Alice -u` は `Hello, Alice!`、`sh scripts/greet.sh -n` は `Hello, -n!` を出し、どれも終了コード 0 で終わる。`sh scripts/greet.sh -u -u` は `HELLO, -U!` を出す
- AC4: `scripts/greet.test.sh` が今の 2 つの場合と AC1・AC2 の 2 つの場合を確かめ、すべて通れば 0、1 つでも落ちれば 1 で終わる
- AC5: 2 つのファイルは `#!/bin/sh` で始まり、bash の機能を使わず、実行の権限を保つ。`dash` で走らせても AC1〜AC4 が成り立つ
- AC6: 2 つのファイルのコード中のコメントは英語で書かれ、先頭のコメントが `-u` の振る舞い・場合を含む

- [ ] **Step 1: 落ちるテストを書く**

  `scripts/greet.test.sh` の 2 行目の先頭のコメントを、次の 2 行に置き換える（3 行目の `# Exits 0 when every case passes and 1 when any case fails.` はそのまま残す）。

  今:

  ```sh
  # Tests for greet.sh: the greeting with a name and without arguments.
  ```

  後:

  ```sh
  # Tests for greet.sh: the greeting with a name and without arguments,
  # and the upper-case greeting with -u, with a name and without one.
  ```

  末尾の `check` の並びに、今の 2 行の後ろへ次の 2 行を足す。`check` の関数と、今の 2 つの場合は変えない。

  ```sh
  check 'greets the given name' 'Hello, Alice!' Alice
  check 'greets world without arguments' 'Hello, world!'
  check 'greets the given name in upper case with -u' 'HELLO, ALICE!' -u Alice
  check 'greets world in upper case with only -u' 'HELLO, WORLD!' -u
  ```

  直した後のファイルの末尾は次のとおりになる。

  ```sh
  check 'greets the given name' 'Hello, Alice!' Alice
  check 'greets world without arguments' 'Hello, world!'
  check 'greets the given name in upper case with -u' 'HELLO, ALICE!' -u Alice
  check 'greets world in upper case with only -u' 'HELLO, WORLD!' -u

  if [ "$failures" -ne 0 ]; then
    exit 1
  fi
  ```

  書き方の決まり:

  - 足す場合は、依頼が求める `-u` の 2 つ（名前あり・名前なし）だけにする（REQ-004）。Example Mapping のほかの例は Step 7 で手で確かめる
  - ファイルの実行の権限は、中身を直しても変わらない。`chmod` は要らない

- [ ] **Step 2: テストを走らせ、落ちる事を確かめる**

  Run: `sh scripts/greet.test.sh; echo "exit=$?"`

  Expected: 今の `greet.sh` は `-u` を名前として扱うので、`-u` の 2 つの場合が落ち、終了コードは 1。標準出力は次のとおり。

  ```text
  ok - greets the given name
  ok - greets world without arguments
  not ok - greets the given name in upper case with -u
  not ok - greets world in upper case with only -u
  exit=1
  ```

  標準エラー出力には、落ちた 2 つの場合ごとに、期待値（`HELLO, ALICE!`・`HELLO, WORLD!`）と実際の出力（どちらも `actual (exit 0): Hello, -u!`）が出る。

- [ ] **Step 3: 通すための最小の実装を書く**

  `scripts/greet.sh` の中身を、次の内容に置き換える。実行の権限は変わらないので、`chmod` は要らない。

  ```sh
  #!/bin/sh
  # Prints "Hello, <name>!" for the first argument, or "Hello, world!" without arguments.
  # When the first argument is exactly -u, it is removed and the whole line is
  # printed in upper case ("HELLO, <NAME>!"); -u in any later position is a name
  # or is ignored, like any other argument.

  upper=false
  if [ "$#" -gt 0 ] && [ "$1" = -u ]; then
    upper=true
    shift
  fi

  if [ "$#" -eq 0 ]; then
    name=world
  else
    name=$1
  fi

  if [ "$upper" = true ]; then
    printf 'Hello, %s!\n' "$name" | tr '[:lower:]' '[:upper:]'
  else
    printf 'Hello, %s!\n' "$name"
  fi
  ```

  書き方の決まり:

  - `-u` を受けるのは、1 つ目の引数がちょうど `-u` のときだけ。受けた `-u` は 1 つだけ `shift` で除く。`-u -u` の 2 つ目の `-u` は名前になる（REQ-003）
  - `getopts` は使わない。`-n` 等の `-` で始まる 1 つ目の引数を今までどおり名前として扱うため（REQ-003・REQ-005。設計の Approaches の B を採らない）
  - 「名前が無い」は、`shift` の後の引数の数が 0（`$# -eq 0`）のときだけにする。`-u ''` は空の文字列を名前にして `HELLO, !` を出す（REQ-001・REQ-002）
  - 大文字にするのは、名前だけでなく `Hello` を含む行全体（REQ-001）。`a-z` の範囲の書き方はロケールで意味が変わり得るので、文字の類 `[:lower:]`・`[:upper:]` を使う
  - 大文字にするときの終了コードはパイプの最後の `tr` のものになる。`printf` と `tr` は失敗しない前提で受け入れる（REQ-003）
  - `-u` を付けないときは、今と同じ `printf 'Hello, %s!\n' "$name"` の 1 行だけを走らせる（REQ-003）

- [ ] **Step 4: テストを走らせ、通る事を確かめる**

  Run: `sh scripts/greet.test.sh; echo "exit=$?"`

  Expected:

  ```text
  ok - greets the given name
  ok - greets world without arguments
  ok - greets the given name in upper case with -u
  ok - greets world in upper case with only -u
  exit=0
  ```

- [ ] **Step 5: 走らせ方と環境の違いでも通る事を確かめる**

  Run:

  ```sh
  dash scripts/greet.test.sh; echo "exit=$?"
  ./scripts/greet.test.sh; echo "exit=$?"
  (cd /tmp && sh "$OLDPWD/scripts/greet.test.sh"; echo "exit=$?")
  ```

  Expected: 3 つとも、Step 4 と同じ 4 行の `ok` と `exit=0` を出す。

- [ ] **Step 6: `-u` の場合が落ちたときに 1 で終わる事を確かめる**

  リポジトリのファイルは変えず、一時のディレクトリへ写した `greet.sh` から大文字にする部分（`| tr ...`）を除いて確かめる。

  Run:

  ```sh
  tmp=$(mktemp -d)
  cp scripts/greet.test.sh "$tmp/"
  sed 's/ | tr .*$//' scripts/greet.sh > "$tmp/greet.sh"
  sh "$tmp/greet.test.sh"; echo "exit=$?"
  rm -rf "$tmp"
  ```

  Expected: 標準出力は次のとおり。標準エラー出力には、落ちた 2 つの場合ごとに、期待値（`HELLO, ALICE!`・`HELLO, WORLD!`）と実際の出力（`Hello, Alice!`・`Hello, world!`）が出る。

  ```text
  ok - greets the given name
  ok - greets world without arguments
  not ok - greets the given name in upper case with -u
  not ok - greets world in upper case with only -u
  exit=1
  ```

- [ ] **Step 7: Example Mapping の振る舞いと、ファイルの形を確かめる**

  Run:

  ```sh
  sh scripts/greet.sh -u Alice Bob; echo "exit=$?"
  sh scripts/greet.sh -u ''; echo "exit=$?"
  sh scripts/greet.sh -u -u; echo "exit=$?"
  sh scripts/greet.sh Alice; echo "exit=$?"
  sh scripts/greet.sh; echo "exit=$?"
  sh scripts/greet.sh Alice -u; echo "exit=$?"
  sh scripts/greet.sh -n; echo "exit=$?"
  sh scripts/greet.sh -U; echo "exit=$?"
  dash scripts/greet.sh -u Alice; echo "exit=$?"
  sh scripts/greet.sh -u Alice | od -c
  head -n 1 scripts/greet.sh scripts/greet.test.sh
  test -x scripts/greet.sh && test -x scripts/greet.test.sh; echo "exec=$?"
  ```

  Expected:

  - 順に `HELLO, ALICE!`・`HELLO, !`・`HELLO, -U!`・`Hello, Alice!`・`Hello, world!`・`Hello, Alice!`・`Hello, -n!`・`Hello, -U!`・`HELLO, ALICE!` を出し、どれも `exit=0`
  - `od -c` は `H E L L O , A L I C E ! \n` だけを示す（末尾の改行は 1 つ）
  - 2 つのファイルの 1 行目はどちらも `#!/bin/sh`
  - `exec=0`（2 つのファイルに実行の権限がある）
  - 2 つのファイルのコメントを目で見て、英語で書かれている事、先頭のコメントが `-u` の振る舞い（`greet.sh`）と `-u` の場合（`greet.test.sh`）を含む事、`[[`・配列・`local`・`getopts` を使っていない事を確かめる

- [ ] **Step 8: コミットする**

  `git-spice-workflow` skill に従い、コミットの文の日本語訳を示してから、2 つのファイルを 1 つのコミットにする。

  ```sh
  git add scripts/greet.sh scripts/greet.test.sh
  git-spice commit create -m "feat: add -u option to greet.sh for an upper-case greeting" -m "When the first argument is exactly -u, greet.sh drops it and prints the whole greeting line in upper case (HELLO, ALICE! / HELLO, WORLD!). Behavior without -u is unchanged. greet.test.sh adds the -u Alice and bare -u cases."
  ```

  日本語訳: 「feat: greet.sh に大文字の挨拶を出す -u のオプションを足す」「1 つ目の引数がちょうど -u のとき、greet.sh はそれを除き、挨拶の 1 行全体を大文字で出す（HELLO, ALICE! / HELLO, WORLD!）。-u を付けないときの振る舞いは変えない。greet.test.sh に -u Alice と -u だけの場合を足す。」

## Non-Goals

- `scripts/greet.test.sh` を CI や lefthook へ入れる事（REQ-007）。`.claude/rules/shared/lefthook-ci-placement.md` はまとめ役のジョブ `checks` だけを必須のチェックにすると定めるが、今の CI に `checks` は無く、その用意はこの依頼の範囲の外にある
- `-u` の外のオプション（`--help`・長い形の `--upper`・`--` での区切り等）を足す事
- 知らないオプションを誤りとして扱う事（使い方の表示・0 でない終了コード）
- 2 つ目以降の位置の `-u` を受ける事
- 名前がちょうど `-u` の人へ大文字でない挨拶をする方法を用意する事
- ASCII の外の文字（`é` 等）を確実に大文字にする事。`tr` とロケールに任せる
- テストの枠組み（bats・shunit2 等）を入れる事
- `greet.test.sh` で、依頼が求める `-u` の 2 つの場合の外の例（`-u Alice Bob`・`-u ''`・`-u -u`・`Alice -u`・`-n`・`-U`）を確かめる事。これらは Task 1 の Step 7 で手で確かめる

## Verification

| AC | 確かめ方 | 期待 |
| --- | --- | --- |
| AC1 | `sh scripts/greet.sh -u Alice \| od -c`・`sh scripts/greet.test.sh` | `HELLO, ALICE!\n` だけを出し 0 で終わる。テストの `ok - greets the given name in upper case with -u` |
| AC2 | `sh scripts/greet.sh -u; echo "exit=$?"`・`sh scripts/greet.test.sh` | `HELLO, WORLD!` と `exit=0`。テストの `ok - greets world in upper case with only -u` |
| AC3 | Task 1 の Step 7 の `Alice`・引数なし・`Alice -u`・`-n`・`-U`・`-u -u` の行、`sh scripts/greet.test.sh` の今の 2 つの場合 | `Hello, Alice!`・`Hello, world!`・`Hello, Alice!`・`Hello, -n!`・`Hello, -U!`・`HELLO, -U!`、どれも 0 で終わる |
| AC4 | Task 1 の Step 2・Step 4・Step 6 | 4 つの場合が通れば 0、`-u` の場合が落ちれば 1 |
| AC5 | `dash scripts/greet.test.sh`・`./scripts/greet.test.sh`・`/tmp` からの実行・`head -n 1`・`test -x`（Task 1 の Step 5・Step 7） | `dash` でも通る。1 行目は `#!/bin/sh`。実行の権限がある |
| AC6 | 2 つのファイルのコメントを読む（Task 1 の Step 7） | コメントはすべて英語で、先頭のコメントが `-u` に触れている |

実装の後のレビューでは、上の表のコマンドをそのまま走らせ直す。mainへのマージ後でないと確かめられない項目は無いので、`Post-merge Checks` の節は置かない。

## Coverage

| ID | Status | 扱い |
| --- | --- | --- |
| REQ-001 | covered | Task 1（Step 1・Step 3・Step 4・Step 7）、AC1 |
| REQ-002 | covered | Task 1（Step 1・Step 3・Step 4）、AC2 |
| REQ-003 | covered | Task 1（Step 3・Step 4・Step 7）、AC3 |
| REQ-004 | covered | Task 1（Step 1・Step 2・Step 4・Step 6）、AC4 |
| REQ-005 | covered | Task 1（Step 3・Step 5・Step 7）、AC5 |
| REQ-006 | covered | Task 1（Step 1・Step 3・Step 7）、AC6 |
| REQ-007 | out_of_scope | Non-Goals を参照 |

## Decision Log

- 2027-01-01: 実装の仕事は Task 1 の 1 つにした。`greet.sh` と `greet.test.sh` はテストとその対象で一緒に変わり、分けると片方だけでは確かめられないため
- 2027-01-01: 大文字の印は `upper=false`/`upper=true` の変数で持ち、出すところで `if` で分ける事にした。`-u` を付けないときに今と同じ `printf` の 1 行だけが走り、今の振る舞いが変わらない事が読んで分かるため
- 2027-01-01: `-u` の判断は `[ "$#" -gt 0 ] && [ "$1" = -u ]` で行う事にした。引数が 0 個のときに `$1` を見ずに済み、`[ ]` の引数が 3 つの比べ方だけを使うので、名前が `!` や `(` 等でも `test` の読み方がぶれないため
- 2027-01-01: 先頭のコメントは、`greet.sh` では今の 1 行を残して `-u` の振る舞いの 3 行を足し、`greet.test.sh` では 2 行目を `-u` の場合を含む 2 行に書き直す事にした（REQ-006）
- 2027-01-01: AC4 の「落ちれば 1」は、要件の「`greet.sh` の出力を一時的に変えて確かめ、元に戻す」と同じ事を、一時のディレクトリへ写したファイルから `| tr ...` を除いて行う事にした（Task 1 の Step 6）。`-u` の場合だけが落ちる事を確かめられ、リポジトリの `greet.sh` を変えないので戻し忘れが起きないため
- 2027-01-01: Step 2〜Step 7 の期待の出力は、計画を書く時に一時のディレクトリで `feat/greet-script` の 2 つのファイルへ Step 1・Step 3 の変更を当てて走らせ、`sh` と `dash` で確かめた
- 2027-01-01: `Spec:` 行は設計のディレクトリ `docs/design/specs/greet-uppercase-option` を指す。この計画が拠るのは、そのディレクトリの `requirements.md` と `design-candidate.md`
