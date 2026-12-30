---
schema: gc.build.plan.v1
workflow:
  id: gct-3ac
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
    - path: beads/gct-5ap
      hash: bead:gct-5ap
    - path: docs/design/specs/greet-script/requirements.md
      hash: sha256:2606172918fb603bbb260cb7b1699c344d255bbdc5acb97516d8a4793bfb155d
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007]
    - path: docs/design/specs/greet-script/design-candidate.md
      hash: sha256:7231bf85a97683927666a8ff058f03f888550b9ef59837dc4dafe3481ad3ddfe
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
---

# greet-script の実装計画

Spec: docs/design/specs/greet-script/

> **For agentic workers:** このplanの `### Task N` の節が実装の作業の単位になる。各ステップはチェックボックス（`- [ ]`）で進み具合を記す。ステップは書いてある順に、TDD（失敗するテストを先に書き、落ちる事を確かめてから実装する）で進める。

**Goal:** 引数の有無で `Hello, <name>!` と `Hello, world!` を出し分ける POSIX sh のスクリプト `scripts/greet.sh` と、それを確かめる依存の無い POSIX sh のテスト `scripts/greet.test.sh` を足す。

**Architecture:** `scripts/greet.sh` は `name=${1-world}` と `printf 'Hello, %s!\n' "$name"` の2行だけを持つ。`scripts/greet.test.sh` は自分の置き場から `greet.sh` を探し、自前の確かめの関数 `assert_output` で4つの場合の出力と終了コードを期待と比べ、失敗が1つでもあれば終了コード 1 で終わる。

**Tech Stack:** POSIX sh（この環境の `/bin/sh` は dash）。外のコマンドは `printf`・`dirname`・`cd`・`pwd` と、`greet.sh` を呼ぶための `sh` だけ。テストの枠組み（bats 等）は使わない。

## Summary

入力のタスク `gct-5ap` の求めを、承認済みの要件 `docs/design/specs/greet-script/requirements.md`（REQ-001〜REQ-007）と設計 `docs/design/specs/greet-script/design-candidate.md`（案 A）のとおりに実装する。新しいファイルは `scripts/greet.sh` と `scripts/greet.test.sh` の2つで、既存のファイルは変えない。

実装の作業は Task 1 の1つだけにする。2つのファイルは片方だけでは確かめられず（テストは `greet.sh` を呼び、`greet.sh` の振る舞いはテストで固める）、合わせても数十行に収まるため、分けると TDD の赤と緑が別の作業に割れてしまう。

## Current System

- リポジトリに `scripts/` のディレクトリは無く、シェルのスクリプトの既存の型も無い
- 開発環境は Debian bookworm で、`/bin/sh` は dash へのリンク。`sh` で走らせれば bash 固有の書き方は落ちる
- `shellcheck` はコマンドとして入っていない。CI（`.github/workflows/ci.yml`）は markdownlint だけで、`lefthook.yml` も無い
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）

## Proposed Implementation

### File Structure

| ファイル | 種類 | 役目 |
| --- | --- | --- |
| `scripts/greet.sh` | 新規（755） | 第1引数（無ければ `world`）で挨拶を1行、標準出力に出す |
| `scripts/greet.test.sh` | 新規（755） | `greet.sh` を `sh` で呼び、4つの場合の終了コードと出力を確かめる |

### Task 1: `scripts/greet.sh` と `scripts/greet.test.sh` を TDD で足す

**Files:**

- Create: `scripts/greet.test.sh`
- Create: `scripts/greet.sh`
- Test: `scripts/greet.test.sh`

**満たす要件:** REQ-001〜REQ-007（AC1〜AC7）

- [ ] **Step 1: 失敗するテストを書く**

`scripts/greet.test.sh` を次の内容で作る。

```sh
#!/bin/sh
# Dependency-free POSIX sh tests for greet.sh.
# Usage: sh scripts/greet.test.sh (works from any directory)

script_dir=$(cd "$(dirname "$0")" && pwd)
failures=0

# assert_output <description> <expected> [greet.sh args...]
# Runs greet.sh with the given args and checks its exit status and stdout.
assert_output() {
  description=$1
  expected=$2
  shift 2
  actual=$(sh "$script_dir/greet.sh" "$@")
  status=$?
  if [ "$status" -eq 0 ] && [ "$actual" = "$expected" ]; then
    printf 'ok - %s\n' "$description"
  else
    printf 'not ok - %s\n' "$description"
    printf '  expected: %s (exit 0)\n' "$expected"
    printf '  actual:   %s (exit %s)\n' "$actual" "$status"
    failures=$((failures + 1))
  fi
}

assert_output 'no argument greets the world' 'Hello, world!'
assert_output 'a name argument greets that name' 'Hello, Alice!' Alice
assert_output 'a name with a space stays one name' 'Hello, Ada Lovelace!' 'Ada Lovelace'
assert_output 'an empty argument greets an empty name' 'Hello, !' ''

if [ "$failures" -ne 0 ]; then
  printf '%s test(s) failed\n' "$failures"
  exit 1
fi
```

