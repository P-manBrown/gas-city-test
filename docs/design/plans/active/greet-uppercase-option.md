---
schema: gc.build.plan.v1
workflow:
  id: gct-99j
  formula: superpowers-build
methodology:
  pack: superpowers
  name: superpowers-writing-plans
producer:
  formula: superpowers-planning
  stage: plan
  attempt: 1
status: approved
trace:
  upstream:
    - path: docs/design/specs/greet-uppercase-option/requirements.md
      hash: sha256:9e91475fd09c9cc5017e02c1a08334dcbaed1081f33818d7d7130654940a36d4
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007]
    - path: docs/design/specs/greet-uppercase-option/brainstorming/design.md
      hash: sha256:c048d2d4028872d2fb0b28d92b531711ab7695c19f52b0111d7d8d9e18656575
    - path: docs/design/specs/greet-uppercase-option/brainstorming/approval.md
      hash: sha256:800e6316aec151482106492ed437d4ccf2e7eb11200e12395dc16d0b84a39d85
    - path: beads/gct-2k1
      hash: bead:gct-2k1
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
      status: out_of_scope
      rationale: Options other than -u, usage text, "--" handling and errors for unknown options are not requested by gct-2k1 and are not needed by design A.
    - id: REQ-006
      status: out_of_scope
      rationale: Upper-casing multibyte characters is not requested; GNU tr leaves them unchanged and the request and tests use ASCII names only.
    - id: REQ-007
      status: out_of_scope
      rationale: Running the tests in CI or lefthook is already recorded as tech debt on branch docs/tech-debt-greet-test-ci.
---

# greet-uppercase-option 実装計画

Spec: docs/design/specs/greet-uppercase-option

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `scripts/greet.sh` に、挨拶の1行の全体を大文字で出す option `-u` を足し、`scripts/greet.test.sh` に `-u` の2つのケースを足す。

**Architecture:** greet.sh の「名前を決める処理」の前に、第1引数がちょうど `-u` のときだけ印 `upper` を立てて `shift` する短い塊を足す（承認済みの設計の案A）。名前を決める処理は土台のまま使い、出す処理は印があるときだけ `printf` の出力を `tr '[:lower:]' '[:upper:]'` に通す。greet.test.sh は `assert_output` の呼び出しを2行足すだけにする。

**Tech Stack:** POSIX sh（dash = `/bin/sh`）、`printf`・`tr`・`dirname`・`sh`・`[`。テストの道具・shellcheck は使わない（入っていない）。

---

## Summary

- 依頼 `gct-2k1`（convoy `gct-bx3`、workflow root `gct-99j`）の実装計画。承認済みの要件 `docs/design/specs/greet-uppercase-option/requirements.md` の REQ-001〜REQ-004 を、実装の段1つ（下の Task 1）で満たす
- 変えるファイルは `scripts/greet.sh` と `scripts/greet.test.sh` の2つだけ。両方とも土台の作業（`gct-5e2`、ブランチ `feat/greet-script`）で作った既存のファイル
- 進め方は TDD: 先にテストに `-u` の2つのケースを足して失敗を見て、次に greet.sh に `-u` を足して通し、最後に greet.sh の `tr` と `shift` を一時的に外してテストが失敗を拾うことを確かめる
- 下のコードは、計画を書く時点で `feat/greet-script` の2つのファイルを一時のディレクトリに写し、dash で走らせて、赤（`-u` の2つのケースが `actual: Hello, -u!` で FAIL、終了コード 1）・緑（4つの PASS、終了コード 0）・別のディレクトリからの実行・`tr` を外したとき・`shift` を外したときの検出・Example Mapping の例のすべての出力を確かめてある

### 流れの中での位置

この計画は superpowers-build の流れの plan の段の成果物である。準備・要件・計画の審査・分解・実装・実装のまとめ・レビュー・仕上げ・公開の各段は流れ（formula）が行うため、この計画の Task には書かない。分解の段が実装の段に変えるのは `### Task N` の節だけで、この計画では Task 1 だけになる。

