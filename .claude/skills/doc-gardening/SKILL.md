---
name: doc-gardening
description: `ARCHITECTURE.md`・`docs/decisions/`・`docs/design/plans/`・`docs/tech-debt/`の記述が実装・実際の状態から乖離（陳腐化）していないかを検知し、修正案を提示するスキル。「ドキュメントの陳腐化をチェックして」「doc-gardeningを実行して」「このブランチの変更の範囲でdoc-gardeningして」「差分の範囲でドキュメントの陳腐化をチェックして」等の指示があった場合に使用する。
---

# doc-gardening

既存のドキュメントの陳腐化（実装・実際の状態との乖離）を検知する。書式・必須項目等の形式的な規約準拠は`check-docs.sh`（lefthook pre-commit）が機械的に検証するため、このスキルでは対象としない。

## 対象と参照先

各対象について、記述内容が実コード・実際の状態と矛盾していないかを検出する。対象がディレクトリの場合は配下の全ファイルを確認する。基準ファイルは、その対象が何を記述すべきかを把握するために参照する。

- `ARCHITECTURE.md`（基準: `.claude/rules/shared/architecture-md-maintenance.md`）
- `docs/decisions/`（基準: `.claude/rules/shared/decisions-maintenance.md`）
- `docs/design/plans/`（基準: `.claude/rules/shared/plans-maintenance.md`）
- `docs/tech-debt/`（基準: `.claude/rules/shared/tech-debt-maintenance.md`）

## 手順

- 検出した不整合を一覧化し、それぞれについてどう直すべきか修正案を提示する
- 調査中に、今すぐ対応しないが将来問題化しうる技術的負債・設計上の妥協に気づいた場合、`tech-debt-tracker` skillの手順で記録する

## 差分の範囲で確かめるとき

差分の範囲を頼まれたときは、「対象と参照先」の全体を読む代わりに次を行う。

- 差分は、親のブランチ（スタックに積んだブランチなら1つ下のブランチ、無ければ`main`）との分かれ目から`HEAD`までのコミット済みの変更とする
- 差分から、変えたファイルの場所と、足した・消した・名前を変えたシンボル（クラス・モジュール・台本・コマンドの名前）を書き出す
- 書き出したもので`ARCHITECTURE.md`・`docs/decisions/`・`docs/tech-debt/active/`・`docs/design/`を検索し、当たった所だけを読んで、今の変更と食い違っていないかを確かめる
- `ARCHITECTURE.md`は、検索で当たらなくても毎回全部読む。名前に出ない変更（層の境目を越える呼び出し、新しい横断的な仕組み等）を拾う
- 差分で直したtech-debtが`docs/tech-debt/active/`に残っていないかを確かめる。残っていれば`tech-debt-tracker` skillの手順で扱いを終える
- 食い違いは同じブランチで直す。直してよい物は「変更範囲」のとおり

## 変更範囲

- 変更してよい対象: `ARCHITECTURE.md`・`docs/decisions/`・`docs/design/plans/`配下のファイル内容修正、`tech-debt-tracker` skill経由での`docs/tech-debt/`への記録・状態更新
- 変更してはいけない対象: 実装コード。不整合の原因がコード側にあってもコードは修正せず、ドキュメント側の追従、またはコードとドキュメントのどちらを直すべきかの提案に留める。コード側修正が必要と判断した場合は自律的に進めず、提案として報告する

## 完了条件

- 検出した不整合の一覧化と、それぞれの修正が完了している
