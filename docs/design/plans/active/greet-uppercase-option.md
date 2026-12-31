---
schema: gc.build.plan.v1
workflow:
  id: gct-3jf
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
      hash: sha256:9d9c25bd5efe794e9c84096688fbc8aa6eb513e39bd62c3740a1a828902cb6cf
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007]
    - path: docs/design/specs/greet-uppercase-option/design-candidate.md
      hash: sha256:8329efc446cfb75f863fb9dfe378b0b855ac06d0d2186dbd262a80f0565108f3
    - path: beads/gct-c5u
      hash: bead:gct-c5u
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
      rationale: 要件で範囲の外とした。今の CI にはまとめ役のジョブ`checks`が無く、テストを必須のチェックにつなぐには CI の組み直しが要る。greet-script の作業で後の作業として扱われているものと同じで、この計画にはタスクを置かない
---

# greet-uppercase-option 実装計画

Spec: docs/design/specs/greet-uppercase-option/

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `scripts/greet.sh`に、第1引数がちょうど`-u`のときに挨拶を大文字で出す`-u`のオプションを足し、`scripts/greet.test.sh`に`-u`の2つの場合（名前無し・名前有り）を足す。`-u`無しの振る舞いは1バイトも変えない。

**Architecture:** `greet.sh`の頭で`[ "${1-}" = '-u' ]`なら印`upper=1`を立てて`shift`する。挨拶は今と同じ`printf 'Hello, %s!\n' "${1:-world}"`で作り、印があればそれを`tr '[:lower:]' '[:upper:]'`に通す。印が無い道は今の`printf`の行そのまま。`greet.test.sh`は今の`check`関数をそのまま使い、2つの`check`の行を足す。

**Tech Stack:** POSIX sh（Debian bookworm の`/bin/sh`は dash）、`dirname`、`tr`（coreutils）。テストの枠組み・`shellcheck`・`checkbashisms`は使わない。

---

## Summary

- 依頼`gct-c5u`の承認済みの要件（`docs/design/specs/greet-uppercase-option/requirements.md`）と設計（`docs/design/specs/greet-uppercase-option/design-candidate.md`の案A）を、1つの実装タスク（Task 1）にする
- この作業は`feat/greet-script`のブランチ（`scripts/greet.sh`と`scripts/greet.test.sh`を足すコミット`05f59c4`）の上に積む。実装はそのブランチの上の作業ツリーで行う
- Task 1 は TDD の順で進める: 先に`scripts/greet.test.sh`に`-u`の2つの場合を足し、今の`scripts/greet.sh`で落ちるのを見てから`scripts/greet.sh`を変える
- 2つのファイルの変更は1つのコミットに入れる。テストと、テストが確かめる対象は同じ1つの目的の変更のため
- REQ-007（CI・lefthook へのつなぎ）は範囲の外で、タスクを置かない

### Coverage

| ID | Status | 対応 |
| --- | --- | --- |
| REQ-001 | covered | Task 1 の Step 3（`-u`の印と`tr`）・Step 4（テストの場合「-u without name」）・Step 5（`od -c`で末尾の改行が1つ） |
| REQ-002 | covered | Task 1 の Step 3（挨拶の全体を`tr`に通す）・Step 4（テストの場合「-u with name」）・Step 5（空白・`-`で始まる名前） |
| REQ-003 | covered | Task 1 の Step 3（第1引数のときだけ`shift`し、その後は今と同じ`${1:-world}`）・Step 5（`-u ''`・`-u Alice Bob`・`-u -u`・`Alice -u`） |
| REQ-004 | covered | Task 1 の Step 3（`-u`無しの道は今の`printf`の行そのまま）・Step 4（今の2つの場合）・Step 6（今の`greet.sh`と出力・終了コードをバイトで比べる） |
| REQ-005 | covered | Task 1 の Step 1（2つの場合と頭のコメント）・Step 2（今の`greet.sh`で`not ok`・終了コード1）・Step 4（4つとも`ok`・終了コード0） |
| REQ-006 | covered | Task 1 の Step 1・Step 3（`#!/bin/sh`・POSIX sh だけ・英語のコメント）・Step 7（`dash`・`sh -n`・bash 固有の書き方が無いこと・外のコマンド・モード`755`） |
| REQ-007 | out_of_scope | タスク無し。下の「Non-Goals」を参照 |

### ビルドの流れとの対応

この計画は Gas City の`superpowers-build`の流れの`plan`の段で書いた。この後、計画の見直し・タスクへの分け方・実装・実装の見直し・公開は、その流れの後の段が行う。そのため、それらを`### Task N`にはしない。実装のタスクは、依頼のソースの作業である Task 1 だけ。

