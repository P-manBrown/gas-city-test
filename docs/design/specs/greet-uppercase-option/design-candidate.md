---
kind: design-candidate
build_root: gct-mik
brainstorm_bead: gct-czj
iteration: 1
attempt: 1
approval_mode: autonomous
approval_status: approved
---

# 設計候補: greet-uppercase-option

## 求められている成果

入力のconvoy `gct-tpv`が追う`gct-1fv`の内容:

> Depends on the work that adds scripts/greet.sh and scripts/greet.test.sh.
> Add a -u option to scripts/greet.sh that prints the greeting in upper case,
> and add its cases to scripts/greet.test.sh.

- `scripts/greet.sh`に`-u`オプションを足す。`-u`を付けると挨拶の1行全体を大文字で出す
- `scripts/greet.test.sh`に`-u`の場合を足す

## Superpowers checklistの進み具合（項目1-5）

| # | 項目 | 状態 | 記録 |
| --- | --- | --- | --- |
| 1 | project contextを調べた | 済 | 下の「プロジェクトの文脈」を参照 |
| 2 | Visual Companionの要否 | 済（不要） | 出力は1行のテキストで、画面・図の問いが無い。Visual Companionは出さない |
| 3 | 確かめる問い（1度に1つ） | 済（問い無し） | 対象の記述と既存の`greet.sh`・`greet.test.sh`・先行の設計で決まる。記述に無い細部（`-u`の位置、他のオプションの扱い、大文字にする範囲）は下の「自律的に決めた既定」に根拠と共に記録した。人の答えが要る問いは無い |
| 4 | 2〜3の案と比較・推奨 | 済 | 下の「案の比較」を参照 |
| 5 | 推奨の設計を節に分けて示す | 済 | 下の「設計」を参照 |

## プロジェクトの文脈

- 土台はブランチ`feat/greet-script`（`e0f9e3c feat: add greet script and its test`）。まだ`main`にマージされていない。この作業はその上に積む（Cityの規則1: 未マージの土台の上にはスタックで積む）
- 現在の`scripts/greet.sh`（`feat/greet-script`）:
  - 引数の扱いは`name=${1:-world}`の1か所。コメントで「後のオプション（`-u`など）はここを変える」と明記されている
  - 出力は`printf 'Hello, %s!\n' "$name"`。終了コードは0
- 現在の`scripts/greet.test.sh`:
  - `assert_output <説明> <期待値> [引数...]`で、標準出力が「期待値と改行1つ」で終了コードが0であることを確かめる
  - 場合は「引数無し → `Hello, world!`」「`Alice` → `Hello, Alice!`」の2つ。場合は1行足すだけで増やせる
- 先行の設計（`docs/design/specs/greet-script/design-candidate.md`）の制約: POSIX sh、`#!/bin/sh`、bash固有の書き方を使わない、外部のテストフレームワークや新しい道具を足さない、`echo`ではなく`printf`、コメントは英語
- 開発環境は`.devcontainer.json`（`javascript-node:1-22-bookworm`）。`/bin/sh`は`dash`。`tr`（coreutils）は在る（`/usr/bin/tr`）
- CI（`.github/workflows/ci.yml`）はmarkdownlintだけ。シェルのテストのjobは無い
- `README.md`は`greet`に触れていない
- 守る規則: `.claude/rules/shared/code-comments.md`（コメントは英語）、`.claude/rules/shared/scripts-authoring.md`（環境に明示的に入れた言語・コマンドだけを使う。考え方として従う）

## 制約

- POSIX shのまま（`#!/bin/sh`、`[[ ]]`・配列・`local`・`$'...'`・`${var^^}`などbash固有の書き方を使わない）
- 大文字への変換はPOSIXの`tr`で行う。新しい道具・依存を足さない
- `-u`を付けない時の振る舞い（既存の2つの場合）を変えない
- コメントは英語
- 変更は`scripts/greet.sh`・`scripts/greet.test.sh`と`docs/design/`の下の文書だけ

