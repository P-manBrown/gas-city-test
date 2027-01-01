---
schema: gc.build.plan.v1
workflow:
  id: gct-glv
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
    - path: docs/design/specs/greet-script/requirements.md
      hash: sha256:5cc81441a1aa4673374450e7558cd5d3c976f4460b056ecbbb91a1f0da19b6c4
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006]
    - path: beads/gct-act
      hash: bead:gct-act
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
      rationale: 要件（docs/design/specs/greet-script/requirements.md）が CI と lefthook への組み込みを範囲の外とした。今の CI にまとめ役のジョブ checks が無く、その用意は別の仕事になる
---

# greet-script の実装計画

Spec: docs/design/specs/greet-script

> **エージェントの作業者へ:** この計画は `### Task N` の節ごとに実装の仕事へ分けられる。手順はチェックボックス（`- [ ]`）で進み具合を追う。

**Goal:** 名前を受けて挨拶の 1 行を出す POSIX sh の `scripts/greet.sh` と、その 2 つの場合を確かめる `scripts/greet.test.sh` を足す。

**Architecture:** `greet.sh` は引数の数で名前を決め、`printf` で 1 行を出すだけのスクリプトにする。`greet.test.sh` は自分の場所から `greet.sh` を探して `sh` で走らせ、標準出力（末尾の改行を含む）と終了コードを期待値と比べる、それだけで完結するテストにする。

**Tech Stack:** POSIX sh（dev container の `/bin/sh` は `dash`）と、POSIX の標準のコマンド（`printf`・`dirname`）だけ。テストの枠組みは使わない。

---

## Summary

要件 `docs/design/specs/greet-script/requirements.md` の REQ-001〜REQ-005 を、1 つの実装の仕事（Task 1）で満たす。`scripts/` のディレクトリを新たに作り、次の 2 つのファイルを足す。既存のファイルは変えない。

| ファイル | 役目 |
| --- | --- |
| `scripts/greet.sh` | 1 つ目の引数を名前として `Hello, <name>!` を出す。引数が 0 個なら `Hello, world!` を出す。いつも終了コード 0 |
| `scripts/greet.test.sh` | `greet.sh` の 2 つの場合（`Alice` と引数なし）を確かめ、すべて通れば 0、1 つでも落ちれば 1 で終わる |

2 つのファイルは一緒に変わる（テストとその対象）ので、同じ仕事の同じコミットに入れる。REQ-006（CI と lefthook への組み込み）は範囲の外にする。

この計画の後の流れ（計画のレビュー・仕事への分割・実装・レビュー・公開）は、このワークフロー（`superpowers-build`）の段が受け持つ。ここでの `### Task N` は、実装の段が行うソースの仕事だけを書く。

## Current System

- リポジトリに `scripts/` のディレクトリは無い。足す 2 つのファイルの置き場を、Task 1 で初めて作る
- dev container のベースイメージは `mcr.microsoft.com/devcontainers/javascript-node:1-22-bookworm` で、`/bin/sh` は `dash` を指す。`dash` で走らせて確かめられる
- CI（`.github/workflows/ci.yml`）は markdownlint のジョブだけを走らせる。シェルのテストを走らせるジョブは無い
- 既存のシェルのテスト（`.claude/skills/plan-completion/scripts/tests/`）は bash で書かれた共通ファイルで、このリポジトリでは使わず、直さない（`.claude/rules/shared/shared-files.md`）
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）
- コミットは `git-spice-workflow` skill に従い、`git-spice commit create` で、英語の Conventional Commits の文で作る

## Proposed Implementation

### Task 1: 挨拶のスクリプト `scripts/greet.sh` とそのテスト `scripts/greet.test.sh`

**Files:**

- Create: `scripts/greet.test.sh`
- Create: `scripts/greet.sh`

**満たす要件:** REQ-001・REQ-002・REQ-003・REQ-004・REQ-005（AC1〜AC5）

**Acceptance Criteria:**

