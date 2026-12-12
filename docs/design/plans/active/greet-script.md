---
schema: gc.build.plan.v1
workflow:
  id: gct-4vc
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
      hash: sha256:26713a6a2a1f00818b5d9379085e66cff65f8ee50e41d75085a7b4103d3f55e1
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: docs/design/specs/greet-script/brainstorming/design-candidate.md
      hash: sha256:d4bc9b0c2b1b0e6b595d7156860a2dffac777a4c8f8f6bf9ffdedaab148ed1b1
    - path: beads/gct-lkq
      hash: bead:gct-lkq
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

# greet-script 実装計画

Spec: docs/design/specs/greet-script

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 第1引数の名前に`Hello, <name>!`を、名前が無ければ`Hello, world!`を出すPOSIX shのコマンド`scripts/greet.sh`と、そのPOSIX shのテスト`scripts/greet.test.sh`を足す。

**Architecture:** `greet.sh`は`printf 'Hello, %s!\n' "${1:-world}"`の1行だけのスクリプトにする。`greet.test.sh`は自分の場所から`greet.sh`を見つけ、`check`という小さな関数で6つの場合の標準出力と終了コードを比べ、失敗が1つでもあれば1で終わる。外の道具（bats・shunit2等）には頼らない。

**Tech Stack:** POSIX sh（devcontainerの`/bin/sh`は`dash`）、coreutils、git。

---

## Summary

- 対象のbead: `gct-lkq`。承認済みの要件: `docs/design/specs/greet-script/requirements.md`（REQ-001〜REQ-008）。承認済みの設計: `docs/design/specs/greet-script/brainstorming/design-candidate.md`（Approach A）
- 新しいディレクトリ`scripts/`に、ファイルを2つ足す。`scripts/greet.sh`（本体）と`scripts/greet.test.sh`（テスト）。どちらも`#!/bin/sh`で始まり、実行権限（mode 100755）付きでコミットする
- 実装のタスクは**Task 1の1つだけ**にする。2つのファイルは一緒に変わり（テストは本体の挙動そのものを確かめる）、合わせても40行ほどで、分けると片方だけでは確かめられない状態の段ができるため
- テストを先に書く（TDD）。`greet.sh`が無い状態でテストが6件とも`not ok`で1で終わるのを見てから`greet.sh`を足し、6件とも`ok`で0で終わるのを見る
- 後続のbead `gct-969`がこの2つのファイルに`-u`の選択肢を足す。今回は`-u`のための仕組みを何も作らないが、`check`の呼び出しを足すだけで場合を増やせる形にしておく
- この計画で書くコードは、計画を書く段で`dash`の上で一度動かして確かめた（赤→緑、および`Hello`を`Hi`に変えるとテストが落ちること）

ワークフローの段（requirements・plan・plan-review・decompose・implement・review・finalize・publish等）は`superpowers-build`のformulaが進める。この計画の`### Task`の節は、そのうちimplementの段で行うソースの作業だけを書く。

## Current System

- リポジトリ`gct`はGas CityのPRの流れを試すための置き場で、`README.md`・`e2e/`・`docs/`・`.claude/`・`.github/`・`.devcontainer*`がある。`scripts/`のディレクトリもシェルスクリプトもまだ無い
- devcontainerのイメージは`javascript-node:1-22-bookworm`で、`/bin/sh`は`/usr/bin/dash`を指す。bashismを使うと`dash`で落ちるので、厳しめのPOSIX shとして確かめに使える
- CI（`.github/workflows/ci.yml`）は`markdownlint-cli2`で`**/*.md`を確かめるだけ。シェルのテストを走らせるジョブも`lefthook.yml`も無い
- `shellcheck`はこの環境に入っていない
- 守るプロジェクトの決まり
  - `.claude/rules/shared/code-comments.md`: コードのコメントは英語で書く（REQ-008）
  - `.claude/rules/shared/plans-maintenance.md`: planは日本語で書き、`Spec:`行と`Decision Log`の節を持つ
  - `.claude/rules/shared/scripts-authoring.md`の対象は`.claude/`・lefthookのスクリプトで`scripts/`は対象外だが、「環境に入っている道具だけを使う」という趣旨には、POSIX shとcoreutilsだけを使うことで従う
  - コミット・ブランチ・PRの操作はプロジェクトの`git-spice-workflow` skillに従う。City rulesにより、この計画は1つのPRで出す

