---
schema: gc.build.plan.v1
workflow:
  id: gct-18l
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
    - path: docs/design/specs/greet-upper-option/requirements.md
      hash: sha256:72c8369b93214271e4e6b13fc643210291b2739d451eda0ca5c44aacd4ec1184
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: docs/design/specs/greet-upper-option/brainstorming/design.md
      hash: sha256:a93e7f3539c057398d4ee485de3d725d122db6e589cdc7e2325c9a0424f5ff3e
    - path: beads/gct-1c4
      hash: bead:gct-1c4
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

# greet-upper-option Implementation Plan

Spec: docs/design/specs/greet-upper-option

> **For agentic workers:** この計画は Gas City の `superpowers-build`（root `gct-18l`）の中で実行する。`### Task N` の節だけが実装 bead に分解され、Superpowers の実装 workflow（`superpowers-implementation`）が各 Task を実行する。手順は checkbox（`- [ ]`）で追う。

**Goal:** `scripts/greet.sh` に、挨拶の行全体を大文字にする `-u` オプションを足し、そのケースを `scripts/greet.test.sh` に足す。

**Architecture:** `greet.sh` は POSIX の `getopts` でオプションを解析する（`while getopts u opt`）。`-u` なら `upper=1` にし、それ以外のオプションは usage を stderr に出して 2 で終わる。`shift $((OPTIND - 1))` の後は今と同じく `name=${1:-world}` で、`-u` のときだけ `printf` の出力を `LC_ALL=C tr '[:lower:]' '[:upper:]'` に通す。`greet.test.sh` は既存の `check` helper と4ケースをそのまま残し、7ケースを足す。

**Tech Stack:** POSIX sh（dev container の `/bin/sh` は dash）、`getopts`（組み込み）、`printf`、`tr`（Debian bookworm の GNU coreutils）、`dirname`。

---

## Summary

task `gct-1c4`（入力の convoy `gct-4l4`）の要求を、承認済みの要求（`docs/design/specs/greet-upper-option/requirements.md`、REQ-001〜REQ-008）と設計（`docs/design/specs/greet-upper-option/brainstorming/design.md` の Approach A）に従って実装する計画である。

- 変えるファイルは、既存の `scripts/greet.sh` と `scripts/greet.test.sh` の2つだけである。新しいファイル、依存の追加、CI・lefthook・devcontainer の変更は無い
- 2つのファイルは、まだ main にマージされていない `feat/greet-script`（commit `417e360`）にしか無い。この作業はそのブランチの上に積み、1つの PR にする（City のルール1）
- 実装の Task は1つ（Task 1）にする。テストのケースとスクリプトの変更は TDD の1サイクルで一緒に作るもので、片方だけでは検証できる成果にならないため、分けない
- 設計の3つの解釈（行全体を大文字にする、ASCII だけを大文字にする、`-` で始まる名前には `--` が要る）は承認済みの決定として扱う。この計画で変えない

### 要求のトレーサビリティ

| ID | Status | 実装する Task | 確かめる方法 |
| --- | --- | --- | --- |
| REQ-001 | covered | Task 1 | `upper with name`・`upper name with spaces` のケース（Step 4） |
| REQ-002 | covered | Task 1 | `upper without name`・`upper empty name` のケース（Step 4） |
| REQ-003 | covered | Task 1 | 既存の4ケースを変えずに通す（Step 2・Step 4）、Step 7 の `-` の確認 |
| REQ-004 | covered | Task 1 | `double dash ends options` のケース、Step 7 の `Alice -u`・`-uu bob` の確認、Step 6 の `getopts` の確認 |
| REQ-005 | covered | Task 1 | `unknown option status`・`unknown option stdout` のケース、Step 7 の stderr の usage 行と `-ux`・`-Bob` の確認 |
| REQ-006 | covered | Task 1 | Step 6 の `LC_ALL=C tr` の確認、Step 7 の `café` とロケールを変えた確認 |
| REQ-007 | covered | Task 1 | Step 2（変更前の `greet.sh` では 1 で終わる）、Step 4（11行の `ok`）、Step 6 の `set -e` が無いことの確認 |
| REQ-008 | covered | Task 1 | Step 5（作業ディレクトリを変える）、Step 6（`dash -n`・exec bit・shebang・コメントが英語） |