| 流れの段 | この計画との関係 |
| --- | --- |
| 計画の審査 | この文書を審査する |
| 分解 | `### Task 1` を実装の段1つにする |
| 実装 | Task 1 の手順を、`feat/greet-script` の上に積んだ作業ブランチで行う |
| レビュー・公開 | Task 1 のコミットを PR にする（1つの計画を1つの PR にし、未マージの `feat/greet-script` の上に1本の鎖として積む） |

## Current System

- `scripts/greet.sh` と `scripts/greet.test.sh` は `feat/greet-script` にだけあり、`main` にはまだ無い（`feat/greet-script` は `main` の上に `60c88e5 feat: add greet.sh and its POSIX sh test` と `6540b42 docs: ...` の2つのコミットを持つ）
- 今の `scripts/greet.sh`（14行）: `#!/bin/sh`・`set -eu`。`$#` が 0 なら `name=world`、そうでなければ `name=$1`。`printf 'Hello, %s!\n' "$name"` で出す。関数は無く、名前を決める塊と出す塊が分かれている
- 今の `scripts/greet.test.sh`: `assert_output <説明> <期待値> <コマンド> [引数...]` を1つ持ち、ケースは `assert_output "no argument prints Hello, world!" ...` と `assert_output "name argument prints Hello, Alice!" ...` の2行。失敗があれば `N test(s) failed` を出して 1 で終わる
- 両方のファイルのモードは `100755`
- `/bin/sh` は dash。`tr` は `/usr/bin/tr`（GNU coreutils、ベースイメージに入っている POSIX の基本の命令）。shellcheck・checkbashisms・bats は入っていない
- CI（`.github/workflows/ci.yml`）は markdownlint だけ。テストを CI で走らせない事は、ブランチ `docs/tech-debt-greet-test-ci` で技術的負債として記録済み
- コードのコメントは英語（`.claude/rules/shared/code-comments.md`）。コミットメッセージ・PR は英語（`git-spice-workflow` skill）。計画・設計は日本語（`.claude/rules/shared/plans-maintenance.md`）

## Proposed Implementation

### ファイルの構成

| ファイル | 種類 | 受け持ち |
| --- | --- | --- |
| `scripts/greet.sh` | 変更 | 先頭のコメントに `-u` の説明を足す。第1引数がちょうど `-u` なら `upper=true` にして `shift` する塊を、名前を決める塊の前に足す。出す塊を、`upper` が `true` のときだけ `tr '[:lower:]' '[:upper:]'` に通す形にする |
| `scripts/greet.test.sh` | 変更 | 今の2つのケースの後に、`-u` → `HELLO, WORLD!` と `-u Alice` → `HELLO, ALICE!` の `assert_output` の呼び出しを2行足す。他は変えない |

### 要件との対応

| 要件 | 満たす所 |
| --- | --- |
| REQ-001 | Task 1 Step 3 の `upper` の塊（`[ "$#" -gt 0 ] && [ "$1" = "-u" ]` と `shift`）と、出す塊の `tr`。Step 4・Step 6・Step 7 で確かめる |
| REQ-002 | Task 1 Step 3 で名前を決める塊を変えない事と、`-u` の外の引数を option とみなさない事。Step 4（今の2つのケース）・Step 7（`-n`・`-U`・`Alice -u`）で確かめる |
| REQ-003 | Task 1 Step 1 の2行。Step 2（赤）・Step 4（緑）・Step 5（別のディレクトリ）・Step 6（壊したとき）で確かめる |
| REQ-004 | Step 3 の英語のコメントと POSIX の書き方、権限を変えない事。Step 7 で確かめる |

### Task 1: greet.sh に `-u` を足し、テストに `-u` の2つのケースを足す

**前提:** 作業は `feat/greet-script` の上に積んだ作業ブランチで行う（`scripts/greet.sh`・`scripts/greet.test.sh` は `main` には無い）。ブランチの作り方は `git-spice-workflow` skill に従う。

**Files:**

- Modify: `scripts/greet.test.sh`（ケースの2行を足す）
- Modify: `scripts/greet.sh`（全体を下の内容にする）
- Test: `scripts/greet.test.sh`（`sh scripts/greet.test.sh` で走らせる）

**受け入れの基準:**

