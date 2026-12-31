# greet-uppercase-option 設計候補

- 対象: `gct-c5u`（Add -u upper-case option to scripts/greet.sh）
- 試行: 1回目（iteration 1）
- 承認の方式: autonomous（`brainstorming_approval_mode`）
- 土台のブランチ: `feat/greet-script`（`scripts/greet.sh`と`scripts/greet.test.sh`を足す作業。この作業はその上に積む）

## Checklist

| 項目 | 状態 | メモ |
| --- | --- | --- |
| project context inspected | 済 | 下の「Project Context」に記録 |
| visual companion | 不要 | 画面・図の問いが無い CLI スクリプトのため、申し出をしない |
| clarifying questions | 人への問い無し | 依頼文と「`-u`無しの振る舞いを変えない」の制約で結果が決まる。細部の決め事は「Decisions」に記録 |
| approaches with tradeoffs | 済 | 3案を比べ、案Aを推す |
| design presented in sections | 済 | 「Design」の各節 |

## Requested Outcome

- `scripts/greet.sh`に`-u`のオプションを足す。`-u`を付けると挨拶を大文字で出す。名前の引数があってもなくても効く
  - `sh scripts/greet.sh -u` → `HELLO, WORLD!`
  - `sh scripts/greet.sh -u Alice` → `HELLO, ALICE!`
- `scripts/greet.test.sh`に`-u`の場合を足す
- 2つのファイルはどちらも POSIX sh のままにする
- `-u`を付けないときの今の振る舞いは変えない

## Project Context

- 土台のブランチ`feat/greet-script`（コミット`05f59c4`）に、次の2つのファイルがある（どちらもモード`755`）
  - `scripts/greet.sh`: `set -eu`の下で`printf 'Hello, %s!\n' "${1:-world}"`を1行出すだけ。引数を見ない`echo`は使わず、名前は書式の外に置く
  - `scripts/greet.test.sh`: `dirname -- "$0"`で同じディレクトリの`greet.sh`を求めて`sh`で呼ぶ。比べる関数`check <name> <expected> [args...]`が`ok - <name>` / `not ok - <name>`（と期待値・実際の値）を出し、落ちた数が0でなければ`exit 1`。今の場合は「引数無し → `Hello, world!`」「`Alice` → `Hello, Alice!`」の2つ
- greet-script の要件（`docs/design/specs/greet-script/requirements.md`）・計画（`docs/design/plans/active/greet-script.md`の Task 1 の Step 6）は、今の振る舞いとして次を決めて確かめている
  - 空文字の引数 → `Hello, world!`
  - 2つ目以降の引数は無視する（`Alice Bob` → `Hello, Alice!`）
  - `-n`・`\`・空白を含む名前はそのまま出る（`sh scripts/greet.sh '-n'` → `Hello, -n!`）
- CI（`.github/workflows/ci.yml`）は markdownlint だけを走らせる。まとめ役のジョブ`checks`は無く、`lefthook.yml`も無い。テストを CI につなぐことは greet-script の作業で範囲の外とし、後の作業として扱われている
- 開発環境は Debian bookworm。`/bin/sh`は dash で、`/usr/bin/dash`もある。`tr`は coreutils（Debian の essential のパッケージ）にある。手元のロケールは`POSIX`
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）
- `docs/`の下の Markdown は CI の markdownlint の対象

## Constraints

- POSIX sh だけで書く。`[[ ]]`・配列・`local`・`function`・`echo`・`$'...'`・`declare`・`typeset`・`source`等は使わない
- 使う外のコマンドは POSIX のもの（`dirname`・`tr`）だけ。新しい道具・設定を足さない
- `-u`を付けないときの出力・終了コードは、今の`greet.sh`と1バイトも変えない。上の「Project Context」の振る舞い（`-n`等の`-`で始まる名前を含む）もそのまま残す
- 今のテストの2つの場合は変えずに残す
- コメントは英語
- 2つのファイルのモードは`755`のまま

## Non-goals

- `-u`のほかのオプション（`-h`・`--help`・`--upper`等の長い形）を足すこと
- オプションの解析の一般化（`getopts`・`--`での打ち切り・オプションをまとめる`-uX`の形・名前の後ろの`-u`）
- ASCII でない文字（`é`等）を大文字にすること。`tr`はロケールにより振る舞いが変わり、Debian の GNU `tr`はマルチバイトの文字を変えないため、ASCII の`a`〜`z`だけを保証する
- 知らないオプションを誤りにすること（「Decisions」を参照）
- テストを CI・lefthook の必須のチェックにつなぐこと（greet-script の作業と同じく範囲の外。下の「Out-of-scope Follow-up」を参照）
- テストの枠組み・`shellcheck`・`checkbashisms`を入れること

## Approaches

### 案A: 第1引数がちょうど`-u`のときだけを`-u`のオプションとして扱う（推す）

`greet.sh`の頭で`[ "${1-}" = '-u' ]`なら印を立てて`shift`する。それ以外の引数は今と同じに名前として扱う。挨拶は今と同じ`printf`で作り、印が立っていれば`tr '[:lower:]' '[:upper:]'`に通す。

- 良い点: `-u`のほかの入力は今と同じ道を通るので、`-u`無しの振る舞い（`-n`等の`-`で始まる名前を含む）がそのまま残る。数行で済み、読んで分かる
- 悪い点: `-u`は第1引数の位置でしか効かない（`greet.sh Alice -u`は今と同じく`Hello, Alice!`）。`-u`という名前の人に`-u`無しで挨拶する道が無くなる（これは`-u`を足す以上どの案でも避けられない。案Bの`--`だけが逃げ道を作る）

### 案B: `getopts`でオプションを解析する

`while getopts u opt`で`-u`を読み、知らないオプションは使い方を標準エラー出力に出して`exit 2`にする。

- 良い点: POSIX の決まった形。`--`で打ち切れ、後でオプションを足しやすい
- 悪い点: `-n`・`-x`等の`-`で始まる名前が知らないオプションの誤りになり、今の振る舞い（`Hello, -n!`）が変わる。依頼の「`-u`無しの振る舞いを変えない」に反する。後でオプションを足す予定は無い（YAGNI）

### 案C: どの位置の`-u`もオプションとして扱う

全部の引数を見て`-u`を取り除き、残りの第1引数を名前にする。

- 良い点: `greet.sh Alice -u`でも効く
- 悪い点: 今は無視している2つ目以降の引数を見るようになり、`greet.sh Alice -u`の今の出力（`Hello, Alice!`）が変わる。引数の並べ直しを POSIX sh で書くと長くなる

**推す案: 案A。** 依頼が求める2つの形（`-u`・`-u <name>`）にちょうど合い、`-u`無しの振る舞いを全く変えない唯一の案。

## Design

### `scripts/greet.sh`

```sh
#!/bin/sh
# Print a greeting for the first argument, or for "world" when none is given.
# With -u as the first argument, print the greeting in upper case.
set -eu