- AC1: `sh scripts/greet.sh Alice` が標準出力に `Hello, Alice!` と改行だけを出し、終了コード 0 で終わる
- AC2: `sh scripts/greet.sh` が標準出力に `Hello, world!` と改行だけを出し、終了コード 0 で終わる
- AC3: `scripts/greet.test.sh` が AC1 と AC2 の 2 つの場合を確かめ、どちらも通れば 0、どちらかが落ちれば 1 で終わる。どのディレクトリから走らせても同じ結果になる
- AC4: 2 つのファイルは `#!/bin/sh` で始まり、bash の機能（`[[ ]]`・配列・`local` 等）を使わず、実行の権限が付いている。`dash` で走らせても AC1〜AC3 が成り立つ
- AC5: 2 つのファイルのコード中のコメントは英語で書かれている

- [ ] **Step 1: 落ちるテストを書く**

  `scripts/greet.test.sh` を次の内容で作り、実行の権限を付ける。

  ```sh
  #!/bin/sh
  # Tests for greet.sh: the greeting with a name and without arguments.
  # Exits 0 when every case passes and 1 when any case fails.

  script_dir=$(dirname -- "$0")
  greet="$script_dir/greet.sh"
  nl='
  '
  failures=0

  # check <case name> <expected line> [greet.sh arguments...]
  check() {
    case_name=$1
    expected=$2
    shift 2
    # Append the exit status after a sentinel so that command substitution
    # keeps the trailing newline of the output.
    output=$(sh "$greet" "$@"; printf '.%s' "$?")
    status=${output##*.}
    actual=${output%.*}
    if [ "$status" -eq 0 ] && [ "$actual" = "$expected$nl" ]; then
      printf 'ok - %s\n' "$case_name"
    else
      printf 'not ok - %s\n' "$case_name"
      printf '  expected (exit 0): %s' "$expected$nl" >&2
      printf '  actual (exit %s): %s\n' "$status" "$actual" >&2
      failures=$((failures + 1))
    fi
  }

  check 'greets the given name' 'Hello, Alice!' Alice
  check 'greets world without arguments' 'Hello, world!'

  if [ "$failures" -ne 0 ]; then
    exit 1
  fi
  ```

  ```sh
  chmod +x scripts/greet.test.sh
  ```

  書き方の決まり:

  - `greet.sh` は `sh` で走らせる。`greet.sh` の実行の権限の有無に結果が左右されないようにするため（REQ-003）
  - `$(...)` は出力の末尾の改行を落とすので、終了コードを `.` の後ろに足して受け、末尾の改行まで期待値と比べる（AC1・AC2 の「改行だけ」）
  - `greet.sh` が見つからない・走らないときは、`sh` が 0 でない終了コードを返すので、その場合は `not ok` になる（REQ-003）

- [ ] **Step 2: テストを走らせ、落ちる事を確かめる**

  Run: `sh scripts/greet.test.sh; echo "exit=$?"`

  Expected: `greet.sh` がまだ無いので、標準出力は次のとおりで、終了コードは 1。標準エラー出力には `sh: 0: cannot open scripts/greet.sh: No such file` と、場合ごとの期待値と実際の出力（`exit 2`）が出る。

  ```text
  not ok - greets the given name
  not ok - greets world without arguments
  exit=1
  ```

- [ ] **Step 3: 通すための最小の実装を書く**

  `scripts/greet.sh` を次の内容で作り、実行の権限を付ける。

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

  ```sh
  chmod +x scripts/greet.sh
  ```

  書き方の決まり:

  - 「引数なし」は引数の数が 0（`$# -eq 0`）のときだけにする。空の文字列を 1 つ目の引数に渡したときは `Hello, !` を出す（REQ-001・REQ-002）
  - 2 つ目以降の引数は無視する（REQ-001）
  - `echo` でなく `printf` を使う。名前が `-n` で始まる・バックスラッシュを含む等のときに、`echo` は実装ごとに出力が変わるため（REQ-001）

