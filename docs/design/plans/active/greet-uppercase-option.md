---
schema: gc.build.plan.v1
workflow:
  id: gct-42a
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
      hash: sha256:7ccfdd55bab8b59c28cc422ed53531909a9367a04ee9e4be1d4f8b1e6da820cd
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007]
    - path: docs/design/specs/greet-uppercase-option/brainstorming/design.md
      hash: sha256:2b1fa8ab76650a5607acdb82d1bce723df9be157a064789fc79923f93afc6513
    - path: beads/gct-969
      hash: bead:gct-969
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

# greet-uppercase-option 実装計画

Spec: docs/design/specs/greet-uppercase-option

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `scripts/greet.sh`に、第1引数がちょうど`-u`のときだけ挨拶の行全体を大文字で出す選択肢を足し、`scripts/greet.test.sh`に場合7〜14を足す。

**Architecture:** `greet.sh`の`printf`を小さな関数`greet`にまとめ、`case ${1-} in -u)`で第1引数がちょうど`-u`なら`shift`して`greet "$@" | tr '[:lower:]' '[:upper:]'`、それ以外は今までどおり`greet "$@"`を呼ぶ。`greet.test.sh`は`check`の関数と既存の6行を変えず、8つの`check`の呼び出しを足すだけにする。

**Tech Stack:** POSIX sh（devcontainerの`/bin/sh`は`dash`）、coreutilsの`tr`、git、git-spice。

---

## Summary

- 対象のbead: `gct-969`。承認済みの要件: `docs/design/specs/greet-uppercase-option/requirements.md`（REQ-001〜REQ-007）。承認済みの設計: `docs/design/specs/greet-uppercase-option/brainstorming/design.md`（Approach A）
- 変えるファイルは2つ。`scripts/greet.sh`（`-u`の処理と先頭のコメント）と`scripts/greet.test.sh`（場合7〜14の`check`の呼び出しを8行足すだけ）。どちらもmode 100755のまま
- 実装のタスクは**Task 1の1つだけ**にする。テストと本体は一緒に変わり、合わせても20行ほどの差分で、分けると片方だけでは確かめられない段ができるため
- テストを先に書く（TDD）。場合7〜14を足して今の`greet.sh`で走らせ、7〜11と14の6件が`not ok`（12と13は今の挙動を固定する場合なので最初から`ok`）で`# 6 of 14 cases failed`・終了コード1になるのを見てから、`greet.sh`を変えて14件とも`ok`になるのを見る
- 土台のブランチは`feat/greet-script`（commit `0bd8d39`。未マージ）。この作業のブランチはその上に積む（City rules: 未マージの土台の上には1本の鎖として積み、この計画は1つのPRで出す）
- この計画のコードは、計画を書く段で`dash`の上で一度動かして確かめた（赤: 6 of 14 failed、緑: all 14 passed、`tr`の管を外すとまた6 of 14 failed、`-u | od -c`で改行1つ、`-u -u`で`HELLO, -U!`、`-u émile`で`HELLO, éMILE!`）

ワークフローの段（requirements・plan・plan-review・decompose・implement・review・finalize・publish等）は`superpowers-build`のformulaが進める。この計画の`### Task`の節は、そのうちimplementの段で行うソースの作業だけを書く。要件・設計・この計画の文書のコミットとPRの作成は、その段の流れに任せる。

## Current System

- `feat/greet-script`（`0bd8d39`）に`scripts/greet.sh`と`scripts/greet.test.sh`がある。どちらもmode 100755。`main`にはまだ`scripts/`が無い。`feat/greet-script`のworktreeは`worktrees/gct-3xe`にある
- 今の`scripts/greet.sh`（全文）:

```sh
#!/bin/sh
# Print "Hello, NAME!" for the first argument, or "Hello, world!" when it is
# missing or empty. Extra arguments are ignored.
# Usage: greet.sh [NAME]

printf 'Hello, %s!\n' "${1:-world}"
```

- 今の`scripts/greet.test.sh`は`check DESCRIPTION EXPECTED [ARGS...]`という関数で`sh "$dir/greet.sh" "$@"`を走らせ、標準出力と終了コード0を比べる。`check`の呼び出しは6行（要件のExample Mappingの1〜6）で、最後の`check`の行の後に空行と、まとめの行を出す`if [ "$failures" -eq 0 ]; then`の塊がある。まとめの行は`$total`で数えるので、場合を足しても書き換えは要らない
- `/bin/sh`は`dash`。`tr`はcoreutilsにある。`shellcheck`は入っていない
- CI（`.github/workflows/ci.yml`）は`markdownlint-cli2`で`**/*.md`を確かめるだけ。シェルのテストはCIで走らない（greet-scriptのワークフローで技術的負債として提案済み）
- 守るプロジェクトの決まり
  - `.claude/rules/shared/code-comments.md`: コードのコメントは英語で書く（REQ-007）
  - `.claude/rules/shared/plans-maintenance.md`: planは日本語で書き、`Spec:`行と`Decision Log`の節を持つ
  - コミット・ブランチ・PRの操作はプロジェクトの`git-spice-workflow` skillに従う。ただしCity rulesが優先し、この計画は1つのPRで出し、`feat/greet-script`の上に1本の鎖として積む