### Lifecycle との対応

この計画が書くのは、ソースコードの作業（Task 1）だけである。prepare・requirements・plan・plan-review・decompose・implement・summarize-implementation・review・finalize・publish の各段は `superpowers-build` の formula が上流・下流の step として実行するので、`### Task N` の節にはしない。ブランチの作成・push・PR は、実装と publish の段が `git-spice-workflow` skill と City のルール（1つの計画を1つの PR にし、マージされていない base のブランチの上に積む）に従って行う。

## Current System

- `feat/greet-script`（commit `417e360`、まだ main にマージされていない）の `scripts/greet.sh` は次の4行で、オプションを持たず、常に 0 で終わり、stderr には何も出さない

  ```sh
  #!/bin/sh
  # Print a greeting for the first argument, or for "world" when it is missing or empty.
  name=${1:-world}
  printf 'Hello, %s!\n' "$name"
  ```

- 同じブランチの `scripts/greet.test.sh` は POSIX sh で `set -u` を使い、`set -e` は使わない。`script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd) || exit 1` で自分のディレクトリを求め、`check <name> <expected> <actual>` の helper（一致なら `ok   <name>`、不一致なら `FAIL <name>` と `expected:`・`actual:` の行を出し、`failures` を数える）で4ケース（`with name`・`without argument`・`empty argument`・`name with spaces`）を比べる。`greet.sh` は `sh "$script_dir/greet.sh" ...` で呼ぶ。最後の行は `[ "$failures" -eq 0 ] || exit 1` である
- 変更前の `greet.sh` は `-u Alice` を `Hello, -u!`、`-x` を `Hello, -x!`（終了コード 0）と出す。この計画の7つの新しいケースは、変更前のスクリプトではすべて失敗する（plan の段で dash を使って確かめた）
- dev container の `/bin/sh` は dash（厳密な POSIX sh）である。`tr` はベースイメージ（Debian bookworm）の GNU coreutils で、`.claude/rules/shared/scripts-authoring.md` が許す道具である。ShellCheck はコマンドとしては入っていない
- CI（`.github/workflows/ci.yml`）は markdownlint だけを走らせる。`greet.test.sh` を CI で走らせる提案は、greet-script の build で mayor に送り済みである
- コードのコメントは英語で書く（`.claude/rules/shared/code-comments.md`）

## Proposed Implementation

### File Structure

| ファイル | 役割 | 外から見た振る舞い |
| --- | --- | --- |
| `scripts/greet.sh`（変更、実行可能のまま） | 挨拶を出す | `greet.sh [-u] [--] [name]` → stdout に `Hello, <name>!` と改行1つ（名前が無いか空なら `world`）。`-u` なら行全体の ASCII 小文字を大文字にする。終了コードは 0。知らないオプションは stdout に何も出さず、stderr に getopts の診断と `usage: greet.sh [-u] [name]` を出し、2 で終わる |
| `scripts/greet.test.sh`（変更、実行可能のまま） | `greet.sh` を検証する | 変わらない: どの作業ディレクトリからでも `ok`/`FAIL` の行を出し、全部通れば 0、1つでも失敗すれば 1 で終わる。ケースは4から11に増える |

### Task 1: `scripts/greet.sh` に `-u` オプションを足し、そのケースを `scripts/greet.test.sh` に足す

**Files:**

- Modify: `scripts/greet.test.sh`（`check 'name with spaces' ...` の行の後、最後の `[ "$failures" -eq 0 ] || exit 1` の前に7ケースを足す）
- Modify: `scripts/greet.sh`（全体を書き換える。4行 → 約20行）
- Test: `scripts/greet.test.sh`

