---
schema: gc.build.plan.v1
workflow:
  id: gct-v2r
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
    - path: /private/tmp/gctest-65fd00/rigs/gct/docs/design/specs/greet-uppercase-option/requirements.md
      hash: sha256:2dc0ef13982f1ddcafac9c02baf39f91d046dad033c0f4a37d31c4005f1996da
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: /private/tmp/gctest-65fd00/rigs/gct/docs/design/specs/greet-uppercase-option/brainstorming/design.md
      hash: sha256:7c7db469814bc8a4ee5a7e2f33a3f4ded255c5e8db0218d71208c287576bc941
    - path: beads/gct-dt5
      hash: bead:gct-dt5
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

Spec: docs/design/specs/greet-uppercase-option

> **実装する人へ:** この計画は Gas City の superpowers-build の流れの中で実装される。`### Task N` の節だけが実装のビードになる。各ステップはチェックボックス（`- [ ]`）で進み具合を記録する。

**Goal:** `scripts/greet.sh`に`-u`のオプション（挨拶の1行を大文字で出す）を足し、`scripts/greet.test.sh`にその場合を足す。

**Architecture:** 設計の案A。1つ目の引数がちょうど`-u`かを`case ${1-} in`で見て、そうなら印`upper=1`を立てて`shift`する。名前は今と同じ`${1-world}`で決め、挨拶の1行を`printf`で作り、`-u`のときだけ`LC_ALL=C tr '[:lower:]' '[:upper:]'`に通して出す。テストは今の`check`の関数に呼び出しを3行足すだけにする。

**Tech Stack:** POSIX sh（`/bin/sh`はdash）、POSIXの`tr`。外のテストの道具は使わない。

## Summary

gct-dt5の求め（`docs/design/specs/greet-uppercase-option/requirements.md`、REQ-001〜REQ-008、承認済み）を、1つの実装タスク（Task 1）で満たす。Task 1はテストを先に足して失敗を見て（TDD）、本体を変え、2つのファイルの変更を1つのコミットにする。コードとして変えるファイルは`scripts/greet.sh`と`scripts/greet.test.sh`の2つだけで、新しいファイルは足さない。作業は`feat/greet-script`（gct-q3b・gct-mjuの作業）のブランチの上に積む。

このビルドの流れ（prepare・requirements・plan・plan-review・decompose・implement・summarize-implementation・review・finalize・publish）は、superpowers-buildのformulaがすでに段として持つ。この計画はそれらの段を実装タスクにしない。各段とこの計画の対応は次のとおり。

| 段 | この計画との関わり |
| --- | --- |
| requirements | 入力。`docs/design/specs/greet-uppercase-option/requirements.md` |
| plan | この文書を書く段 |
| plan-review | この文書を確かめ、`status`を`approved`にする |
| decompose | `### Task 1`を1つの実装のビードにする |
| implement | Task 1のステップを行う |
| summarize-implementation・review・finalize・publish | Task 1のコミットを確かめ、`feat/greet-script`の上に積んだ1つのPRにする（1つの計画を1つのPRにする） |

### 網羅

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

### 求めとタスクの対応

| 求め | 満たす所 |
| --- | --- |
| REQ-001 | Task 1 Step 3（`case ${1-} in -u) upper=1; shift`・`${1-world}`）、テストの場合「option -u without name」「option -u with Alice」、Step 6の`-u ''`・`-u Alice Bob`・`-u -u`の例 |
| REQ-002 | Task 1 Step 3（`printf ... \| LC_ALL=C tr '[:lower:]' '[:upper:]'`）、テストの2つの`-u`の場合、Step 6の`od -c` |
| REQ-003 | Task 1 Step 3（`-u`でなければ今と同じ`printf`）、テストの場合「no argument」「argument Alice」「-u after name is ignored」、Step 6の`-x`・`-U`・`''`の例 |
| REQ-004 | Task 1 Step 3（`printf`のまま・`echo`を使わない・`set -eu`とshebangのまま・頭のコメントを直す）、Step 4（モード`100755`） |
| REQ-005 | Task 1 Step 1（`check`を3行足す・関数と終わり方は変えない）・Step 2（変える前に2つが失敗して1で終わる）・Step 5（根・`scripts/`の中・`/`から通る）・Step 7（出力を壊すと1で終わる） |
| REQ-006 | Task 1 Step 5（`dash`で走らせる）、Step 3（使うコマンドは`printf`・`tr`だけ） |
| REQ-007 | Task 1 Step 1・Step 3（コメントは英語）、Verificationのコメントの確かめ |
| REQ-008 | Task 1 Step 8（`git diff --name-only feat/greet-script`で変えたコードのファイルが2つだけ） |