## Proposed Implementation

### File Structure

| ファイル | 種類 | 受け持つこと |
|----------|------|--------------|
| `scripts/greet.sh` | 新規（mode 100755） | 第1引数（空なら`world`）を`printf`で`Hello, %s!`の形にして標準出力に1行出す。失敗の経路は無く、常に0で終わる |
| `scripts/greet.test.sh` | 新規（mode 100755） | `dirname "$0"`から`greet.sh`を見つけ、`sh "$dir/greet.sh" ...`で6つの場合を走らせ、`ok`/`not ok`の行とまとめの行を出す。失敗があれば1、無ければ0で終わる |

ほかのファイルは変えない。`README.md`への追記もしない（要件に無いため。Decision Log参照）。

### Task 1: `scripts/greet.sh`とそのテスト`scripts/greet.test.sh`を足す

**Files:**

- Create: `scripts/greet.test.sh`
- Create: `scripts/greet.sh`
- Test: `scripts/greet.test.sh`

**この作業で満たす要件:** REQ-001〜REQ-008の全部。

- [ ] **Step 1: 失敗するテストを書く**

`scripts/greet.test.sh`を次の内容で作る（コメントは英語のまま。REQ-008）。

```sh
#!/bin/sh
# Tests for greet.sh. Usage: sh scripts/greet.test.sh
# Prints one "ok"/"not ok" line per case and a summary line.
# Exits 0 when every case passes and 1 when any case fails.

dir=$(dirname "$0")
failures=0
total=0

# check DESCRIPTION EXPECTED [ARGS...]
# Runs greet.sh with ARGS and compares its stdout and exit status.
check() {
  desc=$1
  expected=$2
  shift 2
  total=$((total + 1))
  actual=$(sh "$dir/greet.sh" "$@")
  status=$?
  if [ "$status" -eq 0 ] && [ "$actual" = "$expected" ]; then
    printf 'ok - %s\n' "$desc"
  else
    failures=$((failures + 1))
    printf 'not ok - %s\n' "$desc"
    printf '  expected: %s (exit 0)\n' "$expected"
    printf '  actual:   %s (exit %s)\n' "$actual" "$status"
  fi
}

check "no argument greets world" "Hello, world!"
check "one name" "Hello, Alice!" Alice
check "name with spaces" "Hello, Ada Lovelace!" "Ada Lovelace"
check "extra arguments are ignored" "Hello, Ada!" Ada Bob
check "empty argument greets world" "Hello, world!" ""
check "special characters are printed literally" 'Hello, -n%s\t!' '-n%s\t'

if [ "$failures" -eq 0 ]; then
  printf '# all %s cases passed\n' "$total"
  exit 0
fi
printf '# %s of %s cases failed\n' "$failures" "$total"
exit 1
```

書くときの注意:

- 6つの`check`の呼び出しは、要件のExample Mappingの1〜6にこの順で対応する。6番目は期待値も引数も**単一引用符**で書く。`\t`はタブではなく、バックスラッシュと`t`の2文字として比べる
- `local`・`[[ ]]`・配列・`echo -e`・`$'...'`は使わない（REQ-007）。`check`の中の変数は大域変数になるが、テストの中だけで使うので問題ない
- `status=$?`は、コマンド置換を使う代入の直後に置く。POSIXでは、そのときの`$?`はコマンド置換の中のコマンドの終了コードになる

- [ ] **Step 2: テストが失敗するのを見る**

Run（リポジトリの根で）:

```sh
sh scripts/greet.test.sh; echo "exit=$?"
```

Expected: `greet.sh`がまだ無いので、`dash`の`cannot open .../greet.sh: No such file`が標準エラーに6回出て、6件とも`not ok - ...`（`actual:    (exit 2)`）になり、最後に`# 6 of 6 cases failed`と`exit=1`が出る。

- [ ] **Step 3: 最小の実装を書く**

`scripts/greet.sh`を次の内容で作る。

```sh
#!/bin/sh
# Print "Hello, NAME!" for the first argument, or "Hello, world!" when it is
# missing or empty. Extra arguments are ignored.
# Usage: greet.sh [NAME]

printf 'Hello, %s!\n' "${1:-world}"
```

書くときの注意:

- 名前は`printf`の書式ではなく**引数**として渡す。こうすると`-`で始まる名前や`%`・`\`を含む名前もそのまま出る（REQ-003）。`echo`は使わない
- `${1:-world}`は、引数が無い場合も空の場合も`world`にする（REQ-004）。`${1-world}`にしない（Decision Log参照）
- `exit 0`は書かない。最後のコマンド`printf`が0で終わるので、スクリプトも0で終わる

- [ ] **Step 4: 実行権限を付ける**

```sh
chmod +x scripts/greet.sh scripts/greet.test.sh
```

- [ ] **Step 5: テストが通るのを見る**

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
# all 6 cases passed
exit=0
```

- [ ] **Step 6: 受け入れの確かめを手で行う**

次を1つずつ走らせ、Expectedのとおりか確かめる。

```sh
sh scripts/greet.sh | od -c
```

Expected: `H e l l o , w o r l d ! \n`（改行がちょうど1つ。REQ-002。コマンド置換は末尾の改行を消すので、テストではなくここで確かめる）。

```sh
sh scripts/greet.sh Alice; echo "exit=$?"
```

Expected: `Hello, Alice!`の後に`exit=0`（REQ-003）。

```sh
(cd /tmp && sh "$OLDPWD/scripts/greet.test.sh"); echo "exit=$?"
```

Expected: 6件とも`ok`で`exit=0`（別のディレクトリから走らせても`greet.sh`を見つけられる。REQ-005）。

```sh
head -n 1 scripts/greet.sh scripts/greet.test.sh
```

Expected: どちらも`#!/bin/sh`（REQ-001・REQ-005）。

```sh
sed -i 's/Hello/Hi/' scripts/greet.sh
sh scripts/greet.test.sh; echo "exit=$?"
git checkout -- scripts/greet.sh 2>/dev/null || sed -i 's/Hi/Hello/' scripts/greet.sh
grep -c 'Hello' scripts/greet.sh
```

Expected: 1つめの`sh`では6件とも`not ok`（`actual:   Hi, ... (exit 0)`）で`# 6 of 6 cases failed`と`exit=1`が出る（REQ-006）。最後の`grep -c`は`2`を出し、`greet.sh`が元に戻っていることを示す（まだコミットしていないので`git checkout`は失敗し、`sed`で戻す。どちらでもよい）。

`shellcheck`があれば`shellcheck -s sh scripts/greet.sh scripts/greet.test.sh`が何も出さないことを確かめる。この環境には無いので、無ければ飛ばしてよい（REQ-007。必須の確かめではない）。

両方のファイルのコメントが全部英語であることを目で確かめる（REQ-008）。

- [ ] **Step 7: コミットする**

`git-spice-workflow` skillに従ってブランチを作り（例: `feat/greet-script`）、2つのファイルをコミットする。コミットメッセージのtypeと言語はそのskillに従う。例:

```sh
git add scripts/greet.sh scripts/greet.test.sh
git-spice commit create -m "feat: add scripts/greet.sh with a POSIX sh test"
```

コミットの後、実行権限がgitに記録されたかを確かめる。

```sh
git ls-files -s scripts/greet.sh scripts/greet.test.sh
```

Expected: どちらの行も`100755`で始まる（REQ-001・REQ-005）。`100644`なら（`core.fileMode=false`の環境等）、`git update-index --chmod=+x scripts/greet.sh scripts/greet.test.sh`をしてから、もう一度`git-spice commit create`でコミットする。

**Task 1の受け入れの基準:**

- `sh scripts/greet.test.sh`が6件の`ok -`とまとめの行を出し、0で終わる
- `greet.sh`の`Hello`を変えると`greet.test.sh`が`not ok -`を出し、1で終わる
- `greet.sh`の出力は改行がちょうど1つ付いた1行で、常に0で終わる
- 2つのファイルとも`#!/bin/sh`で始まり、`git ls-files -s`でmode `100755`になっている
- bashismが無く、`dash`で動く。コメントは全部英語
- `scripts/`以外のファイルは変わっていない（この計画のファイルの更新を除く）

## Non-Goals

- `-u`（大文字にする）の選択肢。bead `gct-969`で行う
- 一般的な選択肢の解析、`--help`、使い方やエラーの文言
- 複数の引数をつないで1つの名前にすること。使うのは第1引数だけ
- `scripts/greet.test.sh`を走らせるCIのジョブやlefthookのフックを足すこと。要件の段でmayorへ、このrigの技術的負債として提案済み
- テストの枠組み（bats-core・shunit2）やgolden fileへの依存
- `README.md`等の文書に`scripts/`の使い方を書き足すこと

