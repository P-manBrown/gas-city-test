# greet-uppercase-option 設計候補（brainstorming）

- 対象: convoy `gct-bx3` の依頼 `gct-2k1`（workflow root `gct-99j`）
- 土台の作業: `gct-5e2`（workflow root `gct-b1o`、ブランチ `feat/greet-script`）。この作業は `feat/greet-script` の上に積む
- 承認モード: autonomous（`gc.var.brainstorming_approval_mode`）
- 試行: attempt 1 / iteration 1（brainstorm の段 `gct-qh6`）
- 承認状態: **承認済み**（承認の段 `gct-0dg`、autonomous。要約は `approval.md`）

## 求められている成果

依頼 `gct-2k1` の原文:

> Depends on the work that adds scripts/greet.sh and scripts/greet.test.sh.
> Add a -u option to scripts/greet.sh that prints the greeting in upper case,
> and add its cases to scripts/greet.test.sh (POSIX sh).

- `scripts/greet.sh`: option `-u` を受け付け、`-u` があるときは挨拶の1行を大文字で出す（例: `HELLO, WORLD!`・`HELLO, ALICE!`）
- `scripts/greet.test.sh`: `-u` のケースを足す（POSIX sh のまま）

## Superpowers チェックリスト 1〜5 の記録

| # | 項目 | 状態 | 記録 |
| --- | --- | --- | --- |
| 1 | プロジェクトの文脈を調べる | 済 | 下の「プロジェクトの文脈」を参照 |
| 2 | Visual Companion を勧めるかの判断 | 済（勧めない） | 見た目を問う問いが無い（CLI の文字の出力だけ）。Visual Companion は勧めず、使っていない |
| 3 | 確かめの問い（1つずつ） | 済（問い無し） | 依頼の文と土台の作業の承認済みの要件（`docs/design/specs/greet-script/requirements.md`）で結果が決まるため、人への問いは要らない。依頼が決めていない細部は「決めた事」に理由と共に書いた |
| 4 | 2〜3案と利点・欠点・推し | 済 | 下の「案の比較」を参照 |
| 5 | 推す設計を節に分けて示す | 済 | 下の「設計」を参照 |

### autonomous で承認できる根拠

- 依頼は、変えるファイル2つ（`scripts/greet.sh`・`scripts/greet.test.sh`）、option の名前（`-u`）、その働き（挨拶を大文字で出す）、言語（POSIX sh）を名指ししている
- 「挨拶を大文字で出す」は、挨拶の1行（`Hello, <name>!`）の全体を大文字にする、と字義から1つに決まる
- 依頼が決めていない細部（`-u` を置ける位置・知らない option の扱い・大文字にする文字の範囲・足すケース）は、土台の作業の承認済みの振る舞い（REQ-002: `-n` 等の `-` で始まる名前もそのまま名前として出す）を壊さないこと、POSIX の可搬性、YAGNI から1つに決まる。決め方は「決めた事」に書いた
- 人の答えが要る未解決の問いは無い

## プロジェクトの文脈

- 土台の `feat/greet-script`（コミット `60c88e5`・`6540b42`）に `scripts/greet.sh` と `scripts/greet.test.sh` がある。`main` にはまだ無い
- 今の `scripts/greet.sh`: `set -eu`。`$#` が 0 なら名前を `world`、そうでなければ `$1`。`printf 'Hello, %s!\n' "$name"` で出す。名前を決める処理と出す処理が分かれている（土台の REQ-005 で `gct-2k1` のために決めた形）
- 今の `scripts/greet.test.sh`: 比べる関数 `assert_output <説明> <期待値> <コマンド> [引数...]` を1つ持ち、ケースはその呼び出しを並べる。ケースは引数無し・`Alice` の2つ。失敗があれば終了コード 1
- 土台の承認済みの要件（`docs/design/specs/greet-script/requirements.md`）の REQ-002 と Example Mapping は、`greet.sh -n` が `Hello, -n!`、`greet.sh ""` が `Hello, !`、`greet.sh Alice Bob` が `Hello, Alice!` を出すと決めている（テストのケースにはしていない）
- `/bin/sh` は dash。`tr` は `/usr/bin/tr`（GNU coreutils、Debian bookworm のベースイメージに入っている POSIX の基本の命令）。GNU `tr` の `[:lower:]` は1バイトの文字だけを変え、`é` 等の多バイトの文字は変えない（手元で確かめた）
- CI（`.github/workflows/ci.yml`）は markdownlint だけ。テストを CI で走らせない事は、技術的負債として記録済み（ブランチ `docs/tech-debt-greet-test-ci` の `docs/tech-debt/active/run-greet-test-in-ci.md`）。この作業では扱わない
- コードのコメントは英語（`.claude/rules/shared/code-comments.md`）。設計・計画の文書は日本語