- [ ] **Step 4: テストを走らせ、通る事を確かめる**

  Run: `sh scripts/greet.test.sh; echo "exit=$?"`

  Expected:

  ```text
  ok - greets the given name
  ok - greets world without arguments
  exit=0
  ```

- [ ] **Step 5: 走らせ方と環境の違いでも通る事を確かめる**

  Run:

  ```sh
  dash scripts/greet.test.sh; echo "exit=$?"
  ./scripts/greet.test.sh; echo "exit=$?"
  (cd /tmp && sh "$OLDPWD/scripts/greet.test.sh"; echo "exit=$?")
  ```

  Expected: 3 つとも、Step 4 と同じ 2 行の `ok` と `exit=0` を出す。

- [ ] **Step 6: 落ちたときに 1 で終わる事を確かめる**

  リポジトリのファイルは変えず、一時のディレクトリへ写した `greet.sh` の出力を変えて確かめる。

  Run:

  ```sh
  tmp=$(mktemp -d)
  cp scripts/greet.test.sh "$tmp/"
  printf '#!/bin/sh\nprintf "Hi, %%s!\\n" "${1:-world}"\n' > "$tmp/greet.sh"
  sh "$tmp/greet.test.sh"; echo "exit=$?"
  rm -rf "$tmp"
  ```

  Expected: 標準出力は次のとおり。標準エラー出力には、場合ごとの期待値（`Hello, Alice!`・`Hello, world!`）と実際の出力（`Hi, Alice!`・`Hi, world!`）が出る。

  ```text
  not ok - greets the given name
  not ok - greets world without arguments
  exit=1
  ```

- [ ] **Step 7: 例の表の振る舞いと、ファイルの形を確かめる**

  Run:

  ```sh
  sh scripts/greet.sh Alice Bob; echo "exit=$?"
  sh scripts/greet.sh -n; echo "exit=$?"
  sh scripts/greet.sh ''; echo "exit=$?"
  dash scripts/greet.sh Alice; echo "exit=$?"
  sh scripts/greet.sh Alice | od -c
  head -n 1 scripts/greet.sh scripts/greet.test.sh
  ls -l scripts/greet.sh scripts/greet.test.sh
  ```

  Expected:

  - 順に `Hello, Alice!`・`Hello, -n!`・`Hello, !`・`Hello, Alice!` を出し、どれも `exit=0`
  - `od -c` は `H e l l o , A l i c e ! \n` だけを示す（末尾の改行は 1 つ）
  - 2 つのファイルの 1 行目はどちらも `#!/bin/sh`
  - 2 つのファイルに実行の権限（`-rwxr-xr-x` 等の `x`）が付いている
  - 2 つのファイルのコメントを目で見て、英語で書かれている事と、`[[`・配列・`local` を使っていない事を確かめる

- [ ] **Step 8: コミットする**

  `git-spice-workflow` skill に従い、コミットの文の日本語訳を示してから、2 つのファイルを 1 つのコミットにする。

  ```sh
  git add scripts/greet.sh scripts/greet.test.sh
  git-spice commit create -m "feat: add POSIX sh greeting script with its test" -m "Add scripts/greet.sh, which prints \"Hello, <name>!\" for the first argument or \"Hello, world!\" without arguments, and scripts/greet.test.sh, a self-contained POSIX sh test that checks both cases and exits 1 when either fails."
  ```

  日本語訳: 「feat: POSIX sh の挨拶のスクリプトとそのテストを足す」「1 つ目の引数に `Hello, <name>!` を、引数なしで `Hello, world!` を出す scripts/greet.sh と、その 2 つの場合を確かめて、どちらかが落ちれば 1 で終わる、それだけで完結する POSIX sh のテスト scripts/greet.test.sh を足す。」

## Non-Goals

