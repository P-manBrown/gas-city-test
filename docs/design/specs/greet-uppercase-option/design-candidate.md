# greet-uppercase-option の設計候補

## Requested Outcome

入力のタスク `gct-d4a` の求め：

- `scripts/greet.sh` に `-u` のオプションを足す。`-u` を付けると挨拶を大文字で出す（名前が無ければ `HELLO, WORLD!`、名前があれば `HELLO, <NAME>!`）
- `scripts/greet.test.sh` に `-u` の場合を足す
- どちらのファイルも素の POSIX sh のまま（bash 固有の書き方を使わない）

## Brainstorming Checklist

| # | 項目 | 状態 | 記録 |
| --- | --- | --- | --- |
| 1 | project context inspected | done | 下の「Project Context」 |
| 2 | Visual Companion の要否 | done（不要） | 出力が1行のテキストの CLI で、見て決める問いが無いため申し出ない |
| 3 | clarifying questions（1つずつ） | done（人への問い無し） | 下の「Clarifying Questions」。求めと文脈で決まらない点は、求めの字義と今の振る舞いを変えない事に従って決めた |
| 4 | 2〜3 の案と得失・推奨 | done | 下の「Approaches」 |
| 5 | 推奨の設計を節に分けて示す | done | 下の「Design」 |

## Project Context

- 土台のブランチは `feat/greet-script`。`scripts/greet.sh` と `scripts/greet.test.sh` は先の作業（`gct-5ap`、コミット `37889f7`）で足してあり、その設計は `docs/design/specs/greet-script/design-candidate.md`、要件は `docs/design/specs/greet-script/requirements.md` にある
- 今の `scripts/greet.sh` は `name=${1-world}` と `printf 'Hello, %s!\n' "$name"` の2行。引数が無い時だけ `world` にし、空の引数は空の名前として `Hello, !` を出す。2つ目以降の引数は無視する。`-` で始まる引数も名前としてそのまま出す
- 今の `scripts/greet.test.sh` は自前の `assert_output <説明> <期待> [引数...]` で、`sh "$script_dir/greet.sh" "$@"` の終了コードが 0 で出力が期待と同じかを確かめる。場合は4つ（引数なし・`Alice`・`'Ada Lovelace'`・`''`）。失敗があれば終了コード 1
- 開発環境は Debian bookworm で、`/bin/sh` は dash。`tr` は coreutils（GNU coreutils 9.1、`/usr/bin/tr`）で入っており、POSIX で決まっているコマンド
- CI はシェルのテストを走らせない。`shellcheck` はコマンドとしては入っていない
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）

## Constraints

- 2つのファイルは `#!/bin/sh` のまま、POSIX sh の範囲で書く（`[[ ]]`・配列・`local`・`$'...'`・`echo -e`・`${var^^}` 等を使わない）
- 外のコマンドは POSIX で決まっている物だけを使う。今の `printf`・`dirname`・`cd`・`pwd` に `tr` を足す
- `-u` を付けない時の振る舞い（今の4つの場合を含む）は変えない
- テストは外の枠組みを使わず、`sh scripts/greet.test.sh` だけで走る

## Non-goals

- `-u` 以外のオプション（`-h`・`--help`・小文字にするオプション等）
- `getopts` による一般的なオプションの解釈：`--` での区切り、知らないオプションへのエラーと使い方の表示、`-u` の重ね書き（`-uu`）
- 名前の後ろに置いた `-u`（`greet.sh Alice -u`）を `-u` として扱う事。今の通り2つ目の引数として無視する
- `-u` という名前の人への挨拶（`--` で区切る手段は作らない）
- ASCII 以外の文字の大文字への変換を確かめる事（`tr` とロケールに任せ、AC にしない）
- CI や lefthook へのテストの組み込み

## Clarifying Questions

自律の実行（`brainstorming_approval_mode=autonomous`）のため、人への問いは出していない。求めで決まらない点は次のように決め、理由を残す。

1. `-u` をどこに置いた時に `-u` と見るか
   - 決定：第1引数がちょうど `-u` の時だけ `-u` と見て取り除き、残りの第1引数を名前にする。`greet.sh -u Alice` は `HELLO, ALICE!`、`greet.sh Alice -u` は今の通り `Hello, Alice!`
   - 理由：POSIX のユーティリティの書き方の決まり（オプションはオペランドの前）に合い、求めの例（`-u` と名前）を満たす。名前の後ろの引数は今も無視しており、それを変えると求めに無い振る舞いを作る事になる
2. 大文字にする範囲
   - 決定：名前だけでなく挨拶の行の全体を大文字にする（`HELLO, WORLD!`・`HELLO, <NAME>!`）
   - 理由：求めの例が `HELLO` を含む行の全体を大文字にしている
3. `-u` と空の引数（`greet.sh -u ""`）
   - 決定：`-u` を取り除いた後も今と同じく引数の有無で分け、空の名前で `HELLO, !` を出す
   - 理由：今の空の引数の扱い（`${1-world}`、`docs/design/specs/greet-script/design-candidate.md` の「Clarifying Questions」の1）を `-u` の時にも揃える。`-u` の時だけ別の扱いにする理由が求めに無い
4. `-u` 以外の `-` で始まる第1引数（`greet.sh -x`・`greet.sh --`・`greet.sh -u -u` の2つ目）
   - 決定：今の通り名前として出す（`Hello, -x!`、`greet.sh -u -u` は `HELLO, -U!`）
   - 理由：求めは `-u` を足すだけで、ほかの引数の扱いを変える事を求めていない。エラーにすると今の振る舞いを変える