## 非目標

- `-u`以外のオプション（`-h`・`--help`・`--upper`などの長いオプション）
- 知らないオプション（例: `-x`）をエラーにすること。今と同じく名前として扱う
- `--`（オプションの終わり）の対応。`-u`という名前そのものに挨拶する手段は作らない
- ASCII以外の文字（例: `é`）を大文字にすること
- `-u`を名前の後ろに置く書き方（`greet.sh Alice -u`）を大文字にすること
- CIにシェルのテストやshellcheckのjobを足すこと
- `README.md`の更新

## 案の比較

### 案A: 第1引数だけを`case`で見て、`-u`なら`shift`し、出力を`tr`に通す（推奨）

- `upper=0`。`case ${1-} in -u) upper=1; shift ;; esac`。その後は既存の`name=${1:-world}`をそのまま使う
- 大文字の時は`printf 'Hello, %s!\n' "$name" | LC_ALL=C tr '[:lower:]' '[:upper:]'`、そうでなければ今の`printf`
- 良い点: 差分が最小。既存の引数の扱いの1か所に足すだけで、先行の設計の意図どおり。`-u`を付けない時は、`-x`のような`-`で始まる名前も含めて振る舞いが変わらない。新しいエラーの道が無い
- 悪い点: `-u`は第1引数の時だけ効く。オプションが増えるとこの`case`では足りなくなる（その時に`getopts`へ移せばよい）

### 案B: `getopts 'u'`でオプションを解析する

- 良い点: POSIXの標準のやり方。`--`が使え、オプションが増えても伸ばしやすい
- 悪い点: 知らないオプション（`-x`）が`getopts`のエラーになり、今は`Hello, -x!`を出す入力の振る舞いが変わる。エラーの終了コード・メッセージを新たに決めて試す必要がある。オプションが1つだけの今は過剰（YAGNI）

### 案C: 大文字の挨拶を別のスクリプトか環境変数（例: `GREET_UPPER=1`）で出す

- 良い点: `greet.sh`の引数の扱いに触れない
- 悪い点: 求められているのは`greet.sh`の`-u`オプション。要求に合わない

推奨: 案A。要求をそのまま満たし、既存の振る舞いを変えず、差分が最も小さい。

## 設計

### `scripts/greet.sh`

- 引数の扱い（既存の1か所を広げる）:
  - `upper=0`
  - 第1引数がちょうど`-u`なら`upper=1`にして`shift`する。それ以外の第1引数は今までどおり名前として扱う
  - 名前は既存の`name=${1:-world}`。`-u`の後の引数が無いか空なら`world`
- 出力:
  - `upper=1`: `printf 'Hello, %s!\n' "$name" | LC_ALL=C tr '[:lower:]' '[:upper:]'`。挨拶の1行全体（`Hello`と名前の両方）を大文字にする
  - `upper=0`: 今の`printf 'Hello, %s!\n' "$name"`のまま
  - `LC_ALL=C`で`tr`の変換をASCIIの`a-z`→`A-Z`に固定し、ロケールに左右されないようにする
  - `echo`は使わない（先行の設計と同じ）
- 2つ目以降の引数は今までどおり無視する（`-u`で`shift`した後は、`-u`の次が名前で、その後は無視）
- 終了コードは0
- ファイルの頭のコメントと、引数の扱いのコメントを`-u`の振る舞いに合わせて英語で直す（例: "Print "Hello, <name>!" ... With -u as the first argument, print the greeting in upper case."）

挙動の表（試作を`dash`で走らせて確かめた）:

| 入力 | 標準出力 |
| --- | --- |
| （引数無し） | `Hello, world!` |
| `Alice` | `Hello, Alice!` |
| `-u` | `HELLO, WORLD!` |
| `-u Alice` | `HELLO, ALICE!` |
| `-u ""` | `HELLO, WORLD!`（既定の振る舞い。受け入れ基準ではない） |
| `Alice -u` | `Hello, Alice!`（既定の振る舞い。受け入れ基準ではない） |
| `-x` | `Hello, -x!`（今と同じ。受け入れ基準ではない） |