## 制約

- POSIX sh だけで書く。使う命令は POSIX の基本の命令（`printf`・`tr`・`dirname`・`sh` 等）だけ
- 土台の承認済みの振る舞いを、`-u` を足すのに要る所の外では変えない
- コメントは英語
- 今の2つのテストのケースを残す

## 作らない物

- `-u` 以外の option（`-h`・`--help`・`--upper` 等）と使い方の文（usage）
- 知らない option をエラーにする仕組み
- `--`（option の終わりの印）の扱い
- 多バイトの文字（`é` 等）を大文字にすること
- テストを CI・lefthook で走らせる仕組み（記録済みの技術的負債）
- テストの道具（bats 等）や shellcheck の導入

## 案の比較

### 案A（推し）: 第1引数がちょうど `-u` のときだけ option とみなす

- greet.sh の先頭で、`$#` が 1 以上で `$1` が `-u` なら、大文字にする印を立てて `shift` する。その後は今の「名前を決める処理」をそのまま使う
- 大文字にするときは、出す1行を `tr '[:lower:]' '[:upper:]'` に通す
- 利点: `-u` の外の入力の振る舞いが土台と同じ（`-n` は `Hello, -n!` のまま）。足す行が少なく、読みやすい。エラーの経路が増えない
- 欠点: `greet.sh Alice -u` のように後ろに置いた `-u` は名前の後の余分な引数として無視される。`-u` という名前は出せない（どちらも依頼が求めていない）

### 案B: `getopts u` で option を解析する

- 利点: POSIX の決まった option の解析。`--`・`-u` を重ねる書き方等を扱える。option を増やすときに伸ばしやすい
- 欠点: `-` で始まる名前（`-n` 等）が知らない option になり、土台の承認済みの REQ-002 の振る舞い（`Hello, -n!`）を壊す。知らない option のエラーの文と終了コードを新しく決める必要があり、依頼の範囲を超える

### 案C: 引数のどこにある `-u` でも option とみなす

- 利点: `greet.sh Alice -u` でも大文字になる
- 欠点: 引数を全部見て `-u` を取り除く処理が要り、POSIX sh では書くのが込み入る。一般的な CLI の慣わし（option は名前の前）から外れる

### 推しと理由

案Aを推す。依頼の「`-u` option を足す」を最小の変更で満たし、土台の承認済みの振る舞いを `-u` の外では1つも変えない。後で option を増やすときは、そのときに案Bへ移ればよい（YAGNI）。

## 設計

### 1. `scripts/greet.sh`

- 先頭の説明のコメントに `-u` の働き（挨拶を大文字で出す）を足す
- option を決める処理を、名前を決める処理の前に足す:
  - 印の変数（例: `upper`）を「大文字にしない」で初めにする
  - `[ "$#" -gt 0 ] && [ "$1" = "-u" ]` のとき、印を「大文字にする」にして `shift` する（`$#` を先に見るのは、`set -u` で未設定の `$1` を読まないため。土台と同じ考え方）
- 名前を決める処理は今のまま（`shift` の後の `$#` と `$1` を使う）。そのため `-u` だけなら `world`、`-u Alice` なら `Alice` になる
- 出す処理:
  - 印が「大文字にしない」なら今のまま `printf 'Hello, %s!\n' "$name"`
  - 印が「大文字にする」なら同じ `printf` の出力を `tr '[:lower:]' '[:upper:]'` に通す
- 終了コードは 0（`tr` が失敗しない限り。`set -e` により、失敗すれば 0 以外で終わる）

