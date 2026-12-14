# build-artifact検証がrig内でスキーマ（schemas/build）を見つけられず、全てのgc.build.*.v1スキーマで失敗する

- **Status:** Open
- **Priority:** Medium
- **Category:** Infrastructure
- **Area:** `.gc/scripts/validate_build_artifact.py`、`schemas/build`（リポジトリに存在しない）
- **Detected:** 2026-12-13
- **Description:** リグの`.gc/scripts/`の下の検証のスクリプトは、スキーマの置き場所として`<rig>/schemas/build`を探す。このリポジトリには`schemas/build/`が無いため、`gc.build.plan.v1`をはじめとする全ての`gc.build.*.v1`スキーマで`unknown build artifact schema`になり、検証が失敗する。`GC_BUILD_SCHEMA_ROOTS`にパックの`gascity/schemas/build`（`~/.gc/caches/.../gascity/schemas/build`）を渡せば通る。
- **Impact:** 計画・仕様などのbuild artifactの検証が、そのままでは常に失敗する。ワーカーごとに環境変数を手で渡す回避策が必要で、渡し忘れると検証の失敗をartifactの不備と取り違えるおそれがある。
- **Proposed Resolution:** スキーマの置き場所をリグから解決できるようにする。パックの`schemas/build`をリグの既定の検索先に加えるか、リグに`schemas/build`を置く。どちらにするかは未定。
- **Related:** `docs/design/specs/greet-script/plan-review-apply-summary.md`、`docs/design/specs/greet-script/spec-feedback-apply-iteration-1-attempt-1.md`
