# CIがmarkdownlintしか実行せず、POSIX shテストがCIで走らない

- **Status:** Open
- **Priority:** Medium
- **Category:** Test
- **Area:** `.github/workflows/ci.yml`、`lefthook.yml`、`scripts/greet.test.sh`
- **Detected:** 2026-12-13
- **Description:** `.github/workflows/ci.yml`のジョブは`markdownlint`だけである。`scripts/greet.test.sh`などのPOSIX shテストを走らせる`test`ジョブも、必須のチェックをまとめる`checks`ジョブも無い。lefthookの設定（`lefthook.yml`）も無い。
- **Impact:** シェルスクリプトのテストがPRで自動実行されないため、テストが落ちる変更がそのままmainにマージされうる。`lefthook-ci-placement`ルールが求める、テストをCIの必須チェックにする構成を満たさない。
- **Proposed Resolution:** `ci.yml`にPOSIX shテストを走らせる`test`ジョブを追加し、`markdownlint`と`test`をまとめる`checks`ジョブを作って必須のチェックにする。あわせて、変えたファイルだけで確かめられるテストをlefthookのpre-commitに置くかを、`lefthook-ci-placement`ルールに沿って判断し、`lefthook.yml`を用意する。
- **Related:** `.claude/rules/shared/lefthook-ci-placement.md`、PR #72（`scripts/greet.test.sh`を追加）
