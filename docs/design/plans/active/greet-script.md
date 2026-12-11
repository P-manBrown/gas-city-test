---
schema: gc.build.plan.v1
workflow:
  id: gct-3xb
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
    - path: beads/gct-436
      hash: bead:gct-436
    - path: docs/design/specs/greet-script/requirements.md
      hash: sha256:a86c779993bac7d07b31ab5e598026b187d53abe2bdb70fac41899f370359fec
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007]
    - path: docs/design/specs/greet-script/design-candidate.md
      hash: sha256:14fd2204cfdaa4d10998aff39e360e4d119155a9eed744fdf3e0883ed26f57e0
    - path: docs/design/specs/greet-script/spec-approval.md
      hash: sha256:6b99add54d0323d46202c5c0ae441398aa42b7adfa3579fc7249eb5ba70f5eac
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

# greet-script 実装計画

Spec: docs/design/specs/greet-script

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 第1引数に挨拶する POSIX sh の `scripts/greet.sh` と、その2つの場合を確かめる POSIX sh の `scripts/greet.test.sh` を足す。

**Architecture:** `greet.sh` は名前を1つの代入で決め、`printf 'Hello, %s!\n'` で出す。`greet.test.sh` は自分のディレクトリを求めて `sh "$dir/greet.sh"` を走らせ、その場で定義した `check` で結果を比べ、失敗の数を終了コードで返す（設計の案 A）。

**Tech Stack:** POSIX sh（dash の `/bin/sh`）、`printf`・`cd`・`dirname`・`pwd` だけ。新しい依存は無い。

---

## Summary

対象の bead `gct-436` の求めにより、リポジトリの根に `scripts/` を作り、次の2つのファイルを足す。

- `scripts/greet.sh`: 引数が無ければ `Hello, world!`、あれば `Hello, <第1引数>!` を改行付きで標準出力に出し、常に 0 で終わる
- `scripts/greet.test.sh`: 引数無しと `Alice` の2つの場合を確かめ、場合ごとの結果の行と失敗の数の行を出し、全部通れば 0、1つでも落ちれば 1 で終わる

実装のタスクは Task 1 の1つだけ。2つのファイルは片方だけでは意味を成さず（テストは `greet.sh` を、`greet.sh` の受け入れはテストを要る）、合わせて数十行なので分けない。

ビルドの流れのうち、この計画より後の段（計画の見直し、タスクへの分解、実装、実装のまとめ、レビュー、仕上げ、公開）はこの formula が回す。それらは `### Task N` にしない。下の表は、流れの段とこの計画の対応を示すだけのもの。

| 流れの段 | この計画での扱い |
| --- | --- |
| 計画の見直し・分解 | `## Proposed Implementation` の `### Task 1` だけを実装の bead にする |
| 実装 | Task 1 の手順を TDD で行う |
| レビュー・仕上げ・公開 | `## Verification` の確かめを使う。1つの計画を1つの PR にする |

## Current System

- リポジトリはまだ試し用の種の状態で、`README.md`・`.claude/`（規則とスキル）・`.devcontainer*`・`.github/`（PR のテンプレートと CI）・`.markdownlint-cli2.jsonc` しか無い。`scripts/` ディレクトリは無い
- CI（`.github/workflows/ci.yml`）は markdownlint だけを `**/*.md` に走らせる。テストのジョブも `checks` のまとめ役のジョブも無い
- 環境は devcontainer の `javascript-node:1-22-bookworm` で、`/bin/sh` は dash。bats・shellcheck は入っていない
- 既にあるシェルのテスト（`.claude/skills/plan-completion/scripts/tests/`）は bash で、`check <name> <expected> <actual>` の形で `ok`/`FAIL` を出す。この形にならうが、bash なのでコードは使い回さない
- 規則 `.claude/rules/shared/code-comments.md`: コードのコメントは英語で書く
- 後に続く bead `gct-kfm`（`-u` の大文字化のオプション）がこの `greet.sh` の上に作られる

## Proposed Implementation

### ファイルの構成

| ファイル | 作る・変える | 受け持つこと |
| --- | --- | --- |
| `scripts/greet.test.sh` | 作る（mode 755） | `greet.sh` の2つの場合を確かめ、結果を終了コードで返す |
| `scripts/greet.sh` | 作る（mode 755） | 第1引数（無ければ `world`）への挨拶を出す |

ほかのファイルは変えない。CI・lefthook・`README.md` にも触れない（`## Non-Goals` を参照）。

### Task 1: `scripts/greet.sh` とそのテスト `scripts/greet.test.sh` を足す