1. `sh scripts/greet.sh -u` が `HELLO, WORLD!` と改行1つを出し、0 で終わる（REQ-001）
2. `sh scripts/greet.sh -u Alice` が `HELLO, ALICE!` と改行1つを出し、0 で終わる（REQ-001）
3. `sh scripts/greet.sh` が `Hello, world!`、`sh scripts/greet.sh Alice` が `Hello, Alice!` を出し、0 で終わる。`sh scripts/greet.sh -n` が `Hello, -n!` を出す（REQ-002）
4. `sh scripts/greet.test.sh` が、リポジトリの根からでも別のディレクトリからでも `PASS:` の行を4つ出し、0 で終わる（REQ-003）
5. greet.sh の `tr` を外す、または `shift` を外すと、`sh scripts/greet.test.sh` が `-u` の2つのケースで `FAIL:` を出して 1 で終わる（REQ-003）
6. 今の2つのケースの行・`assert_output`・失敗の数え方・終了コードの決め方は変わっていない（REQ-003）
7. 2つのファイルの先頭は `#!/bin/sh`、次に `set -eu` があり、bash 固有の書き方（`[[`・`local`・`function`・`${var^^}`・`$'…'`・`echo -e` 等）を使わず、コメントは英語。greet.sh の先頭のコメントが `-u` を説明している。2つのファイルのモードは `100755` のまま（REQ-004）
8. `-u` 以外の option・usage・`--`・知らない option のエラー・多バイトの文字の大文字化を足していない。`.github/workflows/ci.yml` と lefthook の設定を変えていない（REQ-005〜REQ-007）

- [ ] **Step 1: 失敗するテストを書く**

`scripts/greet.test.sh` の、今の2つ目のケースの行

```sh
assert_output "name argument prints Hello, Alice!" "Hello, Alice!" sh "$greet" Alice
```

の直後に、次の2行を足す（他の行は変えない）。

```sh
assert_output "-u prints HELLO, WORLD!" "HELLO, WORLD!" sh "$greet" -u
assert_output "-u with a name prints HELLO, ALICE!" "HELLO, ALICE!" sh "$greet" -u Alice
```

足した後のケースの並びは次のようになる。

```sh
assert_output "no argument prints Hello, world!" "Hello, world!" sh "$greet"
assert_output "name argument prints Hello, Alice!" "Hello, Alice!" sh "$greet" Alice
assert_output "-u prints HELLO, WORLD!" "HELLO, WORLD!" sh "$greet" -u
assert_output "-u with a name prints HELLO, ALICE!" "HELLO, ALICE!" sh "$greet" -u Alice
```

注意: 説明の文字列が `-u` で始まるが、`assert_output` は第1引数を `description=$1` で受けるだけで、`printf 'PASS: %s\n'` の `%s` に渡すため、option として読まれる事は無い（dash で確かめた）。

- [ ] **Step 2: テストを走らせ、失敗することを確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected（greet.sh がまだ `-u` を知らないため、`-u` を名前として `Hello, -u!` を出し、`-u` の2つのケースが FAIL になる）:

```text
PASS: no argument prints Hello, world!
PASS: name argument prints Hello, Alice!
FAIL: -u prints HELLO, WORLD!
  expected: HELLO, WORLD!
  actual:   Hello, -u!
  exit status: 0
FAIL: -u with a name prints HELLO, ALICE!
  expected: HELLO, ALICE!
  actual:   Hello, -u!
  exit status: 0
2 test(s) failed
exit=1
```

- [ ] **Step 3: greet.sh に `-u` を足す**

`scripts/greet.sh` の全体を次の内容にする（権限は変えない。ファイルを書き換えるだけなら `100755` のまま残る）。

