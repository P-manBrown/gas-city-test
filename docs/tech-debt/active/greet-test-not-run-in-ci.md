# scripts/greet.test.shをCIで実行していない

- **Status:** Open
- **Priority:** Medium
- **Category:** Test
- **Area:** `.github/workflows/ci.yml`、`scripts/greet.test.sh`
- **Detected:** 2026-12-13
- **Description:** `ci.yml`はmarkdownlint（`Lint Markdown`ジョブ）だけを実行しており、`scripts/greet.test.sh`のテストをCIで実行するジョブが無い。
- **Impact:** テストがCIで実行されないため、`greet`関連の変更でテストが失敗していてもPRのチェックで検知できず、回帰がmainに入る恐れがある。
- **Proposed Resolution:** `ci.yml`に`scripts/greet.test.sh`を実行するジョブを追加する。
- **Related:** —