## Verification

実装の後に、次を確かめる。

1. `sh scripts/greet.test.sh`が0で終わり、6件の`ok -`とまとめの行を出す（`dash`の上で）
2. Task 1のStep 6の手での確かめが全部Expectedのとおりになる（`od -c`の改行、別のディレクトリからの実行、`Hello`→`Hi`でテストが落ちること、shebang）
3. `git ls-files -s scripts/greet.sh scripts/greet.test.sh`がどちらも`100755`を示す
4. 変えたMarkdown（この計画のファイル）が`npx --yes markdownlint-cli2@0.24.2 "**/*.md"`で通る（CIと同じ確かめ）

要件との対応:

| ID | Status | 満たすところ | 確かめ方 |
|----|--------|--------------|----------|
| REQ-001 | covered | Task 1 Step 3・4・7 | `head -n 1`が`#!/bin/sh`、`git ls-files -s`が`100755`、英語の使い方のコメントがある |
| REQ-002 | covered | Task 1 Step 3 | `check`の1番目、`sh scripts/greet.sh \| od -c`で改行1つ |
| REQ-003 | covered | Task 1 Step 3 | `check`の2・3・6番目、`sh scripts/greet.sh Alice`が0で終わる |
| REQ-004 | covered | Task 1 Step 3 | `check`の4・5番目 |
| REQ-005 | covered | Task 1 Step 1・4・7 | `dirname "$0"`と`sh "$dir/greet.sh"`を使う、`check`が6つ、`/tmp`から走らせて0、mode `100755` |
| REQ-006 | covered | Task 1 Step 1・2・5・6 | `ok`/`not ok`とまとめの行、全部通れば0、`Hello`→`Hi`で1 |
| REQ-007 | covered | Task 1 Step 1・3 | bashismを使わない、`dash`の上で上の確かめが全部通る（`shellcheck`は任意） |
| REQ-008 | covered | Task 1 Step 1・3 | 2つのファイルのコメントを目で確かめる |

## Decision Log

- **実装のタスクを1つにした。** 理由: `greet.sh`と`greet.test.sh`は一緒に変わり、合わせても40行ほどで、片方だけの段は確かめようがない。TDDの赤→緑は1つのタスクの中の段として書いた
- **テストは`sh "$dir/greet.sh"`で本体を走らせる（直接`"$dir/greet.sh"`で実行しない）。** 理由: 設計と要件（REQ-005）のとおり。実行権限の有無に関わらず、システムの`sh`（`dash`）でのPOSIXの挙動を確かめられる。実行権限は別にStep 7の`git ls-files -s`で確かめる
- **空の第1引数は`Hello, world!`にする（`${1:-world}`）。** 理由: 要件の段で自律的に決めた事をそのまま引き継いだ（requirementsのOpen Questions）。レビューで覆す場合は、`greet.sh`の`${1:-world}`を`${1-world}`にし、`check`の5番目の期待値を`Hello, !`にする
- **`not ok`の行の下に`expected:`/`actual:`の行を2つ出す。** 理由: REQ-006は`not ok`の行が期待値と実際の値を示すことを求める。1行に詰めるより、名前に空白が入る場合も読みやすい。終了コードも一緒に出し、`greet.sh`が0以外で終わった失敗も見分けられるようにした
- **まとめの行は`# all N cases passed`/`# F of N cases failed`にした。** 理由: `#`で始めると、`ok`/`not ok`の行と混ざらず、TAPに似た読み方ができる。要件はまとめの行の文言を決めていないので、ここで決めた
- **`README.md`には書き足さない。** 理由: 要件・設計のどちらも求めていない（YAGNI）。使い方は`greet.sh`の先頭のコメントにある
- **`Post-merge Checks`の節は作らない。** 理由: 確かめる事は全部、mainへのマージ前に手元とCIで確かめられる
- **bead `gct-5e6`の説明にある`slugger.py`/`slugify()`は使わない。** 理由: 説明の文は汎用のfixtureの例で、承認済みの要件（`gct-lkq`のgreet-script）には`slugger.py`の作業が無い。要件に従った