```sh
#!/bin/sh
# Print "Hello, <name>!" for the first argument, or "Hello, world!" when no
# argument is given. With -u as the first argument, print the whole greeting
# in upper case, and take the name from the argument after it.
set -eu

# Decide whether to print in upper case. Only an exact first argument -u is
# an option; any other argument, including one that starts with "-", is a name.
# Check $# first so that set -u never reads an unset $1.
upper=false
if [ "$#" -gt 0 ] && [ "$1" = "-u" ]; then
  upper=true
  shift
fi

# Decide the name. Check $# first so that set -u never reads an unset $1.
if [ "$#" -eq 0 ]; then
  name=world
else
  name=$1
fi

# Print the greeting. printf is used because echo treats "-n" and "\" differently across shells.
if [ "$upper" = true ]; then
  printf 'Hello, %s!\n' "$name" | tr '[:lower:]' '[:upper:]'
else
  printf 'Hello, %s!\n' "$name"
fi
```

土台との差は、先頭のコメントに足した `-u` の説明の文、`upper` の塊（コメントを含め8行）、出す塊の `if` だけ。名前を決める塊は1文字も変えない。

書くときの注意:

- `[ "$#" -gt 0 ] && [ "$1" = "-u" ]` の順を崩さない。`[ "$1" = "-u" ]` を先に置くと、引数無しのとき `set -u` で `$1` が未設定として失敗し、今の「no argument」のケースが FAIL になる
- `getopts` は使わない。`-n` 等の名前が知らない option になり、REQ-002 を壊す（承認済みの設計の案B を退けた理由）
- `${name^^}`・`typeset -u` 等は使わない（bash・ksh 固有、REQ-004）。`tr` の範囲は `a-z` ではなく `[:lower:]`・`[:upper:]` にする
- usage・`--`・知らない option のエラーは足さない（REQ-005）

- [ ] **Step 4: テストを走らせ、通ることを確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected:

```text
PASS: no argument prints Hello, world!
PASS: name argument prints Hello, Alice!
PASS: -u prints HELLO, WORLD!
PASS: -u with a name prints HELLO, ALICE!
exit=0
```

- [ ] **Step 5: 別のディレクトリから走らせる**

Run: `(cd /tmp && sh "$OLDPWD/scripts/greet.test.sh"); echo "exit=$?"`

Expected: Step 4 と同じ4行の `PASS:` と `exit=0`。

- [ ] **Step 6: テストが `-u` の失敗を拾うことを確かめ、元に戻す**

greet.sh の `tr` と `shift` を、1つずつ一時的に外して走らせ、終わるたびに必ず元に戻す。

```sh
cp scripts/greet.sh /tmp/greet.sh.orig

# Remove the tr stage.
sed -i "s/ | tr '\[:lower:\]' '\[:upper:\]'//" scripts/greet.sh
sh scripts/greet.test.sh; echo "exit=$?"
cp /tmp/greet.sh.orig scripts/greet.sh

# Remove the shift.
sed -i '/^  shift$/d' scripts/greet.sh
sh scripts/greet.test.sh; echo "exit=$?"
cp /tmp/greet.sh.orig scripts/greet.sh

rm /tmp/greet.sh.orig
sh scripts/greet.test.sh; echo "exit=$?"
git diff --stat -- scripts/greet.sh
```

Expected:

- `tr` を外したとき: 今の2つのケースは `PASS:`、`-u` の2つのケースが `FAIL:`（`actual:   Hello, world!`・`actual:   Hello, Alice!`）、`2 test(s) failed`、`exit=1`
- `shift` を外したとき: `-u` の2つのケースが `FAIL:`（両方とも `actual:   HELLO, -U!`）、`2 test(s) failed`、`exit=1`
- 戻した後: `PASS:` が4行で `exit=0`。`git diff --stat` は Step 3 で入れた差だけを示す（Step 6 の一時の変更が残っていない）

- [ ] **Step 7: 例・改行・権限・POSIX の書き方を手で確かめる**

```sh
sh scripts/greet.sh -u | od -c
sh scripts/greet.sh -u Alice | od -c
sh scripts/greet.sh -u "Mary Ann"; sh scripts/greet.sh -u Alice Bob; sh scripts/greet.sh -u -u
sh scripts/greet.sh Alice -u; sh scripts/greet.sh -n; sh scripts/greet.sh -U
git ls-files -s scripts/greet.sh scripts/greet.test.sh
head -n 1 scripts/greet.sh scripts/greet.test.sh
grep -nE '\[\[|\blocal\b|\bfunction\b|\$'"'"'|echo -e|declare|source |\^\^|typeset|getopts' scripts/greet.sh scripts/greet.test.sh || echo "no bashisms found"
git status --short -- .github lefthook.yml
```

