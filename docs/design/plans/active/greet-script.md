---
schema: gc.build.plan.v1
workflow:
  id: gct-0xs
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
      hash: sha256:3ba9e6e13536e0de31b76c025bcd7d78b2a6dad05e1a68c67efd9db402e3efd4
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009]
    - path: docs/design/specs/greet-script/brainstorming/design-candidate.md
      hash: sha256:e2f41483bd80c4e8b7ad2af25e2bf5578179c186df79d5f19d2eac9a54ec2278
    - path: beads/gct-7m4
      hash: bead:gct-7m4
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

# greet-script 実装計画

Spec: docs/design/specs/greet-script/

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 名前を受けて `Hello, <name>!` を出す POSIX sh のスクリプト `scripts/greet.sh` と、その POSIX sh のテスト `scripts/greet.test.sh` を足し、CI のジョブ `greet-test` で PR ごとにテストを走らせる。

**Architecture:** `greet.sh` は `${1:-world}` で名前を決め、`printf` で 1 行を出すだけの 6 行のスクリプト。`greet.test.sh` は道具を使わず、場合ごとに `check` 関数で `sh greet.sh` の出力と終了コードを比べ、失敗を数えて終了コードで知らせる。`.github/workflows/ci.yml` に、既存の `markdownlint` と並ぶジョブを 1 つ足す。

**Tech Stack:** POSIX sh（dev container と CI の `ubuntu-latest` の `/bin/sh` はどちらも dash）、POSIX の標準のコマンド、GitHub Actions。

---

## Summary

- 対象の bead `gct-7m4` と、承認済みの要求の仕様 `docs/design/specs/greet-script/requirements.md`（REQ-001〜REQ-009）を実装する計画
- 実装の作業は **Task 1 の 1 つだけ**。新しいファイル 2 つ（`scripts/greet.sh`・`scripts/greet.test.sh`）と、`.github/workflows/ci.yml` へのジョブ 1 つを、1 つのコミット・1 つの PR で足す
- 3 つの変更は互いに依存し（テストはスクリプトを呼び、CI のジョブはテストを呼ぶ）、合わせても数十行なので、分けずに 1 つの作業にする（Decision Log を参照）
- 進め方は TDD: 先にテストを書いて失敗を見てから、スクリプトを書いて通す

### この計画とワークフローの段階の対応

ワークフロー（`superpowers-build`）の段階は、この計画の Task にしない。各段階でのこの計画の扱いを下にまとめる。

| 段階 | この計画での扱い |
| --- | --- |
| requirements | 入力。`requirements.md` の REQ-001〜REQ-009 を、この計画の Coverage の表で受ける |
| plan | この文書を作る段階 |
| plan-review | この文書の Task 1 と Coverage の表を見て、要求の抜けを確かめる |
| decompose | `### Task 1` だけを実装の bead にする |
| implement | Task 1 の手順を上から順に行う |
| review 以降 | Verification の節の確かめを、PR の CI と手元の結果で見る |

## Current System

- リポジトリは Gas City の PR の流れを確かめるための試し用のリポジトリ。`scripts/` のディレクトリはまだ無い
- `.github/workflows/ci.yml` は `pull_request` で走り、ジョブは `markdownlint`（name: `Lint Markdown`）の 1 つだけ。中身は次のとおり（全 18 行）

```yaml
name: CI

on:
  pull_request:

permissions:
  contents: read

jobs:
  markdownlint:
    name: Lint Markdown
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - name: Run markdownlint-cli2
        run: npx --yes markdownlint-cli2@0.24.2 "**/*.md"
```

- markdownlint の設定は `.markdownlint-cli2.jsonc`。`.github/**` と `.claude/**` は対象の外。`docs/` の下の Markdown（この計画を含む）は対象
- lefthook・shellcheck のコマンドは入れていない。新しい道具は入れない
- `git config core.fileMode` は `true`。`chmod +x` した実行のビットは `git add` でそのまま mode `100755` になる
- 守る決まり:
  - `.claude/rules/shared/code-comments.md`: コード中のコメントは英語
  - `.claude/rules/shared/lefthook-ci-placement.md`: テストが通るかの確かめは CI に入れる
  - `git-spice-workflow` skill: コミットは `git-spice commit create` で作り、コミットメッセージは英語の Conventional Commits。hook を飛ばさない

