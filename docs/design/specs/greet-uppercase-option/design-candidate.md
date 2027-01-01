# greet-uppercase-option の設計の候補

## Requested Outcome

`gct-1pw` の依頼に従い、次の 2 つを変える。土台は `scripts/greet.sh` と `scripts/greet.test.sh` を足した仕事（ブランチ `feat/greet-script`）。

- `scripts/greet.sh`: `-u` のオプションを足す。`-u` を付けたときは挨拶の 1 行を大文字で出す
- `scripts/greet.test.sh`: `-u` の場合を足す

## Brainstorming Checklist

- [x] project context inspected: `feat/greet-script` の `scripts/greet.sh` は、引数が 0 個なら `world`、そうでなければ 1 つ目の引数を名前として `printf 'Hello, %s!\n'` で 1 行を出し、2 つ目以降の引数は無視する。オプションは 1 つも無く、`-n` のような `-` で始まる引数も名前として扱う（`Hello, -n!`）。`scripts/greet.test.sh` は `check <場合の名前> <期待の行> [引数...]` の関数で `greet.sh` を `sh` で走らせ、出力（末尾の改行を含む）と終了コード 0 を比べる。場合は `Alice` と引数なしの 2 つ。`/bin/sh` は `dash`。CI は markdownlint だけを走らせ、まとめ役のジョブ `checks` は無い。コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）
- [x] visual companion: 見た目を問う問いは無いので、申し出ない
- [x] clarifying questions: 人に問う問いは無い。依頼の文と今のスクリプトの振る舞いで結果が決まる（下の Approval Status を参照）。依頼の文だけでは決まらない点は、Decisions で決めて書いた
- [x] approaches: 3 つの案と推す案を Approaches に書いた
- [x] design sections: Design に、仕事の大きさに合わせて短く書いた

## Constraints

- 2 つのファイルは POSIX sh のまま保ち、bash の機能（`[[ ]]`・配列・`local` 等）を使わない。`dash` で走る
- このプロジェクトの環境で明示的に入れてある道具だけを使う。`sh` と、ベースイメージ（`mcr.microsoft.com/devcontainers/javascript-node:1-22-bookworm`）にある POSIX の標準のコマンド（`printf`・`tr`・`dirname`）だけにする
- `-u` を付けないときの今の振る舞いは変えない（`Hello, <name>!`・`Hello, world!`・`-` で始まる名前・空の文字列・2 つ目以降の引数の無視）
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）

## Non-goals

- `-u` の外のオプション（`--help`・`--upper` の長い形・`--` での区切り等）を足す事
- 知らないオプションを誤りとして扱う事（使い方の表示・0 でない終了コード）
- ASCII の外の文字（`é` 等）を確実に大文字にする事。`tr` とロケールに任せる
- `scripts/greet.test.sh` を CI や lefthook へ入れる事。今の CI にまとめ役のジョブ `checks` が無く、その用意はこの依頼の範囲の外にある（土台の仕事の要件の REQ-006 と同じ扱い）
- テストの枠組み（bats・shunit2 等）を入れる事

## Approaches

### A. 1 つ目の引数がちょうど `-u` のときだけオプションとして受ける（推す）

`greet.sh` は、1 つ目の引数が `-u` なら大文字の印を立てて `shift` し、残りの引数で今までどおり名前を決める。`-u` の外の引数の扱いは何も変えない。

- 良い点: `-u` を付けないときの振る舞いが今と全く同じで、`-n` 等の `-` で始まる名前も今までどおり挨拶する。足すのは数行で、誤りの道が増えない
- 悪い点: 名前がちょうど `-u` の人へは挨拶できない（`-u` のオプションとして受ける）。オプションを増やすと手で書く分岐が増える

### B. `getopts` でオプションを読む

- 良い点: POSIX の決まった読み方で、`-u` の外のオプションを後で足しやすい。`--` で区切れば `-u` という名前も渡せる
- 悪い点: `-n` のような `-` で始まる 1 つ目の引数が、名前でなく知らないオプションになり、今の振る舞い（`Hello, -n!`）が変わる。知らないオプションの誤りの道（メッセージ・終了コード）を新たに決める事になり、依頼が求めていない振る舞いが増える

### C. どの位置の `-u` も受ける

- 良い点: `greet.sh Alice -u` でも大文字になる
- 悪い点: 「2 つ目以降の引数は無視する」という今の振る舞いが変わる。`-u` を名前の後ろに書いたときと前に書いたときの意味を両方決める事になり、分岐が増える

A を推す。依頼の「`-u` のオプションを足す」を、今の振る舞いを変えず、足すものが一番少ない形で満たす。B の良い点（オプションの追加のしやすさ）は、今は要らない（YAGNI）。

## Design

### `scripts/greet.sh`

- 1 つ目の引数がちょうど `-u` なら、大文字の印を立て、その引数を `shift` で除く
- 残りの引数で、今までどおり名前を決める。残りが 0 個なら `world`、そうでなければ残りの 1 つ目を名前にし、2 つ目以降は無視する
- 挨拶の 1 行は今までどおり `printf 'Hello, %s!\n' "$name"` で作る
- 大文字の印が立っていれば、その 1 行を `tr '[:lower:]' '[:upper:]'` に通して出す。名前の部分だけでなく、`Hello` を含む行全体を大文字にする（`HELLO, ALICE!`）
- 印が立っていなければ、今までどおりそのまま出す
- どちらの場合も終了コード 0 で終わる
- 先頭のコメントを、`-u` の振る舞いを含むように英語で書き直す