Expected:

- `od -c` の出力が `H E L L O , W O R L D ! \n` と `H E L L O , A L I C E ! \n` で、末尾の `\n` がちょうど1つ
- 例の行が順に `HELLO, MARY ANN!`・`HELLO, ALICE!`・`HELLO, -U!`・`Hello, Alice!`・`Hello, -n!`・`Hello, -U!`（要件の Example Mapping と同じ）
- `git ls-files -s` の2つのモードが `100755`
- 両方の1行目が `#!/bin/sh`
- grep は `no bashisms found` を出す
- `git status` は `.github` と `lefthook.yml` について何も出さない

- [ ] **Step 8: コミットする**

`git-spice-workflow` skill に従い、英語のメッセージで、body 付きでコミットする。2つのファイルは同じ目的の1つの変更なので、1つのコミットにする。

```sh
git add scripts/greet.sh scripts/greet.test.sh
git-spice commit create --no-restack -m "feat: add -u option to greet.sh to print the greeting in upper case

When the first argument is exactly -u, greet.sh shifts it off, decides
the name from the remaining arguments as before, and pipes the greeting
through tr '[:lower:]' '[:upper:]'. Any other argument, including one
that starts with \"-\", is still printed as the name.

greet.test.sh gains the -u and -u Alice cases; the existing cases and
the assert_output helper are unchanged."
```

Expected: コミットが1つでき、`git show --stat HEAD` が `scripts/greet.sh` と `scripts/greet.test.sh` の2つだけを示す。両方のモードが `100755` のまま（`git show HEAD` に `mode change` の行が無い）。

## Non-Goals

- `-u` 以外の option（`-h`・`--help`・`--upper` 等）、usage、`--` の扱い、知らない option のエラー（REQ-005）
- 多バイトの文字（`é` 等）の大文字化（REQ-006。`sh scripts/greet.sh -u José` は `HELLO, JOSé!` のままでよい）
- テストを CI・lefthook で走らせる仕組み（REQ-007、ブランチ `docs/tech-debt-greet-test-ci` で記録済み）
- テストの道具（bats 等）や shellcheck の導入
- Example Mapping で「足さない」とした例（`-u "Mary Ann"`・`-u Alice Bob`・`-u -u`・`Alice -u`・`-n`・`-U`・`-u José`）のテストのケース。振る舞いは Step 7 で手で確かめるだけ
- `scripts/` の他のスクリプト、2つのファイルの `-u` に関わらない書き換え

## Verification

### 受け入れの判定

| 受け入れの基準 | 確かめ方 | 期待 |
| --- | --- | --- |
| 1・2（REQ-001） | `sh scripts/greet.sh -u \| od -c; echo $?` と `sh scripts/greet.sh -u Alice \| od -c; echo $?` | `HELLO, WORLD!\n`・`HELLO, ALICE!\n`、0 |
| 3（REQ-002） | `sh scripts/greet.sh`・`sh scripts/greet.sh Alice`・`sh scripts/greet.sh -n` | `Hello, world!`・`Hello, Alice!`・`Hello, -n!` |
| 4（REQ-003） | `sh scripts/greet.test.sh` を根と `/tmp` から | `PASS:` が4行、0 |
| 5（REQ-003） | Task 1 Step 6 | `tr`・`shift` のどちらを外しても `FAIL:`、1。戻した後は 0 |
| 6（REQ-003） | `git diff <base> -- scripts/greet.test.sh` | 足した2行だけ |
| 7（REQ-004） | Task 1 Step 7 の `head`・`grep`・`git ls-files -s` と目視 | `#!/bin/sh`・`set -eu`・bash 固有の書き方無し・英語のコメント・`-u` の説明・`100755` |
| 8（REQ-005〜REQ-007） | `git diff --stat <base>...HEAD` と目視 | `scripts/` の2つのファイルだけが変わる。`-u` 以外の option 無し |

`<base>` は `feat/greet-script`。

### 要件の対応表