対象: 入力の bead `gct-436`。満たす要件: REQ-001〜REQ-007。

**Files:**

- Create: `scripts/greet.test.sh`
- Create: `scripts/greet.sh`
- Test: `scripts/greet.test.sh`

作業はリポジトリの根で、この計画の作業ブランチの上で行う。ブランチの作成・コミット・PR は `git-spice-workflow` skill に従う。1つの計画を1つの PR にする（ブランチは1本で、名前は `feat/greet-script`）。

- [ ] **Step 1: 落ちるテストを書く**

`scripts/greet.test.sh` を次の内容で作る。コメントは英語のまま書く。

```sh
#!/bin/sh
# Tests for greet.sh. Run from any directory: sh scripts/greet.test.sh

# Resolve this file's directory so the test works from any working directory.
dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
failures=0

# check <name> <expected> <actual>: print one result line and count failures.
check() {
  if [ "$2" = "$3" ]; then
    printf 'ok   %s\n' "$1"
  else
    printf 'FAIL %s\n  expected: %s\n  actual:   %s\n' "$1" "$2" "$3"
    failures=$((failures + 1))
  fi
}

check 'no argument' 'Hello, world!' "$(sh "$dir/greet.sh")"
check 'one argument' 'Hello, Alice!' "$(sh "$dir/greet.sh" Alice)"

printf '%d failure(s)\n' "$failures"
if [ "$failures" -ne 0 ]; then
  exit 1
fi
```

実行の権限を付ける:

```sh
chmod 755 scripts/greet.test.sh
```

- [ ] **Step 2: テストが落ちることを確かめる**

```sh
sh scripts/greet.test.sh; echo "exit=$?"
```

期待する出力（`greet.sh` がまだ無いので2件とも落ちる。`sh: 0: cannot open ...: No such file` の行が標準エラーに2回出る）:

```text
FAIL no argument
  expected: Hello, world!
  actual:   
FAIL one argument
  expected: Hello, Alice!
  actual:   
2 failure(s)
exit=1
```

- [ ] **Step 3: 通るだけの最小の実装を書く**

`scripts/greet.sh` を次の内容で作る。

```sh
#!/bin/sh
# Print "Hello, <name>!" for the first argument, or "Hello, world!" when no
# argument is given. Extra arguments are ignored.

# ${1-world} falls back only when $1 is unset ($# -eq 0); an empty first
# argument is kept, so `greet.sh ""` prints "Hello, !".
name=${1-world}

printf 'Hello, %s!\n' "$name"
```

実行の権限を付ける:

```sh
chmod 755 scripts/greet.sh
```

注意:

- `${1:-world}`（コロン付き）にしない。空の第1引数で `Hello, world!` になり、BR-4 に反する
- `echo` を使わない。`-n` や `\t` を含む名前がそのまま出なくなり、BR-3 に反する
- 名前を決める代入は1つに保つ。`gct-kfm` がこの代入の前にオプションの分岐を足せるようにするため（TS-2）

- [ ] **Step 4: テストが通ることを確かめる**

```sh
sh scripts/greet.test.sh; echo "exit=$?"
```

期待する出力:

```text
ok   no argument
ok   one argument
0 failure(s)
exit=0
```

- [ ] **Step 5: dash・ほかの作業ディレクトリ・直接の実行で確かめる（REQ-006・US-3）**

```sh
dash scripts/greet.test.sh; echo "exit=$?"
repo=$(pwd); (cd /tmp && sh "$repo/scripts/greet.test.sh"); echo "exit=$?"
scripts/greet.test.sh; echo "exit=$?"
dash scripts/greet.sh Alice
```

期待: 上の3つはどれも Step 4 と同じ3行と `exit=0`。最後は `Hello, Alice!`。

- [ ] **Step 6: テストで自動にしない振る舞いを手で一度確かめる（BR-2〜BR-5・末尾の改行）**

```sh
sh scripts/greet.sh | od -c
sh scripts/greet.sh Alice | od -c
sh scripts/greet.sh Alice Bob
sh scripts/greet.sh -n
sh scripts/greet.sh 'a\tb'
sh scripts/greet.sh ""; echo "exit=$?"
```

期待:

```text
0000000   H   e   l   l   o   ,       w   o   r   l   d   !  \n
0000016
0000000   H   e   l   l   o   ,       A   l   i   c   e   !  \n
0000016
Hello, Alice!
Hello, -n!
Hello, a\tb!
Hello, !
exit=0
```

- [ ] **Step 7: テストが本当に落ちうることを確かめる（REQ-005）**

テストの期待の文字列を一時的に変えて走らせ、元に戻す。

