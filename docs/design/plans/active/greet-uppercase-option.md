---
schema: gc.build.plan.v1
workflow:
  id: gct-ikj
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
    - path: beads/gct-d4a
      hash: bead:gct-d4a
    - path: docs/design/specs/greet-uppercase-option/requirements.md
      hash: sha256:a1298734a326790a288dc7c99fe286c829a42942560558e0a4f2923e8f3fe379
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: docs/design/specs/greet-uppercase-option/design-candidate.md
      hash: sha256:e6fdb17ba69496ed57696dcca3f428dffa66c1cf558178f59035c803cd077c17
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

# greet-uppercase-option の実装計画

Spec: docs/design/specs/greet-uppercase-option/

> **For agentic workers:** このplanの `### Task N` の節が実装の作業の単位になる。各ステップはチェックボックス（`- [ ]`）で進み具合を記す。ステップは書いてある順に、TDD（失敗するテストを先に書き、落ちる事を確かめてから実装する）で進める。

**Goal:** `scripts/greet.sh` に第1引数の `-u` を足し、挨拶の行の全体を大文字で出す（`HELLO, WORLD!`・`HELLO, <NAME>!`）。`scripts/greet.test.sh` に `-u` の4つの場合を足す。

**Architecture:** `scripts/greet.sh` は第1引数がちょうど `-u` の時だけ印 `upper` を立てて `shift` し、その後は今の `name=${1-world}` のまま。印があれば今と同じ `printf 'Hello, %s!\n' "$name"` の出力を `tr '[:lower:]' '[:upper:]'` に通す。`scripts/greet.test.sh` は今の `assert_output` と4つの場合をそのまま残し、`-u` の4つの場合を足す。

**Tech Stack:** POSIX sh（この環境の `/bin/sh` は dash）。外のコマンドは今の `printf`・`dirname`・`cd`・`pwd` に `tr`（GNU coreutils）を足すだけ。テストの枠組み（bats 等）は使わない。

## Summary

入力のタスク `gct-d4a` の求めを、承認済みの要件 `docs/design/specs/greet-uppercase-option/requirements.md`（REQ-001〜REQ-008）と設計 `docs/design/specs/greet-uppercase-option/design-candidate.md`（案 A）のとおりに実装する。変えるファイルは既存の `scripts/greet.sh` と `scripts/greet.test.sh` の2つで、新しいファイルは足さない。

実装の作業は Task 1 の1つだけにする。テストの4つの場合を足すだけでは `greet.sh` が変わらないため落ちるだけで、`greet.sh` の変更はそのテストで固める。分けると TDD の赤（テストが落ちる）と緑（実装で通る）が別の作業に割れ、合わせても十数行の差分に収まる。

## Current System

- `scripts/greet.sh`（`100755`、コミット `37889f7`）は次の内容で、`name=${1-world}` により引数が無い時だけ `world` にし、空の引数は空の名前、2つ目以降の引数は無視、`-` で始まる引数も名前としてそのまま出す

  ```sh
  #!/bin/sh
  # Print a greeting for the first argument, or for "world" when no argument is given.
  # An empty argument is still an argument, so it greets an empty name.

  name=${1-world}
  printf 'Hello, %s!\n' "$name"
  ```

- `scripts/greet.test.sh`（`100755`）は自前の `assert_output <description> <expected> [greet.sh args...]` で、`sh "$script_dir/greet.sh" "$@"` の終了コードが 0 で、出力が期待と同じかを確かめる。場合は4つ（引数なし・`Alice`・`'Ada Lovelace'`・`''`）。失敗が1つでもあれば `<n> test(s) failed` を出して終了コード 1
- この振る舞いは `docs/design/specs/greet-script/requirements.md` が決めており、`-u` を付けない時は変えない
- 開発環境は Debian bookworm で、`/bin/sh` は dash。`tr` は `/usr/bin/tr`（GNU coreutils 9.1）
- `shellcheck` はコマンドとして入っていない。CI（`.github/workflows/ci.yml`）はシェルのテストを走らせない
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）

## Proposed Implementation

### File Structure

| ファイル | 種類 | 役目 |
| --- | --- | --- |
| `scripts/greet.sh` | 変更（755 のまま） | 第1引数の `-u` を取り除き、印があれば挨拶の行を `tr` で大文字にする |
| `scripts/greet.test.sh` | 変更（755 のまま） | 今の4つの場合に `-u` の4つの場合を足し、8つを確かめる |

### Task 1: `scripts/greet.sh` に `-u` を TDD で足す

**Files:**

