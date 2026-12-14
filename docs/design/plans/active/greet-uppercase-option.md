---
schema: gc.build.plan.v1
workflow:
  id: gct-mik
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
      hash: sha256:f64f3f9f20fb3e799b28d4bcc56c305e83b633b71a0bbb55831960d00177829c
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: docs/design/specs/greet-uppercase-option/brainstorming/design.md
      hash: sha256:45d1db95d4eb6b28cffb0430cbe465de50c6b31a1912579f6acf86afa9e3e69d
    - path: docs/design/specs/greet-uppercase-option/brainstorming/spec-approval-summary.md
      hash: sha256:e721ec7d0677bade1cf2ee89fb78c6fd2d9a8eb86af23d19e9056c3ba0174084
    - path: beads/gct-1fv
      hash: bead:gct-1fv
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

# greet-uppercase-option 実装計画

Spec: docs/design/specs/greet-uppercase-option/

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `scripts/greet.sh`に`-u`オプション（挨拶の1行全体を大文字で出す）を足し、`scripts/greet.test.sh`に`-u`の2つの場合を足す。

**Architecture:** 設計の案A。`greet.sh`の引数の扱いの1か所で、第1引数がちょうど`-u`なら`upper=1`にして`shift`する。名前は既存の`name=${1:-world}`のまま。`upper=1`なら`printf`の出力を`LC_ALL=C tr '[:lower:]' '[:upper:]'`に通す。テストは既存の`assert_output`に2行足すだけ。

**Tech Stack:** POSIX sh（`/bin/sh`。開発環境では`dash`）と`tr`（coreutils）だけ。新しい道具・依存は足さない。

---

## Summary

- 元の作業: `gct-1fv`（入力のconvoy `gct-tpv`）。承認済みの要求仕様は`docs/design/specs/greet-uppercase-option/requirements.md`（REQ-001〜REQ-008）
- 変えるもの: 既存の`scripts/greet.sh`と`scripts/greet.test.sh`の2つのファイルだけ
- 実装のtaskは1つ（Task 1）。2つのファイルは互いを確かめ合う一組で、TDDの順（`-u`の場合を足す→失敗を見る→実装する）を1つのtaskの中で行う
- 土台はブランチ`feat/greet-script`（`e0f9e3c`）。まだ`main`にマージされていないため、このplanのブランチはその上にスタックで積む（Cityの規則1）

### ワークフローの段との対応

この計画はSuperpowersのbuildのformula（`superpowers-build`）の`plan`の段の成果物。準備・要求・計画・計画のレビュー・分解・実装・実装の要約・レビュー・仕上げ・公開の各段はformulaが進めるため、ここではtaskにしない。分解の段が実装のbeadにするのは下の`### Task 1`だけ。

| 段 | この計画との関わり |
| --- | --- |
| requirements | 入力。`requirements.md`（承認済み） |
| plan-review | この計画を読み、`status`を判定する |
| decompose | `### Task 1`を実装のbead 1つにする |
| implement | Task 1の手順を、TDDの順で行う |
| review / publish | 1つのplanを1つのPRにする。土台`feat/greet-script`の上に積む（Cityの規則1） |

## Current System

- `scripts/greet.sh`（`feat/greet-script`、mode `100755`）の今の中身:

  ```sh
  #!/bin/sh
  # Print "Hello, <name>!" for the first argument, or "Hello, world!" when it is missing or empty.

  # Keep all argument handling in this one place so later options (such as -u) have a single spot to change.
  name=${1:-world}

  printf 'Hello, %s!\n' "$name"
  ```

