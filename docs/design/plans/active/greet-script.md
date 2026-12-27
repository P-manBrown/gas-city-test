---
schema: gc.build.plan.v1
workflow:
  id: gct-lus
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
      hash: sha256:6f57449647949a054c68ccc9d42d767a2d43740e3c0c098a74c9d3214254e6d0
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: docs/design/specs/greet-script/brainstorming/design-candidate.md
      hash: sha256:5181f1c4f18d936d8119d2ea320804b92e592cc3ec30f5be0eabdaca019e7bb7
    - path: beads/gct-7z0
      hash: bead:gct-7z0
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

> **実装するエージェントへ:** この計画の`### Task N`の節は、Gas Cityの実装ワークフローが1節ずつ実装beadにする。各Taskのチェックボックス（`- [ ]`）の手順は、そのbeadを実装するときの手順として使う。

**Goal:** 引数の名前（無ければ`world`）にあいさつを出すPOSIX shのスクリプト`scripts/greet.sh`と、その2つの場合を確かめるPOSIX shのテスト`scripts/greet.test.sh`を足す。

**Architecture:** スクリプトは、`$#`で名前を選ぶ段と、`printf`で出す段の2段だけにする。テストは自分のディレクトリから`greet.sh`を探し、`sh`でサブプロセスとして実行して、標準出力を`assert_eq`で期待値と比べる。

**Tech Stack:** POSIX sh（dev containerでは`/bin/sh`はdash）と、POSIXの標準のユーティリティだけ。テストフレームワークは使わない。

---

## Summary

承認済みの要件（`docs/design/specs/greet-script/requirements.md`、REQ-001〜REQ-008）を、1つの実装Task（Task 1）で満たす。Task 1は`scripts/greet.sh`と`scripts/greet.test.sh`の2つのファイルを新しく作り、両方を実行できるファイル（gitのモード100755）としてコミットする。

2つのファイルを1つのTaskにまとめる理由は次のとおり。

- テストはスクリプトの振る舞いを確かめるためだけにあり、TDDの順（テストを先に書いて失敗を見てから、スクリプトを書く）で一緒に作るのが自然である
- どちらのファイルも10〜20行ほどで、分けても独立して確かめられる単位にならない

この計画に入るのはソースの作業だけである。要件・計画・計画のレビュー・分解・実装後のレビュー・PRの公開といった工程は、`superpowers-build`のワークフローの別の段が受け持つので、Taskにはしない（下の「工程との対応」を参照）。

## Current System

- リポジトリには`scripts/`ディレクトリも、シェルのコードも無い。木にあるのは`README.md`、`e2e/`のMarkdownのフィクスチャ、`.github/`、`.devcontainer/`、`.claude/`、`docs/`である
- CI（`.github/workflows/ci.yml`）は`markdownlint-cli2`で`**/*.md`を検査するだけで、シェルのテストもshellcheckも走らせない
- dev containerは`javascript-node:1-22-bookworm`に`common-utils`・git・git-spice・gh・bunを足したもの。`/bin/sh`はdashへのリンク。shellcheck・bats・shunit2は入っていない
- `core.fileMode`は`true`なので、`chmod +x`した実行のビットはそのまま`git add`でインデックスに入る
- 守るルール: `.claude/rules/shared/code-comments.md`（コードのコメントは英語）。`.claude/rules/shared/scripts-authoring.md`は`.claude/`とlefthookのパスが対象で`scripts/`は含まないが、その趣旨に沿ってPOSIX shとその標準のユーティリティ以外の道具は使わない
- 後続のbuild `gct-ljg`（`scripts/greet.sh`に`-u`の大文字化のオプションを足す）が、この2つのファイルを広げる

## Proposed Implementation

### ファイルの構成

| ファイル | 作る/変える | 責務 |
| --- | --- | --- |
| `scripts/greet.sh` | 作る（モード100755） | 第1引数（無ければ`world`）にあいさつを1行出す |
| `scripts/greet.test.sh` | 作る（モード100755） | `greet.sh`をサブプロセスで実行し、引数なしと`Alice`の2つの場合の出力を確かめる |