**前提:** 作業のブランチは `feat/greet-script` の上に積む（`feat/greet-script` の commit `417e360` を含む）。`scripts/greet.sh` と `scripts/greet.test.sh` が無い状態で始まったら、base のブランチが違うので、作業を止めて報告する。

**振る舞い（受け入れ基準）:**

- `scripts/greet.sh -u Alice` は `HELLO, ALICE!` と改行1つだけを出し、0 で終わる。`scripts/greet.sh -u 'Ada Lovelace'` は `HELLO, ADA LOVELACE!` を出す。大文字にするのは名前だけでなく行全体で、名前は `printf '%s'` で整形してから変換する（REQ-001）
- `scripts/greet.sh -u` と `scripts/greet.sh -u ""` は `HELLO, WORLD!` と改行1つを出し、0 で終わる（REQ-002）
- `-u` が無いとき、`-` で始まらない引数と `-` だけの引数の出力は変更前とバイト単位で同じである（`Alice` → `Hello, Alice!`、引数なしと `""` → `Hello, world!`、`'Ada Lovelace'` → `Hello, Ada Lovelace!`、`-` → `Hello, -!`）。終了コードは 0 である（REQ-003）
- オプションは組み込みの `getopts` で解析する。オプションは名前より前に置く。`--` でオプションの解析を終える（`-- -u` → `Hello, -u!`）。最初のオペランドで解析を止める（`Alice -u` → `Hello, Alice!`）。同じフラグを重ねても害は無い（`-uu bob` → `HELLO, BOB!`）。`-u` は引数を取らない（REQ-004）
- 知らないオプション（`-x`・`-U`・`-Bob`・`-ux`）は usage のエラーで、stdout には何も出さず、stderr に shell の getopts の診断と `usage: greet.sh [-u] [name]` の行を出し、2 で終わる。`-` で始まる名前は `-- -Bob` と書く必要がある（REQ-005）
- 大文字への変換は `printf` で整形した行に対する `LC_ALL=C tr '[:lower:]' '[:upper:]'` で行い、`-u` のときだけ使う。`LC_ALL=C` は `tr` のコマンドにだけ付け、スクリプト全体に export しない。ASCII の `a`〜`z` だけが変わり、ほかのバイト（UTF-8 の多バイト文字を含む）はそのまま通る（`-u café` → `HELLO, CAFé!`）。結果は呼び出し側の `LANG`/`LC_*` に依らない（REQ-006）
- `scripts/greet.test.sh` は既存の4ケースを変えずに残し、既存の `check` helper で次の7ケースをこの順に足す: `upper with name`、`upper without name`、`upper empty name`、`upper name with spaces`、`double dash ends options`、`unknown option status`、`unknown option stdout`。最後の2つは `out=$(sh "$script_dir/greet.sh" -x 2>/dev/null)` と `status=$?` の1回の呼び出しから取る。`set -u` は残し、`set -e` は使わない。全11ケースが通れば 0、1つでも失敗すれば 1 で終わる（REQ-007）
- 両ファイルは実行可能のままで、1行目は `#!/bin/sh`、POSIX sh だけで書き（`dash -n` が通る）、POSIX の道具（`getopts`・`printf`・`tr`・`dirname`）だけを使う。テストはどの作業ディレクトリからでも通る。コメントはすべて英語で書く（REQ-008）
- 差分は `scripts/greet.sh` と `scripts/greet.test.sh` だけにする（`docs/design/` の workflow の成果物は除く）

**Dependencies:** なし（この計画で唯一の Task）。base のブランチ `feat/greet-script` が先にあることだけが前提である。

**Steps:**

- [ ] **Step 1: 失敗するテストを書く**