upper=0
if [ "${1-}" = '-u' ]; then
  upper=1
  shift
fi

if [ "$upper" -eq 1 ]; then
  printf 'Hello, %s!\n' "${1:-world}" | tr '[:lower:]' '[:upper:]'
else
  printf 'Hello, %s!\n' "${1:-world}"
fi
```

- `${1-}`は、引数が無いときに`set -u`の下でも落ちずに空文字になる
- `-u`は第1引数がちょうど`-u`のときだけ効く。`shift`の後は、今と同じ`${1:-world}`で名前を決める。そのため、`-u`の後の空文字・2つ目以降の引数の扱いも`-u`無しと同じ（空文字 → `WORLD`、余分な引数は無視）
- `-u`無しの道は今の`printf`の行そのままで、出力・終了コードは変わらない
- 大文字にするのは挨拶全体（`Hello`・名前・`world`）。依頼は「greeting」を大文字で出すと言うため
- `tr '[:lower:]' '[:upper:]'`は POSIX の文字クラスで、ASCII の`a`〜`z`を`A`〜`Z`にする。`printf`の`\n`はそのまま通るので、出力は今と同じく1行で末尾の改行が1つ
- 2つの`printf`の行は同じだが、関数にまとめない。5行ほどのスクリプトで、`-u`無しの道が今の行そのままであることが一目で分かるほうを取る（細かい書き方は計画の段で変えてよい）
- 終了コードは0。パイプの終了コードは`tr`のものになるが、`printf`も`tr`も通常は落ちない

### `scripts/greet.test.sh`

- 今の`check`関数・2つの場合・終わり方は変えない
- 次の2つの場合を足す
  - `check '-u without name greets WORLD in upper case' 'HELLO, WORLD!' -u`
  - `check '-u with name greets the name in upper case' 'HELLO, ALICE!' -u Alice`
- 頭のコメントを、`-u`の場合も確かめることが分かる英語に直す（例: `# Check that greet.sh greets the given name, or "world" when none is given, and in upper case with -u.`）
- `check`は`sh "$script" "$@"`で引数をそのまま渡すので、`-u`を渡すのに変える所は無い

### Data Flow

`sh scripts/greet.sh [-u] [name]` → 第1引数が`-u`なら印を立てて`shift` → `printf`で`Hello, <name>!`を作る → 印があれば`tr`で大文字にする → 標準出力に1行。

`sh scripts/greet.test.sh` → 4つの場合でそれぞれ`sh scripts/greet.sh ...`を呼ぶ → 出力を期待値と文字列で比べる → `ok` / `not ok`の行を出し、どれかが落ちれば`exit 1`。

### Error Handling

- `greet.sh`に新しい失敗の道筋は無い。知らないオプションは誤りにせず、今と同じく名前として扱う
- `greet.test.sh`の失敗の扱いは今と同じ。不一致を数えて最後に`exit 1`、`greet.sh`が無い・0以外で終わるときは`set -e`で止まり0以外で終わる

### Testing