### 設計の要点

- 名前の選び方は`$#`で決める（BR-2・BR-3・BR-5）。`${1:-world}`は使わない。そのため明示的な空の引数（`greet.sh ""`）は引数として扱われ、`Hello, !`を出す。2つ目以降の引数は無視する
- 出力は`printf 'Hello, %s!\n' "$name"`で出す（BR-4）。`echo`は使わない。`-n`で始まる名前や`\`を含む名前も、そのまま出る
- スクリプトは必ず終了コード0で終わり、標準エラー出力には何も出さない（BR-6）。コメントは目的を書いた英語の1行だけにする（BR-7）
- 名前を選ぶ段と出す段を分けておく（TS-1）。`gct-ljg`は、名前を選ぶ前に`-u`の判定を、出す前に大文字化を差し込める
- テストは`dir=$(dirname "$0")`で自分のディレクトリを求め、`sh "$dir/greet.sh" ...`で実行する（BR-9）。どのディレクトリから実行しても動き、スクリプトの実行のビットにも頼らない
- テストは`assert_eq <説明> <期待値> <実際の値>`を持つ（BR-10・TS-2）。一致すれば`ok - <説明>`、食い違えば`not ok - <説明>`と期待値・実際の値を出し、失敗の数を1つ増やす。`gct-ljg`は1行で場合を足せる
- テストは2つの場合をすべて実行し（BR-11・BR-12）、失敗の数が0なら0、そうでなければ1で終わる
- コマンド置換は末尾の改行を落とすので、テストの期待値には改行を含めない（BR-13）。末尾の改行そのものは、Task 1の手順の`od -c`で確かめる

### Task 1: `scripts/greet.sh`とPOSIX shのテスト`scripts/greet.test.sh`を足す

**Files:**

- Create: `scripts/greet.test.sh`
- Create: `scripts/greet.sh`

**満たす要件:** REQ-001〜REQ-008（BR-1〜BR-16）

**受け入れ条件:**

- `scripts/greet.sh`と`scripts/greet.test.sh`が`#!/bin/sh`で始まり、`test -x`が通り、`git ls-files -s scripts/`でどちらもモード`100755`になる（REQ-001・REQ-004）
- `sh scripts/greet.sh`の出力がちょうど`Hello, world!`と改行で、終了コードが0（REQ-002）
- `sh scripts/greet.sh Alice`の出力がちょうど`Hello, Alice!`と改行で、終了コードが0（REQ-003）
- `sh scripts/greet.test.sh`が、リポジトリの根からでも別のディレクトリからでも`ok - ...`を2行出して終了コード0で終わる。スクリプトの出力を一時的に壊すと`not ok - ...`を出して終了コード1で終わる（REQ-004・REQ-005）
- `dash -n`が両方のファイルで通り、両方ともdashで動く。bashism（`[[ ]]`・配列・`local`・`echo -e`・`$'...'`・`source`）を使わない（REQ-006）
- 両方のファイルのコメントが英語（REQ-007）
- Markdownを足さないか、足すならmarkdownlintが通る（REQ-008）

- [ ] **Step 1: 失敗するテストを書く**

`scripts/greet.test.sh`を次の内容で作り、実行のビットを付ける。

```sh
#!/bin/sh
# Run greet.sh as a subprocess and check its output for each case.
dir=$(dirname "$0")
failures=0

assert_eq() {
  if [ "$2" = "$3" ]; then
    printf 'ok - %s\n' "$1"
  else
    printf 'not ok - %s\n' "$1"
    printf '  expected: %s\n' "$2"
    printf '  actual:   %s\n' "$3"
    failures=$((failures + 1))
  fi
}

assert_eq "no argument greets world" "Hello, world!" "$(sh "$dir/greet.sh")"
assert_eq "one argument greets that name" "Hello, Alice!" "$(sh "$dir/greet.sh" Alice)"

if [ "$failures" -ne 0 ]; then
  exit 1
fi
exit 0
```

