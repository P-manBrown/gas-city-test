---
schema: gc.build.plan.v1
workflow:
  id: gct-1bk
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
      hash: sha256:20e5678062eb6f27c8b9638d444f04e5c86839251f7f5a223b3d381bb8a672ff
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005]
    - path: docs/design/specs/greet-script/design.md
      hash: sha256:a1dd0989d1d6726f7538ba5bb0e36c02e887418c16fe5be458d4322c5743d026
    - path: beads/gct-m5s
      hash: bead:gct-m5s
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
---

# greet-script 実装計画

Spec: docs/design/specs/greet-script

> **エージェントの作業者へ:** この計画の `### Task N` の節は、流れの decompose の段で実装の bead に分けられる。各手順はチェックボックス（`- [ ]`）で進み具合を記す。

**Goal:** 第 1 引数で挨拶する POSIX sh のスクリプト `scripts/greet.sh` と、その 2 つの場合を確かめる POSIX sh のテスト `scripts/greet.test.sh` を足す。

**Architecture:** `greet.sh` は `$#` で引数の有無を見て、`printf 'Hello, %s!\n'` で 1 行を出す（設計の案 A）。`greet.test.sh` は自分の置き場所から `greet.sh` を探して `sh` で動かし、`check` の関数で出力を期待値と比べて `ok`／`FAIL` の行を出す。

**Tech Stack:** POSIX sh（`/bin/sh` は dash）、coreutils（`dirname`）。`shellcheck`・`checkbashisms` は使わない。

---

## Summary

- 依頼（bead `gct-m5s`）と承認済みの要件 `docs/design/specs/greet-script/requirements.md`（REQ-001〜REQ-005）を、1 つの実装の作業（Task 1）で満たす
- 作るファイルは `scripts/greet.sh` と `scripts/greet.test.sh` の 2 つ。どちらも新しく作る
- TDD で進める。テストを先に書き、`greet.sh` がない状態で失敗するのを見てから `greet.sh` を書く
- 2 つのファイルは互いに依存し合い（テストは `greet.sh` を動かす）、片方だけでは確かめられないので、作業を 1 つにまとめる

## Current System

- リポジトリには `scripts/` のディレクトリがまだない
- 開発環境は Debian 12 を基にしたイメージで、`/bin/sh` は `dash`（`/usr/bin/dash`）。`shellcheck`・`checkbashisms` は入っていない
- 既存のシェルのテスト `.claude/skills/plan-completion/scripts/tests/helpers.sh` は、`check <name> <expected> <actual>` の関数で `ok   <name>` か `FAIL <name>` と期待値・実際の値を出し、失敗があれば 0 以外で終わる。ただし bash で書かれている。今回のテストはこの出力の形に合わせ、POSIX sh で書く
- `.claude/rules/shared/scripts-authoring.md` は「基本は bash」と定めるが、その `paths` は `.claude/` と lefthook の下に限られ、`scripts/` には当たらない。依頼が POSIX sh を求めるので、それに従う
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）
- CI（`.github/workflows/ci.yml`）は Markdown の lint だけを走らせ、lefthook もない。テストは手で走らせる

## Proposed Implementation

### ファイルの構成

| ファイル | 役目 |
| --- | --- |
| `scripts/greet.sh`（新規） | 第 1 引数があれば `Hello, <name>!` を、なければ `Hello, world!` を標準出力へ 1 行出す。終了コード 0 |
| `scripts/greet.test.sh`（新規） | 同じディレクトリの `greet.sh` を `sh` で動かし、引数 `Alice` と引数なしの 2 つの場合を確かめる。失敗があれば 1、なければ 0 で終わる |

### 流れとの対応

この計画の作業は Task 1 の 1 つだけである。要件・計画・計画のレビュー・分解・実装・レビュー・公開といった流れの段は、superpowers-build の formula が進めるもので、この計画の作業には含めない。

### Task 1: `scripts/greet.sh` とその POSIX sh のテスト

**Files:**

- Create: `scripts/greet.test.sh`
- Create: `scripts/greet.sh`

**満たす要件:** REQ-001、REQ-002、REQ-003、REQ-004、REQ-005

- [ ] **Step 1: 失敗するテストを書く**