## Current System

- 土台のブランチ`feat/greet-script`（コミット`05f59c4`）に、次の2つのファイルがある（どちらもモード`755`）
  - `scripts/greet.sh`: `set -eu`の下で`printf 'Hello, %s!\n' "${1:-world}"`を1行出すだけ。今は`sh scripts/greet.sh -u`が`Hello, -u!`を出す
  - `scripts/greet.test.sh`: `dirname -- "$0"`で同じディレクトリの`greet.sh`を求め、関数`check <name> <expected> [args...]`が`sh "$script" "$@"`の出力を期待値と比べて`ok - <name>` / `not ok - <name>`（と`expected:`・`actual:`の2行）を出す。今の場合は「引数無し → `Hello, world!`」「`Alice` → `Hello, Alice!`」の2つで、落ちた数が0でなければ`exit 1`
- 今の`greet.sh`の振る舞い（greet-script の計画`docs/design/plans/active/greet-script.md`の Task 1 の Step 6 で確かめたもの）: 空文字 → `Hello, world!`、2つ目以降の引数は無視（`Alice Bob` → `Hello, Alice!`）、`-n`・`\`・空白を含む名前はそのまま出る
- CI（`.github/workflows/ci.yml`）は markdownlint だけを走らせる。まとめ役のジョブ`checks`は無く、`lefthook.yml`も無い
- 開発環境は Debian bookworm。`/bin/sh`は dash で、`/usr/bin/dash`もある。`tr`は coreutils（Debian の essential のパッケージ）にある。`shellcheck`・`checkbashisms`は入っていない
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）
- コミットは`git-spice-workflow` skill に従い、`git-spice commit create`で作る。メッセージは Conventional Commits の形で、原則 body 付き

## Proposed Implementation

### ファイルの構成

| ファイル | 操作 | 役目 |
| --- | --- | --- |
| `scripts/greet.test.sh` | 変える（モード`755`のまま） | 頭のコメントを直し、`-u` → `HELLO, WORLD!`と`-u Alice` → `HELLO, ALICE!`の2つの`check`を足す。`check`関数・今の2つの場合・終わり方は変えない |
| `scripts/greet.sh` | 変える（モード`755`のまま） | 第1引数がちょうど`-u`なら`shift`して、挨拶を`tr`で大文字にして出す。それ以外は今と同じ |

ほかのファイルは変えない。インデントは今のファイルと同じく空白2つにする。

### Task 1: `scripts/greet.sh`の`-u`のオプションとそのテスト

**Files:**

- Modify: `scripts/greet.test.sh`（2行目の頭のコメントと、`check 'name argument greets the name' ...`の行の後）
- Modify: `scripts/greet.sh`（全体。5行から16行になる）
- Test: `scripts/greet.test.sh`

**受け入れの条件:** 要件の AC-1〜AC-7 を満たす。つまり、`sh scripts/greet.sh -u`が`HELLO, WORLD!`を、`sh scripts/greet.sh -u Alice`が`HELLO, ALICE!`を1行で出して0で終わる。第1引数が`-u`でないときの出力・終了コードは今の`greet.sh`と1バイトも変わらない。`scripts/greet.test.sh`が今の2つの場合と`-u`の2つの場合を確かめ、`greet.sh`を変える前は`-u`の2つが落ちて0以外、変えた後は4つとも通って0で終わる。`sh scripts/greet.test.sh`と`dash scripts/greet.test.sh`がリポジトリの根から通り、`sh -n`が両方のファイルで通る。両方が`#!/bin/sh`で始まり、bash 固有の書き方を含まず、外のコマンドは`dirname`・`sh`・`tr`だけで、モードが`755`のままで、コメントが英語。

すべてのコマンドは、`feat/greet-script`の上に積んだ作業ツリーのリポジトリの根（`git rev-parse --show-toplevel`）で走らせる。始める前に`scripts/greet.sh`と`scripts/greet.test.sh`があり、`sh scripts/greet.test.sh`が`ok - ...`の2行で通ることを確かめる。無いときは土台が違うので、作業を止めて報告する。

- [ ] **Step 1: 落ちるテストを書く**

`scripts/greet.test.sh`の2行目の頭のコメントを次の2行に置き換える。

```sh
# Check that greet.sh greets the given name, or "world" when none is given,
# and in upper case with -u.
```

`check 'name argument greets the name' 'Hello, Alice!' Alice`の行の直後に、次の2行を足す。

