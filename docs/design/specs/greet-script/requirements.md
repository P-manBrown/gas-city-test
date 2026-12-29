---
schema: gc.build.requirements.v1
workflow:
  id: gct-0xs
  formula: superpowers-build
methodology:
  pack: superpowers
  name: superpowers-brainstorming
producer:
  formula: superpowers-brainstorming
  stage: write-requirements-spec
  attempt: 1
status: approved
trace:
  upstream:
    - path: beads/gct-7m4
      hash: bead:gct-7m4
      ids: [REQ-001, REQ-002, REQ-003]
    - path: docs/design/specs/greet-script/brainstorming/design-candidate.md
      hash: sha256:e2f41483bd80c4e8b7ad2af25e2bf5578179c186df79d5f19d2eac9a54ec2278
      ids: [REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009]
    - path: docs/design/specs/greet-script/brainstorming/approval-summary.md
      hash: sha256:6df3c41c94e03beb02bd4bb68e91d9373a55e682fa9d8347bfcb2f90ae2ebaa3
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
    - id: REQ-006
      status: covered
    - id: REQ-007
      status: covered
    - id: REQ-008
      status: covered
    - id: REQ-009
      status: covered
---

# 要求の仕様: greet-script

- 対象の bead: `gct-7m4`
- 設計候補（承認済み）: `docs/design/specs/greet-script/brainstorming/design-candidate.md`
- 承認の記録: `docs/design/specs/greet-script/brainstorming/approval-summary.md`（`gct-w69`、autonomous、iteration 1）
- 置き場所: このプロジェクトの決まり（`plans-maintenance.md`）で設計は `docs/design/specs/<slug>/` に置く。そのため、この文書を設計の文書として扱い、`docs/superpowers/specs/` へは写さない

## Problem Statement

リポジトリには、名前を受けて挨拶を出すスクリプトがまだ無い（`scripts/` も無い）。対象の bead `gct-7m4` は、POSIX sh のスクリプト `scripts/greet.sh` と、その振る舞いを確かめる POSIX sh のテスト `scripts/greet.test.sh` を求めている。

テストを足すだけでは、テストを走らせる仕組みがどこにも無く、壊れても気づけない。プロジェクトの決まり（`.claude/rules/shared/lefthook-ci-placement.md`）は、テストが通るかの確かめを CI に入れるとしている。そこで、承認された設計（案 B）に従い、スクリプトとテストを足し、`.github/workflows/ci.yml` にテストを走らせるジョブを 1 つ足す。

## W6H

- Who（誰が）: このリポジトリで作業する開発者・エージェントがスクリプトを走らせる。CI（GitHub Actions）が PR ごとにテストを走らせる
- What（何を）: `scripts/greet.sh`（挨拶を出す）、`scripts/greet.test.sh`（4 つの場合を確かめる）、`ci.yml` のジョブ `greet-test`
- When（いつ）: スクリプトは手で走らせたとき。テストは手で走らせたときと、PR の CI
- Where（どこで）: dev container（`/bin/sh` は dash）と、CI の `ubuntu-latest`（`/bin/sh` は dash）
- Why（なぜ）: 対象の bead `gct-7m4` の要求を満たし、足したテストが PR ごとに実際に走るようにするため
- How（どうやって）: POSIX sh と POSIX の標準のコマンドだけで書く。名前は `${1:-world}`、出力は `printf 'Hello, %s!\n' "$name"`。テストは `sh` 経由で `greet.sh` を呼び、期待する出力と比べる
- How much（どれだけ）: 新しいファイル 2 つと、`ci.yml` へのジョブ 1 つ。新しい道具は入れない

## User Stories

- 開発者として、`sh scripts/greet.sh Alice` を走らせて `Hello, Alice!` を得たい。名前を渡して挨拶を出せるように
- 開発者として、引数を渡さずに `sh scripts/greet.sh` を走らせて `Hello, world!` を得たい。名前が無くても決まった挨拶が出るように
- 開発者として、`sh scripts/greet.test.sh` を走らせ、スクリプトが期待どおりに動くかを 1 つのコマンドで確かめたい
- PR を見る人として、PR の CI でテストが走るのを見て、スクリプトが壊れていないと分かりたい