## Proposed Implementation

### File Structure

| ファイル | 種類 | 受け持つこと |
|----------|------|--------------|
| `scripts/greet.sh` | 変更（mode 100755のまま） | 第1引数がちょうど`-u`なら外し、残りの引数で今までどおりの挨拶を作って`tr`で大文字にする。それ以外は今までどおり。先頭のコメントに`greet.sh [-u] [NAME]`と`-u`の意味・位置を書く |
| `scripts/greet.test.sh` | 変更（mode 100755のまま） | 既存の6つの`check`の行の直後、空行とまとめの`if`の塊の前に、場合7〜14の`check`を8行足す。ほかの行は1文字も変えない |

ほかのソースのファイルは変えない。

### Task 1: `scripts/greet.sh`に`-u`の選択肢を足し、`scripts/greet.test.sh`に場合7〜14を足す

**Files:**

- Modify: `scripts/greet.test.sh`（最後の`check`の行の直後に8行を足す）
- Modify: `scripts/greet.sh`（全体を置き換える。6行→20行）
- Test: `scripts/greet.test.sh`

**この作業で満たす要件:** REQ-001〜REQ-007の全部。

- [ ] **Step 0: 作業の場所とブランチを用意する**

`feat/greet-script`の上に積んだブランチで作業する。`git-spice-workflow` skillに従い、`feat/greet-script`をチェックアウトした状態から新しいブランチを作る。例:

```sh
git checkout feat/greet-script
git-spice branch create feat/greet-uppercase-option
```

（`feat/greet-script`が別のworktree `worktrees/gct-3xe`でチェックアウトされているため`git checkout`できない場合は、実装の段が用意する作業用のworktreeで、`feat/greet-script`を土台にしたブランチを作る。どの方法でも、新しいブランチの親が`feat/greet-script`であればよい。）

確かめ:

```sh
git log --oneline -1 feat/greet-script
sh scripts/greet.test.sh; echo "exit=$?"
```

Expected: `0bd8d39 feat: add scripts/greet.sh with a POSIX sh test`（またはその子孫）、6件の`ok -`、`# all 6 cases passed`、`exit=0`。

- [ ] **Step 1: 失敗するテストを書く**

`scripts/greet.test.sh`の次の行（既存の6番目の`check`）を探す。

```sh
check "special characters are printed literally" 'Hello, -n%s\t!' '-n%s\t'
```

その**直後**（その後の空行と`if [ "$failures" -eq 0 ]; then`より前）に、次の8行をそのまま足す。

```sh
check "-u greets world in upper case" "HELLO, WORLD!" -u
check "-u upper-cases the name" "HELLO, ALICE!" -u Alice
check "-u upper-cases a name with spaces" "HELLO, ADA LOVELACE!" -u "Ada Lovelace"
check "-u with an empty argument greets world" "HELLO, WORLD!" -u ""
check "-u ignores extra arguments" "HELLO, ADA!" -u Ada Bob
check "-u after the name is not an option" "Hello, Alice!" Alice -u
check "-U is a name, not an option" "Hello, -U!" -U
check "-u keeps special characters literal" 'HELLO, -N%S\T!' -u '-n%s\t'
```

足した後のファイルの該当部分は次のようになる。

```sh
check "no argument greets world" "Hello, world!"
check "one name" "Hello, Alice!" Alice
check "name with spaces" "Hello, Ada Lovelace!" "Ada Lovelace"
check "extra arguments are ignored" "Hello, Ada!" Ada Bob
check "empty argument greets world" "Hello, world!" ""
check "special characters are printed literally" 'Hello, -n%s\t!' '-n%s\t'
check "-u greets world in upper case" "HELLO, WORLD!" -u
check "-u upper-cases the name" "HELLO, ALICE!" -u Alice
check "-u upper-cases a name with spaces" "HELLO, ADA LOVELACE!" -u "Ada Lovelace"
check "-u with an empty argument greets world" "HELLO, WORLD!" -u ""
check "-u ignores extra arguments" "HELLO, ADA!" -u Ada Bob
check "-u after the name is not an option" "Hello, Alice!" Alice -u
check "-U is a name, not an option" "Hello, -U!" -U
check "-u keeps special characters literal" 'HELLO, -N%S\T!' -u '-n%s\t'

if [ "$failures" -eq 0 ]; then
```