| ID | Status | 満たす所 |
| --- | --- | --- |
| REQ-001 | covered | Task 1 Step 3・Step 4・Step 6・Step 7 |
| REQ-002 | covered | Task 1 Step 3・Step 4・Step 7 |
| REQ-003 | covered | Task 1 Step 1・Step 2・Step 4・Step 5・Step 6 |
| REQ-004 | covered | Task 1 Step 3・Step 7・Step 8 |
| REQ-005 | out_of_scope | 依頼 `gct-2k1` が求めておらず、案Aでは要らない |
| REQ-006 | out_of_scope | 依頼が求めていない。GNU `tr` は多バイトの文字を変えない |
| REQ-007 | out_of_scope | ブランチ `docs/tech-debt-greet-test-ci` で技術的負債として記録済み |

### 危うい点

- 土台の `feat/greet-script` がまだ `main` にマージされていない。この作業はその上に積むため、土台が直されたら積み直し（`git-spice` の restack）が要る
- `tr` を通す経路では、`printf` が失敗しても pipe の終了コードは `tr` のものになる（POSIX sh に `pipefail` は無い）。`printf` が失敗する場面は実際には無く、危うさは小さい
- 末尾の改行の欠けや二重はテストで拾えない。Step 7 の `od -c` で手で補う
- テストを CI で走らせないため、後の変更で壊れても自動では気付けない（REQ-007）

## Decision Log

- 実装の段は Task 1 の1つにする。テストの2行だけの段は greet.sh の変更無しでは緑にできず、2つのファイルの変更は1つの目的（依頼 `gct-2k1`）の1つの変更であるため。分けると、テストだけの段が赤のまま終わる
- 計画の段の指示文は「build fixture では slugger.py / slugify() の Task を1つ」と例を挙げているが、承認済みの要件は `scripts/greet.sh`・`scripts/greet.test.sh` を求めている。要件を正とし、slugger.py の Task は作らない
- greet.sh は Step 3 で全体を示す。差は小さいが、名前を決める塊を1文字も変えない事と、塊の並び（`upper` の塊 → 名前 → 出す）を実装する者が取り違えないようにするため
- 印の変数は `upper`、値は `true`・`false` の文字列にする。設計が例に挙げた名前であり、`[ "$upper" = true ]` で読みやすく比べられるため。`true`・`false` の命令として実行する形（`if $upper; then`）は、変数の中身を命令として走らせる書き方を避けるため使わない
- 出す塊は `if` で2つの `printf` に分け、`tr` を通さない経路を土台と同じ1行のまま残す。`tr` を常に通して印で範囲を変える形（`tr '' ''` 等）は、意図が読み取りにくく、`-u` 無しの経路の振る舞いを土台から変える危うさがあるため使わない
- テストのケースの説明の文言は、今のケースの形（`<入力> prints <期待値>`）に揃えて `-u prints HELLO, WORLD!`・`-u with a name prints HELLO, ALICE!` にする
- テストが失敗を拾う事の確かめは、`tr` を外す場合と `shift` を外す場合の2つにする。要件の Example Mapping の「テストは失敗を数えて終了コードで返す」の2つの例（大文字にしない・`-u` を取り除かない）に合わせるため
- bash 固有の書き方の確かめは `grep` の目安だけにする。shellcheck・checkbashisms が入っておらず、入っていない道具を使わない決まりの趣旨に合わせるため
- コミットの type は `feat` にする。greet.sh に使える新しい option を足す変更であるため。PR のタイトルの type は公開の段が `git-spice-workflow` skill で決める
- この計画には `Post-merge Checks` の節を作らない。main へのマージ後でないと確かめられない項目が無いため
- 作業ブランチは未マージの `feat/greet-script` の上に1本の鎖として積む（City の決まり: 土台が未マージの間は、続きの作業をその上に1本の鎖として積む）。ブランチの名前と作り方は実装の段が `git-spice-workflow` skill で決める
- `docs/design/specs/greet-uppercase-option/` とこの計画は、計画を書いた時点で git に入っていない（untracked）。これらの文書を PR に入れるかどうかは公開の段の扱いとし、Task 1 のコミットには含めない