- TDD の順: 先に`greet.test.sh`に`-u`の2つの場合を足し、今の`greet.sh`で落ちる（`not ok`で`expected: HELLO, WORLD!` / `actual: Hello, -u!`）のを見てから`greet.sh`を変える
- `sh scripts/greet.test.sh`と`dash scripts/greet.test.sh`で4つの場合が全部通ること
- `sh -n scripts/greet.sh scripts/greet.test.sh`で構文の誤りが無いこと
- 手で確かめる（自動のテストには足さない）
  - `-u`無しの今の振る舞いが変わらないこと: `sh scripts/greet.sh ''` → `Hello, world!`、`sh scripts/greet.sh Alice Bob` → `Hello, Alice!`、`sh scripts/greet.sh '-n'` → `Hello, -n!`、`sh scripts/greet.sh 'a\nb'` → `Hello, a\nb!`、`sh scripts/greet.sh Alice -u` → `Hello, Alice!`
  - `-u`の細部: `sh scripts/greet.sh -u ''` → `HELLO, WORLD!`、`sh scripts/greet.sh -u 'Mary Ann'` → `HELLO, MARY ANN!`、`sh scripts/greet.sh -u | od -c`で末尾の改行が1つだけ
- 両方のファイルが`#!/bin/sh`で始まり、bash 固有の書き方を含まず、モードが`755`で、コメントが英語であること

## Decisions

- `-u`は第1引数がちょうど`-u`のときだけ効く（案A）。理由: 依頼が求める形は`-u`と`-u <name>`で、どちらも`-u`が先頭にある。`getopts`は`-n`等の名前を誤りにし、どの位置でも効く形は今の`greet.sh Alice -u`の出力を変える。どちらも「`-u`無しの振る舞いを変えない」に反する
- 知らないオプション（`-x`等）は誤りにせず、今と同じく名前として扱う。理由: 今の`greet.sh`は`-`で始まる名前をそのまま出し、greet-script の計画がそれを確かめている。誤りにすると振る舞いが変わる
- `-u`を2度並べた形（`greet.sh -u -u`）は、2つ目を名前として扱い`HELLO, -U!`を出す。理由: 案Aの素直な帰結で、特別な扱いを足す必要が無い（YAGNI）
- `-u`という名前の人に`-u`無しで挨拶する道は無くなる（今の`greet.sh -u`は`Hello, -u!`を出すが、これは`HELLO, WORLD!`になる）。理由: 依頼が`-u`をオプションとして求める以上避けられない変化で、`-u`無しの振る舞いの変化には当たらない。`--`での逃げ道は求められていないので足さない
- 大文字にするのに`tr '[:lower:]' '[:upper:]'`を使う。理由: POSIX のコマンドで、Debian の essential の coreutils にあり、新しい道具を足さない。sh の組み込みには大文字にする手段が無い。`awk`の`toupper`も使えるが、`tr`のほうが短く意図が分かる
- 大文字にするのは ASCII だけを保証する。理由: 依頼の例はすべて ASCII で、ロケールに頼る振る舞いを保証の外に置けば、テストが環境で揺れない
- 自動のテストに足すのは依頼が求める2つの`-u`の場合だけにする。理由: greet-script の作業と同じく、依頼の場合だけを自動にし、細部は手で確かめる。今の2つの場合で`-u`無しの振る舞いも確かめ続ける

## Out-of-scope Follow-up

- テストを CI の必須のチェックにつなぐこと。greet-script の作業で範囲の外とし、後の作業として mayor に申し出たものと同じで、この作業で新しく増える物は無い。この PR には入れない

## Acceptance Criteria

- `sh scripts/greet.sh -u`が`HELLO, WORLD!`を、`sh scripts/greet.sh -u Alice`が`HELLO, ALICE!`を1行で出し、0で終わる
- `-u`無しの振る舞いが今と同じ: `sh scripts/greet.sh`が`Hello, world!`を、`sh scripts/greet.sh Alice`が`Hello, Alice!`を出し、空文字・余分な引数・`-n`等の`-`で始まる名前の扱いも変わらない
- `scripts/greet.test.sh`が今の2つの場合に加えて`-u`の2つの場合（名前無し・名前有り）を確かめ、全部通れば0、どれかが落ちれば0以外で終わる
- `sh scripts/greet.test.sh`と`dash scripts/greet.test.sh`がリポジトリの根から通る
- `sh -n`が両方のファイルで通る
- 両方のファイルが`#!/bin/sh`で始まり、bash 固有の書き方を含まず、モードが`755`のまま
- コード中のコメントが英語

## Unresolved Questions

- 無し。人の答えが要る問いは無い

## Approval Status

- 状態: 承認済み（autonomous。iteration 1 の design approval の段で承認。承認の記録は`docs/design/specs/greet-uppercase-option/design-approval-iteration-1.md`）
- autonomous の承認の根拠: 依頼文が、オプションの名前（`-u`）・効き目（挨拶を大文字で出す）・効く場合（名前の有無どちらでも）・テストに足す物（`-u`の場合）・制約（POSIX sh・`-u`無しの振る舞いを変えない）を決めている。オプションの解析の形は「`-u`無しの振る舞いを変えない」の制約で案Aに決まる。残る細部（`-u`の位置・知らないオプション・ASCII だけの保証・大文字にする手段）は依頼の結果を変えない小さな決め事で、「Decisions」に理由と共に記録した