書くときの注意:

- 8行は要件のExample Mappingの7〜14にこの順で対応する
- 14番目（最後の行）は期待値も引数も**単一引用符**で書く（REQ-005）。`\t`・`\T`はタブではなく、バックスラッシュと文字の2文字。`%`もそのまま
- `check`の関数、既存の6行、`dir=`の行、まとめの`if`の塊は変えない。まとめの行は`$total`で数えるので14件と出る（REQ-005）
- 説明の文字列が`-u`で始まっても問題ない。`check`の中では`printf 'ok - %s\n' "$desc"`のように引数として渡すため

- [ ] **Step 2: テストが失敗するのを見る**

Run（リポジトリの根で）:

```sh
sh scripts/greet.test.sh; echo "exit=$?"
```

Expected: 1〜6・12・13の8件が`ok -`、7〜11と14の6件が`not ok -`（どれも`actual:   Hello, -u! (exit 0)`）。最後は次の2行。

```text
# 6 of 14 cases failed
exit=1
```

12（`-u after the name is not an option`）と13（`-U is a name, not an option`）がここで`ok`なのは正しい。変えてはいけない今の挙動を固定する場合だから。

- [ ] **Step 3: 最小の実装を書く**

`scripts/greet.sh`の中身を、次の内容に**全部置き換える**（コメントは英語。REQ-001・REQ-007）。

```sh
#!/bin/sh
# Print "Hello, NAME!" for NAME, or "Hello, world!" when NAME is missing or
# empty. Extra arguments are ignored.
# Usage: greet.sh [-u] [NAME]
# -u prints the whole greeting in upper case. It must be the first argument;
# in any other position, or in any other spelling, it is not an option.

greet() {
  printf 'Hello, %s!\n' "${1:-world}"
}

case ${1-} in
  -u)
    shift
    greet "$@" | tr '[:lower:]' '[:upper:]'
    ;;
  *)
    greet "$@"
    ;;
esac
```

書くときの注意:

- `case ${1-} in`の`${1-}`は、引数が無いときに空として扱う書き方。`-u)`の型はちょうど`-u`にだけ合い、`-U`・`-uu`・`-n%s\t`等には合わない（REQ-004）
- 名前は今までどおり`printf`の**引数**として渡す。書式にはしない（REQ-002）。`${1:-world}`は空の名前も`world`にする（REQ-002）
- `greet`の中の`$1`は関数の第1引数で、`greet "$@"`で渡した残りの引数の先頭。`-u`を`shift`した後なら名前、`-u`が無ければ今までどおりの第1引数になる
- 大文字にするのは`tr '[:lower:]' '[:upper:]'`だけ。外のコマンドは`tr`のほかに足さない（REQ-006）。`${var^^}`・`typeset -u`等のbashismは使わない
- `exit`は書かない。管の終了コードは`tr`の0、`-u`が無いときは`printf`の0になる（REQ-003）
- ファイルを置き換えてもmode 100755が保たれることを、Step 6で確かめる

- [ ] **Step 4: テストが通るのを見る**

Run（リポジトリの根で）:

```sh
sh scripts/greet.test.sh; echo "exit=$?"
```

Expected:

```text
ok - no argument greets world
ok - one name
ok - name with spaces
ok - extra arguments are ignored
ok - empty argument greets world
ok - special characters are printed literally
ok - -u greets world in upper case
ok - -u upper-cases the name
ok - -u upper-cases a name with spaces
ok - -u with an empty argument greets world
ok - -u ignores extra arguments
ok - -u after the name is not an option
ok - -U is a name, not an option
ok - -u keeps special characters literal
# all 14 cases passed
exit=0
```

- [ ] **Step 5: 受け入れの確かめを手で行う**

次を1つずつ走らせ、Expectedのとおりか確かめる。

```sh
sh scripts/greet.sh -u | od -c
```

Expected: `H E L L O , W O R L D ! \n`（改行がちょうど1つ。REQ-002。コマンド置換は末尾の改行を消すので、テストではなくここで確かめる）。

```sh
sh scripts/greet.sh -u Alice; echo "exit=$?"
```

Expected: `HELLO, ALICE!`の後に`exit=0`（REQ-003）。

```sh
sh scripts/greet.sh -u -u
sh scripts/greet.sh -u émile
```

