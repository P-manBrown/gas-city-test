---
schema: gc.build.plan.v1
workflow:
  id: gct-l0p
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
      hash: sha256:a7d70e6e963075568d5814d9cf1b43e99e5929d6af5f414dab54b164a851b7df
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: docs/design/specs/greet-script/brainstorming/design.md
      hash: sha256:5ec6f2d9772f5665d5c008b3a7cc242ceaeba8f2fb60408d39868c80af360ddd
    - path: beads/gct-cav
      hash: bead:gct-cav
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

# greet-script Implementation Plan

Spec: docs/design/specs/greet-script

> **For agentic workers:** この計画は Gas City の `superpowers-build`（root `gct-l0p`）の中で実行する。`### Task N` の節だけが実装 bead に分解され、Superpowers の実装 workflow（`superpowers-implementation`）が各 Task を実行する。手順は checkbox（`- [ ]`）で追う。

**Goal:** 第1引数の名前に挨拶する POSIX sh スクリプト `scripts/greet.sh` と、その POSIX sh のテスト `scripts/greet.test.sh` を追加する。

**Architecture:** `greet.sh` の処理は `name=${1:-world}` と `printf 'Hello, %s!\n' "$name"` の2行だけにする。`greet.test.sh` は自分の場所から `greet.sh` を探し、`check <name> <expected> <actual>` の helper で4つのケースを比べ、1つでも失敗すれば 1 で終わる。テストの framework は使わない。

**Tech Stack:** POSIX sh（dev container の `/bin/sh` は dash）、`printf`、`dirname`。

---

## Summary

task `gct-cav`（入力の convoy `gct-729`）の要求を、承認済みの要求（`docs/design/specs/greet-script/requirements.md`、REQ-001〜REQ-008）と設計（`docs/design/specs/greet-script/brainstorming/design.md` の Approach A）に従って実装する計画である。

- 新しいファイルは `scripts/greet.sh` と `scripts/greet.test.sh` の2つだけである。依存の追加、CI・lefthook・devcontainer の変更はしない
- 実装の Task は1つ（Task 1）にする。テストとスクリプトは TDD の1サイクルで一緒に書くもので、片方だけでは検証できる成果にならないため、分けない
- 後続の bead `gct-1c4`（`-u` で大文字にするオプション）は、この2つのファイルを拡張する。この計画の範囲には入れない

### 要求のトレーサビリティ

| ID | Status | 実装する Task | 確かめる方法 |
| --- | --- | --- | --- |
| REQ-001 | covered | Task 1 | `with name`・`name with spaces` のケース、Step 7 の手動の確認（余分な引数） |
| REQ-002 | covered | Task 1 | `without argument` のケース |
| REQ-003 | covered | Task 1 | `empty argument` のケース |
| REQ-004 | covered | Task 1 | Step 6 の exec bit・shebang・`sh -n`・bashism と stderr の確認 |
| REQ-005 | covered | Task 1 | Step 1 のテストの内容、Step 6 の exec bit・shebang・`sh -n` の確認 |
| REQ-006 | covered | Task 1 | Step 2（`greet.sh` が無いと失敗）、Step 4（成功）、Step 9（出力を壊すと失敗） |
| REQ-007 | covered | Task 1 | Step 5 で repo の根と `/tmp` から実行 |
| REQ-008 | covered | Task 1 | Step 6 でコメントが英語であることを確かめる |

### Lifecycle との対応

この計画が書くのは、ソースコードの作業（Task 1）だけである。prepare・requirements・plan・plan-review・decompose・implement・summarize-implementation・review・finalize・publish の各段は `superpowers-build` の formula が上流・下流の step として実行するので、`### Task N` の節にはしない。ブランチの作成・push・PR は、実装と publish の段が `git-spice-workflow` skill と City のルール（1つの計画を1つの PR にする）に従って行う。

## Current System