`scripts/greet.test.sh` を次の内容で作る（`scripts/` のディレクトリがなければ `mkdir -p scripts` で作る）。

```sh
#!/bin/sh
# Tests for greet.sh. Run with: sh scripts/greet.test.sh
# Prints one "ok" or "FAIL" line per case and exits 1 if any case fails.
dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd) || exit 1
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

check 'greets the given name' 'Hello, Alice!' "$(sh "$dir/greet.sh" Alice)"
check 'greets the world without arguments' 'Hello, world!' "$(sh "$dir/greet.sh")"

[ "$failures" -eq 0 ] || exit 1
exit 0
```

実行の権限を付ける。

```sh
chmod +x scripts/greet.test.sh
```

- [ ] **Step 2: テストを走らせ、失敗するのを確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected: `greet.sh` がまだないので、dash のエラー（`sh: 0: cannot open .../scripts/greet.sh: No such file`）が標準エラー出力に出たうえで、次の行が出て `exit=1` になる。

```text
FAIL greets the given name
  expected: Hello, Alice!
  actual:   
FAIL greets the world without arguments
  expected: Hello, world!
  actual:   
exit=1
```

- [ ] **Step 3: テストを通す最小の実装を書く**

`scripts/greet.sh` を次の内容で作る。

```sh
#!/bin/sh
# Prints a greeting to standard output.
#
# Usage: greet.sh [name]
#   With a name:    prints "Hello, <name>!"
#   Without a name: prints "Hello, world!"
# Arguments after the first are ignored. An empty first argument still counts
# as a name, so `greet.sh ''` prints "Hello, !".

if [ "$#" -ge 1 ]; then
  name=$1
else
  name=world
fi
printf 'Hello, %s!\n' "$name"
```

実行の権限を付ける。

```sh
chmod +x scripts/greet.sh
```

`${1:-world}` や `echo` に書き換えない。`${1:-world}` は空文字の引数を「引数なし」と同じに扱い、`echo` は名前の中身（`-n` やバックスラッシュ）で出力が変わりうる（設計の案 B・案 C を見よ）。

- [ ] **Step 4: テストを走らせ、通るのを確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected:

```text
ok   greets the given name
ok   greets the world without arguments
exit=0
```

Run: `dash scripts/greet.test.sh; echo "exit=$?"`

Expected: 上と同じ 3 行。

Run: `cd /tmp && sh "$OLDPWD/scripts/greet.test.sh"; echo "exit=$?"; cd "$OLDPWD"`

Expected: 上と同じ 3 行（リポジトリの根以外から走らせても同じ結果になる）。

- [ ] **Step 5: スクリプトを直接動かし、出力と終了コードを確かめる**

Run: `./scripts/greet.sh Alice; echo "exit=$?"; ./scripts/greet.sh; echo "exit=$?"; ./scripts/greet.sh Alice Bob; ./scripts/greet.sh -n`

Expected:

```text
Hello, Alice!
exit=0
Hello, world!
exit=0
Hello, Alice!
Hello, -n!
```

- [ ] **Step 6: テストが誤りを捕まえるのを確かめ、元に戻す**

Run: `sed -i 's/Hello, %s/Hi, %s/' scripts/greet.sh && sh scripts/greet.test.sh; echo "exit=$?"`

Expected: 2 件とも `FAIL` で、`actual:   Hi, Alice!` と `actual:   Hi, world!` が出て `exit=1` になる。

Run: `sed -i 's/Hi, %s/Hello, %s/' scripts/greet.sh && sh scripts/greet.test.sh; echo "exit=$?"`

Expected: 2 件とも `ok` に戻り、`exit=0` になる。`grep -c 'Hello, %s' scripts/greet.sh` が `1` を出し、Step 3 の内容に戻ったことを確かめる。

- [ ] **Step 7: 1 行目・実行の権限・bashism を確かめる**

Run: `head -n 1 scripts/greet.sh scripts/greet.test.sh; ls -l scripts/greet.sh scripts/greet.test.sh`

Expected: どちらも 1 行目が `#!/bin/sh` で、権限の欄に `x` がある（例: `-rwxr-xr-x`）。