```sh
check '-u without name greets WORLD in upper case' 'HELLO, WORLD!' -u
check '-u with name greets the name in upper case' 'HELLO, ALICE!' -u Alice
```

変えた後の`scripts/greet.test.sh`の全体は次のとおり（ほかの行は変えない）。

```sh
#!/bin/sh
# Check that greet.sh greets the given name, or "world" when none is given,
# and in upper case with -u.
set -eu

script="$(dirname -- "$0")/greet.sh"
failures=0

# check <name> <expected> [args...]: run greet.sh with args and compare stdout.
check() {
  name=$1
  expected=$2
  shift 2
  actual=$(sh "$script" "$@")
  if [ "$actual" = "$expected" ]; then
    printf 'ok - %s\n' "$name"
  else
    printf 'not ok - %s\n' "$name"
    printf '  expected: %s\n' "$expected"
    printf '  actual:   %s\n' "$actual"
    failures=$((failures + 1))
  fi
}

check 'no argument greets world' 'Hello, world!'
check 'name argument greets the name' 'Hello, Alice!' Alice
check '-u without name greets WORLD in upper case' 'HELLO, WORLD!' -u
check '-u with name greets the name in upper case' 'HELLO, ALICE!' -u Alice

if [ "$failures" -ne 0 ]; then
  exit 1
fi
```

要点:

- `check`は`sh "$script" "$@"`で引数をそのまま渡すので、`-u`を渡すのに`check`を変える所は無い
- 場合の名前は`-`で始まるが、`printf 'ok - %s\n' "$name"`で書式の外に置くので、そのまま出る

- [ ] **Step 2: テストを走らせて落ちるのを見る**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected（今の`greet.sh`は`-u`を名前として扱い、2つ目以降の引数を無視するため、`-u`の2つの場合はどちらも`Hello, -u!`になる）:

```text
ok - no argument greets world
ok - name argument greets the name
not ok - -u without name greets WORLD in upper case
  expected: HELLO, WORLD!
  actual:   Hello, -u!
not ok - -u with name greets the name in upper case
  expected: HELLO, ALICE!
  actual:   Hello, -u!
exit=1
```

今の2つの場合が`ok`のままで、落ちたのが`-u`の2つだけであり、理由が`actual: Hello, -u!`であることを確かめる。ほかの落ち方（構文の誤り等）なら Step 1 を直す。

- [ ] **Step 3: 最小の実装を書く**

`scripts/greet.sh`の全体を次の内容に置き換える（モードは`755`のまま）。

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when none is given.
# With -u as the first argument, print the greeting in upper case.
set -eu

upper=0
if [ "${1-}" = '-u' ]; then
  upper=1
  shift
fi

if [ "$upper" -eq 1 ]; then
  printf 'Hello, %s!\n' "${1:-world}" | tr '[:lower:]' '[:upper:]'
else
  printf 'Hello, %s!\n' "${1:-world}"
