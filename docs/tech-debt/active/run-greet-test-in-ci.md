# scripts/greet.test.shをCIで走らせ、まとめ役のchecksジョブを必須チェックにする

- **Status:** Open
- **Priority:** Medium
- **Category:** Test
- **Area:** `scripts/greet.test.sh`、`.github/workflows/ci.yml`
- **Detected:** 2026-12-29
- **Description:** `scripts/greet.test.sh`はCIで走っておらず、`.github/workflows/ci.yml`にはMarkdownのlintのジョブしかない。まとめ役のジョブ`checks`も無く、必須のチェックになっていない。
- **Impact:** `scripts/greet.sh`を壊す変更がテストに検知されないままマージされうる。まとめ役の`checks`ジョブが無いと、中身を確かめるチェックを増やしても必須のチェックとして強制できない。
- **Proposed Resolution:** `ci.yml`に`scripts/greet.test.sh`を走らせるジョブを追加し、中身を確かめる全ジョブのまとめ役として`checks`ジョブを置く。ブランチ保護で必須のチェックを`checks`だけにする。
- **Related:** `.claude/rules/shared/lefthook-ci-placement.md`