### 2. `scripts/greet.test.sh`

- 今の2つのケースは変えない
- `assert_output` の呼び出しを2行足す:
  - `-u` だけ → `HELLO, WORLD!`
  - `-u Alice` → `HELLO, ALICE!`
- 比べる関数・終了コードの決め方・走らせ方（`sh scripts/greet.test.sh`）は変えない

### 3. データの流れ

`greet.sh [-u] [name] [extra...]` → 第1引数が `-u` なら印を立てて `shift` → `$#`・`$1` で名前を決める → `printf` で1行を作る → 印があれば `tr` で大文字にする → 標準出力

### 4. エラーの扱い

- 新しいエラーの経路は作らない。`-u` の外の `-` で始まる引数は、土台と同じく名前として扱う
- greet.test.sh は、greet.sh が 0 以外で終わった場合も `FAIL` として数える（土台のまま）

## 決めた事

| 決めた事 | 理由 |
| --- | --- |
| 大文字にするのは挨拶の1行の全体（`Hello` と名前の両方） | 依頼は「the greeting」を大文字で出すと言っている。挨拶は `Hello, <name>!` の全体 |
| `-u` は第1引数がちょうど `-u` のときだけ option とみなす（案A） | 土台の承認済みの REQ-002（`-n` 等の名前をそのまま出す）を壊さない。依頼は置ける位置を決めておらず、最小の形で足りる |
| `-u` の後ろの引数は、土台と同じ規則で扱う（第1が名前、残りは無視） | 今の「名前を決める処理」をそのまま使い、振る舞いを1つの規則に揃えるため |
| `greet.sh -u -u` は `HELLO, -U!` を出す | 2つ目の `-u` は名前の位置にあるため、名前として扱う。規則から自然に決まる。テストのケースにはしない |
| 大文字にするのは `tr '[:lower:]' '[:upper:]'` | `tr` は POSIX の基本の命令で、ベースイメージに入っている。`[:lower:]` は `a-z` より意図がはっきりする。POSIX sh には大文字にする展開が無い（`${var^^}` は bash 固有） |
| 多バイトの文字は大文字にしなくてよい | GNU `tr` は多バイトの文字を変えない。依頼もテストも英字の名前だけを扱う |
| テストに足すのは `-u` だけと `-u Alice` の2つ | 今の2つのケース（引数無し・名前あり）に対になり、`-u` の働き（`world` と名前の両方が大文字になる事）を確かめられる。余分な例はテストにしない（土台と同じ方針） |
| 知らない option・`--`・usage は作らない | 依頼が求めていない。案Aでは要らない |

## 受け入れの基準

1. `sh scripts/greet.sh -u` が `HELLO, WORLD!` と改行を出し、0 で終わる
2. `sh scripts/greet.sh -u Alice` が `HELLO, ALICE!` と改行を出し、0 で終わる
3. `sh scripts/greet.sh` が `Hello, world!`、`sh scripts/greet.sh Alice` が `Hello, Alice!` を出し、0 で終わる（土台のまま）
4. `sh scripts/greet.sh -n` が `Hello, -n!` を出す（`-u` の外の `-` で始まる引数は名前のまま）
5. `sh scripts/greet.test.sh` が今の2つと `-u` の2つ、合わせて4つのケースを確かめ、すべて通れば 0 で終わる
6. greet.sh の `-u` の処理を壊す（例: `tr` を外す）と `sh scripts/greet.test.sh` が 0 以外で終わる
7. 2つのスクリプトは dash（`/bin/sh`）で動き、bash 固有の書き方を使っていない。実行の権限は土台のまま
8. コードのコメントは英語で、greet.sh の先頭のコメントが `-u` を説明している

## 未解決の問い・範囲外の事

- 人の答えが要る未解決の問いは無い
- 範囲外: テストを CI で走らせること（`docs/tech-debt-greet-test-ci` で記録済み）。`-u` 以外の option・usage・`--`・多バイトの文字の大文字化

## 承認の状態

- 状態: 承認済み（`gct-0dg`、autonomous、iteration 1）
- 承認の要約: `docs/design/specs/greet-uppercase-option/brainstorming/approval.md`
- 直しの要求: 無し