Run: `grep -n -E -e '\[\[' -e '(^|[[:space:]])(local|function|declare|typeset)[[:space:]]' -e "[$]'" -e 'echo -e' -e '<<<' -e '[A-Za-z_]+=\(' scripts/greet.sh scripts/greet.test.sh; echo "grep exit=$?"`

Expected: 一致する行が出ず、`grep exit=1` になる。そのうえで 2 つのファイルを読み、`[[ ]]`、配列、`local`、`$'...'`、`function` キーワード、`echo -e` を含まないこと、コメントがすべて英語であることを目で確かめる。

- [ ] **Step 8: コミットする**

`git-spice-workflow` の skill に従い、英語の Conventional Commits のメッセージでコミットする。push や PR は流れの公開の段が行うので、ここでは行わない。

```sh
git add scripts/greet.sh scripts/greet.test.sh
git-spice commit create -m 'feat: add greet.sh greeting script with POSIX sh test'
```

**受け入れの基準:**

- `scripts/greet.sh Alice` が `Hello, Alice!` を出し、0 で終わる（REQ-001）
- `scripts/greet.sh`（引数なし）が `Hello, world!` を出し、0 で終わる（REQ-002）
- `sh scripts/greet.test.sh` が 2 件の `ok` を出し、0 で終わる。`greet.sh` の出力が違えば `FAIL` を出し、1 で終わる（REQ-003）
- 2 つのファイルとも `#!/bin/sh` で始まり、実行の権限を持ち、bashism を含まず、`sh`（dash）と `dash` で同じ結果になる（REQ-004）
- 2 つのファイルのコメントが英語で書かれ、`scripts/greet.sh` の先頭に使い方と出力が書かれている（REQ-005）

## Non-Goals

- CI やフックにテストを組み込むこと
- 2 つ目以降の引数の利用、オプション（`--help` 等）、挨拶の文言の切り替え
- 空文字の引数や余分な引数の場合を自動のテストで確かめること（振る舞いは REQ-001 で決まっており、Task 1 の Step 5 で手で確かめる）
- `shellcheck`・`checkbashisms` 等、環境にない道具を入れること

## Verification

各要件と、それを満たす作業・確かめ方の対応は次のとおり。

| ID | Status | 作業 | 確かめ方 |
| --- | --- | --- | --- |
| REQ-001 | covered | Task 1 Step 3 | Task 1 Step 4（テストの `greets the given name`）と Step 5（終了コード、余分な引数、`-n`） |
| REQ-002 | covered | Task 1 Step 3 | Task 1 Step 4（テストの `greets the world without arguments`）と Step 5（終了コード） |
| REQ-003 | covered | Task 1 Step 1 | Task 1 Step 2（`greet.sh` がないと 1 で終わる）、Step 4（根以外からも通る）、Step 6（誤りを捕まえる） |
| REQ-004 | covered | Task 1 Step 1・Step 3 | Task 1 Step 4（`sh` と `dash`）と Step 7（1 行目、実行の権限、bashism の grep と目視） |
| REQ-005 | covered | Task 1 Step 1・Step 3 | Task 1 Step 7（コメントの目視） |

最後にまとめて走らせる確かめ:

```sh
sh scripts/greet.test.sh; echo "exit=$?"
dash scripts/greet.test.sh; echo "exit=$?"
```

Expected: どちらも `ok` の行が 2 つと `exit=0`。

## Decision Log

- 2026-12-31: 実装の作業を Task 1 の 1 つにまとめた。テストは `greet.sh` を動かして確かめるので、2 つのファイルを別の作業に分けると、片方だけでは確かめられず、TDD の「失敗を見てから実装する」流れも 1 つの作業の中で閉じなくなるため
- 2026-12-31: テストは `greet.sh` の出力だけを `check` で比べ、終了コードは確かめない。REQ-003 が確かめる場合を出力の 2 つと定めているため。`greet.sh` の終了コード 0（REQ-001・REQ-002）は Task 1 Step 5 で手で確かめる
- 2026-12-31: bashism の確かめに、目視に加えて `grep` の一致を足した。`shellcheck`・`checkbashisms` が環境にないため、要件の一覧のうち機械で拾えるものだけを拾い、残りは目視で補う
- 2026-12-31: 計画のレビュー（iteration 1）で承認されたので、計画の `status` を `approved` とした
