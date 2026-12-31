# greet-script 設計候補

- 対象: `gct-5e9`（Add scripts/greet.sh greeting script with POSIX sh test）
- 試行: 1回目（iteration 1）
- 承認の方式: autonomous（`brainstorming_approval_mode`）

## Checklist

| 項目 | 状態 | メモ |
| --- | --- | --- |
| project context inspected | 済 | 下の「Project Context」に記録 |
| visual companion | 不要 | 画面・図の問いが無いCLIスクリプトのため、申し出をしない |
| clarifying questions | 人への問い無し | 依頼文と文脈で結果が決まる。細部の決め事は「Decisions」に記録 |
| approaches with tradeoffs | 済 | 3案を比べ、案Aを推す |
| design presented in sections | 済 | 「Design」の各節 |

## Requested Outcome

- `scripts/greet.sh`を足す。第1引数があれば`Hello, <name>!`を、引数が無ければ`Hello, world!`を標準出力に1行で出す
- `scripts/greet.test.sh`を足す。上の2つの場合を確かめる
- 2つのファイルはどちらもPOSIX sh で書き、bash固有の書き方を使わない

## Project Context

- リポジトリは Gas City の PR の流れを試すための試し用のもの。中身は文書（`docs/`・`e2e/`）だけで、`scripts/`は無い
- CI（`.github/workflows/ci.yml`）は markdownlint だけを走らせる。まとめ役のジョブ`checks`は無い
- `lefthook.yml`は無い
- 開発環境は`mcr.microsoft.com/devcontainers/javascript-node:1-22-bookworm`（Debian bookworm）。`/bin/sh`は dash。`shellcheck`は入っていない（VS Code 拡張だけ）
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）
- `docs/`の下の Markdown は CI の markdownlint の対象

## Constraints

- POSIX sh だけで書く。`[[ ]]`・配列・`local`・`function`・`echo -e`・`$'...'`等は使わない
- 外のコマンドに頼らない。使うのは sh の組み込み（`printf`・`[`・`$(...)`・`set`）と`dirname`（POSIX のコマンド）だけ
- コメントは英語
- 試しのリポジトリなので、新しい道具・設定を足さない

## Non-goals

- 2つ目以降の引数を扱うこと（無視する）
- オプション（`-h`等）・多言語・名前の検証
- テストの枠組み（bats・shunit2等）を入れること
- CI・lefthook にテストをつなぐこと（下の「Out-of-scope Follow-up」を参照）
- `shellcheck`・`checkbashisms`を入れること

## Approaches

### 案A: 素の sh のテストスクリプト（推す）

`greet.test.sh`が`greet.sh`を`sh`で呼び、出力を期待値と比べる。小さな比べる関数を1つ持ち、どれかが落ちたら0以外で終わる。

- 良い点: 道具を何も足さない。依頼の「POSIX sh test」にそのまま合う。読んで分かる
- 悪い点: テストの報告の形を自分で書く（数行で済む）

### 案B: bats 等のテストの枠組みを使う

- 良い点: 報告の形・前後の処理が揃っている
- 悪い点: 新しい道具を入れることになり、依頼の「POSIX sh test」から外れる。bats のテストは bash で動く

### 案C: 案Aに加えて CI にテストのジョブを足す

- 良い点: PR ごとにテストが走る
- 悪い点: 依頼の範囲の外。`.claude/rules/shared/lefthook-ci-placement.md`に従うには、まとめ役のジョブ`checks`を作って必須のチェックにする組み直しが要り、ブランチの保護の設定にも及ぶ

**推す案: 案A。** 依頼の範囲にちょうど合い、道具を足さない。CI へのつなぎは範囲の外の後の作業として mayor に申し出る。

## Design

### `scripts/greet.sh`

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when none is given.
set -eu