## Current System

`feat/greet-script`のブランチ（コミット`bf1a8ed feat: add POSIX sh greeting script with tests`）の状態。`main`にはまだ`scripts/`が無い。

- `scripts/greet.sh`（モード`100755`）の今の中身:

  ```sh
  #!/bin/sh
  # Print a greeting for the first argument, or for "world" when no argument is given.
  set -eu

  # ${1-world} keeps an empty first argument as the name; only a missing one falls back.
  name=${1-world}
  printf 'Hello, %s!\n' "$name"
  ```

  1つ目の引数が空の文字列でも名前とし、2つ目より後は無視する。`-x`・`-n`等の`-`で始まる引数もそのまま名前として出す。今は`./scripts/greet.sh -u`が`Hello, -u!`を出す
- `scripts/greet.test.sh`（モード`100755`）: `set -u`だけ（`set -e`は付けない）。`check NAME EXPECTED_STDOUT EXPECTED_STATUS [ARGS...]`の関数で、`$(dirname -- "$0")/greet.sh`を直に実行し、標準出力と終了コードを比べる。合わなければ`FAIL: <名前>`と期待・実際を標準エラー出力に出して数え、最後に1つでも失敗があれば`<n> case(s) failed`で1、無ければ`all cases passed`で0で終わる。場合は「no argument」「argument Alice」の2つで、次の2行が並んでいる:

  ```sh
  check "no argument" "Hello, world!" 0
  check "argument Alice" "Hello, Alice!" 0 Alice
  ```

- `$(...)`は末尾の改行を取るため、`check`は末尾の改行を比べない。改行は手で`od -c`で確かめる
- CIはMarkdownのlint（markdownlint-cli2）だけ。シェルのテストのjob・shellcheckは無く、この計画でも足さない
- `/bin/sh`はdash。bats・shunit2は入っていない
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）
- コミットとPRは`git-spice-workflow` skillに従う（git-spiceを使う・メッセージは英語・Conventional Commits・hookを飛ばさない）

## Proposed Implementation

### Task 1: scripts/greet.shに-uのオプションを足し、scripts/greet.test.shにその場合を足す

**Files:**

- Modify: `scripts/greet.sh`（全体を書き換える。今は7行）
- Modify: `scripts/greet.test.sh`（`check "argument Alice" ...`の行の後に3行足す）
- Test: `scripts/greet.test.sh`

**振る舞い:** 1つ目の引数がちょうど`-u`なら、それを取り除いて残りから今と同じ規則で名前を決め、挨拶の1行全体をASCIIの大文字にして出す（`./scripts/greet.sh -u` → `HELLO, WORLD!`、`./scripts/greet.sh -u Alice` → `HELLO, ALICE!`）。1つ目の引数が`-u`でない（引数なしを含む）ときは今と全く同じ（`Hello, world!`・`Hello, Alice!`・`Alice -u`は`Hello, Alice!`・`-x`は`Hello, -x!`）。どれも終了コード0で、末尾の改行は1つ。`scripts/greet.test.sh`は今の2つの場合に加えて`-u`・`-u Alice`・`Alice -u`の3つを確かめ、すべて合えば0、1つでも合わなければ1で終わる。

**受け入れ基準:** requirements.mdのAcceptance Criteria 1〜8（REQ-001〜REQ-008）。

**依存:** `feat/greet-script`のブランチ（`scripts/greet.sh`と`scripts/greet.test.sh`がある状態）。ほかのタスクへの依存は無い。

- [ ] **Step 0: 土台のブランチの上に作業のブランチを作る**

`git-spice-workflow` skillに従う。作る前に`git-spice ls --all`で全ブランチを見て、`feat/greet-script`の上にほかの作業のブランチが無いこと（あれば、その一直線の上に積む）を確かめる。

Run:

```sh
git-spice ls --all
git checkout feat/greet-script
git-spice branch create feat/greet-uppercase-option --no-commit
ls -l scripts/
```

Expected: `feat/greet-uppercase-option`が`feat/greet-script`の上にでき、`scripts/greet.sh`と`scripts/greet.test.sh`がどちらも`-rwxr-xr-x`である。

- [ ] **Step 1: 失敗するテストを足す**

`scripts/greet.test.sh`の次の行:

```sh
check "argument Alice" "Hello, Alice!" 0 Alice
```

のすぐ後に、次の3行を足す（ほかの行は変えない）。

```sh
check "option -u without name" "HELLO, WORLD!" 0 -u
check "option -u with Alice" "HELLO, ALICE!" 0 -u Alice
check "-u after name is ignored" "Hello, Alice!" 0 Alice -u
```

足した後、`check`の呼び出しの並びは次の5行になる。

```sh
check "no argument" "Hello, world!" 0
check "argument Alice" "Hello, Alice!" 0 Alice
check "option -u without name" "HELLO, WORLD!" 0 -u
check "option -u with Alice" "HELLO, ALICE!" 0 -u Alice
check "-u after name is ignored" "Hello, Alice!" 0 Alice -u
```

- [ ] **Step 2: テストを走らせ、失敗することを確かめる**

Run: `dash scripts/greet.test.sh; echo "exit=$?"`

Expected（`greet.sh`がまだ`-u`を知らないため）:

```text
FAIL: option -u without name
  expected: stdout=HELLO, WORLD! status=0
  actual:   stdout=Hello, -u! status=0
FAIL: option -u with Alice
  expected: stdout=HELLO, ALICE! status=0
  actual:   stdout=Hello, -u! status=0
2 case(s) failed
exit=1
```

「no argument」「argument Alice」「-u after name is ignored」の3つは今の本体でも合うため`FAIL`に出ない。

- [ ] **Step 3: 本体を書き換える**

`scripts/greet.sh`の中身を次で置き換える。ファイルを消して作り直さず、中身だけを書き換える（実行権を落とさないため）。

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when no argument is given.
# With -u as the first argument, print the whole greeting in upper case (ASCII only).
set -eu

upper=0
# Only an exact -u in the first position is an option; anything else stays a name.
case ${1-} in
  -u)
    upper=1
    shift
    ;;
esac

# ${1-world} keeps an empty first argument as the name; only a missing one falls back.
name=${1-world}
if [ "$upper" -eq 1 ]; then
  # LC_ALL=C limits the conversion to ASCII a-z whatever the locale is.
  printf 'Hello, %s!\n' "$name" | LC_ALL=C tr '[:lower:]' '[:upper:]'
else
  printf 'Hello, %s!\n' "$name"
fi
```

- `case ${1-} in`の`${1-}`は、`set -u`のもとで引数が無いときに止まらないため（requirements.mdの「危うい点」）
- `echo`は使わない（名前が`-n`で始まる・`\`を含むときにも名前をそのまま出すため。REQ-004）
- `printf ... | tr ...`の終了コードは`tr`のものになる。`printf`・`tr`に考える失敗の道は無く、`pipefail`はPOSIXの範囲に無いため、この形で許す（requirements.mdの「危うい点」）
- 知らないオプション（`-x`・`-U`）はエラーにしない。`--`も足さない（REQ-003・REQ-008）

- [ ] **Step 4: 実行権とshebangが残っていることを確かめる**

Run: `ls -l scripts/ && head -n 1 scripts/greet.sh scripts/greet.test.sh`

Expected: 2つのファイルがどちらも`-rwxr-xr-x`で、1行目が`#!/bin/sh`。落ちていたら`chmod +x scripts/greet.sh scripts/greet.test.sh`で戻す。

- [ ] **Step 5: テストを走らせ、通ることを確かめる**

Run:

```sh
sh scripts/greet.test.sh; echo "exit=$?"
./scripts/greet.test.sh; echo "exit=$?"
dash scripts/greet.test.sh; echo "exit=$?"
(cd scripts && ./greet.test.sh; echo "exit=$?")
(cd / && dash "$OLDPWD/scripts/greet.test.sh"; echo "exit=$?")
```

Expected: 5つとも`all cases passed`と`exit=0`。リポジトリの根・`scripts/`の中・別のディレクトリ（`/`）のどこから走らせても通る（AC 5・6）。