- Modify: `scripts/greet.test.sh`（`assert_output` の呼び出しの4行の後ろ、`if [ "$failures" -ne 0 ]` の前）
- Modify: `scripts/greet.sh`（先頭のコメントと、`name=${1-world}` からの処理の全体）
- Test: `scripts/greet.test.sh`

**満たす要件:** REQ-001〜REQ-008（AC1〜AC8）

- [ ] **Step 1: 失敗するテストを書く**

`scripts/greet.test.sh` の今の4つの `assert_output` の行（`an empty argument greets an empty name` の行まで）はそのまま残し、その直後に次の4行を足す。`assert_output` の関数とファイルのほかの部分は変えない。

```sh
assert_output '-u alone greets the world in upper case' 'HELLO, WORLD!' -u
assert_output '-u with a name greets that name in upper case' 'HELLO, ALICE!' -u Alice
assert_output '-u with a name with a space stays one name' 'HELLO, ADA LOVELACE!' -u 'Ada Lovelace'
assert_output '-u with an empty argument greets an empty name' 'HELLO, !' -u ''
```

足した後の呼び出しの部分は次のとおりになる。

```sh
assert_output 'no argument greets the world' 'Hello, world!'
assert_output 'a name argument greets that name' 'Hello, Alice!' Alice
assert_output 'a name with a space stays one name' 'Hello, Ada Lovelace!' 'Ada Lovelace'
assert_output 'an empty argument greets an empty name' 'Hello, !' ''
assert_output '-u alone greets the world in upper case' 'HELLO, WORLD!' -u
assert_output '-u with a name greets that name in upper case' 'HELLO, ALICE!' -u Alice
assert_output '-u with a name with a space stays one name' 'HELLO, ADA LOVELACE!' -u 'Ada Lovelace'
assert_output '-u with an empty argument greets an empty name' 'HELLO, !' -u ''
```

足した4つの場合は REQ-001〜REQ-004 に、今の4つの場合は REQ-005 に対応する。説明の文字列は `printf 'ok - %s\n'` の `%s` に渡るため、`-u` で始まってもオプションと解釈されない。

- [ ] **Step 2: テストを走らせ、足した4つだけが落ちる事を確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected: 今の `greet.sh` は `-u` を名前として出すので、次のとおりになる。

```text
ok - no argument greets the world
ok - a name argument greets that name
ok - a name with a space stays one name
ok - an empty argument greets an empty name
not ok - -u alone greets the world in upper case
  expected: HELLO, WORLD! (exit 0)
  actual:   Hello, -u! (exit 0)
not ok - -u with a name greets that name in upper case
  expected: HELLO, ALICE! (exit 0)
  actual:   Hello, -u! (exit 0)
not ok - -u with a name with a space stays one name
  expected: HELLO, ADA LOVELACE! (exit 0)
  actual:   Hello, -u! (exit 0)
not ok - -u with an empty argument greets an empty name
  expected: HELLO, ! (exit 0)
  actual:   Hello, -u! (exit 0)
4 test(s) failed
exit=1
```

- [ ] **Step 3: 最小の実装を書く**

`scripts/greet.sh` の全体を次の内容にする（ファイルを書き直しても権限の 755 は変わらない。変わった時は `chmod 755 scripts/greet.sh` で戻す）。

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when no argument is given.
# An empty argument is still an argument, so it greets an empty name.
# With -u as the first argument, print the greeting in upper case.

upper=
if [ "${1-}" = -u ]; then
  upper=1
  shift
fi

name=${1-world}
if [ -n "$upper" ]; then
  printf 'Hello, %s!\n' "$name" | tr '[:lower:]' '[:upper:]'
else
  printf 'Hello, %s!\n' "$name"
