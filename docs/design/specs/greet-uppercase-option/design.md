# 設計: greet-uppercase-option

- 対象: rig `gct`、bead `gct-uol`「Add -u upper-case option to scripts/greet.sh」
- ワークフローの根: `gct-c1g`（superpowers-build）
- 基のブランチ: `feat/add-greet-script`（`scripts/greet.sh` と `scripts/greet.test.sh` を足すブランチ。この作業はその上に積む）
- 承認の方式: autonomous
- 試行: 1 回目

## Brainstorming checklist

| 項目 | 状態 | 記録 |
| --- | --- | --- |
| 1. project context inspected | 済み | 下の「プロジェクトの文脈」に記す |
| 2. visual companion | 不要 | 見た目に関わる問いがない（標準出力へ 1 行を出すスクリプトにオプションを足すだけ）ため、Visual Companion は申し出ない |
| 3. clarifying questions | 人への問いなし | 依頼と文脈で決まる。依頼の文に書かれていない細部（`-u` を認める位置、`-u` 以外の `-` で始まる引数、大文字にする範囲）は、依頼の「`-u` なしの振る舞いを変えない」という条件から決まる。根拠は下の「決めたこと」に記す |
| 4. approaches | 済み | 下の「進め方の案」に 3 案と推す案を記す |
| 5. design sections | 済み | 下の「設計」に記す |

## Requested outcome

- `scripts/greet.sh` に `-u` オプションを足す。`-u` を付けると挨拶を大文字で出す。名前の引数がある場合とない場合の両方で効く
  - `greet.sh -u Alice` → `HELLO, ALICE!`
  - `greet.sh -u` → `HELLO, WORLD!`
- `scripts/greet.test.sh` に `-u` の場合（名前あり・名前なし）を足す
- 2 つのファイルとも POSIX sh のまま保ち、bashism を使わない
- `-u` を付けないときの振る舞いを変えない

## プロジェクトの文脈

- `feat/add-greet-script` の `scripts/greet.sh` は、`$#` が 1 以上なら `name=$1`、0 なら `name=world` とし、`printf 'Hello, %s!\n' "$name"` で出す。2 つ目以降の引数は無視する。空文字の第 1 引数も名前として扱い、`Hello, !` を出す。オプションの解釈はしないので、`greet.sh -x` は `Hello, -x!`、`greet.sh --` は `Hello, --!` を出す
- `scripts/greet.test.sh` は `check <name> <expected> <actual>` で `ok`・`FAIL` の行を出し、失敗があれば 1 で終わる。いまは「名前あり」「引数なし」の 2 件を確かめる
- その設計は `docs/design/specs/greet-script/design.md` にある（`$#` で引数の有無を見る、`echo` でなく `printf` を使う、等）。今回もその判断に沿う
- `/bin/sh` は dash（Debian 12 の開発環境）。`shellcheck`・`checkbashisms` は環境に入っていない
- `tr` は coreutils に入っており、POSIX の文字クラス `[:lower:]`・`[:upper:]` を扱える
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）
- 別のテストの実行で作られたリモートのブランチ `feat/add-greet-upper-option` があるが、履歴が `feat/add-greet-script` と別で、今回の基ではない。参考にしない

## Constraints

- POSIX sh だけで書く。`[[ ]]`、配列、`local`、`$'...'`、`function` キーワード、`echo -e`、`${var^^}` 等の bashism を使わない
- 環境に明示的に入れてある道具（`sh`、coreutils の `tr` 等）だけを使う
- `-u` を付けないときの出力と終了コードを、どの引数の並びでも変えない
- コメントは英語で書く

## Non-goals

- `-u` 以外のオプション（`--help`、`--upper` 等の長い名前、`-l` 等）
- 不明なオプションをエラーにすること（`-u` なしの振る舞いを変えてしまうため、しない）
- `-u` を第 2 引数以降の位置で認めること
- ASCII 以外の文字（例: `é`）を大文字にすることの保証。`tr` のロケールの扱いに任せる
- CI やフックにテストを組み込むこと

## 進め方の案

### 案 A: 第 1 引数がちょうど `-u` のときだけ認めて `shift` する（推す）

```sh
upper=0
if [ "$#" -ge 1 ] && [ "$1" = -u ]; then
  upper=1
  shift
fi
```

- 良い点: `-u` なしの振る舞いを、どの引数の並びでもそのまま残す。変わるのは第 1 引数が `-u` の場合だけで、これは依頼が求める変化そのもの
- 良い点: 既存の「2 つ目以降の引数は無視する」とも合う（`greet.sh Alice -u` は前と同じく `Hello, Alice!`）
- 悪い点: `getopts` の慣習（`--` で終わりを示す、`-ux` のようなまとめ書き）を扱わない。今回はオプションが 1 つだけなので困らない

### 案 B: `getopts u` で解釈する

- 良い点: POSIX の標準の道具で、オプションを足していくときに広げやすい
- 悪い点: `-u` なしの振る舞いが変わる。`greet.sh -x` は `Hello, -x!` でなく、`getopts` のエラーになる。`greet.sh --` は `Hello, --!` でなく `Hello, world!` になる。依頼の「`-u` なしの振る舞いを変えない」に反する

