---
schema: gc.build.plan.v1
workflow:
  id: gct-c1g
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
      hash: sha256:c77688782a129bb1102894e59d7d3d8229de3806ce4abc2db4b2f89cf577ea0e
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006]
    - path: docs/design/specs/greet-uppercase-option/design.md
      hash: sha256:2264c2d9c043069e21295b3d67435a24c6e4dd94b5e99e10ccb2743d432b78e5
    - path: beads/gct-uol
      hash: bead:gct-uol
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
---

# greet-uppercase-option 実装計画

Spec: docs/design/specs/greet-uppercase-option

> **エージェントの作業者へ:** この計画の `### Task N` の節は、流れの decompose の段で実装の bead に分けられる。各手順はチェックボックス（`- [ ]`）で進み具合を記す。

**Goal:** `scripts/greet.sh` に、第 1 引数がちょうど `-u` のときに挨拶の行全体を大文字で出すオプションを足し、`scripts/greet.test.sh` にその 2 つの場合（名前あり・名前なし）を足す。

**Architecture:** `greet.sh` は第 1 引数がちょうど `-u` のときだけ `upper=1` として `shift` し、名前は今と同じく `$#` で決め、`upper=1` なら `printf` の出力を `tr '[:lower:]' '[:upper:]'` に通す（設計の案 A）。`getopts` は使わない。`greet.test.sh` は既存の `check` の形で 2 件を足す。

**Tech Stack:** POSIX sh（`/bin/sh` は dash）、coreutils（`tr`、`dirname`、`mktemp`）、git。`shellcheck`・`checkbashisms` は使わない。

---

## Summary

- 依頼（bead `gct-uol`）と承認済みの要件 `docs/design/specs/greet-uppercase-option/requirements.md`（REQ-001〜REQ-006）を、1 つの実装の作業（Task 1）で満たす
- 変えるファイルは `scripts/greet.sh` と `scripts/greet.test.sh` の 2 つ。どちらも `feat/add-greet-script` のブランチにすでにあり、新しく作るファイルはない
- TDD で進める。テストに `-u` の 2 件を先に足し、今の `greet.sh` で 2 件が `FAIL`（`Hello, -u!`）になるのを見てから `greet.sh` を変える
- `-u` なしの振る舞いが変わらないこと（REQ-003）は、テストの既存の 2 件に加え、`feat/add-greet-script` の `greet.sh` と新しい `greet.sh` の出力・終了コードを同じ引数の並びで比べて確かめる
- テストは `greet.sh` を動かして確かめるので、2 つのファイルを別の作業に分けると TDD の流れが 1 つの作業の中で閉じない。そのため作業を 1 つにまとめる

## Current System

- 作業の基は `feat/add-greet-script` のブランチ（先頭のコミット `338e20c feat: add greet.sh greeting script with POSIX sh test`）。`main` には `scripts/` がまだない。この作業のブランチは `feat/add-greet-script` の上に積む
- `scripts/greet.sh`（15 行、権限 `100755`）は、2〜8 行目が英語の先頭のコメント（`Usage: greet.sh [name]` 等）、10〜14 行目が `$#` で名前を決める `if`、15 行目が `printf 'Hello, %s!\n' "$name"` である。オプションは解釈しないので、`greet.sh -u` は `Hello, -u!` を出す
- `scripts/greet.test.sh`（22 行、権限 `100755`）は、`check <name> <expected> <actual>` で `ok   <name>` か `FAIL <name>` と期待値・実際の値を出し、18〜19 行目で 2 件（`Alice` で `Hello, Alice!`、引数なしで `Hello, world!`）を確かめ、失敗があれば 1 で終わる
- 開発環境は Debian 12 を基にしたイメージで、`/bin/sh` は dash。`tr` は coreutils に入っている。`shellcheck`・`checkbashisms` は入っていない
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）
- `.claude/rules/shared/scripts-authoring.md` は「基本は bash」と定めるが、その `paths` は `.claude/` と lefthook の下に限られ、`scripts/` には当たらない。依頼が POSIX sh を求めるので、それに従う
- CI（`.github/workflows/ci.yml`）は Markdown の lint だけを走らせる。テストは手で走らせる
- リモートの `feat/add-greet-upper-option` は別のテストの実行で作られたブランチで、履歴が `feat/add-greet-script` と別である。使わない