- [ ] **Step 6: テストが比べない所と、そのほかの例を手で確かめる**

Run:

```sh
./scripts/greet.sh -u | od -c
./scripts/greet.sh -u Alice | od -c
./scripts/greet.sh -u ''
./scripts/greet.sh -u Alice Bob
./scripts/greet.sh -u -u
./scripts/greet.sh -x
./scripts/greet.sh -U
./scripts/greet.sh ''
./scripts/greet.sh Alice -u
```

Expected:

- `od -c`の2つは、それぞれ`H E L L O , W O R L D ! \n`と`H E L L O , A L I C E ! \n`で終わり、末尾の`\n`は1つだけ（AC 1・2）
- `HELLO, !`（`-u`の後の空の文字列も名前）
- `HELLO, ALICE!`（2つ目より後は無視）
- `HELLO, -U!`（1つ目だけがオプションで、2つ目の`-u`は名前）
- `Hello, -x!`（知らないオプションは名前のまま）
- `Hello, -U!`（ちょうど`-u`だけがオプション）
- `Hello, !`（今と同じ）
- `Hello, Alice!`（`-u`は1つ目の位置だけで見る）

- [ ] **Step 7: 本体の誤りでテストが失敗することを確かめ、戻す**

Run:

```sh
cp scripts/greet.sh /tmp/greet.sh.bak
sed -i "s/LC_ALL=C tr '\[:lower:\]' '\[:upper:\]'/cat/" scripts/greet.sh
dash scripts/greet.test.sh; echo "exit=$?"
cp /tmp/greet.sh.bak scripts/greet.sh
dash scripts/greet.test.sh; echo "exit=$?"
git diff --stat
ls -l scripts/greet.sh
```

Expected:

- 大文字への変換を外したとき: 「option -u without name」（`actual: stdout=Hello, world!`）と「option -u with Alice」（`actual: stdout=Hello, Alice!`）が`FAIL`になり、`2 case(s) failed`・`exit=1`（AC 5）
- 戻した後: `all cases passed`と`exit=0`
- `git diff --stat`は`scripts/greet.sh`と`scripts/greet.test.sh`の2つだけを出し、`scripts/greet.sh`の中身はStep 3と同じ（`cat scripts/greet.sh`で確かめる）。`ls -l`は`-rwxr-xr-x`

- [ ] **Step 8: 変更の範囲を確かめてコミットする**

Run:

```sh
git add scripts/greet.sh scripts/greet.test.sh
git diff --cached --name-only feat/greet-script
git ls-files -s scripts/
git status --short
```

Expected: `git diff --cached --name-only feat/greet-script`が出すのは`scripts/greet.sh`と`scripts/greet.test.sh`の2つだけ（AC 8）。`git ls-files -s scripts/`の2つの行のモードがどちらも`100755`。`git status --short`に、ほかのコードのファイルの変更が無い（このビルドの設計・計画の文書は除く）。

`git-spice-workflow` skillに従い、git-spiceでコミットする。

```sh
git-spice commit create -m "feat: add -u option to greet.sh for an upper-case greeting" -m "When the first argument is exactly -u, greet.sh shifts it off and pipes the greeting through LC_ALL=C tr to print it in ASCII upper case. Without -u the output is unchanged, and -u in any later position is still treated as a name or ignored. greet.test.sh adds check cases for -u, -u Alice and Alice -u."
```

Expected: hookを飛ばさずにコミットが通る（`--no-verify`を使わない）。`git log --oneline -2`で、新しいコミットが`bf1a8ed`の上にある。

## Non-Goals

- `-u`のほかのオプション（`-h`・`--help`・`--upper`等）、使い方の表示
- 知らないオプションをエラーにすること（`getopts`の案Bは採らない）
- `--`によるオプションの終わりの印（`-u`という名前で挨拶する手立て。今の`Hello, -u!`は出せなくなる）
- 2つ目より後の位置での`-u`の解釈（`Alice -u`で大文字にすること）
- ASCIIのほかの文字（`é`・かな等）の大文字への変換
- CIへのシェルのテストのjobの追加、shellcheckの導入
- README・ARCHITECTURE.mdの更新
- `docs/superpowers/specs/`・`docs/superpowers/plans/`への写し
- 2つのスクリプトのほかのコードのファイルの追加・変更

