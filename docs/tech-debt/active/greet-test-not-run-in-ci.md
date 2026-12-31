# scripts/greet.test.sh がCIで走らない

- **Status:** Open
- **Priority:** Medium
- **Category:** Test
- **Area:** .github/workflows/ci.yml, scripts/greet.test.sh
- **Detected:** 2026-12-31
- **Description:** PR #271（ブランチ feat/add-greet-script）が scripts/greet.sh とそのテスト scripts/greet.test.sh を足すが、CI（.github/workflows/ci.yml）は Markdown の lint のジョブだけで、このテストを走らせない。
- **Impact:** .claude/rules/shared/lefthook-ci-placement.md は、テストが通るかはCIに入れて必須のチェックにすると定めるが、守られていない。scripts/greet.sh を壊す変更でテストが落ちてもCIは通り、気付かれずに main へ入る。
- **Proposed Resolution:** .github/workflows/ci.yml に scripts/greet.test.sh を走らせるジョブを足し、lefthook-ci-placement.md のCIの節に従って、まとめ役のジョブ checks だけを必須のチェックにする。同じPRで lefthook にも要るかを確かめる。
- **Related:** PR #271
