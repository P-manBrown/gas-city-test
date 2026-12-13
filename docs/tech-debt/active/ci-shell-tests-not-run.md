# CIがmarkdownlintしか実行せず、シェルテストがCIで走らない

- **Status:** Open
- **Priority:** Medium
- **Category:** Test
- **Area:** `.github/workflows/ci.yml`、`.claude/skills/plan-completion/scripts/tests/run.sh`、今後追加されるシェルテスト
- **Detected:** 2026-12-13
- **Description:** 必須チェックのCIワークフロー（`.github/workflows/ci.yml`）のジョブは`markdownlint`だけで、リポジトリ内のシェルテスト（`.claude/skills/plan-completion/scripts/tests/run.sh`や、`scripts/greet.test.sh`などの今後追加されるもの）を実行するジョブが無い。
- **Impact:** シェルテストはローカルで実行しない限り走らず、壊れたスクリプトがPRのチェックを通ってmainにマージされうる。テストを書いても回帰の検知に使われない。
- **Proposed Resolution:** `ci.yml`にシェルテストを実行するジョブを追加し、必須チェックに含める。
- **Related:** —
