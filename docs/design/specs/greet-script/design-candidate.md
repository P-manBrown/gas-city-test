# greet-script の設計の候補

## Requested Outcome

`gct-act` の依頼に従い、次の 2 つを足す。

- `scripts/greet.sh`: POSIX sh のスクリプト。1 つ目の引数を名前として `Hello, <name>!` を出す。引数なしで走らせたときは `Hello, world!` を出す
- `scripts/greet.test.sh`: POSIX sh のテスト。上の 2 つの場合（引数あり・引数なし）を確かめる

## Brainstorming Checklist

- [x] project context inspected: リポジトリには `scripts/` がまだ無い。CI（`.github/workflows/ci.yml`）は markdownlint だけを走らせる。dev container のベースイメージ（`mcr.microsoft.com/devcontainers/javascript-node:1-22-bookworm`）に POSIX sh（`/bin/sh`）がある。既存のシェルのテスト（`.claude/skills/plan-completion/scripts/tests/`）は bash で書かれた共通ファイルで、このリポジトリでは直さない
- [x] visual companion: 見た目を問う問いは無いので、申し出ない
- [x] clarifying questions: 人に問う問いは無い。依頼の文とリポジトリの状態で結果が決まる（下の Approval Status を参照）。依頼の文だけでは決まらない点は、Decisions で決めて書いた
- [x] approaches: 3 つの案と推す案を Approaches に書いた
- [x] design sections: Design に、仕事の大きさに合わせて短く書いた

## Constraints

- 2 つのファイルは POSIX sh で書き、bash の機能（`[[ ]]`・配列・`local` 等）を使わない。先頭は `#!/bin/sh`
- このプロジェクトの環境で明示的に入れてある道具だけを使う。`sh` と、POSIX が定める標準のコマンド（`printf`・`dirname` 等）だけにする
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）
- 共通ファイル（`.claude/rules/shared/shared-files.md` の `paths` に当たるもの）は直さない

## Non-goals

- CI や lefthook へ `scripts/greet.test.sh` を入れる事。`.claude/rules/shared/lefthook-ci-placement.md` はテストを CI の必須のチェックに入れると定めるが、今の CI にはまとめ役のジョブ `checks` が無く、その用意はこの依頼の範囲の外にある。mayor へ別の仕事として提案する
- 2 つ目以降の引数を使う事、オプション（`--help` 等）、挨拶の言葉を変える事
- テストの枠組み（bats・shunit2 等）を入れる事

## Approaches

### A. 素の sh のスクリプトと、それだけで完結する sh のテスト（推す）

`greet.sh` は `printf` で 1 行を出すだけにする。`greet.test.sh` は `greet.sh` を `sh` で走らせて出力を期待値と比べ、食い違えば 0 でない終了コードで終わる。

- 良い点: 依頼の「POSIX sh」をそのまま満たす。新しい道具が要らない。どちらのファイルも数行で読める
- 悪い点: テストの報告の形は自前で書く（数行で済む）

### B. テストの枠組み（bats・shunit2）を使う

- 良い点: テストの報告の形が揃う
- 悪い点: どちらもこの環境に入っていない。入っている道具だけを使う決まりに反し、依頼の「POSIX sh の test」とも食い違う

### C. 既存の `.claude/skills/plan-completion/scripts/tests/helpers.sh` を使う

- 良い点: リポジトリの中のテストの書き方と揃う
- 悪い点: bash で書かれていて POSIX sh でない。共通ファイルなので、このリポジトリの都合で直せない。skill の中のものに `scripts/` が頼ると、境目がまたがる

A を推す。依頼と決まりの両方を、足すものが一番少ない形で満たす。

## Design

### `scripts/greet.sh`

- 引数が 1 つ以上あれば、1 つ目の引数を名前にする。引数が無ければ名前を `world` にする
- `printf 'Hello, %s!\n' "$name"` で標準出力へ 1 行を出し、終了コード 0 で終わる
- `echo` でなく `printf` を使う。名前が `-n` で始まる・バックスラッシュを含む等のときに、`echo` は実装ごとに出力が変わるため
- 実行の権限を付ける

### `scripts/greet.test.sh`

- 自分のファイルの場所から `greet.sh` を探す（`dirname -- "$0"`）。どのディレクトリから走らせても同じ結果になる
- 2 つの場合を確かめる
  - `sh greet.sh Alice` の出力が `Hello, Alice!` と一致する
  - `sh greet.sh` の出力が `Hello, world!` と一致する
- 各場合について、`greet.sh` の終了コードが 0 である事も確かめる
- 場合ごとに `ok`/`not ok` とその場合の名前を出す。食い違ったときは期待値と実際の出力を標準エラー出力へ出す
- すべて通れば終了コード 0、1 つでも落ちれば 1 で終わる
- 実行の権限を付ける。`sh scripts/greet.test.sh` でも `./scripts/greet.test.sh` でも走る

### Error Handling

- `greet.sh` には失敗の道が無い（引数の数によらず 1 行を出して 0 で終わる）
- `greet.test.sh` は `greet.sh` が見つからない・走らないときも、その場合を `not ok` として数え、1 で終わる

## Decisions

- 「引数なし」は引数の数が 0 の時だけとする（`$# -eq 0`）。空の文字列を 1 つ目の引数に渡した時は、依頼の文の「1 つ目の引数を名前に」をそのまま当てて `Hello, !` を出す。依頼が求めるテストの 2 つの場合には入らないので、テストには足さない
- 2 つ目以降の引数は無視する。依頼は 1 つ目の引数だけを名前にすると言っている
- テストは `greet.sh` を `sh` で走らせる。実行の権限の有無に結果が左右されないようにするため

## Acceptance Criteria

- AC1: `sh scripts/greet.sh Alice` が標準出力に `Hello, Alice!` と改行だけを出し、終了コード 0 で終わる
- AC2: `sh scripts/greet.sh` が標準出力に `Hello, world!` と改行だけを出し、終了コード 0 で終わる
- AC3: `scripts/greet.test.sh` が AC1 と AC2 の 2 つの場合を確かめ、どちらも通れば 0、どちらかが落ちれば 0 でない終了コードで終わる
- AC4: 2 つのファイルは `#!/bin/sh` で始まり、bash の機能を使わない。`dash` で走らせても AC1〜AC3 が成り立つ
- AC5: 2 つのファイルのコメントは英語で書かれている

## Unresolved Questions

- なし

## Approval Status

- 状態: approved（autonomous。2027-01-01、承認の段 `gct-eta`）
- 根拠: 依頼（`gct-act`）が、ファイルの道・言語（POSIX sh）・出力の文・テストする 2 つの場合を決めている。依頼で決まらない点（空の文字列の引数・2 つ目以降の引数・`printf` の使用）は、依頼の文をそのまま当てて Decisions に書いた。人の答えが要る問いは無い