- `scripts/greet.test.sh`（mode `100755`）: `assert_output <説明> <期待値> [引数...]`で、標準出力が「期待値と改行1つ」で終了コード0であることを、末尾の`exit=`の印を使って1回の比較で確かめる。場合は「引数無し → `Hello, world!`」「`Alice` → `Hello, Alice!`」の2つで、最後の`assert_output`の行の後に1行ずつ足せば場合が増える。失敗が1つでもあれば終了コード1
- 今の`greet.sh -u`は`Hello, -u!`を出す（`-u`を名前として扱う）
- 開発環境は`.devcontainer.json`（`javascript-node:1-22-bookworm`）。`/bin/sh`は`dash`、`tr`は`/usr/bin/tr`。`shellcheck`のCLIは無い
- CI（`.github/workflows/ci.yml`）はmarkdownlintだけ。シェルのテストのjobは無く、この計画でも足さない（REQ-008）
- 守る規則:
  - `.claude/rules/shared/code-comments.md`: コード中のコメントは英語（REQ-007）
  - `.claude/rules/shared/scripts-authoring.md`: 環境に明示的に入れた言語・コマンドだけを使う（考え方として従う）
  - `.claude/skills/git-spice-workflow`: コミット・ブランチ・PRはgit-spiceで行い、コミットのメッセージは英語のConventional Commits

## Proposed Implementation

### File Structure

| ファイル | 種別 | 役目 |
| --- | --- | --- |
| `scripts/greet.sh` | 変更（mode `100755`のまま） | 第1引数がちょうど`-u`なら`shift`して挨拶の1行全体を大文字で出す。`-u`が無ければ今までどおり |
| `scripts/greet.test.sh` | 変更（mode `100755`のまま） | 既存の2つの場合の後に、`-u`→`HELLO, WORLD!`と`-u Alice`→`HELLO, ALICE!`の2つを足す |

### 要求とtaskの対応

| 要求 | 実装する場所 | 確かめる手順 |
| --- | --- | --- |
| REQ-001 | Task 1 Step 3（`greet.sh`） | Task 1 Step 4・Step 5 |
| REQ-002 | Task 1 Step 3（`greet.sh`） | Task 1 Step 4・Step 5 |
| REQ-003 | Task 1 Step 3（`upper=0`の分岐は今の`printf`のまま） | Task 1 Step 4・Step 5 |
| REQ-004 | Task 1 Step 1（`greet.test.sh`） | Task 1 Step 2・Step 4・Step 6・Step 8 |
| REQ-005 | Task 1 Step 1・Step 3 | Task 1 Step 7 |
| REQ-006 | Task 1全体（既存のファイルを書き換えるだけで、modeを変えない） | Task 1 Step 9 |
| REQ-007 | Task 1 Step 3（コメント） | Task 1 Step 7 |
| REQ-008 | Task 1全体（2つのファイルだけ） | Task 1 Step 9 |

### Task 1: `scripts/greet.sh`に`-u`を足し、`scripts/greet.test.sh`に`-u`の場合を足す

`gct-1fv`の要求をTDDの順で満たす。先に`-u`の2つの場合を足して失敗を見てから、`greet.sh`を変える。作業は土台`feat/greet-script`の上に積んだこのplanのブランチで行う。

**Files:**
- Modify: `scripts/greet.test.sh`（最後の`assert_output`の行の後）
- Modify: `scripts/greet.sh`（頭のコメント、引数の扱い、出力）
- Test: `scripts/greet.test.sh`（`sh scripts/greet.test.sh`で走らせる）

- [ ] **Step 1: 失敗するテストを足す**

`scripts/greet.test.sh`の次の行の直後に、

```sh
assert_output "first argument is the name" "Hello, Alice!" Alice
```

次の2行を足す。既存の`assert_output`の関数・既存の2つの場合・頭のコメントは変えない。

```sh
assert_output "-u upper-cases the default greeting" "HELLO, WORLD!" -u
assert_output "-u upper-cases the greeting with a name" "HELLO, ALICE!" -u Alice
```

- [ ] **Step 2: テストが失敗することを確かめる（`-u`がまだ無い）**

Run: `sh scripts/greet.test.sh; echo "rc=$?"`