```sh
sed -i 's/Hello, Alice!/Hello, Bob!/' scripts/greet.test.sh
sh scripts/greet.test.sh; echo "exit=$?"
sed -i 's/Hello, Bob!/Hello, Alice!/' scripts/greet.test.sh
sed -i 's/Hello, world!/Hello, there!/' scripts/greet.test.sh
sh scripts/greet.test.sh; echo "exit=$?"
sed -i 's/Hello, there!/Hello, world!/' scripts/greet.test.sh
sh scripts/greet.test.sh; echo "exit=$?"
```

期待: 1回目は `FAIL one argument`（expected `Hello, Bob!`・actual `Hello, Alice!`）と `1 failure(s)`・`exit=1`。2回目は `FAIL no argument` と `1 failure(s)`・`exit=1`。3回目は Step 4 と同じで `exit=0`。最後に `grep -n "^check" scripts/greet.test.sh` で、期待の文字列が `Hello, world!` と `Hello, Alice!` に戻っていることを確かめる。

- [ ] **Step 8: 形の確かめ（REQ-001・REQ-004・REQ-006・REQ-007）**

```sh
head -n 1 scripts/greet.sh scripts/greet.test.sh
test -x scripts/greet.sh && test -x scripts/greet.test.sh && echo executable
grep -nE '\[\[|local |BASH_SOURCE|^[[:space:]]*[A-Za-z_]+=\(|echo ' scripts/greet.sh scripts/greet.test.sh || echo 'no bashisms'
grep -n '#' scripts/greet.sh scripts/greet.test.sh
```

期待: 2つとも先頭行が `#!/bin/sh`。`executable` が出る。`no bashisms` が出る。コメントの行がすべて英語である（目で見る）。

- [ ] **Step 9: コミットする**

2つのファイルを mode 755 のまま足し、`git-spice-workflow` skill に従ってコミットする。コミットのメッセージは英語で、コミットの前に日本語訳を示す。

```sh
git add scripts/greet.sh scripts/greet.test.sh
git ls-files -s scripts/
git-spice commit create -m 'feat: add greet script and its POSIX sh test' -m 'Add scripts/greet.sh, which prints "Hello, <name>!" for its first argument or "Hello, world!" when no argument is given, and scripts/greet.test.sh, which checks both cases and reports the result through its exit status. Both are POSIX sh so they run under dash without new dependencies.'
```

期待: `git ls-files -s scripts/` の2行がどちらも `100755` で始まる。

受け入れの基準（Task 1）:

- REQ-001〜REQ-007 がすべて満たされている（`## Verification` の表の確かめで判定する）
- `scripts/` の2つのファイルのほかに、作業ツリーの変更が無い
- コメントはすべて英語

## Non-Goals

- `-u`（大文字化）のオプション。後に続く bead `gct-kfm` が受け持つ
- テストを CI や lefthook で走らせること。`checks` のまとめ役のジョブを作る変更は別の作業で、要件・設計の段で mayor への範囲外の提案として扱うと決まっている。この計画の PR では `.github/workflows/ci.yml` も `lefthook.yml` も変えない
- オプションの解析、`--help`、多言語化、標準入力からの名前の読み取り
- 共有のテストの補助のライブラリ（案 B）や、bats・shunit2 などのテストの枠組み（案 C）
- 空の第1引数・余分な引数の場合の自動のテスト。振る舞いは必要（BR-2・BR-4）で、Task 1 の Step 6 で手で確かめるが、対象の bead はテストを2つの場合だけに求めている

## Verification

レビュー・仕上げの段では、作業ブランチの先端で次を走らせ、要件ごとに判定する。

| 要件 | 確かめ | 期待 |
| --- | --- | --- |
| REQ-001 | `head -n 1 scripts/greet.sh`・`test -x scripts/greet.sh`・`git ls-files -s scripts/greet.sh` | `#!/bin/sh`、実行できる、`100755` |
| REQ-002 | `sh scripts/greet.sh \| od -c`・`sh scripts/greet.sh; echo $?` | `Hello, world!\n` だけ、終了コード 0 |
| REQ-003 | `sh scripts/greet.sh Alice \| od -c`・`sh scripts/greet.sh Alice; echo $?` | `Hello, Alice!\n` だけ、終了コード 0 |
| REQ-004 | `head -n 1 scripts/greet.test.sh`・`test -x scripts/greet.test.sh`・`git ls-files -s scripts/greet.test.sh`・`check` の行を読む | `#!/bin/sh`、実行できる、`100755`、`no argument` と `one argument` の2つの場合がある |
| REQ-005 | `sh scripts/greet.test.sh; echo $?` と、Task 1 の Step 7 の書き換え | 正しい実装で 0、期待の文字列のどちらを変えても 1 |
| REQ-006 | `dash scripts/greet.test.sh; echo $?`・`dash scripts/greet.sh Alice`・Step 8 の bashism の grep | 0、`Hello, Alice!`、`no bashisms` |
| REQ-007 | 2つのファイルのコメントを読む | すべて英語 |

