# CIがscripts/*.test.shを実行しておらず、checks集約ジョブも無い
- **Status:** Open
- **Priority:** Medium
- **Category:** Test
- **Area:** `.github/workflows/ci.yml`、`scripts/*.test.sh`
- **Detected:** 2026-12-11
- **Description:** CIワークフロー（`.github/workflows/ci.yml`）は`markdownlint`ジョブだけを実行しており、`scripts/*.test.sh`のシェルスクリプトのテストを実行するジョブが無い。必須チェックをまとめて判定する`checks`集約ジョブも無い。
- **Impact:** シェルスクリプトのテストが壊れてもPRのCIで検知できず、回帰がmainへ入る。集約ジョブが無いため、ジョブを追加・改名するたびにブランチ保護の必須チェックの設定を個別に直す必要があり、設定漏れでチェックが素通りする恐れがある。
- **Proposed Resolution:** `scripts/*.test.sh`を実行するジョブをCIに追加する。あわせて、全ジョブの成否をまとめる`checks`集約ジョブを追加し、ブランチ保護の必須チェックを`checks`だけにする。
- **Related:** —