Expected: 既存の2つは`ok`。足した2つは`FAIL`で、どちらも`got:  Hello, -u!`。最後に`2 test(s) failed`と`rc=1`。

- [ ] **Step 3: 最小の実装を書く**

`scripts/greet.sh`を次の内容にする（ファイルを置き換えてよいが、modeは`100755`のまま保つ）。

```sh
#!/bin/sh
# Print "Hello, <name>!" for the first argument, or "Hello, world!" when it is missing or empty.
# With -u as the first argument, print the whole greeting in upper case and take the name from the next argument.

# Keep all argument handling in this one place; move to getopts when more options are added.
upper=0
case ${1-} in
  -u)
    upper=1
    shift
    ;;
esac
name=${1:-world}

if [ "$upper" -eq 1 ]; then
  # LC_ALL=C limits the conversion to ASCII a-z so the output does not depend on the locale.
  printf 'Hello, %s!\n' "$name" | LC_ALL=C tr '[:lower:]' '[:upper:]'
else
  printf 'Hello, %s!\n' "$name"
fi
```

注意:

- `-u`は第1引数がちょうど`-u`の時だけ効く。`-x`など他の`-`で始まる第1引数は今までどおり名前として扱う（`Hello, -x!`）。新しいエラーの道は作らない
- `${1-}`（`:`無し）で、引数が無い時も`case`が空文字を見るだけで済む
- `-u`の後の名前が無いか空なら、既存の`${1:-world}`で`world`になる
- `echo`は使わない。`upper=0`の分岐の`printf`は今の行と同じ
- パイプの終了コードは`tr`のもの。通常の入力では0

- [ ] **Step 4: テストが通ることを確かめる**

Run: `sh scripts/greet.test.sh; echo "rc=$?"`

Expected:

```text
ok - no argument greets the world
ok - first argument is the name
ok - -u upper-cases the default greeting
ok - -u upper-cases the greeting with a name
all tests passed
rc=0
```

- [ ] **Step 5: 直接の出力も確かめる（REQ-001〜REQ-003）**

Run:

```sh
sh scripts/greet.sh -u | od -c; echo "rc=$?"
sh scripts/greet.sh -u Alice | od -c; echo "rc=$?"
sh scripts/greet.sh; sh scripts/greet.sh Alice
sh scripts/greet.sh -u ""; sh scripts/greet.sh Alice -u; sh scripts/greet.sh -x
```

Expected: 1つ目は`H E L L O ,   W O R L D ! \n`だけ、2つ目は`H E L L O ,   A L I C E ! \n`だけで、どちらも`rc=0`。続けて`Hello, world!`・`Hello, Alice!`。最後の3つは設計の既定どおり`HELLO, WORLD!`・`Hello, Alice!`・`Hello, -x!`（受け入れ基準ではない。確認のため）。

- [ ] **Step 6: テストが壊れた大文字の処理を見つけることを確かめ、元に戻す（REQ-004）**

Run:

```sh
cp scripts/greet.sh /tmp/greet.sh.bak
sed -i "s/ | LC_ALL=C tr '\[:lower:\]' '\[:upper:\]'//" scripts/greet.sh
grep -n "printf" scripts/greet.sh
sh scripts/greet.test.sh; echo "rc=$?"
cp /tmp/greet.sh.bak scripts/greet.sh
sh scripts/greet.test.sh; echo "rc=$?"
```

Expected: `grep`で2つの`printf`の行がどちらも`tr`無しになっている。1回目は`-u`の2つが`FAIL`（`got:  Hello, world!`・`got:  Hello, Alice!`）で`rc=1`、既存の2つは`ok`。元に戻した後の2回目は`all tests passed`で`rc=0`。`cat scripts/greet.sh`で`tr`の行が戻っていることを目でも確かめる。

- [ ] **Step 7: POSIXに合うか・コメントが英語かを確かめる（REQ-005・REQ-007）**