## Proposed Implementation

### ファイルの構成

| ファイル | 変更 |
| --- | --- |
| `scripts/greet.sh`（変更） | 先頭のコメントを `Usage: greet.sh [-u] [name]` と `-u` の説明に改め、第 1 引数がちょうど `-u` のときの `shift` と、`tr` で大文字にする出力の分かれ道を足す |
| `scripts/greet.test.sh`（変更） | 19 行目の後ろに `-u Alice` と `-u` の 2 件を足す。既存の 2 件と `check` の関数は変えない |

### 流れとの対応

この計画の作業は Task 1 の 1 つだけである。要件・計画・計画のレビュー・分解・実装・レビュー・公開といった流れの段は、superpowers-build の formula が進めるもので、この計画の作業には含めない。

### Task 1: `scripts/greet.sh` の `-u` オプションとそのテスト

**Files:**

- Modify: `scripts/greet.test.sh:19`（19 行目の後ろに 2 行を足す）
- Modify: `scripts/greet.sh:1-15`（ファイル全体を下の内容に置き換える）

**満たす要件:** REQ-001、REQ-002、REQ-003、REQ-004、REQ-005、REQ-006

- [ ] **Step 1: 作業の基を確かめる**

Run: `git merge-base --is-ancestor feat/add-greet-script HEAD; echo "ancestor exit=$?"; git diff --stat feat/add-greet-script -- scripts/`

Expected: `ancestor exit=0` が出て、`git diff --stat` は何も出さない（作業のブランチが `feat/add-greet-script` の上にあり、`scripts/` の 2 つのファイルがまだ変わっていない）。`ancestor exit=1` なら、`feat/add-greet-script` の上に積んだブランチで作業していないので、先へ進まない。

- [ ] **Step 2: 失敗するテストを書く**

`scripts/greet.test.sh` の 19 行目（`check 'greets the world without arguments' ...` の行）の直後に、次の 2 行を足す。他の行は変えない。

```sh
check 'greets the given name in upper case with -u' 'HELLO, ALICE!' "$(sh "$dir/greet.sh" -u Alice)"
check 'greets the world in upper case with -u alone' 'HELLO, WORLD!' "$(sh "$dir/greet.sh" -u)"
```

足したあとの `check` の呼び出しの部分は次のとおりになる。

```sh
check 'greets the given name' 'Hello, Alice!' "$(sh "$dir/greet.sh" Alice)"
check 'greets the world without arguments' 'Hello, world!' "$(sh "$dir/greet.sh")"
check 'greets the given name in upper case with -u' 'HELLO, ALICE!' "$(sh "$dir/greet.sh" -u Alice)"
check 'greets the world in upper case with -u alone' 'HELLO, WORLD!' "$(sh "$dir/greet.sh" -u)"

[ "$failures" -eq 0 ] || exit 1
exit 0
```

- [ ] **Step 3: テストを走らせ、失敗するのを確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected: 既存の 2 件は `ok` のまま、`-u` の 2 件が `FAIL` になり、`exit=1` になる。

```text
ok   greets the given name
ok   greets the world without arguments
FAIL greets the given name in upper case with -u
  expected: HELLO, ALICE!
  actual:   Hello, -u!
FAIL greets the world in upper case with -u alone
  expected: HELLO, WORLD!
  actual:   Hello, -u!
exit=1
```

- [ ] **Step 4: テストを通す最小の実装を書く**

`scripts/greet.sh` の中身を次の内容に置き換える。ファイルを消して作り直さず、上書きして実行の権限（`100755`）を保つ。