Expected: `HELLO, -U!`と`HELLO, éMILE!`（要件の「テストにはしないが決めた場合」。非ASCIIの文字が大文字にならないのは受け入れた制約。REQ-003）。

```sh
cp scripts/greet.sh /tmp/greet.sh.bak
sed -i "s/ | tr '\[:lower:\]' '\[:upper:\]'//" scripts/greet.sh
grep -c 'tr ' scripts/greet.sh
sh scripts/greet.test.sh; echo "exit=$?"
cp /tmp/greet.sh.bak scripts/greet.sh
grep -c "tr '\[:lower:\]' '\[:upper:\]'" scripts/greet.sh
sh scripts/greet.test.sh >/dev/null; echo "exit=$?"
```

Expected: 1つめの`grep -c`は`0`（`tr`の管が外れた）。`sh`では7〜11と14の6件が`not ok`（`actual:   Hello, world! (exit 0)`等）で`# 6 of 14 cases failed`と`exit=1`が出る（REQ-005の、大文字にする処理を外すとテストが落ちること）。最後の`grep -c`は`1`、最後の`sh`は`exit=0`を出し、`greet.sh`が元に戻ったことを示す（`cp`で戻すので、`chmod`のmodeも中身もStep 3のとおり。コミットの前でも後でも行える）。

```sh
head -n 1 scripts/greet.sh scripts/greet.test.sh
```

Expected: どちらも`#!/bin/sh`（REQ-001・REQ-006）。

`shellcheck`があれば`shellcheck -s sh scripts/greet.sh scripts/greet.test.sh`が何も出さないことを確かめる。この環境には無いので、無ければ飛ばしてよい（REQ-006。必須の確かめではない）。

両方のファイルのコメントが全部英語であること、`greet.sh`の先頭のコメントに`greet.sh [-u] [NAME]`・`-u`で大文字になること・`-u`は第1引数でなければならないことが書いてあることを目で確かめる（REQ-001・REQ-007）。

- [ ] **Step 6: コミットする**

`git-spice-workflow` skillに従って、2つのファイルをコミットする。コミットメッセージのtypeと言語はそのskillに従う。例:

```sh
git add scripts/greet.sh scripts/greet.test.sh
git-spice commit create -m "feat: add -u option to scripts/greet.sh"
```

コミットの後、次を確かめる。

```sh
git ls-files -s scripts/greet.sh scripts/greet.test.sh
git diff feat/greet-script -- scripts/greet.test.sh
git diff --stat feat/greet-script
```

Expected:

- `git ls-files -s`はどちらの行も`100755`で始まる（REQ-001・REQ-006）。`100644`なら`git update-index --chmod=+x scripts/greet.sh scripts/greet.test.sh`をしてから、もう一度`git-spice commit create`でコミットする
- `git diff feat/greet-script -- scripts/greet.test.sh`は`+`で始まる8行だけを示し、`-`で始まる行（消した・変えた行）が無い。足した8行は6番目の`check`の直後、空行の前にある（REQ-005）
- `git diff --stat feat/greet-script`はソースとして`scripts/greet.sh`と`scripts/greet.test.sh`の2つだけを示す（計画・要件等の文書がこのブランチに入っている場合はそれも出てよい）

**Task 1の受け入れの基準:**

- `sh scripts/greet.test.sh`が14件の`ok -`と`# all 14 cases passed`を出し、0で終わる
- `greet.sh`から`tr`の管を外すと`greet.test.sh`が6件の`not ok -`を出し、1で終わる
- `sh scripts/greet.sh -u`の出力は`HELLO, WORLD!`と改行1つで、0で終わる
- 第1引数がちょうど`-u`でない呼び出し（場合1〜6・12・13）の出力は`feat/greet-script`と同じ
- `git diff feat/greet-script -- scripts/greet.test.sh`は足した8行だけで、消した・変えた行が無い
- 2つのファイルとも`#!/bin/sh`で始まり、mode `100755`。bashismが無く`dash`で動き、`greet.sh`の外のコマンドは`tr`だけ。コメントは全部英語
- `scripts/`以外のソースのファイルは変わっていない

## Non-Goals

- `getopts`による一般的な選択肢の解析、選択肢の組み合わせ、`--`、`--help`、知らない選択肢へのエラーの文言
- `--upper`のような長い形や、`-U`の別名
- 非ASCIIの文字を正しく大文字にすること（`tr`は1バイトずつ扱う。REQ-003で受け入れた制約）
- `scripts/greet.test.sh`を走らせるCIのジョブを足すこと（greet-scriptのワークフローで技術的負債として提案済み）
- 挨拶の文言や、第1引数が`-u`でないときの挙動を変えること
- `README.md`等の文書に`-u`の使い方を書き足すこと（使い方は`greet.sh`の先頭のコメントにある）

