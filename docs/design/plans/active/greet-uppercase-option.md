---
schema: gc.build.plan.v1
workflow:
  id: gct-mfn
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
      hash: sha256:d6b68dd42950c1fd277610d40c5af5f0b521100fa2a6933b63632d262e2fdbfc
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009]
    - path: docs/design/specs/greet-uppercase-option/brainstorming/design-candidate.md
      hash: sha256:5c2809bba6342efcca62a13448e3760bb8010135bf4108d0fa96349b87c57e45
    - path: beads/gct-ljg
      hash: bead:gct-ljg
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

# greet-uppercase-option 実装計画

Spec: docs/design/specs/greet-uppercase-option

> **実装するエージェントへ:** この計画の`### Task N`の節は、Gas Cityの実装ワークフローが1節ずつ実装beadにする。各Taskのチェックボックス（`- [ ]`）の手順は、そのbeadを実装するときの手順として使う。

**Goal:** `scripts/greet.sh`に、第1引数がちょうど`-u`のときにあいさつの行全体を大文字で出すオプションを足し、`scripts/greet.test.sh`にその2つの場合（名前なし・名前あり）を足す。

**Architecture:** 今の「名前を選ぶ段」と「`printf`で出す段」はそのまま残す。その前に「オプションの段」（第1引数がちょうど`-u`なら`upper=1`にして`shift`）を足し、出す段では`upper=1`のときだけ、変えていない`printf`の行を`tr '[:lower:]' '[:upper:]'`に通す。テストは既存の`assert_eq`で1行ずつ2つの場合を足す。

**Tech Stack:** POSIX sh（dev containerでは`/bin/sh`はdash）と、POSIXの標準のユーティリティ（`tr`）だけ。テストフレームワークは使わない。

---

## Summary

承認済みの要件（`docs/design/specs/greet-uppercase-option/requirements.md`、REQ-001〜REQ-009、BR-1〜BR-15）を、1つの実装Task（Task 1）で満たす。Task 1は、ベースのブランチ`feat/greet-script`（コミット`cc33a36`）にある`scripts/greet.sh`と`scripts/greet.test.sh`の2つのファイルを変える。新しいファイルは作らない。

2つのファイルを1つのTaskにまとめる理由は次のとおり。

- 要件のテストの期待（TDDの順）が、テストの2つの場合を先に足して失敗を見てから、スクリプトを変えることを求めている。2つのファイルを分けると、どちらのTaskも単独では確かめられない
- 変更はどちらも数行で、分けても独立して確かめられる単位にならない

この計画に入るのはソースの作業だけである。要件・計画・計画のレビュー・分解・実装後のレビュー・PRの公開といった工程は、`superpowers-build`のワークフローの別の段が受け持つので、Taskにはしない（下の「工程との対応」を参照）。

## Current System

- ベースのブランチ`feat/greet-script`（コミット`cc33a36`、まだmainにマージされていない）に、`greet-script`の要件（`docs/design/specs/greet-script/requirements.md`）で作った2つのファイルがある。どちらもgitのモードは`100755`
- `scripts/greet.sh`（8行）の今の内容:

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

  オプションは無い。今は`greet.sh -u`が`-u`という名前の人にあいさつして`Hello, -u!`を出す

- `scripts/greet.test.sh`（23行）は、`dir=$(dirname "$0")`、`assert_eq <説明> <期待値> <実際の値>`の関数、2つの場合（18行目: 引数なし、19行目: `Alice`）、失敗の数が0でなければ`exit 1`、という作り。各場合は`sh "$dir/greet.sh" ...`の標準出力をコマンド置換で受け取る
- CI（`.github/workflows/ci.yml`）は`markdownlint-cli2`で`**/*.md`を検査するだけで、シェルのテストもshellcheckも走らせない
- dev containerの`/bin/sh`はdash。shellcheck・bats・shunit2は入っていない。`tr`はベースのイメージにある
- 守るルール: `.claude/rules/shared/code-comments.md`（コードのコメントは英語）。`.claude/rules/shared/scripts-authoring.md`は`.claude/`とlefthookのパスが対象で`scripts/`は含まないが、その趣旨に沿ってPOSIX shとその標準のユーティリティ以外の道具は使わない
- `greet-script`の設計は、この作業のために「名前を選ぶ前に`-u`の判定を、出す前に大文字化を差し込める」形にしてある

## Proposed Implementation

### ファイルの構成