- repo の根に `scripts/` のディレクトリは無い。シェルのコードは `.claude/skills/plan-completion/scripts/` にしか無い
- 既存のテストの書き方（`.claude/skills/plan-completion/scripts/tests/helpers.sh`）: framework を使わず、`check <name> <expected> <actual>` の helper が一致すれば `ok   <name>`、不一致なら `FAIL <name>` と `expected:`・`actual:` の行を出し、`failures` を数える。最後に `[ "$failures" -eq 0 ]` で終わる。ただしこれは bash 用（`BASH_SOURCE` を使う）なので、今回は POSIX sh に置き換えて同じ形にする
- dev container は `mcr.microsoft.com/devcontainers/javascript-node:1-22-bookworm` で、`/bin/sh` は dash（厳密な POSIX sh）である。ShellCheck はコマンドとしては入っていない
- CI（`.github/workflows/ci.yml`）は `**/*.md` の markdownlint だけを走らせる。lefthook の設定は無い
- コードのコメントは英語で書く（`.claude/rules/shared/code-comments.md`）

## Proposed Implementation

### File Structure

| ファイル | 役割 | 外から見た振る舞い |
| --- | --- | --- |
| `scripts/greet.sh`（新規、実行可能） | 挨拶を出す | `greet.sh [name]` → stdout に `Hello, <name>!` と改行1つ（名前が無いか空なら `Hello, world!`）、終了コードは常に 0、stderr には何も出さない |
| `scripts/greet.test.sh`（新規、実行可能） | `greet.sh` を検証する | どの作業ディレクトリからでも `ok`/`FAIL` の行を出し、全部通れば 0、1つでも失敗すれば 1 で終わる |

### Task 1: `scripts/greet.sh` とその POSIX sh のテストを追加する

**Files:**

- Create: `scripts/greet.test.sh`
- Create: `scripts/greet.sh`
- Test: `scripts/greet.test.sh`

**振る舞い（受け入れ基準）:**

- `scripts/greet.sh Alice` は `Hello, Alice!` と改行1つだけを出し、0 で終わる。`scripts/greet.sh "Ada Lovelace"` は `Hello, Ada Lovelace!` を出す。名前は `printf '%s'` でそのまま出す。使うのは第1引数だけで、残りの引数は無視する（REQ-001）
- 引数が無いとき `Hello, world!` と改行1つを出し、0 で終わる（REQ-002）
- 第1引数が空文字列のときは無いものとみなし、`Hello, world!` を出して 0 で終わる（REQ-003）
- `greet.sh` は実行可能で、1行目が `#!/bin/sh`、POSIX sh の構文と道具だけを使う（`[[ ]]`・配列・`local`・`BASH_SOURCE`・出力のための `echo` を使わない）。stderr には何も出さず、失敗で終わる経路を持たない（REQ-004）
- `greet.test.sh` は実行可能で、1行目が `#!/bin/sh`、`set -u` を使い、POSIX sh だけで書く。`check <name> <expected> <actual>` の helper を持ち、`with name`・`without argument`・`empty argument`・`name with spaces` の4ケースを走らせる（REQ-005）
- `greet.test.sh` は全ケースが通れば 0、1つでも失敗すれば 1 で終わる。`greet.sh` が無い・壊れているときは FAIL の行と 0 以外の終了コードになる（REQ-006）
- `greet.test.sh` は `CDPATH= cd -- "$(dirname -- "$0")" && pwd` で自分のディレクトリを求め、`sh "$script_dir/greet.sh" ...` で実行する。`./scripts/greet.test.sh` でも `sh scripts/greet.test.sh` でも、どの作業ディレクトリからでも通り、`greet.sh` の exec bit に頼らない（REQ-007）
- 両ファイルのコメントはすべて英語で書く（REQ-008）
- 差分は `scripts/greet.sh` と `scripts/greet.test.sh` だけにする（`docs/design/` の workflow の成果物は除く）

**Dependencies:** なし（この計画で唯一の Task）。

**Steps:**

- [ ] **Step 1: 失敗するテストを書く**

`scripts/greet.test.sh` を次の内容で作る。