## Verification

実装の後に、次を確かめる。

1. `sh scripts/greet.test.sh`が0で終わり、14件の`ok -`と`# all 14 cases passed`を出す（`dash`の上で）
2. Task 1のStep 5の手での確かめが全部Expectedのとおりになる（`od -c`の改行、`-u Alice`の終了コード0、`-u -u`と`-u émile`、`tr`を外すとテストが落ちること、shebang、コメント）
3. Task 1のStep 6の`git ls-files -s`・`git diff feat/greet-script`の確かめがExpectedのとおりになる
4. 変えたMarkdown（この計画のファイル等）が`npx --yes markdownlint-cli2@0.24.2 "**/*.md"`で通る（CIと同じ確かめ）

要件との対応:

| ID | Status | 満たすところ | 確かめ方 |
|----|--------|--------------|----------|
| REQ-001 | covered | Task 1 Step 3・5・6 | `head -n 1`が`#!/bin/sh`、`git ls-files -s`が`100755`、先頭のコメントに`greet.sh [-u] [NAME]`と`-u`の意味・位置がある |
| REQ-002 | covered | Task 1 Step 1・3・5 | `check`の7〜11・14番目、`sh scripts/greet.sh -u \| od -c`で改行1つ |
| REQ-003 | covered | Task 1 Step 1・3・5 | `check`の14番目、`sh scripts/greet.sh -u Alice`が0で終わる、`-u émile`が`HELLO, éMILE!` |
| REQ-004 | covered | Task 1 Step 1・3 | `check`の1〜6・12・13番目、既存の6行が変わっていない |
| REQ-005 | covered | Task 1 Step 1・2・4・5・6 | `git diff feat/greet-script -- scripts/greet.test.sh`が足した8行だけ、14件`ok`で0、`tr`を外すと1 |
| REQ-006 | covered | Task 1 Step 3・5・6 | bashismを使わない、`dash`の上で上の確かめが全部通る、mode `100755`、`greet.sh`の外のコマンドは`tr`だけ（`shellcheck`は任意） |
| REQ-007 | covered | Task 1 Step 1・3・5 | 2つのファイルのコメントを目で確かめる |

## Decision Log

- **実装のタスクを1つにした。** 理由: テストと本体は一緒に変わり、差分は合わせて20行ほど。片方だけの段は確かめようがない。TDDの赤→緑は1つのタスクの中の段として書いた
- **`printf`を関数`greet`にまとめ、`case`の2つの枝から呼ぶ。** 理由: 大文字にする枝とそうでない枝で`printf 'Hello, %s!\n' "${1:-world}"`を2回書かずに済む（DRY）。設計の「`upper`の印を覚えておき、後で管を通すか決める」という書き方と同じ挙動で、印の変数が要らない分短い。挙動は要件のとおりで、`dash`の上で14件とも通ることを確かめた
- **大文字にする処理は`case`の`-u)`の枝の中の管`greet "$@" | tr ...`で行う。** 理由: 管の終了コードは最後のコマンド`tr`のもので、要件REQ-003が求める「upper-case modeの終了コードは管（`tr`）のもの」にそのまま合う
- **場合12・13の説明文を「not an option」とした。** 理由: 変えてはいけない今の挙動を固定する場合であることを、`not ok`の行を読んだ人が分かるようにした。要件は説明文の文言を決めていないので、ここで決めた
- **Step 5の「`tr`を外すとテストが落ちる」の確かめは、`cp`で控えを取って戻す。** 理由: `git checkout`で戻すと、コミット前には`greet.sh`が`feat/greet-script`の内容（`-u`が無い版）に戻ってしまう。`cp`ならコミットの前後どちらでも同じ手順で戻せる
- **作業のブランチは`feat/greet-script`の上に積む（例: `feat/greet-uppercase-option`）。** 理由: 土台のブランチが未マージで、City rulesが「未マージの土台の上には1本の鎖として積み、1つの計画は1つのPRで出す」と決めているため
- **`Post-merge Checks`の節は作らない。** 理由: 確かめる事は全部、mainへのマージ前に手元とCIで確かめられる
- **bead `gct-e3n`の説明にある`slugger.py`/`slugify()`は使わない。** 理由: 説明の文は汎用のfixtureの例で、承認済みの要件（`gct-969`のgreet-uppercase-option）には`slugger.py`の作業が無い。要件に従った