5. ASCII 以外の文字（例：`é`）
   - 決定：`tr '[:lower:]' '[:upper:]'` に任せる。GNU の `tr` はマルチバイトの文字を変えないため、そのまま出る事がある。AC やテストでは ASCII の文字だけを確かめる
   - 理由：求めの例は ASCII だけで、マルチバイトの扱いを決める手掛かりが無い

人の答えが要る問いは残っていない。

## Approaches

### A. 第1引数を `case`/`[ ]` で見て取り除き、`tr` で大文字にする（推奨）

- `greet.sh` の先頭で、第1引数が `-u` なら印を立てて `shift` する。その後は今の `name=${1-world}` のまま。印があれば `printf` の出力を `tr '[:lower:]' '[:upper:]'` に通す
- 得：`-u` を付けない時の振る舞いが今と同じに保てる。数行で読んで分かる。`tr` は POSIX で決まっており、入っている
- 失：`--` や知らないオプションのエラーは無い（Non-goals の通り、この規模では要らない）

### B. `getopts` でオプションを解釈する

- 得：`--` での区切り・`-uu` のような重ね書き・知らないオプションのエラーが POSIX の決まりの通りに手に入る
- 失：今は名前として出している `-x` や `--` がエラーや区切りに変わり、`-u` を付けない時の振る舞いが変わる。エラーの文言・終了コード・使い方の表示という求めに無い要件を決める事になる

### C. 大文字への変換を `tr` を使わずシェルだけで行う（1文字ずつ `case` で置き換える）

- 得：外のコマンドを足さない
- 失：26文字の対応とループで長くなり、読みにくい。POSIX sh には大文字にする変数の展開が無いため、自前で書く事になる。`tr` は既に POSIX で決まっていて入っているので、避ける理由が弱い

推奨は A。求めの `-u` を最小の変更で足し、`-u` を付けない時の今の振る舞い（要件 `docs/design/specs/greet-script/requirements.md`）を変えない。

## Design

### 1. `scripts/greet.sh`

- 先頭の `#!/bin/sh` と実行の権限（755）はそのまま
- 処理は次の形にする

  ```sh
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

- `"${1-}"` で引数が無い時も比べられるようにする（`set -u` を使っていないので無くても動くが、意図を明かにする）
- `-u` を取り除いた後の `${1-world}` はコロン無しの形のままで、空の引数は空の名前になる
- 大文字にするのは `printf` の出力の行の全体。書式の文字列を大文字の文で別に持たず、1つの書式を `tr` に通す事で、文言が二重にならない
- 先頭のコメント（英語）に `-u` の意味を足す（例：`With -u as the first argument, print the greeting in upper case.`）
- 終了コードは常に 0。標準エラー出力には何も出さない（パイプの終了コードは `tr` の物で、通常は 0）

### 2. `scripts/greet.test.sh`

- 今の `assert_output` と4つの場合はそのまま残す（`-u` を付けない時の振る舞いが変わっていない事の確かめ）
- `-u` の場合を足す：
  5. `-u` → `HELLO, WORLD!`
  6. `-u Alice` → `HELLO, ALICE!`
  7. `-u 'Ada Lovelace'`（空白を含む1つの名前） → `HELLO, ADA LOVELACE!`
  8. `-u ''`（空の名前） → `HELLO, !`
- 求めの2つの例は 5 と 6。7 と 8 は今の場合 3・4 と同じ振る舞いが `-u` の時にも保たれる事を固める
- `assert_output` の形は変えない（期待と引数を渡すだけで足りる）

### 3. 確かめ方

- `sh scripts/greet.test.sh` が終了コード 0 で、8つの場合がすべて `ok` になる（この環境の `sh` は dash）
- `sh scripts/greet.sh -u` が `HELLO, WORLD!`、`sh scripts/greet.sh -u Alice` が `HELLO, ALICE!` を出す
- `sh scripts/greet.sh` と `sh scripts/greet.sh Alice` が今と同じく `Hello, world!`・`Hello, Alice!` を出す

## Acceptance Criteria

- AC1: `scripts/greet.sh -u` は標準出力に `HELLO, WORLD!` と改行を出し、終了コード 0 で終わる
- AC2: `scripts/greet.sh -u Alice` は `HELLO, ALICE!` と改行を出し、終了コード 0 で終わる
- AC3: `-u` の後の空白を含む1つの引数は、そのまま1つの名前として大文字で出す（`HELLO, ADA LOVELACE!`）
- AC4: `-u` の後の空の文字列の引数は空の名前として扱い、`HELLO, !` と改行を出す
- AC5: `-u` を第1引数に置かない時の出力は今と同じ（引数なし `Hello, world!`・`Alice` で `Hello, Alice!`・`'Ada Lovelace'` で `Hello, Ada Lovelace!`・`''` で `Hello, !`）
- AC6: `scripts/greet.test.sh` は今の4つの場合と AC1〜AC4 の場合を確かめ、すべて合えば終了コード 0、1つでも違えば 0 以外で終わる
- AC7: 2つのファイルは `#!/bin/sh` で始まり、dash（`/bin/sh`）で走らせて AC1〜AC6 を満たす。外のコマンドは POSIX で決まっている物（`printf`・`tr`・`dirname`・`cd`・`pwd`）だけを使う
- AC8: コード中のコメントは英語で書く

## Unresolved Questions

無し。

## Approval Status

- 状態：approved（autonomous、iteration 1 の承認の段の判定 `design-approval.md`）
- autonomous の根拠：`brainstorming_approval_mode=autonomous`。求め（`gct-d4a`）が `-u` の意味・出力の例・POSIX sh の制約を決めており、残る点（`-u` の置き場・大文字の範囲・空の引数・ほかの `-` で始まる引数・ASCII 以外の文字）は、求めの字義と `-u` を付けない時の今の振る舞いを変えない事に従って上の通り決めた。人の答えが要る問いは無い

## Revision History

- iteration 1：初めの候補
