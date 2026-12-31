---
schema: gc.build.plan.v1
workflow:
  id: gct-i3k
  formula: build-basic
methodology:
  pack: gascity
  name: build-basic
producer:
  formula: build-basic
  stage: plan
  attempt: 1
status: approved
trace:
  upstream:
    - path: docs/design/specs/greet-script/requirements.md
      hash: sha256:7c18a1eb2df0f9de4c8813d9b6b5e6293cf9e5382a5e34dd71b3d60282b85158
      ids:
        - REQ-001
        - REQ-002
        - REQ-003
        - REQ-004
        - REQ-005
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
---

# 計画: scripts/greet.sh と scripts/greet.test.sh を足す

Spec: docs/design/specs/greet-script

要件は `docs/design/specs/greet-script/requirements.md` にある（REQ-001〜REQ-005、AC-001〜AC-007）。

## Summary

リポジトリ直下に `scripts/` ディレクトリを作り、POSIX sh のスクリプトを 2 本足す。

- `scripts/greet.sh`: 第 1 引数があればそれを、なければ `world` を名前として、`Hello, <name>!` を標準出力へ 1 行出す（REQ-001・REQ-002・REQ-003）
- `scripts/greet.test.sh`: `greet.sh` を `sh` で実行して出力と終了コードを期待値と比べ、全ケースが通れば 0、1 つでも落ちれば 1 で終わる（REQ-004・REQ-005）

どちらも 1 行目を `#!/bin/sh` にし、bash だけの構文を使わず、git のファイルモード `100755` で commit する。新しい道具・依存・CI は足さない。

## Current System

- リポジトリにあるのは `README.md`、`docs/`、`e2e/` だけで、`scripts/` ディレクトリもシェルスクリプトも無い
- テストの枠組み・CI・lefthook は無い。テストは `sh scripts/greet.test.sh` を手で（またはエージェントが）実行して終了コードで判定する
- この環境の `/bin/sh` は `dash`（`/bin/sh -> dash`）。`dash -n` で構文を確かめられる。shellcheck 等は入っていない
- `.claude/rules/shared/code-comments.md` により、コード中のコメントは英語で書く。標準エラー出力へ出す文言はコメントではないので対象外

## Proposed Implementation

### 1. `scripts/greet.sh` を足す（REQ-001・REQ-002・REQ-003）

- [ ] `scripts/greet.sh` を次の中身で作る

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when none is given.

if [ "$#" -gt 0 ]; then
  name=$1
else
  name=world
fi

printf 'Hello, %s!\n' "$name"
```

- 判定は `$#` で行う。空文字列の引数（`''`）は「引数あり」として扱い、`Hello, !` を出す（要件の Q-001 の仮定どおり）
- 第 2 引数以降は読まない（REQ-001）
- 出力は `echo` ではなく `printf` の `%s` に名前を渡す。名前が `-n` やバックスラッシュを含んでも文字どおり出る（TS-003）
- `set -e` 等は付けない。失敗しうるのは `printf` だけで、その終了コードがそのままスクリプトの終了コードになる
- [ ] `chmod +x scripts/greet.sh` で実行権限を付ける

### 2. `scripts/greet.test.sh` を足す（REQ-004・REQ-005）

- [ ] `scripts/greet.test.sh` を次の中身で作る

```sh
#!/bin/sh
# Tests for greet.sh. Exits 0 when every case passes, 1 otherwise.

# Resolve greet.sh relative to this file so the test works from any directory.
script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd) || exit 1
greet="$script_dir/greet.sh"

failures=0

# check <description> <expected output> [greet.sh arguments...]
check() {
  description=$1
  expected=$2
  shift 2
  actual=$(sh "$greet" "$@")
  status=$?
  if [ "$status" -ne 0 ]; then
    printf 'FAIL: %s: exit status %s (expected 0)\n' "$description" "$status" >&2
    failures=$((failures + 1))
  elif [ "$actual" != "$expected" ]; then
    printf 'FAIL: %s\n  expected: %s\n  actual:   %s\n' "$description" "$expected" "$actual" >&2
    failures=$((failures + 1))
  else
    printf 'ok: %s\n' "$description"
  fi
}

check 'greets the first argument' 'Hello, Alice!' Alice
check 'greets world without arguments' 'Hello, world!'
check 'ignores the second and later arguments' 'Hello, Alice!' Alice Bob
check 'keeps a name with a space as one argument' 'Hello, Mary Ann!' 'Mary Ann'
check 'prints the name literally' 'Hello, -n!' -n

if [ "$failures" -ne 0 ]; then
  printf '%s case(s) failed\n' "$failures" >&2
  exit 1
fi
```

- `greet.sh` は `sh "$greet"` の形で呼ぶ（要件の Q-002 の仮定どおり）。実行権限は Verification の AC-003 で別に確かめる
- `greet.sh` の場所は `$0` のディレクトリから求める。`CDPATH=` を空にして `cd` が余計な出力をしないようにする（TS-004）
- 引数ありのケース（`Alice` 等）と引数なしのケースの両方を持つ（AC-005）。Example Mapping の残りの例（第 2 引数を使わない、空白を含む名前、`-n`）も同じ `check` で確かめる
- 落ちたケースは期待値と実際の出力（または 0 以外の終了コード）を標準エラー出力へ出し、最後に 1 で終わる（REQ-004・AC-006）
- `local`・`[[ ]]`・配列・`function` キーワード・`==` を使わない。算術展開 `$((...))` と `shift 2` は POSIX の範囲（TS-001）
- 関数の中の変数（`description` 等）は `local` を使えないのでグローバルになるが、テストの中だけで使う名前なので衝突しない
- [ ] `chmod +x scripts/greet.test.sh` で実行権限を付ける