fi
```

要点:

- `${1-}`は、引数が無いときに`set -u`の下でも落ちずに空文字になる
- `-u`は第1引数がちょうど`-u`のときだけ効く。`shift`の後は今と同じ`${1:-world}`で名前を決めるので、`-u`の後の空文字は`WORLD`、2つ目以降の引数は無視になる（REQ-003）
- `else`の道は今の`printf`の行そのままで、`-u`無しの出力・終了コードは変わらない（REQ-004）
- 2つの`printf`の行は同じだが、関数にまとめない（下の「Decision Log」を参照）
- `tr '[:lower:]' '[:upper:]'`は挨拶の全体（`Hello`・名前・`world`）を大文字にする。保証するのは ASCII の`a`〜`z`だけ（REQ-002）

- [ ] **Step 4: テストを走らせて通るのを見る**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected:

```text
ok - no argument greets world
ok - name argument greets the name
ok - -u without name greets WORLD in upper case
ok - -u with name greets the name in upper case
exit=0
```

- [ ] **Step 5: テストの場合に入れない`-u`の細部を手で確かめる**

Run:

```bash
sh scripts/greet.sh -u | od -c
sh scripts/greet.sh -u ''
sh scripts/greet.sh -u 'Mary Ann'
sh scripts/greet.sh -u Alice Bob
sh scripts/greet.sh -u -n
sh scripts/greet.sh -u -u
sh scripts/greet.sh Alice -u
```

Expected（上から順に）:

- `od -c`の出力が`H E L L O , W O R L D ! \n`で、`\n`が末尾に1つだけ（REQ-001・AC-2）
- `HELLO, WORLD!`（REQ-003・AC-2）
- `HELLO, MARY ANN!`（REQ-002・AC-2）
- `HELLO, ALICE!`（REQ-003）
- `HELLO, -N!`（REQ-002）
- `HELLO, -U!`（REQ-003）
- `Hello, Alice!`（第1引数でない`-u`は今と同じく無視。REQ-003・AC-2）

- [ ] **Step 6: `-u`無しの振る舞いが今と1バイトも変わらないことを確かめる**

コミットの前の`HEAD`（土台の`feat/greet-script`のコミット）の`greet.sh`を一時のディレクトリに出し、第1引数が`-u`でない入力で、新しい`greet.sh`と出力・終了コードをバイトで比べる（REQ-004・AC-3）。リポジトリのファイルは変えない。

Run:

```bash
tmp=$(mktemp -d)
git show HEAD:scripts/greet.sh > "$tmp/old.sh"
compare() {
  sh "$tmp/old.sh" "$@" > "$tmp/old.out"; old_status=$?
  sh scripts/greet.sh "$@" > "$tmp/new.out"; new_status=$?
  if cmp -s "$tmp/old.out" "$tmp/new.out" && [ "$old_status" -eq "$new_status" ]; then
    printf 'same: %s\n' "$(cat "$tmp/new.out")"
  else
    printf 'DIFF for args: %s\n' "$*"
  fi
}
compare
compare Alice
compare ''
compare Alice Bob
compare '-n'
compare '-x'
compare 'a\nb'
compare 'Mary Ann'
compare Alice -u
rm -rf "$tmp"
```

Expected: 次の9行が出て、`DIFF`の行は1つも出ない。

```text
same: Hello, world!
same: Hello, Alice!
same: Hello, world!
same: Hello, Alice!
same: Hello, -n!
same: Hello, -x!
same: Hello, a\nb!
same: Hello, Mary Ann!
same: Hello, Alice!
```

続けて、`-u`無しの道が今の行そのままであることを差分で見る。

Run: `git diff HEAD -- scripts/greet.sh`

Expected: 足した行は3行目のコメント・`upper=0`から`if [ "$upper" -eq 1 ]; then`までの行・`tr`の行・`else`・`fi`だけ。今の`printf 'Hello, %s!\n' "${1:-world}"`の行は消えずに（字下げが変わるだけで）`else`の下に残る。

- [ ] **Step 7: POSIX sh への合い・外のコマンド・モード・コメントを確かめる**

Run:

```bash
dash scripts/greet.test.sh; echo "exit=$?"
sh -n scripts/greet.sh scripts/greet.test.sh && echo syntax-ok
head -n 1 scripts/greet.sh scripts/greet.test.sh
grep -nE '\[\[|\blocal\b|\bfunction\b|echo|\$'"'"'|declare|typeset|source ' scripts/greet.sh scripts/greet.test.sh || echo no-bashisms
stat -c '%a %n' scripts/greet.sh scripts/greet.test.sh
grep -n '#' scripts/greet.sh scripts/greet.test.sh
```

Expected:

- `dash`で`ok - ...`の行が4つ出て`exit=0`（AC-5）
- `syntax-ok`（AC-6）
- 両方のファイルの1行目が`#!/bin/sh`（AC-7）
- `no-bashisms`（`grep`が`[[`・`local`・`function`・`echo`・`$'...'`・`declare`・`typeset`・`source`のどれも見つけない。`$((...))`は POSIX の算術展開なので探さない）（AC-7）
- `755 scripts/greet.sh`と`755 scripts/greet.test.sh`（AC-7）
- `#`の行（シバン・`# ...`のコメント・`tr`の`'[:lower:]'`等の行は含まない）がすべて英語（AC-7）
- 目で見て、外のコマンドが`dirname`・`sh`・`tr`だけであること（REQ-006）

- [ ] **Step 8: コミットする**

`git-spice-workflow` skill に従って、`feat/greet-script`の上に積んだブランチにコミットする。push・PR の作成はしない（この流れの公開の段が行う）。

```bash
git add scripts/greet.sh scripts/greet.test.sh
git ls-files -s scripts/greet.sh scripts/greet.test.sh
git-spice commit create -m "feat: add -u upper-case option to greet.sh" -m "When the first argument is exactly -u, greet.sh shifts it off and pipes the usual greeting through tr to print it in upper case, with or without a name. Any other input takes the unchanged printf path, so the output without -u stays byte-for-byte the same. greet.test.sh adds the -u and -u Alice cases."
```