## Technical Stories

- `scripts/greet.sh` は `#!/bin/sh` と `set -eu` で始め、bash の機能を使わない。`echo` は名前の `\` や `-n` の扱いがシェルで違うので使わず、`printf` で出す
- `scripts/greet.test.sh` はテストの道具を使わず、POSIX sh だけで書く。自分の置き場所を `script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)` で求め、`sh "$script_dir/greet.sh" ...` で呼ぶ。実行のビットやシバンに頼らず、どのディレクトリから走らせても動く
- テストは 1 つの場合ごとに、得た出力と期待する出力を比べる関数を 1 つ持つ。合えば標準出力へ `ok - <場合の名前>`、違えば `not ok - <場合の名前>` と、期待と実際を標準エラー出力へ出し、失敗を数える。最後に失敗が 1 つでもあれば終了コード 1、無ければ 0 で終わる
- `ci.yml` にジョブ `greet-test`（name: `Test greet script`）を足す。手順は、既存のジョブと同じピン留めの `actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1`（`persist-credentials: false`）の後に `sh scripts/greet.test.sh`。既存の `markdownlint` のジョブは変えない
- 2 つのスクリプトは実行のビットを付けてコミットする（git の mode `100755`）
- コード中のコメントは英語で書く（`.claude/rules/shared/code-comments.md`）

### テストの期待

- 自動のテストは `scripts/greet.test.sh` の 4 つの場合（Example Mapping の例 1〜4）。CI のジョブ `greet-test` で PR ごとに走る
- テストが失敗を検知できることは、実装の作業の中で手で確かめる。例えば `greet.sh` の文言を一時的に変えてテストを走らせ、`not ok` と終了コード 1 になることを見てから元に戻す。この確かめの変更はコミットしない
- リポジトリの根以外のディレクトリから走らせる確かめ、`dash` で走らせる確かめ、mode の確かめは、実装の作業の中で手で行う

## Behavior Requirements

- **REQ-001**: `scripts/greet.sh` は、最初の引数を名前として `Hello, <name>!` を 1 行で標準出力へ出す（`gct-7m4`）
- **REQ-002**: `scripts/greet.sh` は、引数が無いとき `Hello, world!` を出す（`gct-7m4`）
- **REQ-003**: POSIX sh のテスト `scripts/greet.test.sh` があり、REQ-001 と REQ-002 の場合を確かめる（`gct-7m4`）
- **REQ-004**: 最初の引数が空の文字列のときは、名前が無いとみなして `Hello, world!` を出す（設計の「決定」。`Hello, !` は挨拶として意味を持たないため）
- **REQ-005**: 名前はそのまま 1 つの値として出す。空白を含む名前を分けず、`\` や `-` で始まる文字列も解釈せずに出す。2 つ目より後の引数は無視する。どの場合も終了コードは 0
- **REQ-006**: `scripts/greet.test.sh` は、引数無し・`Alice`・`Mary Ann`・空の文字列の 4 つの場合を確かめる。どのディレクトリから走らせても動き、`greet.sh` は `sh` 経由で呼ぶ。場合ごとに `ok` / `not ok` を出し、失敗が 1 つでもあれば終了コード 1、無ければ 0
- **REQ-007**: `.github/workflows/ci.yml` のジョブ `greet-test` が、PR ごとに `sh scripts/greet.test.sh` を走らせる
- **REQ-008**: 2 つのスクリプトは POSIX sh と POSIX の標準のコマンドだけを使い、コメントは英語で、git の mode は `100755`
- **REQ-009**: 足した・変えた Markdown を含め、CI の markdownlint（`npx --yes markdownlint-cli2@0.24.2 "**/*.md"`）が通る

## Example Mapping

規則: 最初の引数が空でない文字列なら、それを名前にする（REQ-001、REQ-005）

- 例 2: `sh scripts/greet.sh Alice` → `Hello, Alice!`
- 例 3: `sh scripts/greet.sh 'Mary Ann'` → `Hello, Mary Ann!`
- 例 5: `sh scripts/greet.sh Alice Bob` → `Hello, Alice!`（2 つ目の引数は無視）
- 例 6: `sh scripts/greet.sh -u` → `Hello, -u!`（今回の範囲ではオプションを解かない。`-u` は後の `gct-lf6` が足す）
- 例 7: `sh scripts/greet.sh 'a\nb'` → `Hello, a\nb!`（`\` を解釈しない）

規則: 名前が無ければ `world` にする（REQ-002、REQ-004）

- 例 1: `sh scripts/greet.sh` → `Hello, world!`
- 例 4: `sh scripts/greet.sh ''` → `Hello, world!`

規則: テストは失敗を数えて終了コードで知らせる（REQ-006）

- 例 8: `greet.sh` が期待どおり → 4 行の `ok - ...` と終了コード 0
- 例 9: `greet.sh` の文言が違う → 合わない場合ごとに `not ok - ...` と、期待と実際を標準エラー出力へ出し、終了コード 1

自動のテスト（`greet.test.sh`）が確かめるのは例 1〜4。例 5〜7 は設計が決めた振る舞いの説明で、自動のテストには入れない。

## Acceptance Criteria

| ID | Status | 受け入れの基準 |
| --- | --- | --- |
| REQ-001 | covered | `sh scripts/greet.sh Alice` が `Hello, Alice!` を出し、終了コード 0 |
| REQ-002 | covered | `sh scripts/greet.sh` が `Hello, world!` を出し、終了コード 0 |
| REQ-003 | covered | `scripts/greet.test.sh` があり、引数無しと `Alice` の場合を確かめる |
| REQ-004 | covered | `sh scripts/greet.sh ''` が `Hello, world!` を出す |
| REQ-005 | covered | `sh scripts/greet.sh 'Mary Ann'` が `Hello, Mary Ann!` を出す。`greet.sh` は `echo` を使わず `printf` で出す |
| REQ-006 | covered | `sh scripts/greet.test.sh` が 4 つの場合すべてで `ok` を出し、終了コード 0。`greet.sh` の出力を壊すと終了コード 1。リポジトリの根以外のディレクトリから `sh /path/to/scripts/greet.test.sh` を走らせても通る。`dash scripts/greet.test.sh` でも通る |
| REQ-007 | covered | `ci.yml` の `greet-test` のジョブが PR で走り、通る。既存の `markdownlint` のジョブは変わっていない |
| REQ-008 | covered | 2 つのスクリプトのコメントが英語で、`git ls-files -s scripts/` が 2 つとも mode `100755` を示す。bash の機能・POSIX の外のコマンドを使っていない |
| REQ-009 | covered | `npx --yes markdownlint-cli2@0.24.2 "**/*.md"` が通る |

## Out Of Scope

- `-u` などのオプションの解析（後に続く bead `gct-lf6` の範囲）
- 2 つ目より後の引数を使うこと（無視する）
- `shellcheck`・lefthook の導入
- CI のまとめ役のジョブ `checks` を作ること、GitHub の必須のチェックの設定を変えること。このリポジトリの CI 全体の作り直しで、今回の作業の外。足した `greet-test` は、`checks` ができるまでは必須のチェックにならない（mayor へ提案する）
- `README.md` の更新

## Open Questions

- 無し（人の答えが要る問いは無い）

### リスク

- 足した `greet-test` のジョブは、まとめ役の `checks` が無いので、すぐには必須のチェックにならない。テストが落ちても PR のマージを止めない。もとからある不足で、Out Of Scope に書いたとおり mayor へ提案する
- `gct-lf6` が `-u` を足すと、例 6（`-u` を名前として出す）の振る舞いは変わる。今回のテストは例 6 を確かめないので、`gct-lf6` の作業を妨げない