| ファイル | 作る/変える | 責務 |
| --- | --- | --- |
| `scripts/greet.sh` | 変える（全8行を書き換え、モード100755のまま） | 先頭の`-u`を読み取り、第1引数（無ければ`world`）にあいさつを1行出す。`-u`があれば行全体を大文字にする |
| `scripts/greet.test.sh` | 変える（19行目の後に2行を足す、モード100755のまま） | `greet.sh`をサブプロセスで実行し、4つの場合の出力を確かめる |

### 設計の要点

- オプションの段（BR-1）: `upper=0`にしてから、`$#`が1以上で`$1`がちょうど`-u`のときだけ`upper=1`にして`shift`する。見るのは第1引数だけで、文字列がちょうど`-u`のときだけ。`-U`・`-uv`・2つ目以降の`-u`はオプションではない
- 名前を選ぶ段（BR-2）は変えない。`shift`の後の`$#`で決めるので、`greet.sh -u ""`は`HELLO, !`を出す（`greet-script`のBR-5と同じ扱い）
- 出す段（BR-3〜BR-5）: `upper=1`なら`printf 'Hello, %s!\n' "$name" | tr '[:lower:]' '[:upper:]'`、そうでなければ今の`printf 'Hello, %s!\n' "$name"`をそのまま実行する。`printf`の書式の文字列は両方とも変えない。大文字にするのは`Hello`と名前を含む行全体
- `tr`には範囲（`a-z`/`A-Z`）ではなく、POSIXの文字クラス`[:lower:]`/`[:upper:]`を使う（BR-6）。範囲は照合順序に左右されうるため。ASCII以外の文字の結果は定めず、テストもしない
- 終了コードは常に0で、標準エラー出力には何も出さない（BR-7）。`-u`のときのパイプラインの終了コードは`tr`のもので、この入力では0になる
- `greet.sh`のコメントはヘッダの英語の1行だけにして、`-u`に触れる文に変える（BR-8）
- テストの構造は変えず（BR-9）、既存の2つの場合の後に`assert_eq`を1行ずつ2つ足す（BR-10・BR-11）。期待値には末尾の改行を含めない（コマンド置換が落とすため）。末尾の改行は手順5の`od -c`で確かめる。テストのヘッダのコメントは変えない（BR-12）

### Task 1: `scripts/greet.sh`に`-u`の大文字化のオプションを足し、テストに2つの場合を足す

**Files:**

- Modify: `scripts/greet.test.sh:19`（19行目の`Alice`の場合の直後に2行を足す）
- Modify: `scripts/greet.sh:1-8`（全体を書き換える）

**作業の場所:** ベースのブランチ`feat/greet-script`（`cc33a36`）の上に積んだ、このbuildのブランチで作業する。作業の前に`git log -1 --format=%h feat/greet-script`が`cc33a36`（またはその子孫）であること、`scripts/greet.sh`と`scripts/greet.test.sh`が上の「Current System」の内容であることを確かめる。ブランチの作り方とコミットは`git-spice-workflow` skillに従う。

**満たす要件:** REQ-001〜REQ-009（BR-1〜BR-15）

**受け入れ条件:**

- `sh scripts/greet.sh -u`の出力がちょうど`HELLO, WORLD!`と改行で、終了コードが0（REQ-001）
- `sh scripts/greet.sh -u Alice`の出力がちょうど`HELLO, ALICE!`と改行で、終了コードが0（REQ-002）
- `sh scripts/greet.sh`の出力がちょうど`Hello, world!`、`sh scripts/greet.sh Alice`の出力がちょうど`Hello, Alice!`で、どちらも終了コード0（REQ-003）
- 先頭が`-u`でない入力は今の出力のまま。少なくとも`-bob`→`Hello, -bob!`、`Alice -u`→`Hello, Alice!`、`-U`→`Hello, -U!`で、終了コード0（REQ-004）
- `scripts/greet.test.sh`がちょうど4つの場合をBR-11の順に持ち、リポジトリの根からでも`/tmp`からでも`ok - ...`を4行出して終了コード0で終わる（REQ-005）
- スクリプトの変更の前は、新しい2つの場合が`not ok`になってテストが終了コード1で終わる。`tr`の段を一時的に外しても、新しい2つの場合が`not ok`になって終了コード1で終わる（REQ-006）
- 両方のファイルが`#!/bin/sh`で始まり、`git ls-files -s scripts/`でどちらもモード`100755`、`dash -n`が通り、dashで動く。bashism（`[[ ]]`・配列・`local`・`echo -e`・`$'...'`・`source`・`${var^^}`）を使わず、外部の道具は`tr`だけ（REQ-007）
- 両方のファイルのコメントが英語で、`scripts/greet.sh`のコメントはヘッダの1行だけ（REQ-008）
- このTaskはMarkdownを足さない。`markdownlint-cli2`のCIが通る（REQ-009）