```bash
chmod +x scripts/greet.test.sh
```

- [ ] **Step 2: テストを実行して失敗を確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected: `greet.sh`がまだ無いので、2つの場合の両方で`not ok - ...`が出て、最後が`exit=1`になる。

```text
sh: 0: cannot open scripts/greet.sh: No such file
not ok - no argument greets world
  expected: Hello, world!
  actual:
sh: 0: cannot open scripts/greet.sh: No such file
not ok - one argument greets that name
  expected: Hello, Alice!
  actual:
exit=1
```

- [ ] **Step 3: スクリプトを書く**

`scripts/greet.sh`を次の内容で作り、実行のビットを付ける。

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when none is given.
if [ "$#" -ge 1 ]; then
  name=$1
else
  name=world
fi
printf 'Hello, %s!\n' "$name"
```

```bash
chmod +x scripts/greet.sh
```

- [ ] **Step 4: テストを実行して通ることを確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected:

```text
ok - no argument greets world
ok - one argument greets that name
exit=0
```

Run: `(cd /tmp && sh "$OLDPWD/scripts/greet.test.sh"; echo "exit=$?")`

Expected: 上と同じ3行（別のディレクトリからでも通る）。

- [ ] **Step 5: 出力のバイト・構文・失敗の経路を確かめる**

末尾の改行まで含めた出力（REQ-002・REQ-003）:

Run: `sh scripts/greet.sh | od -c; sh scripts/greet.sh Alice | od -c`

Expected:

```text
0000000   H   e   l   l   o   ,       w   o   r   l   d   !  \n
0000016
0000000   H   e   l   l   o   ,       A   l   i   c   e   !  \n
0000016
```

構文（REQ-006）:

Run: `dash -n scripts/greet.sh && dash -n scripts/greet.test.sh && echo syntax-ok`

Expected: `syntax-ok`

失敗の経路（REQ-005）。スクリプトを一時的に壊してテストを走らせ、必ず元に戻す。この一時的な変更はコミットしない。

```bash
sed -i 's/Hello/Hi/' scripts/greet.sh
sh scripts/greet.test.sh; echo "exit=$?"
sed -i 's/Hi/Hello/' scripts/greet.sh
grep -c 'Hello' scripts/greet.sh
```

Expected: 2つの場合の両方で`not ok - ...`と`actual:   Hi, ...`が出て`exit=1`になる。最後の`grep -c`は`1`を出す（元に戻っている）。

- [ ] **Step 6: コミットしてモードを確かめる**

`git-spice-workflow` skillに従ってコミットする。コミットメッセージは英語で、bodyを付ける。

```bash
git add scripts/greet.sh scripts/greet.test.sh
git ls-files -s scripts/
git-spice commit create -m "feat: add scripts/greet.sh greeting script with POSIX sh test" \
  -m "Print Hello, <name>! for the first argument, or Hello, world! when no argument is given. The plain sh test runs the script as a subprocess and covers both cases, so the follow-up -u option can extend it."