## Proposed Implementation

### ファイルの構成

| ファイル | 変更 | 役目 |
| --- | --- | --- |
| `scripts/greet.sh` | 作る（mode `100755`） | 最初の引数（空なら `world`）へ `Hello, <name>!` を 1 行出す |
| `scripts/greet.test.sh` | 作る（mode `100755`） | `greet.sh` を `sh` 経由で 4 つの場合で呼び、`ok` / `not ok` を出し、失敗があれば終了コード 1 |
| `.github/workflows/ci.yml` | 変える（ジョブを 1 つ足す） | PR ごとに `sh scripts/greet.test.sh` を走らせるジョブ `greet-test` |

### Task 1: greet.sh・greet.test.sh と CI のジョブ greet-test を足す

**Files:**

- Create: `scripts/greet.test.sh`
- Create: `scripts/greet.sh`
- Modify: `.github/workflows/ci.yml`（ファイルの末尾、`markdownlint` のジョブの後にジョブを足す。既存の 18 行は変えない）
- Test: `scripts/greet.test.sh`

**要求:** REQ-001〜REQ-009 のすべて（下の Coverage の表を参照）

**作業の場所:** リポジトリの根（以下のコマンドは、とくに書かない限りリポジトリの根で走らせる）

- [ ] **Step 1: 失敗するテストを書く**

`scripts/greet.test.sh` を次の内容で作る。

```sh
#!/bin/sh
# Tests for greet.sh. Run with: sh scripts/greet.test.sh
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
failures=0

# check NAME EXPECTED [ARG...]: run greet.sh with ARGs via sh and compare
# its output and exit status with EXPECTED and 0.
check() {
  case_name=$1
  expected=$2
  shift 2
  if actual=$(sh "$script_dir/greet.sh" "$@"); then
    status=0
  else
    status=$?
  fi
  if [ "$status" -eq 0 ] && [ "$actual" = "$expected" ]; then
    printf 'ok - %s\n' "$case_name"
  else
    printf 'not ok - %s\n' "$case_name"
    printf '  expected: %s (exit 0)\n' "$expected" >&2
    printf '  actual:   %s (exit %s)\n' "$actual" "$status" >&2
    failures=$((failures + 1))
  fi
}

check 'no argument prints the default greeting' 'Hello, world!'
check 'a name is greeted' 'Hello, Alice!' Alice
check 'a name with a space is kept as one value' 'Hello, Mary Ann!' 'Mary Ann'
check 'an empty name falls back to world' 'Hello, world!' ''

if [ "$failures" -gt 0 ]; then
  printf '%s test(s) failed\n' "$failures" >&2
  exit 1
fi
```

書き方の要点:

- `if actual=$(...); then ... else status=$?; fi` で、`set -e` の下でも `greet.sh` の失敗で止まらずに終了コードを取る
- `"$@"` をクォートして渡すので、`Mary Ann` は 1 つの引数、`''` は空の 1 つの引数のまま `greet.sh` へ届く
- `echo` を使わず `printf` で出す。bash の機能（`[[ ]]`・配列・`local` 等）は使わない

実行のビットを付ける:

```bash
chmod +x scripts/greet.test.sh
```

- [ ] **Step 2: テストを走らせて失敗を見る**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected: `greet.sh` がまだ無いので、4 つの場合すべてが `not ok`。標準エラー出力に `sh: 0: cannot open .../scripts/greet.sh: No such file` と `expected: ... (exit 0)` / `actual:    (exit 2)` が出て、最後に `4 test(s) failed` と `exit=1`。

```text
not ok - no argument prints the default greeting
not ok - a name is greeted
not ok - a name with a space is kept as one value
not ok - an empty name falls back to world
4 test(s) failed
exit=1
```

- [ ] **Step 3: 最小の実装を書く**

`scripts/greet.sh` を次の内容で作る。

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when none is given.
set -eu