### 案 C: 引数のどこにあっても `-u` を認める（全引数を走査して取り除く）

- 良い点: `greet.sh Alice -u` のような書き方も受け付ける
- 悪い点: `greet.sh Alice -u` はいま `Hello, Alice!` を出しており、その振る舞いが変わる。名前として `-u` を出したい場合（`greet.sh -u -u`）の扱いも複雑になる

推す案: 案 A。依頼の 2 つの条件（`-u` で大文字にする、`-u` なしは変えない）を最も小さな変化で満たす。

## 設計

### `scripts/greet.sh`

- 先頭の英語のコメントの使い方を `Usage: greet.sh [-u] [name]` に改め、`-u` の説明（挨拶全体を大文字で出す、第 1 引数のときだけオプションとして扱う）を足す
- 案 A のとおり、第 1 引数がちょうど `-u` なら `upper=1` とし、`shift` する。それ以外は何もしない
- そのあとの名前の決め方（`$#` が 1 以上なら `name=$1`、0 なら `name=world`）は今のまま。`shift` のあとの `$#` で見るので、`greet.sh -u` は `world`、`greet.sh -u Alice` は `Alice` になる
- 出力:
  - `upper=0`: 今と同じ `printf 'Hello, %s!\n' "$name"`
  - `upper=1`: 同じ `printf` の出力を `tr '[:lower:]' '[:upper:]'` に通す。名前だけでなく挨拶の行全体（`HELLO`）を大文字にする
- 大文字にする道具は `tr` を使う。`${name^^}` は bashism、`awk 'toupper'` は `tr` で足りる所に重い
- 空文字の名前は今と同じく名前として扱う（`greet.sh -u ''` → `HELLO, !`）
- 名前の 2 回目の `-u` はオプションでなく名前になる（`greet.sh -u -u` → `HELLO, -U!`）
- 終了コードは 0（`upper=1` のときは `tr` の終了コード。通常 0）

### `scripts/greet.test.sh`

- 既存の 2 件はそのまま残す（`-u` なしの振る舞いが変わらないことの確かめを兼ねる）
- 次の 2 件を足す:
  - `-u Alice` を渡すと `HELLO, ALICE!` を出す
  - `-u` だけを渡すと `HELLO, WORLD!` を出す
- 足し方は既存と同じ `check '<name>' '<expected>' "$(sh "$dir/greet.sh" ...)"` の形

### 確かめ方（実装の段）

- テストを先に足し、今の `greet.sh` で `-u` の 2 件が `FAIL` になる（`Hello, -u!` 等が出る）のを見てから `greet.sh` を変える（TDD）
- `sh scripts/greet.test.sh`（`/bin/sh` は dash）で 4 件とも `ok` になり、終了コードが 0 になること
- `dash scripts/greet.test.sh` でも同じ結果になること
- `-u` なしの振る舞いが変わらないことを、テストの 2 件に加えて手で確かめる: `greet.sh -x` → `Hello, -x!`、`greet.sh --` → `Hello, --!`、`greet.sh Alice -u` → `Hello, Alice!`、`greet.sh ''` → `Hello, !`
- 2 つのファイルに bashism がないことを、上の Constraints の一覧に照らして読んで確かめる

## Acceptance criteria

- `scripts/greet.sh -u Alice` が `HELLO, ALICE!` を出し、0 で終わる
- `scripts/greet.sh -u`（名前なし）が `HELLO, WORLD!` を出し、0 で終わる
- `-u` を第 1 引数に付けないときは、どの引数の並びでも出力と終了コードが `feat/add-greet-script` の `greet.sh` と同じ（`greet.sh Alice` → `Hello, Alice!`、`greet.sh` → `Hello, world!`、`greet.sh -x` → `Hello, -x!`、`greet.sh Alice -u` → `Hello, Alice!`）
- `sh scripts/greet.test.sh` が既存の 2 件と `-u` の 2 件、合わせて 4 件の `ok` を出し、0 で終わる。`greet.sh` の出力が違えば `FAIL` を出し、0 以外で終わる
- 2 つのファイルとも `#!/bin/sh` で始まり、bashism を含まず、dash で動く
- `greet.sh` の先頭のコメントが `-u` を説明している。コメントは英語で書かれている

## Unresolved questions

- なし。人の答えが要る問いはない

## Approval status

- 状態: 承認（autonomous、bead `gct-4q9`、試行 1 回目）
- 承認の記録: `docs/design/specs/greet-uppercase-option/design-approval.md`
- autonomous で承認した根拠: 依頼（bead `gct-uol`）が、オプションの名前（`-u`）・効果（挨拶を大文字で出す）・効く場合（名前あり・名前なし）・テストに足す場合・POSIX sh という条件・「`-u` なしの振る舞いを変えない」という条件をすべて決めている。依頼に書かれていない細部（`-u` を認める位置、`getopts` を使うかどうか、大文字にする範囲と道具）は、「`-u` なしの振る舞いを変えない」という条件と POSIX での移植性から決まり、人の好みに委ねる余地がない