振る舞いの例:

| 走らせ方 | 出力 |
| --- | --- |
| `sh scripts/greet.sh -u Alice` | `HELLO, ALICE!` |
| `sh scripts/greet.sh -u` | `HELLO, WORLD!` |
| `sh scripts/greet.sh Alice` | `Hello, Alice!`（今と同じ） |
| `sh scripts/greet.sh` | `Hello, world!`（今と同じ） |
| `sh scripts/greet.sh Alice -u` | `Hello, Alice!`（2 つ目の引数は無視。今と同じ） |
| `sh scripts/greet.sh -n` | `Hello, -n!`（今と同じ） |
| `sh scripts/greet.sh -u -u` | `HELLO, -U!`（`-u` は 1 つ目の引数だけで受ける） |
| `sh scripts/greet.sh -u ''` | `HELLO, !` |

### `scripts/greet.test.sh`

- 今の `check` の関数と 2 つの場合は変えない
- 次の 2 つの場合を足す
  - `-u Alice` の出力が `HELLO, ALICE!` と改行だけで、終了コードが 0
  - `-u` だけの出力が `HELLO, WORLD!` と改行だけで、終了コードが 0
- 先頭のコメントを、`-u` の場合も確かめる事を含むように英語で書き直す
- すべて通れば 0、1 つでも落ちれば 1 で終わる振る舞いは今のまま

### Error Handling

- `greet.sh` には、今までどおり失敗の道が無い。`-u` の有無によらず 1 行を出して 0 で終わる
- 大文字にするときの終了コードはパイプの最後の `tr` のものになる。`printf` と `tr` は失敗しない前提で、これを受け入れる
- `greet.test.sh` は今までどおり、`greet.sh` が見つからない・走らない・出力が違うときに、その場合を `not ok` として数え、1 で終わる

## Decisions

- 「大文字で出す」は、名前だけでなく挨拶の 1 行全体を大文字にする事とする（`HELLO, ALICE!`）。依頼は「the greeting in upper case」と挨拶全体を指している
- `-u` は 1 つ目の引数がちょうど `-u` のときだけオプションとして受ける（Approaches の A）。`-u` を付けないときの振る舞いを今のまま保つため
- `-u` の後ろに名前が無いときは、今の「引数なし」と同じく `world` を名前にする（`HELLO, WORLD!`）
- 大文字にするのは `tr '[:lower:]' '[:upper:]'` で行う。`a-z` の範囲の書き方はロケールで意味が変わり得るので、文字の類（`[:lower:]`・`[:upper:]`）を使う。`tr` はベースイメージ（Debian bookworm の coreutils）にある POSIX の標準のコマンド
- テストに足すのは、依頼が求める `-u` の場合の 2 つ（名前あり・名前なし）だけにする。`Alice -u`・`-n`・`-u -u` 等の例は、実装の後に手で確かめる

## Acceptance Criteria

- AC1: `sh scripts/greet.sh -u Alice` が標準出力に `HELLO, ALICE!` と改行だけを出し、終了コード 0 で終わる
- AC2: `sh scripts/greet.sh -u` が標準出力に `HELLO, WORLD!` と改行だけを出し、終了コード 0 で終わる
- AC3: `-u` を付けないときの振る舞いが変わらない。`sh scripts/greet.sh Alice` は `Hello, Alice!`、`sh scripts/greet.sh` は `Hello, world!`、`sh scripts/greet.sh Alice -u` は `Hello, Alice!`、`sh scripts/greet.sh -n` は `Hello, -n!` を出し、どれも終了コード 0 で終わる
- AC4: `scripts/greet.test.sh` が今の 2 つの場合と AC1・AC2 の 2 つの場合を確かめ、すべて通れば 0、1 つでも落ちれば 1 で終わる
- AC5: 2 つのファイルは `#!/bin/sh` で始まり、bash の機能を使わず、実行の権限を保つ。`dash` で走らせても AC1〜AC4 が成り立つ
- AC6: 2 つのファイルのコード中のコメントは英語で書かれている

## Unresolved Questions

- なし

## Approval Status

- 状態: 承認済み（autonomous approval、`gct-881`）。確かめた事: Unresolved Questions は「なし」で人の答えを待つ問いが無い。プレースホルダ（TBD・TODO 等）が無い。Project context の記述は `feat/greet-script` の `scripts/greet.sh`・`scripts/greet.test.sh` と合う。環境の前提（`/bin/sh -> dash`、`tr`・`dirname` がある）が成り立つ。AC1〜AC6 は確かめられる形で書かれている
- autonomous で決める根拠: 依頼（`gct-1pw`）が、変えるファイル・オプションの名前（`-u`）・振る舞い（挨拶を大文字で出す）・テストに場合を足す事を決めている。依頼で決まらない点（大文字にする範囲・`-u` を受ける位置・名前が無いとき・大文字にする道具・テストに足す場合）は、依頼の文と今のスクリプトの振る舞いを保つ事から決め、Decisions に書いた。人の答えが要る問いは無い
