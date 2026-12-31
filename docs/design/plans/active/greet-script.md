---
schema: gc.build.plan.v1
workflow:
  id: gct-dx4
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
      hash: sha256:92a8dec94086bd2b109101111fa0343dd0f162b93868614c2465421b588685ca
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

# 計画: scripts/greet.sh 挨拶スクリプトとPOSIX shのテスト

Spec: docs/design/specs/greet-script

## Summary

`docs/design/specs/greet-script/requirements.md`の要件（REQ-001〜REQ-005）を満たすため、リポジトリの根に`scripts/`ディレクトリを作り、次の2ファイルを足す。

- `scripts/greet.sh`: POSIX shの挨拶スクリプト。1つ目の引数があれば`Hello, <name>!`、無ければ`Hello, world!`を、改行1つを付けて標準出力に出し、終了コード0で終わる
- `scripts/greet.test.sh`: POSIX shのテスト。`scripts/greet.sh`を`sh`で起動し、名前を渡す場合と引数無しの場合の出力を、末尾の改行まで含めて期待値と比べる。すべて通れば終了コード0、1つでも失敗すれば0でない終了コードで終わり、失敗した場合の期待値と実際の出力を標準エラー出力に出す

作業は1つのコミット（1つのPR）にまとまる大きさで、既存のファイルの振る舞いは変えない。

## Current System

- リポジトリの根に`scripts/`ディレクトリは無い。シェルスクリプトもテストを一括で動かす仕組みも無い
- CI（`.github/workflows/ci.yml`）はMarkdownのlint（`markdownlint-cli2`）だけを走らせる。`lefthook.yml`はこのリポジトリに無い
- `.claude/rules/shared/scripts-authoring.md`の対象は`.claude/hooks/**`・`.lefthook/**`等で、`scripts/`は対象に入らない。今回はbashでなくPOSIX shで書くことを要件（REQ-001・REQ-004）が求める
- `.claude/rules/shared/code-comments.md`により、コード中のコメントは英語で書く
- 開発環境（`.devcontainer/devcontainer.json`のベースイメージ`javascript-node:1-22-bookworm`）では`/bin/sh`が`dash`を指すので、`sh scripts/...`でそのままPOSIX shとして動かせる

## Proposed Implementation

### 1. `scripts/greet.sh`を足す（REQ-001・REQ-002・REQ-003）

- 1行目を`#!/bin/sh`にする。英語のコメントで、何をするスクリプトかを1〜2行書く
- 引数の個数`$#`で分ける。`$# -gt 0`なら`name=$1`、そうでなければ`name=world`にする（要件のOQ-1の既定の扱い: 空文字でも引数として渡されたなら`Hello, !`を出す。OQ-2: 2つ目以降の引数は無視する）
- 出力は`printf 'Hello, %s!\n' "$name"`で出す。`echo`は使わない（TS-1。`echo`の実装差と、名前に`-n`や`\`が入るときの差を避ける）
- `[[ ]]`・配列・`local`・`echo -e`・`$'...'`・`function`のキーワード等のbashismを使わない
- 終了コードは`printf`の結果のまま（正常なら0）で、明示の`exit`は置かない

本体の形（参考）:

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

### 2. `scripts/greet.test.sh`を足す（REQ-004・REQ-005）

- 1行目を`#!/bin/sh`にし、POSIX shの範囲で書く（TS-2）
- `$0`から自分の置き場所を求め（`dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)`）、`"$dir/greet.sh"`を対象にする。実行時のカレントディレクトリがリポジトリの根でなくても動く（TS-3）
- 1つの場合を確かめる関数`check`を置く。引数は「場合の名前」「期待する出力（末尾の改行を含む）」と、`greet.sh`へ渡す引数
  - 実際の出力と終了コードは`check_out=$(sh "$script" "$@"; printf 'x%s' "$?")`で、出力の後ろに番兵の文字`x`と終了コードを付けて取る。`check_status=${check_out##*x}`で終了コードを、`check_actual=${check_out%x*}`で出力を切り分ける。番兵があるので、コマンド置換が落とす末尾の改行まで比べられる（TS-4）
  - 終了コードが0であることも確かめる（REQ-002・REQ-003の「終了コード0で終わる」）
  - 期待値と一致し終了コードが0なら成功。そうでなければ、場合の名前・期待値・実際の出力・終了コードを標準エラー出力に出し、失敗の数を1増やす。期待値と実際の出力は改行が見えるよう`printf '%s'`で囲んで出す
  - 関数の中の変数は`local`を使わずに、名前の衝突しない接頭辞（例: `check_`）を付ける
- 確かめる場合（要件のExample Mappingから）:
  - 名前を渡す: `check 'with a name' "Hello, Alice!$nl" Alice`
  - 引数無し: `check 'without an argument' "Hello, world!$nl"`
  - 期待値の末尾の改行は、改行1文字だけを持つ変数（`nl='`と次の行の`'`で囲んだ文字列）を連結して作る。`"$(printf 'Hello, Alice!\n')"`のようにコマンド置換で作ると末尾の改行が落ちるので使わない
- すべて終えた後、失敗の数が0なら終了コード0、そうでなければ1で終わる（REQ-005）
- `set -e`は使わない（失敗した場合があっても残りの場合を確かめ続けるため）
- コメントは英語で書く

### 3. 実行の権限

- 両ファイルに`chmod +x`を付けてコミットする（要件のOQ-3の既定の扱い）。受け入れの条件は`sh`経由で動かすので、権限が無くても条件は満たす

### 4. リスクと戻し方

- 新しい2ファイルを足すだけで、既存のファイル・公開のインターフェース・CIは変えない。データの移行も無い
- 戻すときは、そのコミットをrevertすれば足りる