あわせて次を確かめる。

- `cd /tmp && sh <repo>/scripts/greet.test.sh` が 0 で終わる（US-3・TS-3）
- `sh scripts/greet.sh ""` が `Hello, !`、`sh scripts/greet.sh -n` が `Hello, -n!`、`sh scripts/greet.sh 'a\tb'` が `Hello, a\tb!`、`sh scripts/greet.sh Alice Bob` が `Hello, Alice!`（BR-2〜BR-4）
- 既にある CI の markdownlint が通る。この計画で足す Markdown は `docs/design/` の下だけ

mainへのマージの後でないと確かめられない項目は無いので、`Post-merge Checks` の節は作らない。

## Coverage

| ID | Status |
| --- | --- |
| REQ-001 | covered |
| REQ-002 | covered |
| REQ-003 | covered |
| REQ-004 | covered |
| REQ-005 | covered |
| REQ-006 | covered |
| REQ-007 | covered |

どの要件も Task 1 で満たす。REQ-001・REQ-004 は Step 1・3 の `chmod 755` と Step 8・9、REQ-002・REQ-003 は Step 3・4・6、REQ-005 は Step 4・7、REQ-006 は Step 5・8、REQ-007 は Step 1・3 のコードと Step 8 で満たし、確かめる。

## Decision Log

- 実装のタスクを Task 1 の1つにした。2つのファイルは互いを要り、合わせても小さいので、分けると片方だけでは受け入れを判定できないタスクができるため
- 名前を `name=${1-world}`（コロン無し）の1つの代入で決める。`$1` が無い（`$# -eq 0`）ときだけ `world` になり、空の第1引数はそのまま残るので BR-4 を満たす。if 文で2か所に代入するより、TS-2 の「1つの代入」に素直に合うため
- テストの最後は `if [ "$failures" -ne 0 ]; then exit 1; fi` と明示した。BR-7 の「落ちれば 1」を、最後の `[ ]` の終了コード頼みにせず読んで分かる形にするため
- テストは `greet.sh` の終了コードを確かめない。要件のテストは出力の2つの場合だけを求めており、終了コード 0（BR-5）は `## Verification` で手で確かめるため
- テストが落ちる段（Step 2）ではコミットせず、通った後に2つのファイルを1つのコミットにした。`git-spice-workflow` skill の「1つのコミットは1つの目的」に合わせ、落ちる状態を履歴に残さないため
- この段の bead の説明は、試しの fixture として `slugger.py`・`slugify()` の1つのタスクを例に挙げていた。しかし承認済みの要件（`docs/design/specs/greet-script/requirements.md`）の対象は `scripts/greet.sh` と `scripts/greet.test.sh` で、このリポジトリに `slugger.py` は無い。説明にも「承認済みの要件が別のソースの作業を示すならそれに従う」とあるので、承認済みの要件に従った
- 計画の文書は `plans運用方針`（`.claude/rules/shared/plans-maintenance.md`）に従い日本語で書いた。ただし、build の検査（`gc.build.plan.v1`）が求める節の見出し（Summary・Current System・Proposed Implementation・Non-Goals・Verification）と `### Task N` の見出しの形は英語のまま残した。検査と分解の段がこれらの見出しを読むため
- 作業前の試しとして、Task 1 のコードを一時のディレクトリで実際に走らせ、Step 2・4〜8 の期待の出力がそのとおりになることを確かめた（sh・dash、別の作業ディレクトリ、直接の実行、期待の文字列を変えたときの `exit=1`）

## Self-Review

| 観点 | 結果 |
| --- | --- |
| 要件の網羅 | REQ-001〜REQ-007・BR-1〜BR-7・TS-1〜TS-5・US-1〜US-3 のそれぞれを Task 1 のどの Step が満たすかを `## Coverage` と `## Verification` に示した。抜けは無い |
| 仮の記述 | 未定の印・「後で」・「適切に」の類いは無い。コードの手順にはすべてコードがある |
| 名前の一貫 | `check`・`failures`・`dir`・`name` と、場合の名前 `no argument`・`one argument` は、コードと期待の出力で一致している |
| 流れの段との分け | 計画の見直し以降の流れの段は `### Task N` にせず、`## Summary` の表だけで扱った |