```sh
#!/bin/sh
# Prints a greeting to standard output.
#
# Usage: greet.sh [-u] [name]
#   With a name:    prints "Hello, <name>!"
#   Without a name: prints "Hello, world!"
#   -u:             prints the whole greeting in upper case, so
#                   `greet.sh -u Alice` prints "HELLO, ALICE!" and
#                   `greet.sh -u` prints "HELLO, WORLD!"
# -u is an option only when it is exactly the first argument. Any other first
# argument (such as -U, -ux or --) is taken as the name, and so is a second -u
# (`greet.sh -u -u` prints "HELLO, -U!").
# Arguments after the name are ignored. An empty name still counts as a name,
# so `greet.sh ''` prints "Hello, !".

upper=0
if [ "$#" -ge 1 ] && [ "$1" = -u ]; then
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

次のように書き換えない。

- `getopts` を使わない。`greet.sh -x` がエラーに、`greet.sh --` が `Hello, world!` に変わり、REQ-003 に反する（設計の案 B）
- 引数のどこにあっても `-u` を拾う走査をしない。`greet.sh Alice -u` の出力が変わり、REQ-003 に反する（設計の案 C）
- `${name^^}` や `awk` で大文字にしない。前者は bashism（REQ-005）、後者は `tr` で足りる所に重い
- 名前だけを大文字にしない。REQ-001 は挨拶の行全体（`HELLO`）を大文字にすることを求める
- `name=${1:-world}` や `echo` に書き換えない。`-u ''` や名前の中身（`-n`、バックスラッシュ）で出力が変わる

- [ ] **Step 5: テストを走らせ、通るのを確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected:

```text
ok   greets the given name
ok   greets the world without arguments
ok   greets the given name in upper case with -u
ok   greets the world in upper case with -u alone
exit=0
```

Run: `dash scripts/greet.test.sh; echo "exit=$?"`

Expected: 上と同じ 5 行。

Run: `cd /tmp && sh "$OLDPWD/scripts/greet.test.sh"; echo "exit=$?"; cd "$OLDPWD"`

Expected: 上と同じ 5 行（リポジトリの根以外から走らせても同じ結果になる）。

- [ ] **Step 6: `-u` の場合をスクリプトを直接動かして確かめる**

Run: `./scripts/greet.sh -u Alice; echo "exit=$?"; ./scripts/greet.sh -u; echo "exit=$?"; ./scripts/greet.sh -u Alice Bob; ./scripts/greet.sh -u ''; ./scripts/greet.sh -u -u`

Expected:

```text
HELLO, ALICE!
exit=0
HELLO, WORLD!
exit=0
HELLO, ALICE!
HELLO, !
HELLO, -U!
```

- [ ] **Step 7: `-u` なしの振る舞いが基のブランチと同じなのを確かめる**

`feat/add-greet-script` の `greet.sh` を一時ファイルに取り出し、同じ引数の並びで新しい `greet.sh` と出力・終了コードを比べる。

Run:

```sh
sh -s <<'EOF'
base=$(mktemp) || exit 1
git show feat/add-greet-script:scripts/greet.sh >"$base" || exit 1
same() {
  old=$(sh "$base" "$@"; echo "exit=$?")
  new=$(sh scripts/greet.sh "$@"; echo "exit=$?")
  if [ "$old" = "$new" ]; then
    printf 'same %s\n' "$(printf '%s' "$new" | tr '\n' ' ')"
  else
    printf 'DIFF old=%s new=%s\n' "$(printf '%s' "$old" | tr '\n' ' ')" "$(printf '%s' "$new" | tr '\n' ' ')"
  fi
}
same Alice
same
same -x
same --
same Alice -u
same ''
same -U
same -ux
same Alice Bob
rm -f "$base"
EOF
```

Expected: 9 行とも `same` で始まり、`DIFF` の行が出ない。

```text
same Hello, Alice! exit=0
same Hello, world! exit=0
same Hello, -x! exit=0
same Hello, --! exit=0
same Hello, Alice! exit=0
same Hello, ! exit=0
same Hello, -U! exit=0
same Hello, -ux! exit=0
same Hello, Alice! exit=0
```

- [ ] **Step 8: テストが誤りを捕まえるのを確かめ、元に戻す**

Run: `sed -i 's/= -u ]/= -U ]/' scripts/greet.sh && sh scripts/greet.test.sh; echo "exit=$?"`

Expected: 既存の 2 件は `ok`、`-u` の 2 件が `FAIL`（`actual:   Hello, -u!`）になり、`exit=1` になる。

Run: `sed -i 's/= -U ]/= -u ]/' scripts/greet.sh && sh scripts/greet.test.sh; echo "exit=$?"; grep -c '= -u ]' scripts/greet.sh`

Expected: 4 件とも `ok` に戻って `exit=0` になり、`grep -c` が `1` を出す（Step 4 の内容に戻った）。

- [ ] **Step 9: 1 行目・実行の権限・bashism・コメントを確かめる**

Run: `head -n 1 scripts/greet.sh scripts/greet.test.sh; git diff --summary feat/add-greet-script -- scripts/; ls -l scripts/greet.sh scripts/greet.test.sh`

Expected: どちらも 1 行目が `#!/bin/sh` で、`git diff --summary` に `mode change` の行が出ず、権限の欄に `x` がある（例: `-rwxr-xr-x`）。