printf 'Hello, %s!\n' "${1:-world}"
```

- `echo`でなく`printf`を使う。`echo`は引数に`\`や`-n`があると sh ごとに振る舞いが違うため
- `${1:-world}`で、引数が無いときと空文字のときに`world`を使う（「Decisions」を参照）
- `set -u`の下でも`${1:-...}`は引数が無くても落ちない
- 終了コードは0
- ファイルのモードは`755`にする

### `scripts/greet.test.sh`

- 自分の置き場所を`dirname -- "$0"`で求め、同じディレクトリの`greet.sh`を`sh`で呼ぶ。どのディレクトリから走らせても動く
- 比べる関数`check <name> <expected> [args...]`を1つ持つ。`actual=$(sh "$script" "$@")`で出力を取り、期待値と等しければ`ok - <name>`を、違えば`not ok - <name>`と期待値・実際の値を出し、落ちた数を数える
- 確かめる場合
  - 引数無し → `Hello, world!`
  - 引数`Alice` → `Hello, Alice!`
- どれかが落ちたら`exit 1`、全部通れば`exit 0`
- `set -eu`を置く。`greet.sh`が0以外で終わったときは、`$(...)`の代入で`set -e`により止まり、テストは0以外で終わる（落ちたことが分かる）
- ファイルのモードは`755`にする
- コメントは英語

### Data Flow

`sh scripts/greet.test.sh` → 各場合で`sh scripts/greet.sh [name]`を呼ぶ → 標準出力を取り、期待値と文字列で比べる → 結果を標準出力に出し、終了コードで全体の合否を返す。

### Error Handling

- `greet.sh`に失敗の道筋は無い（`printf`だけ）
- `greet.test.sh`は、不一致を数えて最後に`exit 1`。`greet.sh`が見つからない・0以外で終わるときは`set -e`で止まり0以外で終わる

### Testing

- `sh scripts/greet.test.sh`（Debian では dash）で全部通ること
- `dash scripts/greet.test.sh`でも通ること（POSIX への合いを、bash でない sh で確かめる）
- `sh -n scripts/greet.sh scripts/greet.test.sh`で構文の誤りが無いこと
- TDD の順: 先に`greet.test.sh`を書き、`greet.sh`が無い状態で落ちるのを見てから`greet.sh`を書く

## Decisions

- 空文字の引数（`greet.sh ""`）は`Hello, world!`にする。理由: `Hello, !`は役に立たず、`${1:-world}`が POSIX sh で最も素直な書き方のため。依頼文は空文字の扱いを決めていないので、ここで決める。テストの場合には足さない（依頼は2つの場合を求めるだけ）
- 2つ目以降の引数は無視する。理由: 依頼は「first argument」と言う
- テストは`greet.sh`を`sh`で呼び、実行の権限に頼らない。理由: 権限が落ちた checkout でもテストが動き、どの sh で走るかがはっきりするため
- テストの報告は`ok - <name>` / `not ok - <name>`の行にする。理由: 読みやすく、TAP に近い見慣れた形のため。TAP の完全な形（`1..N`）は求めない

## Out-of-scope Follow-up

- テストを CI の必須のチェックにつなぐこと（`lefthook-ci-placement.md`は、テストは CI に入れ、まとめ役のジョブ`checks`だけを必須にすると決めている）。今の CI には`checks`が無いため、組み直しが要る。範囲の外なので、この PR には入れず、mayor に`tech-debt-tracker`で記録する申し出を送る

## Acceptance Criteria

- `scripts/greet.sh`があり、`sh scripts/greet.sh`が`Hello, world!`を、`sh scripts/greet.sh Alice`が`Hello, Alice!`を1行で出し、0で終わる
- `scripts/greet.test.sh`があり、上の2つの場合を確かめ、全部通れば0、どれかが落ちれば0以外で終わる
- `sh scripts/greet.test.sh`と`dash scripts/greet.test.sh`が通る
- `sh -n`が両方のファイルで通る
- 両方のファイルが`#!/bin/sh`で始まり、bash固有の書き方を含まない
- 両方のファイルのモードが`755`
- コード中のコメントが英語

## Unresolved Questions

- 無し。人の答えが要る問いは無い

## Approval Status

- 状態: 承認済み（autonomous。iteration 1 の design approval の段で承認）
- 根拠: 依頼文が出力の形（`Hello, <name>!` / `Hello, world!`）・ファイルの道・テストの場合・POSIX sh の制約を決めている。残る細部（空文字・余分な引数・テストの報告の形）は結果を変えない小さな決め事で、「Decisions」に理由と共に記録した