fi
```

要点：

- `-u` と見るのは第1引数がちょうど `-u` の時だけで、`shift` で1つだけ取り除く（`-u -u` は `HELLO, -U!`、`Alice -u` は今の通り `Hello, Alice!`、`-x` は今の通り `Hello, -x!`）
- `"${1-}"` で引数が無い時も `[ ]` に空の文字列を渡して比べる
- `${1-world}` はコロン無しの形のままにする（`${1:-world}` にすると `-u ''` が `HELLO, WORLD!` になり、場合 8 と今の場合 4 が落ちる）
- 大文字にするのは `printf` の出力の行の全体。書式の文字列は1つだけ持ち、大文字の文を別に持たない
- `tr` の引数の `'[:lower:]'`・`'[:upper:]'` は引用符で囲む（囲まないと、カレントディレクトリに1文字の名前のファイルがある時にシェルのパターンとして展開されうる）

- [ ] **Step 4: テストを走らせ、通る事を確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected:

```text
ok - no argument greets the world
ok - a name argument greets that name
ok - a name with a space stays one name
ok - an empty argument greets an empty name
ok - -u alone greets the world in upper case
ok - -u with a name greets that name in upper case
ok - -u with a name with a space stays one name
ok - -u with an empty argument greets an empty name
exit=0
```

- [ ] **Step 5: テストが出力の違いで落ちる事を確かめる（REQ-006）**

`scripts/greet.sh` の書式の `Hello,` を一時的に `Hi,` に変えてテストを走らせ、確かめた後に元へ戻す。

Run: `sed -i 's/Hello,/Hi,/g' scripts/greet.sh && sh scripts/greet.test.sh; echo "exit=$?"; sed -i 's/Hi,/Hello,/g' scripts/greet.sh`

Expected: 8つの場合がすべて `not ok - ...` になり、`expected: Hello, world! (exit 0)` と `actual:   Hi, world! (exit 0)`、`expected: HELLO, WORLD! (exit 0)` と `actual:   HI, WORLD! (exit 0)` のように期待と実際が出る。最後に `8 test(s) failed` と `exit=1`。元へ戻した後に `git diff --stat scripts/greet.sh` が Step 3 の変更だけである事と、Step 4 のコマンドで8行の `ok - ...` と `exit=0` に戻る事を確かめる。

- [ ] **Step 6: 残りの受け入れの条件を確かめる**

下の「Verification」のコマンドをすべて走らせ、期待のとおりである事を確かめる。

- [ ] **Step 7: コミットする**

`git-spice-workflow` skill に従い、英語のメッセージでコミットする。

```bash
git add scripts/greet.sh scripts/greet.test.sh
git-spice commit create -m 'feat: add a -u option to greet.sh that prints the greeting in upper case'
```

**Acceptance criteria:**

- `scripts/greet.sh` が Step 3 の内容で、`scripts/greet.test.sh` が Step 1 の8つの `assert_output` の呼び出しを持つ。どちらも1行目が `#!/bin/sh` で、権限が 755（`git ls-files -s scripts` で `100755`）
- `sh scripts/greet.test.sh` が8行の `ok - ...` を出して終了コード 0 で終わり、`greet.sh` の出力を変えると 0 以外で終わる
- 「Verification」のコマンドがすべて期待のとおり
- 2つのファイルのコメントが英語で、bash 固有の書き方（`[[ ]]`・配列・`local`・`$'...'`・`echo -e`・`${var^^}` 等）が無い。外のコマンドは `printf`・`tr`・`dirname`・`cd`・`pwd`（とテストが `greet.sh` を呼ぶ `sh`）だけ

## Non-Goals

- `-u` 以外のオプション（`-h`・`--help`・小文字にするオプション等）
- `getopts` による一般的なオプションの解釈：`--` での区切り、知らないオプションへのエラーと使い方の表示、`-u` の重ね書き（`-uu`）
- 名前の後ろに置いた `-u`（`greet.sh Alice -u`）を `-u` として扱う事。今の通り2つ目の引数として無視する
- `-u` という名前の人への挨拶（`--` で区切る手段は作らない）
- ASCII 以外の文字の大文字への変換を確かめる事（`tr` とロケールに任せる）
- `Alice -u`・`-x`・`-u -u` の振る舞いをテストの場合にする事（要件の Example Mapping の説明の例で、テストは8つの場合に留める。Verification で手で確かめる）
- CI（`.github/workflows/ci.yml`）や lefthook へのテストの組み込み

## Verification

リポジトリの根で次を走らせる。どの `sh` も dash（`/bin/sh`）で動く。