### 作業の順

- [ ] `scripts/greet.test.sh`を先に書き、`scripts/greet.sh`が無い状態で`sh scripts/greet.test.sh`が0でない終了コードで終わることを確かめる
- [ ] `scripts/greet.sh`を書き、`sh scripts/greet.test.sh`が終了コード0で終わることを確かめる
- [ ] 両ファイルに実行の権限を付ける
- [ ] Verificationの確かめをすべて行い、結果を記録する
- [ ] `git-spice-workflow` skillに従い、`feat`のコミットにする

## Non-Goals

- CI（`.github/workflows/ci.yml`）やlefthookへの`scripts/greet.test.sh`の組み込み（要件のOut Of Scope。`lefthook-ci-placement`ルールではテストはCIに入れるものだが、要件が今回の範囲から外している）
- テストを一括で動かす仕組みを作ること（要件のOQ-4）
- `--help`・言語の切り替え等のオプション、引数の検証・エスケープ
- 空文字の引数・2つ以上の引数の扱いを仕様として決めること、それをテストで確かめること（要件のOQ-1・OQ-2。実装は既定の扱いに従うが、テストには入れない）
- `README.md`・`ARCHITECTURE.md`等への使い方の追記
- shellcheck等の静的解析の道具を新しく入れること

## Verification

リポジトリの根で次を行う。

| 確かめ | 手順 | 期待する結果 | 要件 |
| --- | --- | --- | --- |
| AC-1 | `sh scripts/greet.sh Alice \| od -c` と `sh scripts/greet.sh Alice; echo "exit=$?"` | バイト列がちょうど`Hello, Alice!\n`、`exit=0` | REQ-002 |
| AC-2 | `sh scripts/greet.sh \| od -c` と `sh scripts/greet.sh; echo "exit=$?"` | バイト列がちょうど`Hello, world!\n`、`exit=0` | REQ-003 |
| AC-3 | `sh scripts/greet.test.sh; echo "exit=$?"` | `exit=0` | REQ-004・REQ-005 |
| AC-4 | `head -n 1 scripts/greet.sh scripts/greet.test.sh`、`dash scripts/greet.test.sh; echo "exit=$?"`、両ファイルを読んでbashism（`[[`・配列・`local`・`echo -e`・`$'...'`・`function`）が無いかを見る | 両ファイルの1行目が`#!/bin/sh`、`dash`でも`exit=0`、bashismが無い（`dash`が無い環境では、要件のAC-4のとおりコードを読んで確かめる） | REQ-001・REQ-004 |
| AC-5 | 手元だけで`scripts/greet.sh`の`printf`を一時的に`Hello %s\n`に変え、`sh scripts/greet.test.sh; echo "exit=$?"`を実行した後、`git checkout -- scripts/greet.sh`（またはコミット前なら元の文に戻す）で戻す | 0でない終了コード、標準エラー出力に失敗した場合の名前・期待値・実際の出力が出る。誤った変更はコミットしない | REQ-005 |
| 末尾の改行 | 手元だけで`printf`の`\n`を一時的に外し、`sh scripts/greet.test.sh; echo "exit=$?"`を実行した後に戻す | 0でない終了コード | REQ-005（TS-4） |
| 別のカレントディレクトリ | `cd /tmp && sh <リポジトリの根>/scripts/greet.test.sh; echo "exit=$?"` | `exit=0` | TS-3 |
| Markdownのlint | `npx --yes markdownlint-cli2@0.24.2 "**/*.md"` | エラーが無い（この計画と要件の文書を含む） | - |

要件の対応表:

| ID | Status |
| --- | --- |
| REQ-001 | covered |
| REQ-002 | covered |
| REQ-003 | covered |
| REQ-004 | covered |
| REQ-005 | covered |

- REQ-001: Proposed Implementationの1、VerificationのAC-4
- REQ-002: Proposed Implementationの1、VerificationのAC-1・AC-3
- REQ-003: Proposed Implementationの1、VerificationのAC-2・AC-3
- REQ-004: Proposed Implementationの2、VerificationのAC-3・AC-4
- REQ-005: Proposed Implementationの2、VerificationのAC-3・AC-5・末尾の改行

## Decision Log

- 2026-12-31: `Spec:`行には`docs/design/specs/greet-script`を書いた。build-basicの流れで設計の文書は作らないが、この計画が基づく要件の文書（`docs/design/specs/greet-script/requirements.md`）がそのディレクトリにあり、同じPRに入るため
- 2026-12-31: 引数の有無は`$#`で分け、空文字の引数でも`Hello, !`を出す。2つ目以降の引数は無視する。要件のOQ-1・OQ-2の既定の扱いに合わせた。テストでは確かめない
- 2026-12-31: テストは出力の後ろに番兵の文字を付けて比べる方式にした。`od`等の外部の道具に頼らずにPOSIX shだけで末尾の改行まで比べられ、失敗したときの期待値と実際の出力もそのまま出せるため
- 2026-12-31: テストは`greet.sh`の終了コードが0であることも確かめる。REQ-002・REQ-003が「終了コード0で終わる」ことを求めているため
- 2026-12-31: テストで`set -e`を使わない。1つの場合が失敗しても残りの場合を確かめ続け、失敗したすべての場合を標準エラー出力に出すため
- 2026-12-31: テストの期待値の末尾の改行は、改行1文字の変数を連結して作る。コマンド置換で作ると末尾の改行が落ち、期待値と実際の出力が合わなくなるため
- 2026-12-31: `Post-merge Checks`の節は作らない。すべての確かめがmainへのマージ前に手元でできるため