```

Expected: `git ls-files -s scripts/`が両方のファイルを`100755`で出す。

```text
100755 <hash> 0 scripts/greet.sh
100755 <hash> 0 scripts/greet.test.sh
```

### 工程との対応

次の工程は`superpowers-build`のワークフローの段が受け持つ。どれも実装のTaskではない。

| 工程 | 受け持つもの | この計画との関係 |
| --- | --- | --- |
| requirements | 承認済みの`requirements.md` | この計画の入力 |
| plan-review | 計画のレビューの段 | この計画を審査する |
| decompose | 分解の段 | Task 1を実装beadにする |
| implement | 実装のワークフロー | Task 1の手順を実行する |
| review・finalize・publish | 後の段 | 実装のレビュー、PRの作成と公開。1つの計画を1つのPRにする |

## Non-Goals

- `-u`の大文字化のオプション、およびオプションの解析全般（`gct-ljg`が受け持つ）
- テストをCIに組み込むこと、shellcheck・lefthookを足すこと
- 複数の名前へのあいさつ、多言語化、標準入力からの名前の読み込み
- スクリプトのREADMEや使い方の節
- 空の文字列の引数のテストケース（振る舞いはBR-5で決めてあるが、テストは求めない）
- テストフレームワーク（bats・shunit2）や、関数をsourceする設計（設計の案2・案3）

## Verification

Task 1の手順4〜6が、要件の受け入れ条件を次のように確かめる。

| 要件 | 確かめ方 |
| --- | --- |
| REQ-001 | `head -n 1 scripts/greet.sh`が`#!/bin/sh`、`test -x scripts/greet.sh`、`git ls-files -s scripts/`でモード`100755` |
| REQ-002 | `sh scripts/greet.sh \| od -c`が`Hello, world!\n`、終了コード0 |
| REQ-003 | `sh scripts/greet.sh Alice \| od -c`が`Hello, Alice!\n`、終了コード0 |
| REQ-004 | `head -n 1`・`test -x`・モード`100755`を`scripts/greet.test.sh`でも確かめ、テストが2つの場合を持つ |
| REQ-005 | 根と`/tmp`からの`sh scripts/greet.test.sh`が終了コード0。スクリプトを一時的に壊すと終了コード1 |
| REQ-006 | `dash -n`が両方で通り、`/bin/sh`（dash）で両方が動く |
| REQ-007 | 両方のファイルのコメントを読み、英語であることを確かめる |
| REQ-008 | Task 1はMarkdownを足さない。この計画のファイルを含め、`markdownlint-cli2`のCIが通る |

### Coverage

| ID | Status | Covered by |
| --- | --- | --- |
| REQ-001 | covered | Task 1（手順1・3・6） |
| REQ-002 | covered | Task 1（手順3・4・5） |
| REQ-003 | covered | Task 1（手順3・4・5） |
| REQ-004 | covered | Task 1（手順1・2・6） |
| REQ-005 | covered | Task 1（手順2・4・5） |
| REQ-006 | covered | Task 1（手順5） |
| REQ-007 | covered | Task 1（手順1・3） |
| REQ-008 | covered | Task 1（Markdownを足さない） |

### 未解決の曖昧さ

無い。計画の段のbeadの説明には「build fixtureでは`slugger.py`/`slugify()`の1つのTaskを作る」という定型の文があるが、承認済みの要件は`scripts/greet.sh`と`scripts/greet.test.sh`の作業だけを定めている。この計画は要件に従い、`slugger.py`のTaskは作らない（Decision Logを参照）。

## Decision Log

- 実装のTaskは1つ（Task 1）にした。テストとスクリプトはTDDの順で一緒に作るのが自然で、どちらも小さく、分けても独立して確かめられる単位にならないため
- `slugger.py`/`slugify()`のTaskは作らなかった。計画の段のbeadの説明にあるbuild fixtureの定型の文で、承認済みの要件（`gct-7z0`由来のgreet-script）には無い作業であるため
- テストの失敗の表示で`expected`・`actual`を別の行に出すことにした。BR-10は期待値と実際の値を出すことだけを求めており、行を分けると食い違いが読みやすいため
- テストの終わりを`exit 1`/`exit 0`と明示した。最後のコマンドの終了コードに頼ると、後で行を足したときに結果が変わりうるため
- 計画を確かめるため、Task 1のスクリプトとテストを一時ディレクトリでdashで実行した。失敗する段（`greet.sh`が無い）、通る段、別のディレクトリからの実行、`od -c`のバイト、`dash -n`、壊したときの`exit=1`が、手順のExpectedのとおりになった
- `Post-merge Checks`の節は作らなかった。どの受け入れ条件も、マージの前にブランチの上で確かめられるため