4つの場合は要件の REQ-001〜REQ-004 に対応する（引数なし・`Alice`・`"Ada Lovelace"`・`""`）。

- [ ] **Step 2: 実行の権限を付ける**

Run: `chmod 755 scripts/greet.test.sh`

- [ ] **Step 3: テストを走らせ、落ちる事を確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected: `greet.sh` がまだ無いので、4つの場合がすべて `not ok - ...` になり、各場合に `sh: 0: cannot open .../scripts/greet.sh: No such file` が標準エラー出力に出る。最後に `4 test(s) failed` と `exit=1` が出る。

- [ ] **Step 4: 最小の実装を書く**

`scripts/greet.sh` を次の内容で作る。

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when no argument is given.
# An empty argument is still an argument, so it greets an empty name.

name=${1-world}
printf 'Hello, %s!\n' "$name"
```

`${1-world}` はコロン無しの形にする（`${1:-world}` にすると REQ-004 の `""` が `Hello, world!` になり、テストの場合 4 が落ちる）。出力は `echo` でなく `printf` の書式に名前を `%s` の引数として渡す（`-n` で始まる名前や `%`・`\` を含む名前も解釈せずにそのまま出す）。

- [ ] **Step 5: 実行の権限を付ける**

Run: `chmod 755 scripts/greet.sh`

- [ ] **Step 6: テストを走らせ、通る事を確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected:

```text
ok - no argument greets the world
ok - a name argument greets that name
ok - a name with a space stays one name
ok - an empty argument greets an empty name
exit=0
```

- [ ] **Step 7: テストが出力の違いで落ちる事を確かめる（REQ-005）**

`scripts/greet.sh` の書式の `Hello,` を一時的に `Hi,` に変えてテストを走らせ、確かめた後に元へ戻す。

Run: `sed -i 's/Hello,/Hi,/' scripts/greet.sh && sh scripts/greet.test.sh; echo "exit=$?"; sed -i 's/Hi,/Hello,/' scripts/greet.sh`

Expected: 4つの場合がすべて `not ok - ...` になり、`expected: Hello, world! (exit 0)` と `actual:   Hi, world! (exit 0)` のように期待と実際が出る。最後に `4 test(s) failed` と `exit=1`。元へ戻した後に Step 6 のコマンドをもう一度走らせ、4行の `ok - ...` と `exit=0` に戻る事を確かめる。

- [ ] **Step 8: 残りの受け入れの条件を確かめる**

下の「Verification」のコマンドをすべて走らせ、期待のとおりである事を確かめる。

- [ ] **Step 9: コミットする**

`git-spice-workflow` skill に従い、英語のメッセージでコミットする。

```bash
git add scripts/greet.sh scripts/greet.test.sh
git-spice commit create -m 'feat: add a POSIX sh greet script and its test'
```

**Acceptance criteria:**

- `scripts/greet.sh` と `scripts/greet.test.sh` が上の内容で存在し、どちらも1行目が `#!/bin/sh`、権限が 755（`git ls-files -s scripts` で `100755`）
- `sh scripts/greet.test.sh` が4行の `ok - ...` を出して終了コード 0 で終わり、`greet.sh` の出力を変えると 0 以外で終わる
- 「Verification」のコマンドがすべて期待のとおり
- 2つのファイルのコメントが英語で、bash 固有の書き方（`[[ ]]`・配列・`local`・`$'...'`・`echo -e` 等）が無い

## Non-Goals

- 引数の数の検査やエラーの扱い（2つ目以降の引数は無視する）
- 名前の整形（前後の空白の除去・大文字への変換等）や多言語の挨拶
- CI（`.github/workflows/ci.yml`）や lefthook へのテストの組み込み
- `shellcheck` 等の静的な検査の道具やテストの枠組み（bats 等）を入れる事
- 標準入力から走らせる場合（`sh < scripts/greet.test.sh`）の扱い。テストは `$0` から置き場を探すため、ファイルの道筋を渡して走らせる前提とする