`scripts/greet.test.sh` の `check 'name with spaces' 'Hello, Ada Lovelace!' "$(sh "$script_dir/greet.sh" 'Ada Lovelace')"` の行の直後（最後の `[ "$failures" -eq 0 ] || exit 1` の前）に、次の行を足す。既存の行は1文字も変えない。

```sh
check 'upper with name' 'HELLO, ALICE!' "$(sh "$script_dir/greet.sh" -u Alice)"
check 'upper without name' 'HELLO, WORLD!' "$(sh "$script_dir/greet.sh" -u)"
check 'upper empty name' 'HELLO, WORLD!' "$(sh "$script_dir/greet.sh" -u '')"
check 'upper name with spaces' 'HELLO, ADA LOVELACE!' "$(sh "$script_dir/greet.sh" -u 'Ada Lovelace')"
check 'double dash ends options' 'Hello, -u!' "$(sh "$script_dir/greet.sh" -- -u)"

# An unknown option must fail with status 2 and print nothing on stdout.
out=$(sh "$script_dir/greet.sh" -x 2>/dev/null)
status=$?
check 'unknown option status' '2' "$status"
check 'unknown option stdout' '' "$out"
```

変更後のファイル全体は次のとおりになる。

```sh
#!/bin/sh
# Tests for greet.sh. Exits 0 when every case passes, 1 otherwise.
set -u

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd) || exit 1
failures=0

# check <name> <expected> <actual>
check() {
  if [ "$2" = "$3" ]; then
    printf 'ok   %s\n' "$1"
  else
    printf 'FAIL %s\n  expected: %s\n  actual:   %s\n' "$1" "$2" "$3"
    failures=$((failures + 1))
  fi
}

check 'with name' 'Hello, Alice!' "$(sh "$script_dir/greet.sh" Alice)"
check 'without argument' 'Hello, world!' "$(sh "$script_dir/greet.sh")"
check 'empty argument' 'Hello, world!' "$(sh "$script_dir/greet.sh" '')"
check 'name with spaces' 'Hello, Ada Lovelace!' "$(sh "$script_dir/greet.sh" 'Ada Lovelace')"
check 'upper with name' 'HELLO, ALICE!' "$(sh "$script_dir/greet.sh" -u Alice)"
check 'upper without name' 'HELLO, WORLD!' "$(sh "$script_dir/greet.sh" -u)"
check 'upper empty name' 'HELLO, WORLD!' "$(sh "$script_dir/greet.sh" -u '')"
check 'upper name with spaces' 'HELLO, ADA LOVELACE!' "$(sh "$script_dir/greet.sh" -u 'Ada Lovelace')"
check 'double dash ends options' 'Hello, -u!' "$(sh "$script_dir/greet.sh" -- -u)"

# An unknown option must fail with status 2 and print nothing on stdout.
out=$(sh "$script_dir/greet.sh" -x 2>/dev/null)
status=$?
check 'unknown option status' '2' "$status"
check 'unknown option stdout' '' "$out"

[ "$failures" -eq 0 ] || exit 1
```

- [ ] **Step 2: テストを走らせ、新しいケースだけが失敗することを確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected（plan の段で dash を使って確かめた出力）:

```text
ok   with name
ok   without argument
ok   empty argument
ok   name with spaces
FAIL upper with name
  expected: HELLO, ALICE!
  actual:   Hello, -u!
FAIL upper without name
  expected: HELLO, WORLD!
  actual:   Hello, -u!
FAIL upper empty name
  expected: HELLO, WORLD!
  actual:   Hello, -u!
FAIL upper name with spaces
  expected: HELLO, ADA LOVELACE!
  actual:   Hello, -u!
FAIL double dash ends options
  expected: Hello, -u!
  actual:   Hello, --!
FAIL unknown option status
  expected: 2
  actual:   0
FAIL unknown option stdout
  expected:
  actual:   Hello, -x!
exit=1
```

（`unknown option stdout` の `expected:` の行は、実際の出力では末尾に空白が1つ付く。期待する値が空文字列だからである。）