- `scripts/greet.test.sh` を CI や lefthook へ入れる事（REQ-006）。`.claude/rules/shared/lefthook-ci-placement.md` はまとめ役のジョブ `checks` だけを必須のチェックにすると定めるが、今の CI に `checks` は無い。その用意は別の仕事として mayor へ提案する
- 2 つ目以降の引数を使う事、オプション（`--help` 等）、挨拶の言葉を変える事
- テストの枠組み（bats・shunit2 等）を入れる事
- 既存の `.claude/skills/plan-completion/scripts/tests/helpers.sh` を使う・直す事
- `greet.test.sh` で、依頼が求める 2 つの場合の外の例（2 つ目以降の引数・`-n`・空の文字列）を確かめる事。これらは Task 1 の Step 7 で手で確かめる

## Verification

| AC | 確かめ方 | 期待 |
| --- | --- | --- |
| AC1 | `sh scripts/greet.sh Alice \| od -c`・`sh scripts/greet.test.sh` | `Hello, Alice!\n` だけを出し 0 で終わる。テストの `ok - greets the given name` |
| AC2 | `sh scripts/greet.sh; echo "exit=$?"`・`sh scripts/greet.test.sh` | `Hello, world!` と `exit=0`。テストの `ok - greets world without arguments` |
| AC3 | Task 1 の Step 4・Step 5・Step 6 | 通れば 0、落ちれば 1。`/tmp` から走らせても同じ |
| AC4 | `dash scripts/greet.test.sh`・`head -n 1`・`ls -l`（Task 1 の Step 5・Step 7） | `dash` でも通る。1 行目は `#!/bin/sh`。実行の権限がある |
| AC5 | 2 つのファイルのコメントを読む（Task 1 の Step 7） | コメントはすべて英語 |

実装の後のレビューでは、上の表のコマンドをそのまま走らせ直す。mainへのマージ後でないと確かめられない項目は無いので、`Post-merge Checks` の節は置かない。

## Coverage

| ID | Status | 扱い |
| --- | --- | --- |
| REQ-001 | covered | Task 1（Step 3・Step 4・Step 7）、AC1 |
| REQ-002 | covered | Task 1（Step 3・Step 4）、AC2 |
| REQ-003 | covered | Task 1（Step 1・Step 2・Step 4・Step 5・Step 6）、AC3 |
| REQ-004 | covered | Task 1（Step 1・Step 3・Step 5・Step 7）、AC4 |
| REQ-005 | covered | Task 1（Step 1・Step 3・Step 7）、AC5 |
| REQ-006 | out_of_scope | Non-Goals を参照 |

## Decision Log

- 2027-01-01: 実装の仕事は Task 1 の 1 つにした。`greet.sh` と `greet.test.sh` はテストとその対象で一緒に変わり、分けると片方だけでは確かめられないため
- 2027-01-01: `greet.test.sh` は、終了コードを `.` の後ろに足して出力を受け、末尾の改行まで比べる事にした。`$(...)` は末尾の改行を落とすので、そのままでは AC1・AC2 の「改行だけを出す」を確かめられないため
- 2027-01-01: テストの出力の行は `ok - <場合の名前>`・`not ok - <場合の名前>` の形にした。要件は `ok`/`not ok` と場合の名前を 1 行で出す事だけを決めていて、TAP に似た形が読みやすいため
- 2027-01-01: AC3 の「落ちれば 1」は、要件の「`greet.sh` の出力を一時的に変えて確かめ、元に戻す」と同じ事を、一時のディレクトリへ写したファイルで行う事にした（Task 1 の Step 6）。リポジトリの `greet.sh` を変えないので、戻し忘れが起きないため
- 2027-01-01: 例の表の 2 つ目以降の引数・`-n`・空の文字列の例は、要件のとおりテストに足さず、Task 1 の Step 7 で手で確かめる事にした
- 2027-01-01: `Spec:` 行は設計のディレクトリ `docs/design/specs/greet-script` を指す。この計画が拠るのは、そのディレクトリの `requirements.md`