```sh
#!/bin/sh
# Tests for greet.sh. Exits 0 when every case passes, 1 otherwise.
set -u

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd) || exit 1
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

check 'with name' 'Hello, Alice!' "$(sh "$script_dir/greet.sh" Alice)"
check 'without argument' 'Hello, world!' "$(sh "$script_dir/greet.sh")"
check 'empty argument' 'Hello, world!' "$(sh "$script_dir/greet.sh" '')"
check 'name with spaces' 'Hello, Ada Lovelace!' "$(sh "$script_dir/greet.sh" 'Ada Lovelace')"

[ "$failures" -eq 0 ] || exit 1
```

実行権を付ける。

```sh
chmod +x scripts/greet.test.sh
```

- [ ] **Step 2: テストを走らせ、`greet.sh` が無いために失敗することを確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected: 4ケースとも `FAIL` になる（`actual:` は空）。stderr に `sh: 0: cannot open .../greet.sh: No such file` のような行が出る。最後の行は `exit=1`。

- [ ] **Step 3: 最小の実装を書く**

`scripts/greet.sh` を次の内容で作り、実行権を付ける。

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when it is missing or empty.
name=${1:-world}
printf 'Hello, %s!\n' "$name"
```

```sh
chmod +x scripts/greet.sh
```

- [ ] **Step 4: テストを走らせ、通ることを確かめる**

Run: `sh scripts/greet.test.sh; echo "exit=$?"`

Expected:

```text
ok   with name
ok   without argument
ok   empty argument
ok   name with spaces
exit=0
```

- [ ] **Step 5: 作業ディレクトリと呼び出し方を変えて走らせる（REQ-007）**

Run（repo の根で）: `./scripts/greet.test.sh; echo "exit=$?"`

Expected: Step 4 と同じ4行の `ok` と `exit=0`。

Run: `repo=$(pwd) && (cd /tmp && sh "$repo/scripts/greet.test.sh"; echo "exit=$?")`

Expected: Step 4 と同じ4行の `ok` と `exit=0`。

- [ ] **Step 6: 構文・exec bit・shebang・POSIX の制約を確かめる（REQ-004・REQ-005・REQ-008）**

Run:

```sh
sh -n scripts/greet.sh && sh -n scripts/greet.test.sh && echo syntax-ok
test -x scripts/greet.sh && test -x scripts/greet.test.sh && echo exec-ok
head -n 1 scripts/greet.sh scripts/greet.test.sh
grep -n -E '\[\[|BASH_SOURCE|local |echo ' scripts/greet.sh scripts/greet.test.sh || echo no-bashisms
sh scripts/greet.sh Alice 2>&1 >/dev/null | wc -c
grep -n '#' scripts/greet.sh scripts/greet.test.sh
```

Expected: `syntax-ok`、`exec-ok`、両ファイルの1行目が `#!/bin/sh`、`no-bashisms`、stderr のバイト数が `0`。最後のコマンドで出るコメントの行（shebang を除く）がすべて英語である。

- [ ] **Step 7: 出力のバイト列と余分な引数を確かめる（REQ-001〜REQ-003）**

Run:

```sh
sh scripts/greet.sh Alice | od -c | head -n 2
sh scripts/greet.sh Alice Bob; echo "exit=$?"
sh scripts/greet.sh ''; echo "exit=$?"
sh scripts/greet.sh; echo "exit=$?"
```

Expected: 1つ目は `H e l l o ,   A l i c e ! \n` で終わり、改行は1つだけ。2つ目は `Hello, Alice!` と `exit=0`。3つ目と4つ目は `Hello, world!` と `exit=0`。

- [ ] **Step 8: Commit**

```sh
git add scripts/greet.sh scripts/greet.test.sh
git ls-files -s scripts/greet.sh scripts/greet.test.sh
```

Expected: 両ファイルのモードが `100755`。

コミットのメッセージは英語で、body を付ける（`git-spice-workflow` skill）。git-spice で管理しているブランチなら `git-spice commit create`、そうでなければ `git commit` を使う。

```sh
git-spice commit create -m "feat(scripts): add greet.sh and its POSIX sh test" -m "Add scripts/greet.sh, which prints \"Hello, <name>!\" for its first argument and \"Hello, world!\" when the argument is missing or empty, for task gct-cav. Add scripts/greet.test.sh, a framework-free POSIX sh test with a check helper that covers the with-name, no-argument, empty-argument and spaced-name cases and runs from any working directory."
```