### 3. ファイルモードを確かめて commit する（REQ-003・REQ-005）

- [ ] 2 本を `git add` し、`git ls-files -s scripts/greet.sh scripts/greet.test.sh` で両方のモードが `100755` であることを確かめる。`100644` のままなら `git update-index --chmod=+x <file>` で直す
- [ ] 2 本を 1 つの commit にまとめる（Conventional Commits の `feat`）

## Non-Goals

- `greet.sh` の多言語化、挨拶の文言の切り替え、`--help` 等のオプション
- 第 2 引数以降を使う振る舞い（連結して名前にする等）
- 空文字列の引数を `world` に置き換えること（Q-001 の仮定で `Hello, !` を出す。`greet.test.sh` の必須ケースにも入れない）
- shellcheck・checkbashisms 等の新しい道具の導入
- テストを CI・lefthook・Git のフックへ組み込むこと
- bash・zsh 等、POSIX sh 以外のシェルでの動作確認
- `README.md`・`ARCHITECTURE.md` 等、ほかのファイルの変更

## Verification

リポジトリ直下で次を実行し、すべて期待どおりであることを確かめる。

- AC-001（REQ-001）: `[ "$(sh scripts/greet.sh Alice)" = 'Hello, Alice!' ]` が真、`sh scripts/greet.sh Alice | wc -l` が `1`、`sh scripts/greet.sh Alice; echo $?` の終了コードが `0`
- AC-002（REQ-002）: `[ "$(sh scripts/greet.sh)" = 'Hello, world!' ]` が真、`sh scripts/greet.sh | wc -l` が `1`、終了コードが `0`
- AC-003（REQ-003）: `head -n 1 scripts/greet.sh` が `#!/bin/sh`、`git ls-files -s scripts/greet.sh` のモードが `100755`、`dash -n scripts/greet.sh` が 0 で終わる。AC-001・AC-002 のコマンドの `sh` を `dash` に替えても同じ結果になる
- AC-004（REQ-004）: `sh scripts/greet.test.sh; echo $?` が `0`。`repo=$(pwd) && cd /tmp && sh "$repo/scripts/greet.test.sh"; echo $?` も `0`
- AC-005（REQ-004）: `scripts/greet.test.sh` に、引数ありのケース（`check ... Alice`）と引数なしのケース（`check 'greets world without arguments' 'Hello, world!'`）の両方がある
- AC-006（REQ-004）: `greet.sh` を一時的に壊して落ちることを確かめ、元に戻す

```sh
cp scripts/greet.sh /tmp/greet.sh.orig
sed 's/Hello, /Hi, /' /tmp/greet.sh.orig > scripts/greet.sh
sh scripts/greet.test.sh; echo "exit=$?"   # expect exit=1 and expected/actual lines on stderr
cp /tmp/greet.sh.orig scripts/greet.sh
git diff --exit-code -- scripts/greet.sh   # expect no diff (content and mode restored)
```

- AC-007（REQ-005）: `head -n 1 scripts/greet.test.sh` が `#!/bin/sh`、`git ls-files -s scripts/greet.test.sh` のモードが `100755`、`dash -n scripts/greet.test.sh` が 0 で終わり、`dash scripts/greet.test.sh; echo $?` が `0`

AC-006 の `cp` は既存ファイルへの上書きなので、`scripts/greet.sh` のモード `100755` は変わらない。最後の `git diff --exit-code` で中身とモードが戻ったことを確かめる。

## Decision Log

- 2026-12-31: 空文字列の引数は「引数あり」として扱い `Hello, !` を出す。判定を `$#` で行う。要件の Q-001 の仮定に合わせた
- 2026-12-31: `greet.test.sh` は `greet.sh` を `sh` 経由で呼ぶ。受け入れ条件が `sh scripts/greet.sh` の形で書かれているため（要件の Q-002）。実行権限は AC-003 で別に確かめる
- 2026-12-31: `greet.test.sh` は終了コードも確かめ、0 以外なら落ちたケースとして数える。REQ-001・REQ-002 が終了コード 0 を求めているため
- 2026-12-31: `greet.test.sh` では Example Mapping の例のうち、空文字列以外を全部ケースにした。要件の例を自動で確かめられるようにするため。行数（改行 1 つ）はコマンド置換が末尾の改行を落とすのでテストでは確かめず、Verification の `wc -l` で確かめる
- 2026-12-31: 作業は 2 本のスクリプトだけなので 1 つの commit にまとめる

## Coverage

| ID | Status |
| --- | --- |
| REQ-001 | covered |
| REQ-002 | covered |
| REQ-003 | covered |
| REQ-004 | covered |
| REQ-005 | covered |