## Verification

Task 1のステップの中で、次をすべて確かめる。

| 確かめる事 | コマンド | 期待 | AC |
| --- | --- | --- | --- |
| 変える前にテストが失敗する（TDD） | Step 2の`dash scripts/greet.test.sh` | `-u`の2つの場合が`FAIL`、`exit=1` | 5 |
| `-u`の出力 | `./scripts/greet.sh -u` と `./scripts/greet.sh -u Alice` | `HELLO, WORLD!`・`HELLO, ALICE!`、終了コード0 | 1・2 |
| 改行が1つだけ付く | `./scripts/greet.sh -u \| od -c` と `./scripts/greet.sh -u Alice \| od -c` | 末尾が`\n`1つ | 1・2 |
| `-u`が無いときは今のまま | `./scripts/greet.sh`・`./scripts/greet.sh Alice`・`./scripts/greet.sh Alice -u` | `Hello, world!`・`Hello, Alice!`・`Hello, Alice!`、終了コード0 | 3 |
| テストが5つの場合を確かめる | `grep -c '^check ' scripts/greet.test.sh` | `5` | 4 |
| テストが根から通る | `sh scripts/greet.test.sh` と `./scripts/greet.test.sh` | 終了コード0 | 5 |
| テストが別の作業ディレクトリから通る | `(cd scripts && ./greet.test.sh)` と `(cd / && dash "$OLDPWD/scripts/greet.test.sh")` | 終了コード0 | 5 |
| 誤りでテストが失敗する | Step 7（大文字への変換を外す） | 終了コード1、標準エラー出力に場合の名前・期待・実際 | 5 |
| dashで動く | `dash scripts/greet.test.sh` | 終了コード0 | 6 |
| コメントが英語 | `grep -n '#' scripts/greet.sh scripts/greet.test.sh` | コメントに日本語が無い | 7 |
| 範囲とモード | `git diff --name-only feat/greet-script` と `git ls-files -s scripts/` | コードのファイルは2つだけ・モード`100755` | 8 |
| Markdownのlint | `npx markdownlint-cli2 docs/design/plans/active/greet-uppercase-option.md` | エラーが無い（CIと同じ確かめ） | — |

## Decision Log

- 実装タスクは1つ（Task 1）にした。テストの3行と本体の変更は互いを確かめ合い、別々のコミットにするとテストだけが失敗する・本体だけが確かめられない状態ができるため。TDDの順（テストを先に足して失敗を見る）はTask 1のステップの中で守る
- 本体の`-u`の扱いは設計の案A（`case ${1-} in -u)`と`shift`）にした。requirements.mdの「受け入れた設計」による。`getopts`（案B）は知らないオプションをエラーにして今の振る舞いを変え、シェルだけでの変換（案C）は行が増えて得が無い
- 大文字のときと今のときで`printf`を`if`の2つの枝に分けた。`-u`が無いときの出力の道を今と全く同じに保ち（REQ-003）、パイプの終了コードの考えを`-u`のときだけに閉じるため
- 印は`upper=0`/`upper=1`の数にし、`[ "$upper" -eq 1 ]`で見た。`set -u`のもとで未定義の変数を見ないよう、`case`の前で必ず`upper=0`を入れる
- Step 7の壊し方は「大文字への変換を`cat`に替える」にした。`-u`の場合だけが失敗し、今の場合が合い続けることで、足した場合が本当に`-u`の振る舞いを見ていることを確かめられるため
- Step 0の作業のブランチ名は`feat/greet-uppercase-option`にした。`git-spice-workflow` skillの`<type>/<変更内容>`の形で、PRのタイトルの型は機能を足すため`feat`
- この計画には`Post-merge Checks`の節を作らない。確かめる事はすべてマージの前にブランチの上で確かめられるため
- 段の指示の例は`slugger.py`/`slugify()`を挙げていたが、承認済みのrequirements.mdはgct-dt5（`scripts/greet.sh`・`scripts/greet.test.sh`）を対象にしている。requirementsに従い、`slugger.py`の作業は計画に入れない
- 曖昧で人の答えが要る点は残っていない（requirements.mdのOpen Questionsは「無い」）