- [ ] **Step 9: 出力を壊すとテストが失敗することを確かめ、元に戻す（REQ-006）**

Run:

```sh
sed -i 's/Hello, %s/Hi, %s/' scripts/greet.sh
sh scripts/greet.test.sh; echo "exit=$?"
git checkout -- scripts/greet.sh
git status --porcelain scripts/
sh scripts/greet.test.sh; echo "exit=$?"
```

Expected: 1回目は4ケースとも `FAIL` で、`expected: Hello, ...` と `actual:   Hi, ...` の行が出て `exit=1`。`git status --porcelain scripts/` は何も出さない。2回目は4行の `ok` と `exit=0`。

## Non-Goals

- `-u` で大文字にするオプション。`gct-1c4` で扱い、この build に依存する
- オプションの解析、`--help`、多言語化、複数の名前への挨拶
- `scripts/greet.test.sh` を CI（`.github/workflows/ci.yml`）や lefthook で走らせること。City のルール2に従い、rig `gct` の `tech-debt-tracker` で記録する提案として mayor に別に送る（設計の Follow-ups を参照）
- plan-completion の `run.sh` のような汎用のテストランナー、シェルのテストの framework（bats-core、shunit2）
- `docs/superpowers/specs/` への spec の写し

## Verification

Task 1 の完了の判定には、次をすべて満たすことを使う。

1. `sh scripts/greet.test.sh` が repo の根で4行の `ok` を出し、0 で終わる
2. `./scripts/greet.test.sh`（repo の根）と `sh <repo>/scripts/greet.test.sh`（`/tmp` から）がどちらも 0 で終わる
3. `sh -n` が両ファイルで通り、両ファイルとも `test -x` が真で、1行目が `#!/bin/sh` である
4. TDD の途中で、`greet.sh` が無いとき（Step 2）と出力を壊したとき（Step 9）にテストが 1 で終わることを観察した
5. `greet.sh` の stderr は空で、出力は改行1つで終わる（Step 6・Step 7）
6. 両ファイルのコメントが英語である
7. `git diff --stat main...HEAD` に出るのが `scripts/greet.sh` と `scripts/greet.test.sh`（と `docs/design/` の workflow の成果物）だけである
8. ShellCheck はコマンドとして入っていないので必須にしない。review で走らせる場合は `--shell=sh` で警告が出ない書き方にしてある

mainへのマージの後でないと確かめられない項目は無いので、`Post-merge Checks` の節は作らない。

## Decision Log

- **実装の Task を1つにした。** 理由: テスト（`greet.test.sh`）とスクリプト（`greet.sh`）は TDD の1サイクルで作るもので、片方だけでは検証できる成果にならない。要求も2つのファイルだけを求めている
- **`greet.test.sh` の `check` helper を `.claude/skills/plan-completion/scripts/tests/helpers.sh` と同じ出力の形にした。** 理由: 要求の REQ-005 と Technical Stories が、既存の書き方に合わせることを求めている。ただし既存のものは bash 用なので、`BASH_SOURCE` を `$0` に、`CDPATH=''` を要求どおりの `CDPATH=` に置き換え、POSIX sh で書いた
- **テストの最後を `[ "$failures" -eq 0 ] || exit 1` にした。** 理由: REQ-006 が失敗時の終了コードを 1 と定めている。`[ ... ]` の結果をそのまま返すと、`[` の実装によっては 1 以外になる余地があるため、明示的に 1 にした
- **出力を壊す確認（Step 9）をコミットの後に置いた。** 理由: コミット済みの状態なら `git checkout -- scripts/greet.sh` で確実に元に戻せ、`git status --porcelain` で戻ったことを確かめられる
- **コミットの type を `feat`、scope を `scripts` にした。** 理由: 利用者が実行できる新しいスクリプトを足す変更だからである。`.github/COMMIT_CONVENTION/COMMIT_CONVENTION.md` はこの repo に無いので、scope の一覧は確かめられなかった。実装の段で規約の置き場所が見つかれば、それに合わせて直してよい
- **計画の status は `draft` にした。** 理由: 承認は下流の plan-review の段が行う
