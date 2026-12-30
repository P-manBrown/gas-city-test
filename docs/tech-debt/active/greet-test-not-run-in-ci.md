# CIが`scripts/greet.test.sh`を実行していない

- **Status:** Open
- **Priority:** Medium
- **Category:** Infrastructure
- **Area:** .github/workflows/ci.yml, scripts/greet.test.sh
- **Detected:** 2026-12-30
- **Description:** 本rigのCI（`.github/workflows/ci.yml`）はmarkdownlintのみを実行しており、`scripts/greet.test.sh`を実行するジョブが無い。`scripts/greet.test.sh`は、PR #250（ブランチ`feat/greet-script`、発見時点で未マージ）で`scripts/greet.sh`とともに追加されたPOSIX shのテストである。
- **Impact:** `.claude/rules/shared/lefthook-ci-placement.md`は、「テストが通ること」をCIの必須チェック（集約ジョブのchecks）に含めるよう求めている。該当ジョブが無いため、`scripts/greet.sh`を壊す変更が、すべてのチェックが成功のままマージされ得る。
- **Proposed Resolution:** `.github/workflows/ci.yml`に`sh scripts/greet.test.sh`を実行するジョブを追加し、集約ジョブのchecksに含める。
- **Related:** PR #250