### `scripts/greet.test.sh`

- 既存の`assert_output`と2つの場合は変えない
- 場合を2つ足す:
  1. `-u` → `HELLO, WORLD!`
  2. `-u Alice` → `HELLO, ALICE!`
- 比較は既存の`assert_output`のまま（出力と改行1つと終了コード0を一度に確かめる）
- 頭のコメントは変える必要が無い

### エラーの扱い

- 新しいエラーの道は作らない。`tr`は環境に在る前提（coreutils。先行の設計の範囲でも`sh`と同じく基本のコマンドとして扱う）
- パイプの終了コードは最後の`tr`のものになる。`printf`・`tr`とも通常の入力では失敗しない

### 検証の方法

- `sh scripts/greet.test.sh`が4つの場合とも`ok`で、終了コード0
- `dash scripts/greet.test.sh`でも同じ
- `sh scripts/greet.sh -u Alice | od -c`が`H E L L O ,   A L I C E ! \n`だけ
- 大文字の処理を一時的に外す（例: `tr`の行を消す・`upper=1`を`upper=0`にする）と、足した2つの場合が`FAIL`になり、終了コード1になる（テストが効くことの確認。確かめた後で元に戻す）

## 受け入れ基準

1. `sh scripts/greet.sh -u`が`HELLO, WORLD!`と改行だけを標準出力に出し、終了コード0で終わる
2. `sh scripts/greet.sh -u Alice`が`HELLO, ALICE!`と改行だけを出し、終了コード0で終わる
3. `-u`を付けない時の振る舞いが変わらない: `sh scripts/greet.sh`が`Hello, world!`、`sh scripts/greet.sh Alice`が`Hello, Alice!`を出す
4. `scripts/greet.test.sh`が上の4つの場合（既存の2つと足した2つ）を確かめ、全部通れば終了コード0、1つでも失敗すれば1で終わる。大文字の処理を一時的に壊すと`-u`の場合が失敗する
5. 2つのファイルとも`#!/bin/sh`で始まり、bash固有の書き方を使わない。`dash`でもテストが通る
6. 2つのファイルとも実行の権限（`100755`）を保つ
7. コード中のコメントは英語
8. 新しい道具・依存・CIのjobを足さない。差分は`scripts/greet.sh`・`scripts/greet.test.sh`と`docs/design/`の下の文書だけ

## 自律的に決めた既定

対象の記述に無い細部。人の答えが要る問いではないと判断し、根拠と共に記録する。後のレビューで変えてよい。

- **大文字にする範囲は挨拶の1行全体**（`HELLO, ALICE!`）。記述が"prints the greeting in upper case"で、名前だけではなく挨拶を大文字にすると読めるため
- **`-u`は第1引数の時だけ効く**。POSIXの慣習（オプションは名前の前）に合い、差分が最小。`Alice -u`は今までどおり2つ目の引数を無視する
- **知らないオプションはエラーにしない**。今の振る舞い（`-x`も名前として扱う）を変えないため
- **`LC_ALL=C`でASCIIだけを大文字にする**。結果をロケールに左右されず決まったものにするため。ASCII以外は非目標

## 未解決の問い

- 無し

## 承認の状態

- 状態: 承認済み（承認の段`gct-cxv`が自律的に承認した。`approval-summary.md`を参照）
- 自律的な承認の根拠（承認の段への材料）: `gc.var.brainstorming_approval_mode=autonomous`。求める成果は`gct-1fv`の記述で決まり、既存の`greet.sh`がこの拡張のための1か所を用意している。リポジトリの文脈（POSIX sh、道具を足さない、英語のコメント）と矛盾しない。記述に無い細部は上の「自律的に決めた既定」で、既存の振る舞いを変えない側に倒して決めた。人の答えが要る問いは無い
