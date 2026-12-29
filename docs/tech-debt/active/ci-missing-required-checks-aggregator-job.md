# CIに必須チェックのまとめ役ジョブchecksが無い

- **Status:** Open
- **Priority:** Medium
- **Category:** Infrastructure
- **Area:** `.github/workflows/ci.yml`
- **Detected:** 2026-12-29
- **Description:** `.github/workflows/ci.yml`には`markdownlint`ジョブしかなく、全ジョブの結果をまとめる`checks`ジョブが無い。ブランチ保護の必須ステータスチェックを、個々のジョブ名で指定することになる。
- **Impact:** ジョブの追加・改名・条件付きスキップのたびに、ブランチ保護の必須チェックの設定を手で直す必要がある。直し忘れると、必須のはずのチェックが外れたままマージできる。
- **Proposed Resolution:** 他の全ジョブに`needs`で依存し、`if: always()`で全ジョブの成功（またはスキップ）を判定する`checks`ジョブを追加し、ブランチ保護の必須チェックを`checks`だけにする。
- **Related:** —
