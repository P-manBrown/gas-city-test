# validate_build_artifact.pyがgc.buildのスキーマを見つけられない、または古いスキーマを読む

- **Status:** Open
- **Priority:** Medium
- **Category:** Bug
- **Area:** .gc/scripts/validate_build_artifact.py, .gc/scripts/checks/build-artifact-valid.sh, schemas/build
- **Detected:** 2026-12-12
- **Description:** rigの`.gc/scripts/validate_build_artifact.py`は、スキーマの探索の起点`SCHEMA_ROOT`を自身の位置から相対（`parents[2] / "schemas" / "build"`）で決めている。そのため`schemas/build`が見つからない、または見つかっても古い内容になり、`build-artifact-valid.sh`がgc.buildの各スキーマで失敗する。環境変数`GC_BUILD_SCHEMA_ROOTS`でパックのキャッシュを指すと通る。
- **Impact:** gc.buildのartifactの検証が、スキーマの探索先の状態に左右されて失敗する。失敗の原因が「artifactの不備」ではなく「スキーマが見つからない・古い」ことなので、原因の切り分けが難しい。回避には`GC_BUILD_SCHEMA_ROOTS`の手動設定が要る。
- **Proposed Resolution:** 基準のスキーマの探索先を、パックのキャッシュ（最新のスキーマ）へ確実に解決するようにする。または、`schemas/build`が無い・古いときに、原因が分かるエラーにする。あわせて、`GC_BUILD_SCHEMA_ROOTS`無しで`build-artifact-valid.sh`が通ることを確かめるテストを足す。
- **Related:** —