既存の4ケースが `ok` でなければ、Step 1 で既存の行を変えてしまっているので直す。

- [ ] **Step 3: 最小の実装を書く**

`scripts/greet.sh` の全体を次の内容に書き換える。ファイルの exec bit は変えない（書き換えた後も `test -x scripts/greet.sh` が真であること）。

```sh
#!/bin/sh
# Print a greeting for the first operand, or for "world" when it is missing or empty.
# With -u, print the whole greeting in upper case (ASCII letters only).
upper=0
while getopts u opt; do
  case $opt in
    u) upper=1 ;;
    *)
      printf 'usage: greet.sh [-u] [name]\n' >&2
      exit 2
      ;;
  esac
done
shift $((OPTIND - 1))

name=${1:-world}
if [ "$upper" -eq 1 ]; then
  printf 'Hello, %s!\n' "$name" | LC_ALL=C tr '[:lower:]' '[:upper:]'
else
  printf 'Hello, %s!\n' "$name"
fi
```

- [ ] **Step 4: テストを走らせ、全部通ることを確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected:

```text
ok   with name
ok   without argument
ok   empty argument
ok   name with spaces
ok   upper with name
ok   upper without name
ok   upper empty name
ok   upper name with spaces
ok   double dash ends options
ok   unknown option status
ok   unknown option stdout
exit=0
```

- [ ] **Step 5: 作業ディレクトリと呼び出し方を変えて走らせる（REQ-008）**

Run（repo の根で）: `./scripts/greet.test.sh; echo "exit=$?"`

Expected: Step 4 と同じ11行の `ok` と `exit=0`。

Run: `repo=$(pwd) && (cd /tmp && sh "$repo/scripts/greet.test.sh"; echo "exit=$?")`

Expected: Step 4 と同じ11行の `ok` と `exit=0`。

- [ ] **Step 6: 構文・exec bit・shebang・POSIX の制約・実装の形を確かめる（REQ-004・REQ-006・REQ-007・REQ-008）**

Run:

```sh
dash -n scripts/greet.sh && dash -n scripts/greet.test.sh && echo syntax-ok
test -x scripts/greet.sh && test -x scripts/greet.test.sh && echo exec-ok
head -n 1 scripts/greet.sh scripts/greet.test.sh
grep -n -E '\[\[|BASH_SOURCE|local |echo |\$\{[a-z_]+\^\^' scripts/greet.sh scripts/greet.test.sh || echo no-bashisms
grep -n 'getopts u opt' scripts/greet.sh
grep -n "LC_ALL=C tr '\[:lower:\]' '\[:upper:\]'" scripts/greet.sh
grep -n -E 'export|^LC_ALL=' scripts/greet.sh || echo no-export
grep -n 'set -e' scripts/greet.test.sh || echo no-set-e
grep -n '#' scripts/greet.sh scripts/greet.test.sh
```

Expected: `syntax-ok`、`exec-ok`、両ファイルの1行目が `#!/bin/sh`、`no-bashisms`、`getopts u opt` の行が1つ、`LC_ALL=C tr ...` の行が1つ（`printf ... |` の後ろ）、`no-export`、`no-set-e`。最後のコマンドで出るコメントの行（shebang を除く）がすべて英語である。

- [ ] **Step 7: テストに入れない振る舞いを手で確かめる（REQ-003〜REQ-006）**

Run:

```sh
sh scripts/greet.sh -u Alice | od -c | head -n 2
sh scripts/greet.sh -; echo "exit=$?"
sh scripts/greet.sh Alice -u; echo "exit=$?"
sh scripts/greet.sh -uu bob; echo "exit=$?"
sh scripts/greet.sh -- -Bob; echo "exit=$?"
sh scripts/greet.sh -x; echo "exit=$?"
sh scripts/greet.sh -ux; echo "exit=$?"
sh scripts/greet.sh -Bob; echo "exit=$?"
sh scripts/greet.sh -u café; echo "exit=$?"
LANG=tr_TR.UTF-8 LC_ALL=tr_TR.UTF-8 sh scripts/greet.sh -u istanbul 2>/dev/null; echo "exit=$?"
```