name=${1:-world}
printf 'Hello, %s!\n' "$name"
```

書き方の要点:

- `${1:-world}` は、引数が無いときも最初の引数が空の文字列のときも `world` にする（REQ-002・REQ-004）。`set -u` の下でも未設定の `$1` で止まらない
- `printf 'Hello, %s!\n' "$name"` は、名前の `\` や `-` で始まる文字列を解釈しない（REQ-005）。`echo` は使わない
- 2 つ目より後の引数は読まないので無視される。オプションの解析はしない（`-u` は後の bead `gct-lf6` の範囲）

実行のビットを付ける:

```bash
chmod +x scripts/greet.sh
```

- [ ] **Step 4: テストを走らせて通るのを見る**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected:

```text
ok - no argument prints the default greeting
ok - a name is greeted
ok - a name with a space is kept as one value
ok - an empty name falls back to world
exit=0
```

- [ ] **Step 5: 手での確かめ（別のディレクトリ・dash・テストが失敗を検知すること・設計の例）**

別のディレクトリから走らせる（REQ-006）:

Run: `(cd / && sh "$OLDPWD/scripts/greet.test.sh"); echo "exit=$?"`

Expected: 4 行の `ok - ...` と `exit=0`。

dash で走らせる（REQ-006・REQ-008）:

Run: `dash scripts/greet.test.sh; echo "exit=$?"`

Expected: 4 行の `ok - ...` と `exit=0`。

設計の例 5〜7（自動のテストには入れない振る舞い）:

Run: `sh scripts/greet.sh Alice Bob; sh scripts/greet.sh -u; sh scripts/greet.sh 'a\nb'`

Expected:

```text
Hello, Alice!
Hello, -u!
Hello, a\nb!
```

テストが失敗を検知すること（例 9）。文言を一時的に変え、確かめたら必ず元に戻す。この変更はコミットしない:

```bash
sed -i 's/Hello,/Hi,/' scripts/greet.sh
sh scripts/greet.test.sh; echo "exit=$?"
sed -i 's/Hi,/Hello,/' scripts/greet.sh
grep -c 'Hello, %s' scripts/greet.sh
sh scripts/greet.test.sh; echo "exit=$?"
```

Expected: 1 回目のテストは 4 行の `not ok - ...`、標準エラー出力に `expected: Hello, ... (exit 0)` と `actual:   Hi, ... (exit 0)`、`4 test(s) failed`、`exit=1`。`grep -c` は `1`（元に戻っている）。2 回目のテストは 4 行の `ok - ...` と `exit=0`。この時点で `greet.sh` はまだコミットしていないので、`git checkout` では戻せない。`sed` で戻す。

- [ ] **Step 6: CI のジョブ greet-test を足す**

`.github/workflows/ci.yml` の末尾（`markdownlint` のジョブの最後の行 `run: npx --yes markdownlint-cli2@0.24.2 "**/*.md"` の後）に、次のジョブを足す。インデントは `markdownlint:` と同じ 2 つの空白から始める。既存の行は変えない。

```yaml
  greet-test:
    name: Test greet script
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - name: Run greet.sh tests
        run: sh scripts/greet.test.sh
```

足した後のファイル全体は次のとおりになる。

```yaml
name: CI

on:
  pull_request:

permissions:
  contents: read

jobs:
  markdownlint:
    name: Lint Markdown
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - name: Run markdownlint-cli2
        run: npx --yes markdownlint-cli2@0.24.2 "**/*.md"
  greet-test:
    name: Test greet script
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - name: Run greet.sh tests
        run: sh scripts/greet.test.sh