Run: `grep -n -E -e '\[\[' -e '(^|[[:space:]])(local|function|declare|typeset)[[:space:]]' -e "[$]'" -e 'echo -e' -e '<<<' -e '[A-Za-z_]+=\(' -e '[$][{][A-Za-z_]+(\^|,)' scripts/greet.sh scripts/greet.test.sh; echo "grep exit=$?"`

Expected: 一致する行が出ず、`grep exit=1` になる。そのうえで 2 つのファイルを読み、`[[ ]]`、配列、`local`、`$'...'`、`function` キーワード、`echo -e`、`${var^^}` を含まないこと、使う道具が `sh`・`tr`・`dirname` だけであること、コメントがすべて英語であること、`scripts/greet.sh` の先頭のコメントが `Usage: greet.sh [-u] [name]`、`-u` が挨拶全体を大文字で出すこと、`-u` を第 1 引数のときだけオプションとして扱うことを述べていることを目で確かめる。

- [ ] **Step 10: コミットする**

`git-spice-workflow` の skill に従い、英語の Conventional Commits のメッセージでコミットする。push や PR は流れの公開の段が行うので、ここでは行わない。

```sh
git add scripts/greet.sh scripts/greet.test.sh
git-spice commit create -m 'feat: add -u upper-case option to greet.sh'
```

**受け入れの基準:**

- `scripts/greet.sh -u Alice` が `HELLO, ALICE!` を出し、0 で終わる。`-u Alice Bob` は `HELLO, ALICE!`、`-u ''` は `HELLO, !`、`-u -u` は `HELLO, -U!` を出す（REQ-001）
- `scripts/greet.sh -u` が `HELLO, WORLD!` を出し、0 で終わる（REQ-002）
- 第 1 引数がちょうど `-u` でないとき（`Alice`、引数なし、`-x`、`--`、`Alice -u`、`''`、`-U`、`-ux`、`Alice Bob`）、出力と終了コードが `feat/add-greet-script` の `greet.sh` と同じ（REQ-003）
- `sh scripts/greet.test.sh` が既存の 2 件と `-u` の 2 件、合わせて 4 件の `ok` を出し、0 で終わる。`greet.sh` の出力が違えば `FAIL` と期待値・実際の値を出し、1 で終わる（REQ-004）
- 2 つのファイルとも `#!/bin/sh` で始まり、実行の権限を保ち、bashism を含まず、`sh`（dash）と `dash` で同じ結果になる（REQ-005）
- `scripts/greet.sh` の先頭のコメントが英語で `Usage: greet.sh [-u] [name]`、`-u` の効果、`-u` を認める位置を述べ、2 つのファイルのコメントが英語で書かれている（REQ-006）

## Non-Goals

