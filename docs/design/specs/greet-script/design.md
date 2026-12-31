# 設計: greet-script

- 対象: rig `gct`、bead `gct-m5s`「Add scripts/greet.sh greeting script with POSIX sh test」
- ワークフローの根: `gct-1bk`（superpowers-build）
- 承認の方式: autonomous
- 試行: 1 回目（承認済み）

## Brainstorming checklist

| 項目 | 状態 | 記録 |
| --- | --- | --- |
| 1. project context inspected | 済み | 下の「プロジェクトの文脈」に記す |
| 2. visual companion | 不要 | 見た目に関わる問いがない（標準出力の 1 行を出すだけのスクリプト）ため、Visual Companion は申し出ない |
| 3. clarifying questions | 人への問いなし | 依頼と文脈で決まる。依頼の文に書かれていない細部（空文字の引数、余分な引数）は、依頼の文の字義どおりの読みで決め、下の「決めたこと」に根拠を記す |
| 4. approaches | 済み | 下の「進め方の案」に 3 案と推す案を記す |
| 5. design sections | 済み | 下の「設計」に記す |

## Requested outcome

- POSIX sh のスクリプト `scripts/greet.sh` を足す。第 1 引数があれば `Hello, <name>!` を、引数がなければ `Hello, world!` を標準出力へ出す
- POSIX sh のテスト `scripts/greet.test.sh` を足す。上の 2 つの場合（引数あり・引数なし）を確かめる
- 2 つのファイルとも POSIX sh で書き、bash 固有の書き方（bashism）を使わない

## プロジェクトの文脈

- リポジトリには `scripts/` がまだない。2 つのファイルとも新しく作る
- 開発環境の基になるイメージは `mcr.microsoft.com/devcontainers/javascript-node:1-22-bookworm`（Debian 12）。`/bin/sh` は `dash` で、POSIX sh として動かして確かめられる
- `shellcheck`・`checkbashisms` は環境に入っていない（`shellcheck` は VS Code の拡張だけ）。`.claude/rules/shared/scripts-authoring.md` に従い、入っていない道具を前提にしない
- `.claude/rules/shared/scripts-authoring.md` は「基本は bash」と定めるが、その `paths` は `.claude/` と lefthook の下に限られ、`scripts/` には当たらない。今回は依頼が POSIX sh を求めるので、それに従う
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）
- 既存のシェルのテスト（`.claude/skills/plan-completion/scripts/tests/`）は、`ok`・`FAIL` の行を出し、失敗があれば 0 以外で終わる形。今回のテストもこの形に合わせる
- CI（`.github/workflows/ci.yml`）は Markdown の lint だけを走らせる。lefthook はない

## Constraints

- POSIX sh だけで書く。`[[ ]]`、配列、`local`、`$'...'`、`function` キーワード、`echo -e` 等の bashism を使わない
- 環境に明示的に入れてある道具（`sh`、coreutils 等）だけを使う
- コメントは英語で書く

## Non-goals

- CI やフックにテストを組み込むこと（依頼の範囲外。必要かどうかは mayor へ提案として送る）
- 2 つ目以降の引数・オプション（`--help` 等）・挨拶の文言の切り替え
- 空文字の引数や余分な引数の場合のテスト（依頼が求めるのは 2 つの場合だけ）

## 進め方の案

### 案 A: `$#` で引数の有無を見る（推す）

```sh
if [ "$#" -ge 1 ]; then
  name=$1
else
  name=world
fi
printf 'Hello, %s!\n' "$name"
```

- 良い点: 依頼の「引数がないとき」を字義どおりに表す。空文字の引数も「引数あり」として扱い、`Hello, !` を出す
- 悪い点: 案 B より 4 行ほど長い

### 案 B: `${1:-world}` を使う

- 良い点: 1 行で済む
- 悪い点: 空文字の引数を「引数なし」と同じに扱う。依頼の文にない振る舞いを足すことになる

### 案 C: `echo "Hello, ${1-world}!"` を使う

- 良い点: 短い
- 悪い点: POSIX では `echo` の振る舞いが引数の中身（`-n` やバックスラッシュ）で変わりうる。名前をそのまま出す保証がない

推す案: 案 A。依頼の文をそのまま写し、出力は `printf` で名前の中身に左右されない。

## 設計

### `scripts/greet.sh`

- 1 行目は `#!/bin/sh`。実行の権限（`chmod +x`）を付ける
- 先頭に英語のコメントで使い方と出力を書く
- `$#` が 1 以上なら `name=$1`、0 なら `name=world`
- `printf 'Hello, %s!\n' "$name"` で標準出力へ 1 行出す
- 2 つ目以降の引数は無視する
- 終了コードは 0

### `scripts/greet.test.sh`

- 1 行目は `#!/bin/sh`。実行の権限を付ける
- 自分の置き場所を `CDPATH= cd -- "$(dirname -- "$0")" && pwd` で求め、同じディレクトリの `greet.sh` を `sh "$dir/greet.sh"` で動かす。どこから走らせても、実行の権限の有無にかかわらず動く
- 確かめの関数 `check <name> <expected> <actual>` を持つ。合えば `ok   <name>`、違えば `FAIL <name>` と期待値・実際の値を出し、失敗の数を数える
- 確かめる場合:
  - 引数 `Alice` を渡すと `Hello, Alice!` を出す
  - 引数なしで `Hello, world!` を出す
- 失敗が 1 つでもあれば 1 で、なければ 0 で終わる
- 走らせ方: `sh scripts/greet.test.sh`

### 確かめ方（実装の段）

- テストを先に書き、`greet.sh` がない状態で失敗することを見てから `greet.sh` を書く（TDD）
- `sh scripts/greet.test.sh`（`/bin/sh` は dash）で 2 件とも `ok` になり、終了コードが 0 になること
- `dash scripts/greet.test.sh` でも同じ結果になること
- 2 つのファイルに bashism がないことを、上の Constraints の一覧に照らして読んで確かめる

## Acceptance criteria

- `scripts/greet.sh Alice` が `Hello, Alice!` を出し、0 で終わる
- `scripts/greet.sh`（引数なし）が `Hello, world!` を出し、0 で終わる
- `sh scripts/greet.test.sh` が 2 件の `ok` を出し、0 で終わる。`greet.sh` の出力が違えば `FAIL` を出し、0 以外で終わる
- 2 つのファイルとも `#!/bin/sh` で始まり、bashism を含まず、dash で動く
- コメントは英語で書かれている

## Unresolved questions

- なし。人の答えが要る問いはない

## Approval status

- 状態: 承認済み（autonomous、承認の段 bead `gct-fqm`、試行 1 回目）
- 根拠: 依頼（bead `gct-m5s`）が、ファイルの道・出力の文言・2 つの場合・POSIX sh という条件をすべて決めている。依頼に書かれていない細部（空文字の引数、余分な引数、`echo` と `printf` の別）は、依頼の字義どおりの読みと POSIX での移植性で決まり、人の好みに委ねる余地がない