| 確かめる事 | コマンド | 期待 |
| --- | --- | --- |
| テストがすべて通る（AC1〜AC6） | `sh scripts/greet.test.sh; echo "exit=$?"` | 8行の `ok - ...` と `exit=0` |
| 別のディレクトリから走らせても同じ | `(cd scripts && sh greet.test.sh; echo "exit=$?")` | 8行の `ok - ...` と `exit=0` |
| `-u` だけ（AC1） | `sh scripts/greet.sh -u; echo "exit=$?"` | `HELLO, WORLD!` と `exit=0` |
| `-u` の時の終わりの改行が1つ（AC1） | `sh scripts/greet.sh -u \| od -c` | `H E L L O , W O R L D ! \n` で、終わりの改行が1つだけ |
| `-u` と名前（AC2） | `sh scripts/greet.sh -u Alice; echo "exit=$?"` | `HELLO, ALICE!` と `exit=0` |
| `-u` と空白を含む名前（AC3） | `sh scripts/greet.sh -u 'Ada Lovelace'` | `HELLO, ADA LOVELACE!` |
| `-u` と空の引数（AC4） | `sh scripts/greet.sh -u ''` | `HELLO, !` |
| `-u` が無ければ今と同じ（AC5） | `sh scripts/greet.sh; sh scripts/greet.sh Alice` | `Hello, world!` と `Hello, Alice!` |
| `-u` が無い時の終わりの改行が1つ（AC5） | `sh scripts/greet.sh \| od -c` | `H e l l o , w o r l d ! \n` で、終わりの改行が1つだけ |
| 名前の後ろの `-u` は無視（REQ-005） | `sh scripts/greet.sh Alice -u` | `Hello, Alice!` |
| `-u` 以外の `-` で始まる第1引数は名前（REQ-005） | `sh scripts/greet.sh -x` | `Hello, -x!` |
| `-u` は1つだけ取り除く | `sh scripts/greet.sh -u -u` | `HELLO, -U!` |
| 標準エラー出力に何も出さない | `sh -c 'sh scripts/greet.sh -u Alice 2>&1 >/dev/null' \| wc -c` | `0` |
| shebang（AC7） | `head -n 1 scripts/greet.sh scripts/greet.test.sh` | どちらも `#!/bin/sh` |
| 権限 | `git ls-files -s scripts` | 2つのファイルがどちらも `100755` |
| コメントが英語（AC8） | `grep -n '#' scripts/greet.sh scripts/greet.test.sh` | 出たコメントの行がすべて英語 |

`shellcheck` は入っていないため使わない。bash 固有の書き方が無い事は、上のコマンドを dash で走らせる事と、ファイルを読んで確かめる。

### Coverage

| ID | Status | 満たす所 |
| --- | --- | --- |
| REQ-001 | covered | Task 1 の Step 3（`-u` の `shift` と `tr`）、テストの場合 5、Verification の AC1 の行 |
| REQ-002 | covered | Task 1 の Step 3、テストの場合 6、Verification の AC2 の行 |
| REQ-003 | covered | Task 1 の Step 3（`"$name"` を `%s` に渡す）、テストの場合 7、Verification の AC3 の行 |
| REQ-004 | covered | Task 1 の Step 3（コロン無しの `${1-world}`）、テストの場合 8、Verification の AC4 の行 |
| REQ-005 | covered | Task 1 の Step 3（第1引数がちょうど `-u` の時だけ取り除く）、テストの場合 1〜4、Verification の AC5・REQ-005 の行 |
| REQ-006 | covered | Task 1 の Step 1・Step 2・Step 4・Step 5 |
| REQ-007 | covered | Task 1 の Step 1・Step 3 の shebang と外のコマンド、Verification を dash で走らせる事 |
| REQ-008 | covered | Task 1 の Step 3 のコメント、Step 1 で足す説明の文字列、Verification の AC8 の行 |

## Decision Log

- 2026-12-30: 実装の作業を Task 1 の1つにまとめた。テストの場合を足すだけの作業は落ちるだけで終わり、分けると TDD の赤と緑が別の作業に割れるため
- 2026-12-30: 足すテストの場合は今の4つの後ろに置き、`assert_output` の形は変えなかった。設計の「`assert_output` の形は変えない（期待と引数を渡すだけで足りる）」に従う
- 2026-12-30: `Alice -u`・`-x`・`-u -u` はテストの場合にせず、Verification で手で確かめる事にした。要件の Example Mapping がこれらを「振る舞いの説明であり、テストの8つの場合には含めない」と決めているため
- 2026-12-30: 終わりの改行の数は `assert_output`（`$(...)` で終わりの改行を落とす）では比べられないため、Verification で `od -c` を使って `-u` の有無の両方で確かめる事にした（要件の Risks の1つ目）
- 2026-12-30: 標準エラー出力の確かめは `sh -c '... 2>&1 >/dev/null'` の形にした。zsh で直に `2>&1 >/dev/null |` と書くと、MULTIOS のため標準出力もパイプに流れて数が合わなくなるため
- 2026-12-30: `-u` の時の終了コードはパイプの最後の `tr` の物になる事（要件の Risks の2つ目）は、今の作りでも `printf` の失敗を扱っていないため、このplanでは扱いを足さない
- 2026-12-30: このplanには `Post-merge Checks` の節を作らない。すべての確かめがマージの前に手元で済むため