Expected: `git ls-files -s`の両方の行が`100755`で始まる。コミットが1つでき、`git status --short scripts/`が何も出さない。`100644`だった場合は、コミットの前に`git update-index --chmod=+x scripts/greet.sh scripts/greet.test.sh`で直してから確かめ直す。

## Non-Goals

- テストを CI・lefthook の必須のチェックにつなぐこと（REQ-007）。今の CI にはまとめ役のジョブ`checks`が無く、つなぐには CI の組み直しが要る。greet-script の作業で範囲の外とし、後の作業として扱われているものと同じで、この作業で新しく増える物は無い。この PR には入れない
- `-u`のほかのオプション（`-h`・`--help`・`--upper`等の長い形）を足すこと
- オプションの解析の一般化（`getopts`・`--`での打ち切り・`-uX`のようにまとめた形・名前の後ろの`-u`）
- ASCII でない文字（`é`等）を大文字にすること
- 知らないオプション（`-x`等）を誤りにすること（今と同じく名前として扱う）
- テストの枠組み（bats・shunit2等）・`shellcheck`・`checkbashisms`を入れること
- `-u`の細部（空文字・余分な引数・`-u -u`等）や`-u`無しの細部を自動のテストに足すこと（依頼は`-u`の2つの場合だけを求める。Step 5・Step 6 で手で確かめる）

## Verification

実装の後、リポジトリの根で次を走らせ、すべて期待どおりであることを確かめる。

| 確かめる事 | コマンド | 期待 | 対応 |
| --- | --- | --- | --- |
| `-u`の2つの形 | `sh scripts/greet.sh -u`・`sh scripts/greet.sh -u Alice` | `HELLO, WORLD!`・`HELLO, ALICE!`、終了コード0 | AC-1 |
| `-u`の細部 | Task 1 の Step 5 | 各行が期待どおり、末尾の改行が1つ | AC-2 |
| `-u`無しが変わらない | Task 1 の Step 6 | `same:`の9行、`DIFF`無し | AC-3 |
| TDD の順で落ちた | Task 1 の Step 2 | `-u`の2つが`not ok`、終了コード1 | AC-4 |
| テストが sh で通る | `sh scripts/greet.test.sh` | `ok - ...`が4行、終了コード0 | AC-4・AC-5 |
| テストが dash で通る | `dash scripts/greet.test.sh` | `ok - ...`が4行、終了コード0 | AC-5 |
| 構文 | `sh -n scripts/greet.sh scripts/greet.test.sh` | 出力無し、終了コード0 | AC-6 |
| シバン・bash 固有の書き方・モード・コメント | Task 1 の Step 7 | `#!/bin/sh`・`no-bashisms`・`755`・英語 | AC-7 |
| Markdown | `npx --yes markdownlint-cli2@0.24.2 "**/*.md"` | 誤り無し（この計画を含む`docs/`の文書が CI の対象のため） | CI |

## Decision Log

- 2026-12-31: 実装のタスクを Task 1 の1つにした。理由: 2つのファイルの変更は同じ1つの目的（`-u`のオプションとそのテスト）で、テストが確かめる対象と同じコミットに入れるのが`git-spice-workflow` skill の「コミット内容ルール」に合うため
- 2026-12-31: `greet.sh`の2つの`printf`の行を関数にまとめず、設計の形のまま置いた。理由: 16行ほどのスクリプトで、`-u`無しの道が今の行そのままであることが一目で分かるほうが、REQ-004 の確かめと要件の Technical Stories（`-u`無しの道が今の`printf`の行そのままであることを読んで分かるようにする）に合うため
- 2026-12-31: `greet.test.sh`の頭のコメントは、設計の例の1行を2行に分けた（`... when none is given,` / `# and in upper case with -u.`）。理由: 1行だと100文字ほどになり、ファイルのほかの行（80文字以内）と幅を揃えるため。意味は設計の例と同じ
- 2026-12-31: `-u`無しの振る舞いの確かめ（Step 6）は、コミットの前の`HEAD`の`greet.sh`を一時のディレクトリに出して、新しい`greet.sh`と出力・終了コードを`cmp`で比べる形にした。理由: REQ-004 が「1バイトも変わらない」を求めており、期待値を手で書くより今の実装そのものと比べるほうが確かで、リポジトリのファイルを書き換えずに済むため
- 2026-12-31: 計画の中の期待される出力（Step 2・Step 4・Step 5・Step 6）は、計画を書く段で一時のディレクトリに`feat/greet-script`の2つのファイルを出し、設計のコードを当てて dash で走らせて確かめた値を書いた
