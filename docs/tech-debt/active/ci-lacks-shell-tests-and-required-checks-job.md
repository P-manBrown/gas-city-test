# CIがシェルテストを実行せず、必須のchecks集約ジョブも無い

- **Status:** Open
- **Priority:** Medium
- **Category:** Infrastructure
- **Area:** .github/workflows/ci.yml、scripts/*.test.sh
- **Detected:** 2026-12-12
- **Description:** CI（`.github/workflows/ci.yml`）はmarkdownlintのジョブだけを実行する。`scripts/*.test.sh`などのシェルテストを実行するジョブが無い。また、ブランチ保護で必須にできるchecks集約ジョブも無い。
- **Impact:** シェルテストが壊れても、PRのCIで検知できずmainにマージされる。ジョブが増えたときに、ブランチ保護の必須checksへ個々のジョブを登録し続ける必要があり、登録漏れで検査を素通りするおそれがある。
- **Proposed Resolution:** `scripts/*.test.sh`を実行するジョブを`ci.yml`に追加する。あわせて、全ジョブの成功を確認する集約ジョブ（`needs`と`if: always()`で結果を判定する）を追加し、ブランチ保護の必須checksをこの集約ジョブに一本化する。
- **Related:** —