- `-u` 以外のオプション（`--help`、`--upper` 等の長い名前、`-l` 等）
- 不明なオプションをエラーにすること、`getopts` による解釈（`--` の扱い、`-ux` のようなまとめ書き）
- `-u` を第 2 引数以降の位置でオプションとして認めること
- ASCII 以外の文字（例: `é`）を大文字にすることの保証
- `-u ''`・`-u -u`・`-u Alice Bob`、および `-x`・`--`・`Alice -u`・`''` の場合を `scripts/greet.test.sh` に足すこと（振る舞いは REQ-001・REQ-003 で決まっており、Task 1 の Step 6・Step 7 で手で確かめる）
- CI やフックにテストを組み込むこと
- `shellcheck`・`checkbashisms` 等、環境にない道具を入れること
- リモートの `feat/add-greet-upper-option` を使うこと

## Verification

各要件と、それを満たす作業・確かめ方の対応は次のとおり。

| ID | Status | 作業 | 確かめ方 |
| --- | --- | --- | --- |
| REQ-001 | covered | Task 1 Step 4 | Task 1 Step 5（テストの `greets the given name in upper case with -u`）と Step 6（終了コード、`-u Alice Bob`、`-u ''`、`-u -u`） |
| REQ-002 | covered | Task 1 Step 4 | Task 1 Step 5（テストの `greets the world in upper case with -u alone`）と Step 6（終了コード） |
| REQ-003 | covered | Task 1 Step 4 | Task 1 Step 5（テストの既存の 2 件）と Step 7（基のブランチの `greet.sh` との 9 通りの比べ） |
| REQ-004 | covered | Task 1 Step 2 | Task 1 Step 3（今の `greet.sh` で 2 件が `FAIL`、1 で終わる）、Step 5（4 件の `ok`、根以外からも通る）、Step 8（誤りを捕まえる） |
| REQ-005 | covered | Task 1 Step 2・Step 4 | Task 1 Step 5（`sh` と `dash`）と Step 9（1 行目、実行の権限、bashism の grep と目視） |
| REQ-006 | covered | Task 1 Step 4 | Task 1 Step 9（先頭のコメントと 2 つのファイルのコメントの目視） |

最後にまとめて走らせる確かめ:

```sh
sh scripts/greet.test.sh; echo "exit=$?"
dash scripts/greet.test.sh; echo "exit=$?"
```

Expected: どちらも `ok` の行が 4 つと `exit=0`。

## Decision Log

- 2026-12-31: 実装の作業を Task 1 の 1 つにまとめた。テストは `greet.sh` を動かして確かめるので、2 つのファイルを別の作業に分けると、片方だけでは確かめられず、TDD の「失敗を見てから実装する」流れも 1 つの作業の中で閉じなくなるため
- 2026-12-31: REQ-003 の確かめを、期待値を書き並べる代わりに、`feat/add-greet-script` の `greet.sh` と新しい `greet.sh` を同じ引数の並びで動かして比べる形（Task 1 Step 7）にした。REQ-003 が「基のブランチの `greet.sh` と同じ」と定めているので、その定めをそのまま確かめるため。要件の例の 6 通りに、`-U`・`-ux`・`Alice Bob` を足した
- 2026-12-31: テストが誤りを捕まえる確かめ（Task 1 Step 8）は、`-u` の比べを `-U` に変える 1 文字の書き換えにした。`sed` で確実に戻せ、`-u` の 2 件だけが `FAIL` になることで既存の 2 件との独立も見えるため
- 2026-12-31: bashism の `grep` に `${var^^}`・`${var,,}` の形（`[$][{][A-Za-z_]+(\^|,)`）を足した。REQ-005 の一覧にあり、今回の変更（大文字にする）で入り込みやすいため。`shellcheck`・`checkbashisms` は環境にないので、残りは目視で補う
- 2026-12-31: 計画の各手順の期待する出力は、`feat/add-greet-script` の 2 つのファイルを一時ディレクトリに取り出し、Step 2・Step 4 の内容で実際に走らせて得たものである