## Verification

リポジトリの根で次を走らせる。どの `sh` も dash（`/bin/sh`）で動く。

| 確かめる事 | コマンド | 期待 |
| --- | --- | --- |
| テストがすべて通る（AC5・AC6） | `sh scripts/greet.test.sh; echo "exit=$?"` | 4行の `ok - ...` と `exit=0` |
| 別のディレクトリから走らせても同じ | `(cd scripts && sh greet.test.sh; echo "exit=$?")` | 4行の `ok - ...` と `exit=0` |
| 引数なし（AC1） | `sh scripts/greet.sh \| od -c` | `H e l l o , w o r l d ! \n` で、終わりの改行が1つだけ |
| 名前（AC2） | `sh scripts/greet.sh Alice; echo "exit=$?"` | `Hello, Alice!` と `exit=0` |
| 空白を含む名前（AC3） | `sh scripts/greet.sh 'Ada Lovelace'` | `Hello, Ada Lovelace!` |
| 空の引数（AC4） | `sh scripts/greet.sh ''` | `Hello, !` |
| 2つ目以降の引数は無視 | `sh scripts/greet.sh Alice Bob` | `Hello, Alice!` |
| 名前を解釈しない | `sh scripts/greet.sh '-n %s \t'` | `Hello, -n %s \t!` |
| 標準エラー出力に何も出さない | `sh -c 'sh scripts/greet.sh Alice 2>&1 >/dev/null' \| wc -c` | `0` |
| shebang（AC6） | `head -n 1 scripts/greet.sh scripts/greet.test.sh` | どちらも `#!/bin/sh` |
| 権限 | `git ls-files -s scripts` | 2つのファイルがどちらも `100755` |
| コメントが英語（AC7） | `grep -n '#' scripts/greet.sh scripts/greet.test.sh` | 出たコメントの行がすべて英語 |

`shellcheck` は入っていないため使わない。bash 固有の書き方が無い事は、上のコマンドを dash で走らせる事と、ファイルを読んで確かめる。

### Coverage

| ID | Status | 満たす所 |
| --- | --- | --- |
| REQ-001 | covered | Task 1 の Step 4（`${1-world}`）、テストの場合 1、Verification の AC1 の行 |
| REQ-002 | covered | Task 1 の Step 4、テストの場合 2、Verification の AC2 の行 |
| REQ-003 | covered | Task 1 の Step 4（`"$name"` を `%s` に渡す）、テストの場合 3 |
| REQ-004 | covered | Task 1 の Step 4（コロン無しの `${1-world}`）、テストの場合 4 |
| REQ-005 | covered | Task 1 の Step 1・Step 3・Step 6・Step 7 |
| REQ-006 | covered | Task 1 の Step 1・Step 4 の shebang、Verification を dash で走らせる事 |
| REQ-007 | covered | Task 1 の Step 1・Step 4 のコメント、Verification の AC7 の行 |

## Decision Log

- 2026-12-30: 実装の作業を Task 1 の1つにまとめた。2つのファイルは互いが無いと確かめられず、分けると TDD の赤（テストが落ちる）と緑（実装で通る）が別の作業に割れるため
- 2026-12-30: `assert_output` は出力に加えて `greet.sh` の終了コードが 0 である事も確かめる事にした。設計（`docs/design/specs/greet-script/design-candidate.md`）は出力の比べだけを書くが、REQ-001・REQ-002 は終了コード 0 を求めており、`status=$?` の1行で確かめられるため
- 2026-12-30: `assert_output` の引数は「説明・期待の出力・`greet.sh` に渡す引数」の順にした。設計の「期待の出力と引数を受け取る」に、`ok - <説明>` を出すための説明を先頭に足した形で、残りの引数を `"$@"` のままそのまま渡せるため
- 2026-12-30: 標準エラー出力が空である事（要件の Behavior Requirements の注記）はテストの場合に含めず、Verification の手での確かめにした。要件の REQ-005 がテストに求めるのは REQ-001〜REQ-004 の場合で、テストを小さく保つため
- 2026-12-30: 標準エラー出力の確かめは `sh -c '... 2>&1 >/dev/null'` の形にした。zsh で直に `2>&1 >/dev/null |` と書くと、MULTIOS のため標準出力もパイプに流れて数が合わなくなるため
- 2026-12-30: このplanには `Post-merge Checks` の節を作らない。すべての確かめがマージの前に手元で済むため