```

YAML として読めることを確かめる（dev container に入っている python3 と PyYAML が無い環境では、この確かめは飛ばして PR の CI の結果で見る）:

Run: `python3 -c 'import yaml,sys; d=yaml.safe_load(open(".github/workflows/ci.yml")); print(sorted(d["jobs"]))'`

Expected: `['greet-test', 'markdownlint']`

既存のジョブが変わっていないことを確かめる:

Run: `git diff --unified=0 .github/workflows/ci.yml | grep '^-[^-]' || echo 'no removed lines'`

Expected: `no removed lines`

- [ ] **Step 7: markdownlint を走らせる**

Run: `npx --yes markdownlint-cli2@0.24.2 "**/*.md"`

Expected: エラー 0 件で終了コード 0（REQ-009）。この計画の文書や `docs/design/specs/greet-script/` の文書でエラーが出たら、その Markdown を直してから進む。

- [ ] **Step 8: mode とコメントの言語を確かめてコミットする**

```bash
git add scripts/greet.sh scripts/greet.test.sh .github/workflows/ci.yml
git ls-files -s scripts/
```

Expected: 2 行とも `100755` で始まる（REQ-008）。実際の出力では、`0` とパスの間はタブ。

```text
100755 <hash> 0 scripts/greet.sh
100755 <hash> 0 scripts/greet.test.sh
```

`100644` と出たら `git update-index --chmod=+x scripts/greet.sh scripts/greet.test.sh` で直し、もう一度 `git ls-files -s scripts/` で確かめる。

コメントが英語だけであることを確かめる:

Run: `grep -n '#' scripts/greet.sh scripts/greet.test.sh | grep -P '[^\x00-\x7F]' || echo 'ascii only'`

Expected: `ascii only`

`git-spice-workflow` skill に従ってコミットする。hook を飛ばさない（`--no-verify` を付けない）。AI の帰属の行は付けない:

```bash
git-spice commit create -m 'feat: add POSIX sh greet script with tests and CI job'
```

Expected: コミットが 1 つでき、`git status --short` が空（Step 5 の一時的な変更が残っていない）。

**受け入れの基準:**

- `sh scripts/greet.sh` → `Hello, world!`、`sh scripts/greet.sh Alice` → `Hello, Alice!`、`sh scripts/greet.sh 'Mary Ann'` → `Hello, Mary Ann!`、`sh scripts/greet.sh ''` → `Hello, world!`。どれも終了コード 0
- `sh scripts/greet.test.sh` が 4 行の `ok` と終了コード 0。別のディレクトリからも、`dash` でも通る。`greet.sh` の文言を壊すと `not ok` と終了コード 1
- `git ls-files -s scripts/` が 2 つとも `100755`。コメントは英語。bash の機能・POSIX の外のコマンドを使っていない
- `ci.yml` にジョブ `greet-test` があり、既存の `markdownlint` のジョブは変わっていない
- `npx --yes markdownlint-cli2@0.24.2 "**/*.md"` が通る

## Non-Goals

- `-u` などのオプションの解析（後に続く bead `gct-lf6` の範囲）
- 2 つ目より後の引数を使うこと（無視する）
- `shellcheck`・lefthook の導入
- CI のまとめ役のジョブ `checks` を作ること、GitHub の必須のチェックの設定を変えること。足した `greet-test` は、`checks` ができるまでは必須のチェックにならない。この不足は mayor へ提案する（要求の仕様の Out Of Scope のとおり）
- `README.md` の更新
- 設計の例 5〜7（2 つ目の引数の無視・`-u`・`\` の扱い）を自動のテストに入れること。手での確かめ（Task 1 の Step 5）だけにする

## Verification

自動の確かめ:

| 確かめ | コマンド | 期待 | 走る場所 |
| --- | --- | --- | --- |
| スクリプトのテスト | `sh scripts/greet.test.sh` | 4 行の `ok`、終了コード 0 | 手元、PR の CI（`greet-test`） |
| Markdown の lint | `npx --yes markdownlint-cli2@0.24.2 "**/*.md"` | エラー 0 件 | 手元、PR の CI（`markdownlint`） |

手での確かめ（Task 1 の Step 5・Step 6・Step 8）:

- `(cd / && sh "$OLDPWD/scripts/greet.test.sh")` が通る（別のディレクトリから）
- `dash scripts/greet.test.sh` が通る
- `greet.sh` の文言を一時的に壊すと `not ok` と終了コード 1。確かめた後に元に戻し、コミットしない
- `sh scripts/greet.sh Alice Bob` → `Hello, Alice!`、`sh scripts/greet.sh -u` → `Hello, -u!`、`sh scripts/greet.sh 'a\nb'` → `Hello, a\nb!`
- `git ls-files -s scripts/` が 2 つとも `100755`
- `git diff` で `ci.yml` の既存の行が消えていない

PR での確かめ:

- PR の CI で `Lint Markdown` と `Test greet script` の 2 つのジョブが走り、どちらも通る

mainへのマージ後でないと確かめられない項目は無いので、`Post-merge Checks` の節は作らない。

## Coverage

| ID | Status | 実装の場所 | 確かめ |
| --- | --- | --- | --- |
| REQ-001 | covered | Task 1 Step 3（`greet.sh` の `printf`） | テストの場合 `a name is greeted` |
| REQ-002 | covered | Task 1 Step 3（`${1:-world}`） | テストの場合 `no argument prints the default greeting` |
| REQ-003 | covered | Task 1 Step 1（`greet.test.sh`） | Step 2 で失敗、Step 4 で通る |
| REQ-004 | covered | Task 1 Step 3（`${1:-world}`） | テストの場合 `an empty name falls back to world` |
| REQ-005 | covered | Task 1 Step 3（`printf` と `"$name"`、`echo` 無し） | テストの場合 `a name with a space is kept as one value`、Step 5 の例 5〜7 |
| REQ-006 | covered | Task 1 Step 1（`check` 関数・`script_dir`・`sh` 経由の呼び出し・失敗の数え上げ） | Step 4、Step 5（別のディレクトリ・dash・壊したとき終了コード 1） |
| REQ-007 | covered | Task 1 Step 6（`ci.yml` の `greet-test`） | Step 6 の YAML の確かめ、PR の CI |
| REQ-008 | covered | Task 1 Step 1・Step 3（POSIX sh・英語のコメント）、Step 8（mode） | Step 5 の dash、Step 8 の `git ls-files -s` と英語のコメントの確かめ |
| REQ-009 | covered | Task 1 Step 7 | `npx --yes markdownlint-cli2@0.24.2 "**/*.md"`、PR の CI |

## Decision Log

- **実装の作業を Task 1 の 1 つにした**: 3 つの変更（スクリプト・テスト・CI のジョブ）は、テストがスクリプトを、CI のジョブがテストを呼ぶ一方向の依存で、分けると単独では確かめられない段（テストの無いスクリプト、呼ぶ先の無い CI のジョブ）ができる。合わせても数十行で、1 つのコミット・1 つの PR に収まる。City の決まり（1 つの計画を 1 つの PR にする）にも合う
- **テストを先に書く順にした（TDD）**: Step 2 で `greet.sh` が無いときに 4 つすべてが `not ok` になるのを見て、テストが実際に失敗を検知することを、実装の前に確かめるため
- **テストの `check` 関数で終了コードも比べるようにした**: 要求（REQ-005）はどの場合も終了コード 0 を求める。出力だけを比べると、`greet.sh` が正しい出力の後に 0 以外で終わる壊れ方を見逃すため。比べるのは 1 つの関数のままで、要求の「場合ごとに比べる関数を 1 つ持つ」に合う
- **出力の比べ方は、コマンド置換の結果と期待の文字列を `=` で比べる形にした**: コマンド置換は末尾の改行を落とすので、`Hello, <name>!` の 1 行と期待の文字列がそのまま比べられる。末尾に余分な空の行が付く壊れ方は見逃すが、`printf` 1 つの実装でそれが起きる道は無く、POSIX sh だけで書く範囲で最も素直な形を選んだ
- **CI のジョブは `markdownlint` の後に足し、既存の行は変えない**: 要求（REQ-007・受け入れの基準）が既存のジョブを変えないことを求めるため。checkout は既存のジョブと同じピン留めの版と `persist-credentials: false` にそろえた
- **計画のファイルの場所は `docs/design/plans/active/greet-script.md` にした**: Superpowers の既定の `docs/superpowers/plans/` ではなく、プロジェクトの決まり（`plans-maintenance.md`）とワークフローの `gc.build.plan_path` に従った
- **計画の中のコード（Step 1・Step 3）は、リポジトリの外の一時的なディレクトリで先に走らせて確かめた**: `greet.sh` が無いときに 4 つすべてが `not ok` と終了コード 1、書いた後に 4 つすべてが `ok` と終了コード 0（sh と dash）、文言を壊すと終了コード 1、例 5〜7 の出力が期待どおりになることを見た