- [ ] **Step 1: 失敗するテストを書く**

`scripts/greet.test.sh`の19行目（`assert_eq "one argument greets that name" ...`）の直後に、次の2行を足す。ほかの行は変えない。

```sh
assert_eq "-u alone greets world in upper case" "HELLO, WORLD!" "$(sh "$dir/greet.sh" -u)"
assert_eq "-u with a name greets that name in upper case" "HELLO, ALICE!" "$(sh "$dir/greet.sh" -u Alice)"
```

足した後の18〜21行目は次のとおりになる。

```sh
assert_eq "no argument greets world" "Hello, world!" "$(sh "$dir/greet.sh")"
assert_eq "one argument greets that name" "Hello, Alice!" "$(sh "$dir/greet.sh" Alice)"
assert_eq "-u alone greets world in upper case" "HELLO, WORLD!" "$(sh "$dir/greet.sh" -u)"
assert_eq "-u with a name greets that name in upper case" "HELLO, ALICE!" "$(sh "$dir/greet.sh" -u Alice)"
```

- [ ] **Step 2: テストを実行して失敗を確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected: 既存の2つは`ok`、新しい2つは`-u`が名前として扱われるので`not ok`になり、最後が`exit=1`になる。

```text
ok - no argument greets world
ok - one argument greets that name
not ok - -u alone greets world in upper case
  expected: HELLO, WORLD!
  actual:   Hello, -u!
not ok - -u with a name greets that name in upper case
  expected: HELLO, ALICE!
  actual:   Hello, -u!
exit=1
```

- [ ] **Step 3: スクリプトを変える**

`scripts/greet.sh`の全体を次の内容に書き換える。ファイルのモード（実行のビット）は変えない。

```sh
#!/bin/sh
# Greet the first argument, or "world"; a leading -u prints the greeting in upper case.
upper=0
if [ "$#" -ge 1 ] && [ "$1" = "-u" ]; then
  upper=1
  shift
fi
if [ "$#" -ge 1 ]; then
  name=$1
else
  name=world
fi
if [ "$upper" -eq 1 ]; then
  printf 'Hello, %s!\n' "$name" | tr '[:lower:]' '[:upper:]'
else
  printf 'Hello, %s!\n' "$name"
fi
```

- [ ] **Step 4: テストを実行して通ることを確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected:

```text
ok - no argument greets world
ok - one argument greets that name
ok - -u alone greets world in upper case
ok - -u with a name greets that name in upper case
exit=0
```

Run: `(cd /tmp && sh "$OLDPWD/scripts/greet.test.sh"; echo "exit=$?")`

Expected: 上と同じ5行（別のディレクトリからでも通る）。

- [ ] **Step 5: 出力のバイト・今の振る舞い・構文を確かめる**

末尾の改行まで含めた出力と終了コード（REQ-001〜REQ-003）:

Run: `sh scripts/greet.sh -u | od -c; sh scripts/greet.sh -u Alice | od -c; sh scripts/greet.sh -u >/dev/null; echo "exit=$?"; sh scripts/greet.sh -u Alice >/dev/null; echo "exit=$?"`

Expected:

```text
0000000   H   E   L   L   O   ,       W   O   R   L   D   !  \n
0000016
0000000   H   E   L   L   O   ,       A   L   I   C   E   !  \n
0000016
exit=0
exit=0
```

Run: `sh scripts/greet.sh | od -c; sh scripts/greet.sh Alice | od -c`

Expected:

```text
0000000   H   e   l   l   o   ,       w   o   r   l   d   !  \n
0000016
0000000   H   e   l   l   o   ,       A   l   i   c   e   !  \n
0000016
```

先頭が`-u`でない入力が変わらないこと（REQ-004）と、要件のExample Mappingの例:

Run: `sh scripts/greet.sh -bob; sh scripts/greet.sh Alice -u; sh scripts/greet.sh -U; sh scripts/greet.sh -uv; sh scripts/greet.sh -u Alice Bob; sh scripts/greet.sh -u -u; sh scripts/greet.sh -u ""; echo "exit=$?"`

Expected:

```text
Hello, -bob!
Hello, Alice!
Hello, -U!
Hello, -uv!
HELLO, ALICE!
HELLO, -U!
HELLO, !
exit=0
```

`-bob`・`Alice -u`・`-U`の3つは、ベースのブランチでも同じ出力になることを確かめる。

Run: `for a in -bob -U; do git show feat/greet-script:scripts/greet.sh | sh -s -- "$a"; done; git show feat/greet-script:scripts/greet.sh | sh -s -- Alice -u`

Expected:

```text
Hello, -bob!
Hello, -U!
Hello, Alice!
```

構文・先頭行・コメント（REQ-007・REQ-008）:

Run: `dash -n scripts/greet.sh && dash -n scripts/greet.test.sh && echo syntax-ok; head -n 1 scripts/greet.sh scripts/greet.test.sh; grep -n '^ *#' scripts/greet.sh`

Expected: `syntax-ok`、両方のファイルの先頭行が`#!/bin/sh`、`grep`は1行目の`#!/bin/sh`と2行目の英語のヘッダのコメントの2行だけを出す。

- [ ] **Step 6: `tr`の段を外したときにテストが落ちることを確かめる**

REQ-006の後半。スクリプトを複製してから`tr`の段を一時的に外し、テストを走らせ、必ず複製から元に戻す。この一時的な変更はコミットしない。

```bash
cp scripts/greet.sh "${TMPDIR:-/tmp}/greet.sh.orig"
sed -i "s/ | tr '\[:lower:\]' '\[:upper:\]'//" scripts/greet.sh
sh scripts/greet.test.sh; echo "exit=$?"
cp "${TMPDIR:-/tmp}/greet.sh.orig" scripts/greet.sh && rm "${TMPDIR:-/tmp}/greet.sh.orig"
grep -c "tr '\[:lower:\]' '\[:upper:\]'" scripts/greet.sh
sh scripts/greet.test.sh; echo "exit=$?"
```

Expected: 1回目のテストは次のとおり新しい2つの場合が`not ok`で`exit=1`になる。

```text
ok - no argument greets world
ok - one argument greets that name
not ok - -u alone greets world in upper case
  expected: HELLO, WORLD!
  actual:   Hello, world!
not ok - -u with a name greets that name in upper case
  expected: HELLO, ALICE!
  actual:   Hello, Alice!
exit=1
```

`grep -c`は`1`を出し（元に戻っている）、2回目のテストは`ok - ...`を4行出して`exit=0`になる。

- [ ] **Step 7: コミットしてモードを確かめる**

`git-spice-workflow` skillに従ってコミットする。コミットメッセージは英語で、bodyを付ける。

```bash
git add scripts/greet.sh scripts/greet.test.sh
git diff --cached --stat
git ls-files -s scripts/
git-spice commit create -m "feat: add -u upper-case option to scripts/greet.sh" \
  -m "A leading -u is shifted off and the unchanged printf line is piped through tr '[:lower:]' '[:upper:]', so the whole greeting is printed in upper case. Other input behaves as before. The POSIX sh test gains the -u and -u Alice cases."
```

Expected: `git diff --cached --stat`は`scripts/greet.sh`と`scripts/greet.test.sh`の2つのファイルだけを出す。`git ls-files -s scripts/`は両方のファイルを`100755`で出す。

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
| review・finalize・publish | 後の段 | 実装のレビュー、PRの作成と公開。1つの計画を1つのPRにし、`feat/greet-script`の上に積む |

## Non-Goals

- `-u`以外のオプション（`-h`・`--upper`・`--help`・`-uv`のような組み合わせ）と、使い方のメッセージ
- オプションの終わりの印`--`と、`-u`という名前の人へのあいさつ
- 第1引数以外の位置の`-u`を受け付けること
- ASCII以外の名前をロケールに沿って大文字にすること
- Example Mappingの端の例（`-u ""`・`Alice -u`・`-bob`・`-u -u`）のテストケース。振る舞いは要件で決めてあり、Task 1の手順5で手で確かめるが、テストには足さない
- テストをCIに組み込むこと、shellcheck・lefthookを足すこと
- READMEや使い方の文書
- `getopts`での解析と、環境変数での切り替え（設計の案2・案3）

## Verification

Task 1の手順2〜7が、要件の受け入れ条件を次のように確かめる。