Run:

```sh
head -n 1 scripts/greet.sh scripts/greet.test.sh
grep -nE '\[\[|local |\$'"'"'|declare |[a-z_]+=\(|\^\^' scripts/greet.sh scripts/greet.test.sh; echo "grep rc=$?"
dash scripts/greet.test.sh; echo "rc=$?"
```

Expected: 2つのファイルとも1行目が`#!/bin/sh`。`grep`は何も出さず`grep rc=1`。`dash`で4つとも`ok`、`all tests passed`と`rc=0`。2つのファイルの`#`のコメントがすべて英語であることを目で確かめる。

- [ ] **Step 8: 別の場所から走らせても通ることを確かめる**

Run: `(cd /tmp && sh "$OLDPWD/scripts/greet.test.sh"; echo "rc=$?")`

Expected: `all tests passed`と`rc=0`。

- [ ] **Step 9: 差分の範囲・modeを確かめてコミットする（REQ-006・REQ-008）**

`.claude/skills/git-spice-workflow`に従い、git-spiceでこのplanのブランチ（`feat/greet-script`の上に積んだもの）にコミットする。コミットのメッセージは英語のConventional Commits。

```sh
git add scripts/greet.sh scripts/greet.test.sh
git ls-files -s scripts/
git diff --cached --stat
git diff --stat feat/greet-script
```

Expected: `git ls-files -s scripts/`で2つとも`100755`。`git diff --cached --stat`は`scripts/greet.sh`と`scripts/greet.test.sh`だけ。`git diff --stat feat/greet-script`は（コミットの後で）`scripts/`の2つと`docs/design/`の下の文書だけで、`.github/workflows/ci.yml`・`.devcontainer.json`・`package.json`の類に変更が無い。

コミットのメッセージ（例）:

```text
feat: add -u option to greet.sh to print the greeting in upper case

With -u as the first argument, greet.sh prints the whole greeting in
upper case via LC_ALL=C tr. Without -u the output is unchanged.
greet.test.sh gains the -u and -u Alice cases.
```

**Acceptance Criteria:**

- `sh scripts/greet.sh -u`が`HELLO, WORLD!`と改行だけを出し、終了コード0（REQ-001）
- `sh scripts/greet.sh -u Alice`が`HELLO, ALICE!`と改行だけを出し、終了コード0（REQ-002）
- `sh scripts/greet.sh`が`Hello, world!`、`sh scripts/greet.sh Alice`が`Hello, Alice!`を出す（REQ-003）
- `sh scripts/greet.test.sh`が4つの場合を確かめて終了コード0。大文字の処理を一時的に外すと`-u`の2つが`FAIL`で終了コード1（REQ-004）
- 2つのファイルとも`#!/bin/sh`で始まり、bash固有の書き方が無い。`dash`でもテストが通る（REQ-005）
- `git ls-files -s scripts/`で2つとも`100755`（REQ-006）
- コメントはすべて英語（REQ-007）
- 土台`feat/greet-script`との差分は`scripts/greet.sh`・`scripts/greet.test.sh`と`docs/design/`の下の文書だけ（REQ-008）

## Non-Goals

- `-u`以外のオプション（`-h`・`--help`・`--upper`などの長いオプション）
- 知らないオプション（例: `-x`）をエラーにすること
- `--`（オプションの終わり）の対応
- `getopts`への移行（オプションが増えた時に行う）
- ASCII以外の文字を大文字にすること
- `greet.sh Alice -u`（名前の後ろの`-u`）を大文字にすること
- CIにシェルのテストやshellcheckのjobを足すこと
- `README.md`の更新
- 既定の振る舞い（`-u ""`・`Alice -u`・`-x`）をテストの場合に入れること。受け入れ基準ではなく、入れるかは実装者が決めてよい

## Verification

計画全体の確かめ方。Task 1のStep 4〜Step 9で、すべて手元で行う（CIでは走らせない）。