Expected:

- 1つ目は `H E L L O ,   A L I C E ! \n` で終わり、改行は1つだけ
- `Hello, -!`・`Hello, Alice!`・`HELLO, BOB!`・`Hello, -Bob!` で、どれも `exit=0`
- `-x`・`-ux`・`-Bob` はどれも stdout に挨拶を出さず、stderr に getopts の診断（dash では `Illegal option -x`・`Illegal option -x`・`Illegal option -B`）と `usage: greet.sh [-u] [name]` を出し、`exit=2`。診断の文言は shell によって違うので、比べるのは usage の行と終了コードだけにする
- `HELLO, CAFé!` と `exit=0`（`é` は変わらない）
- 最後は `HELLO, ISTANBUL!`（ドットの付いた `İ` にならない）と `exit=0`。そのロケールが入っていなくても、`LC_ALL=C` を `tr` に付けているので同じ結果になる

- [ ] **Step 8: Commit**

```sh
git add scripts/greet.sh scripts/greet.test.sh
git ls-files -s scripts/greet.sh scripts/greet.test.sh
git diff --cached --stat
```

Expected: 両ファイルのモードが `100755`。staged の差分は `scripts/greet.sh` と `scripts/greet.test.sh` の2つだけ。

コミットのメッセージは英語で、body を付ける（`git-spice-workflow` skill）。git-spice で管理しているブランチなら `git-spice commit create`、そうでなければ `git commit` を使う。

```sh
git-spice commit create -m "feat(scripts): add -u option to greet.sh" -m "Parse options with getopts so that greet.sh -u prints the whole greeting in upper case through LC_ALL=C tr, for task gct-1c4. An unknown option now prints a usage line to stderr and exits 2, and -- ends option parsing, so a name that starts with - must follow --. Add seven cases to greet.test.sh for -u, --, and the unknown-option status and stdout, keeping the four existing cases unchanged."
```

- [ ] **Step 9: 変換を壊すとテストが失敗することを確かめ、元に戻す（REQ-007）**

Run:

```sh
sed -i 's/upper=1 ;;/upper=0 ;;/' scripts/greet.sh
sh scripts/greet.test.sh; echo "exit=$?"
git checkout -- scripts/greet.sh
git status --porcelain scripts/
sh scripts/greet.test.sh; echo "exit=$?"
```

Expected: 1回目は `upper with name`・`upper without name`・`upper empty name`・`upper name with spaces` の4ケースが `FAIL`（`actual:` が `Hello, ...`）で、ほかの7ケースは `ok`、`exit=1`。`git status --porcelain scripts/` は何も出さない。2回目は11行の `ok` と `exit=0`。

## Non-Goals

- `--help`、長いオプション（`--upper` など）、`-u` 以外のオプション
- ロケールに合わせた非 ASCII 文字の大文字化
- 名前の後ろに置いた `-u` を受け付けること（`Alice -u` は `Hello, Alice!` のまま）
- `Alice -u`・`-uu`・`-ux`・`-Bob`・`-`・非 ASCII の入力をテストのケースにすること。これらは要求の帰結として Step 7 で手で確かめるだけにする
- shell の getopts の診断の文言を固定すること
- `scripts/greet.test.sh` を CI や lefthook で走らせること。greet-script の build で mayor に提案済みである
- テストを表駆動のランナーに作り直すこと、シェルのテストの framework を足すこと
- `docs/superpowers/specs/` への spec の写し

## Verification

Task 1 の完了の判定には、次をすべて満たすことを使う。