| 要件 | 確かめ方 |
| --- | --- |
| REQ-001 | `sh scripts/greet.sh -u \| od -c`が`HELLO, WORLD!\n`、終了コード0（手順5） |
| REQ-002 | `sh scripts/greet.sh -u Alice \| od -c`が`HELLO, ALICE!\n`、終了コード0（手順5） |
| REQ-003 | `sh scripts/greet.sh`・`sh scripts/greet.sh Alice`の`od -c`が今の出力のまま（手順5）、テストの場合1・2が`ok`（手順4） |
| REQ-004 | `-bob`・`Alice -u`・`-U`の出力がベースのブランチと同じ（手順5） |
| REQ-005 | テストがBR-11の4つの場合を持ち、根と`/tmp`からの実行が終了コード0（手順1・4） |
| REQ-006 | スクリプトの変更の前に新しい2つの場合が`not ok`で終了コード1（手順2）、`tr`の段を外すと終了コード1（手順6） |
| REQ-007 | `head -n 1`が`#!/bin/sh`、`dash -n`が通る（手順5）、`git ls-files -s scripts/`でモード`100755`（手順7） |
| REQ-008 | `grep -n '^ *#'`でコメントがヘッダの英語の1行だけ（手順5）、テストのコメントは変えない |
| REQ-009 | Task 1はMarkdownを足さない。この計画のファイルを含め、`markdownlint-cli2`のCIがPRで通る |

### Coverage

| ID | Status | Covered by |
| --- | --- | --- |
| REQ-001 | covered | Task 1（手順3・4・5） |
| REQ-002 | covered | Task 1（手順3・4・5） |
| REQ-003 | covered | Task 1（手順3・4・5） |
| REQ-004 | covered | Task 1（手順3・5） |
| REQ-005 | covered | Task 1（手順1・4） |
| REQ-006 | covered | Task 1（手順2・6） |
| REQ-007 | covered | Task 1（手順3・5・7） |
| REQ-008 | covered | Task 1（手順3・5） |
| REQ-009 | covered | Task 1（Markdownを足さない） |

### 未解決の曖昧さ

無い。計画の段のbeadの説明には「build fixtureでは`slugger.py`/`slugify()`の1つのTaskを作る」という定型の文があるが、承認済みの要件は`scripts/greet.sh`と`scripts/greet.test.sh`の作業だけを定めている。この計画は要件に従い、`slugger.py`のTaskは作らない（Decision Logを参照）。

## Decision Log

- 実装のTaskは1つ（Task 1）にした。要件がTDDの順（テストの2つの場合を先に足して失敗を見る）を求めており、2つのファイルの変更はどちらも数行で、分けても独立して確かめられる単位にならないため
- `slugger.py`/`slugify()`のTaskは作らなかった。計画の段のbeadの説明にあるbuild fixtureの定型の文で、承認済みの要件（`gct-ljg`由来のgreet-uppercase-option）には無い作業であるため
- `greet.sh`のヘッダのコメントを`# Greet the first argument, or "world"; a leading -u prints the greeting in upper case.`にした。BR-8は1行の短い英語のコメントで`-u`に触れることを求めており、今の文を短くして`-u`の説明を足すと1行に収まるため
- 出す段は`if [ "$upper" -eq 1 ]`の2つの枝にし、どちらにも同じ`printf`の行を書いた。要件（BR-3・BR-4・TS-2）が「変えていない`printf`の行を`tr`に通す／そのまま実行する」と定めており、関数や変数で出す段を共通にすると今の行の形が変わるため
- テストの新しい場合の説明を`-u alone greets world in upper case`・`-u with a name greets that name in upper case`にした。既存の2つの説明（`no argument greets world`・`one argument greets that name`）と同じ形にそろえるため。説明が`-`で始まっても、`assert_eq`は`printf '%s'`で出すのでそのまま出る
- 手順6で`tr`の段を外すとき、`git checkout`ではなく複製から元に戻すことにした。その時点では`greet.sh`の変更がまだコミットされておらず、`git checkout`では手順3の変更まで消えるため
- 計画を確かめるため、ベースのブランチの2つのファイルを一時ディレクトリに取り出し、手順1〜6をdashで実行した。失敗する段（`actual:   Hello, -u!`）、通る段、`/tmp`からの実行、`od -c`のバイト、Example Mappingの例、`dash -n`、`tr`を外したときの`exit=1`と元に戻した後の`exit=0`が、手順のExpectedのとおりになった
- `Post-merge Checks`の節は作らなかった。どの受け入れ条件も、マージの前にブランチの上で確かめられるため