| 確かめること | コマンド | 期待 |
| --- | --- | --- |
| テストが通る | `sh scripts/greet.test.sh; echo $?` | 4つとも`ok`、`all tests passed`、`0` |
| `dash`でも通る | `dash scripts/greet.test.sh; echo $?` | `0` |
| 別の場所から通る | `(cd /tmp && sh "$OLDPWD/scripts/greet.test.sh")` | 終了コード0 |
| テストが壊れた大文字の処理を見つける | Task 1 Step 6 | 壊すと`1`（`-u`の2つが`FAIL`）、戻すと`0` |
| 大文字の出力が1行と改行だけ | `sh scripts/greet.sh -u Alice \| od -c` | `HELLO, ALICE!\n`だけ |
| `-u`無しが変わらない | `sh scripts/greet.sh; sh scripts/greet.sh Alice` | `Hello, world!`・`Hello, Alice!` |
| 実行の権限 | `git ls-files -s scripts/` | 2つとも`100755` |
| 差分の範囲 | `git diff --stat feat/greet-script` | `scripts/`の2つと`docs/design/`の下の文書だけ |

### カバレッジ

| ID | Status |
| --- | --- |
| REQ-001 | covered |
| REQ-002 | covered |
| REQ-003 | covered |
| REQ-004 | covered |
| REQ-005 | covered |
| REQ-006 | covered |
| REQ-007 | covered |
| REQ-008 | covered |

## Decision Log

- 実装のtaskは1つにした。`greet.test.sh`の2行と`greet.sh`の変更は互いを確かめ合う一組で、TDDの順を1つのtaskの手順の中で行うのが自然なため。計画の段のbeadの指示は試し用のfixtureの例として`slugger.py`/`slugify()`の単一のtaskを挙げているが、「承認済みの要求が別のソースの作業を示すならそちらに従う」とあり、この入力（`gct-1fv`）の承認済みの要求は`scripts/greet.sh`・`scripts/greet.test.sh`だけを示すため、`slugger.py`は計画に入れない
- 引数の扱いは`case ${1-} in -u) ... esac`にした（設計の案A）。`getopts`は知らないオプション（`-x`）の振る舞いを変えるため使わない。`if [ "$1" = -u ]`ではなく`case`にしたのは、`[`が`-u`を演算子と取り違える心配が無く、後で分岐を足しやすいため
- 大文字の分岐は`if`で2つの`printf`に分けた。`upper=0`の時に`tr`を通さないことで、`-u`無しの出力が今の`printf`の1行と同じだと読んで分かる（REQ-003）
- `greet.sh`の引数の扱いのコメントの「later options (such as -u)」は、`-u`を足した後は古くなるため、「move to getopts when more options are added」に直す
- 計画を書くときに一時ディレクトリで、土台の2つのファイルにこの計画のStep 1・Step 3を当てて、Step 2（`Hello, -u!`で2つが`FAIL`、`rc=1`）・Step 4（4つとも`ok`）・Step 5（`od -c`の出力、既定の振る舞い）・Step 6（`tr`を外すと`-u`の2つが`FAIL`、戻すと`0`）・Step 7（`dash`で通る、`grep`が何も出さない）・Step 8が期待どおりになることを確かめた
- `Post-merge Checks`の節は作らない。mainへのマージの後でないと確かめられない項目が無いため（すべて手元のコマンドで確かめられる）
- 計画の置き場所はリポジトリの規則（`.claude/rules/shared/plans-maintenance.md`）とworkflowの`gc.build.plan_path`に従い`docs/design/plans/active/greet-uppercase-option.md`にした。Superpowersの既定の`docs/superpowers/plans/`は使わない
- 上流のtraceには、`requirements.md`・承認済みの`design.md`・要求の承認の記録`spec-approval-summary.md`と元の作業`gct-1fv`を挙げた