1. `sh scripts/greet.test.sh` が repo の根で11行の `ok` を出し、0 で終わる（Step 4）
2. `./scripts/greet.test.sh`（repo の根）と `sh <repo>/scripts/greet.test.sh`（`/tmp` から）がどちらも 0 で終わる（Step 5）
3. TDD の途中で、変更前の `greet.sh` では新しい7ケースが `FAIL` になり、既存の4ケースは `ok` で、テストが 1 で終わることを観察した（Step 2）。変換を壊したときにも 1 で終わることを観察した（Step 9）
4. `dash -n` が両ファイルで通り、両ファイルとも `test -x` が真で、1行目が `#!/bin/sh` である。`getopts` と `LC_ALL=C tr '[:lower:]' '[:upper:]'` を使い、`LC_ALL` を export していない。テストは `set -e` を使っていない（Step 6）
5. `-x` は stdout が空、stderr に `usage: greet.sh [-u] [name]` の行、終了コード 2 である。`-`・`Alice -u`・`-uu bob`・`-- -Bob`・`-u café` が要求どおりの出力になる（Step 7）
6. 両ファイルのコメントが英語である（Step 6）
7. `git diff --stat feat/greet-script...HEAD` に出るのが `scripts/greet.sh` と `scripts/greet.test.sh`（と `docs/design/` の workflow の成果物）だけである
8. ShellCheck はコマンドとして入っていないので必須にしない。review で走らせる場合は `--shell=sh` で警告が出ない書き方にしてある

main へのマージの後でないと確かめられない項目は無いので、`Post-merge Checks` の節は作らない。

## Decision Log

- **実装の Task を1つにした。** 理由: テストのケースとスクリプトの変更は TDD の1サイクルで作るもので、片方だけでは検証できる成果にならない。要求も既存の2つのファイルの変更だけを求めている。decompose の段への指示（slugger の fixture 以外でも、要求が別のソースの作業を求めない限り Task は1つ）とも合う
- **`greet.sh` の形は設計の例をほぼそのまま使い、usage のエラーの分岐だけを複数行にした。** 理由: 設計の例は dash で全ケースを確かめてある。1行に `printf ...; exit 2 ;;` を詰めるより、分岐の中身が2つの命令であることが読みやすい。振る舞いは同じで、plan の段で dash を使って11ケースと Step 7 の各入力を確かめた
- **unknown option の2ケースの前に英語のコメントを1行置いた。** 理由: ほかのケースと違い、1回の呼び出しから stdout と終了コードを取って2つの `check` に分けているので、意図を書いておく。コメントは英語で書くルールに従う
- **REQ-006 の「呼び出し側のロケールに依らない」ことを、トルコ語のロケール（`i` → `İ` になりうる）で手で確かめる手順を Step 7 に入れた。** 理由: `LC_ALL=C` を `tr` に付けた効果を、テストのケースを増やさずに確かめられる。そのロケールが入っていない環境でも、結果は同じになるので手順は壊れない
- **壊して確かめる手順（Step 9）をコミットの後に置き、`upper=1` を `upper=0` に変える形にした。** 理由: コミット済みなら `git checkout -- scripts/greet.sh` で確実に元に戻せる。`-u` の4ケースだけが失敗し、ほかの7ケースは通るので、新しいケースが実際に `-u` の変換を見ていることが分かる
- **コミットの type を `feat`、scope を `scripts` にした。** 理由: 利用者が使える新しいオプションを足す変更で、greet-script の計画のコミット（`feat(scripts): ...`）と揃える
- **計画の status は plan の段では `draft` にし、plan-review の段（iteration 1、verdict approve）の後に `approved` にした。** 理由: 承認は下流の plan-review の段が行う
- **未解決の曖昧さは無い。** 設計の3つの解釈（行全体の大文字化、ASCII だけの大文字化、`-` で始まる名前に `--` が要る）は承認済みの設計と要求で決まっており、この計画はそれに従う。人に聞くなら、最も狭い問いは「`-u` は名前だけを大文字にする（`Hello, ALICE!`）べきか」である
