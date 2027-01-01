# CIにchecksジョブがなく、シェルテストが実行されていない

- **Status:** Open
- **Priority:** Medium
- **Category:** Infrastructure
- **Area:** .github/workflows/ci.yml
- **Detected:** 2027-01-01
- **Description:** `.github/workflows/ci.yml`にはmarkdownlintのジョブしかない。まとめのジョブ`checks`がなく、テストを実行するジョブもない。`.claude/rules/shared/lefthook-ci-placement.md`は、内容の検査（テストを含む）を1つのworkflowの必須チェックとしてCIに置き、そのworkflowのまとめのジョブ`checks`だけを必須チェックにすると定めている。CIで実行されていないシェルテストは`.claude/skills/plan-completion/scripts/tests/run.sh`と`scripts/greet.test.sh`である（後者はbead gct-actの作業で追加中のため、まだmainにない場合がある）。
- **Impact:** これらのテストを壊す変更が、失敗するチェックが1つもないままマージできる。また、ルールとCIの実態が食い違っており、必須チェックによる品質の担保がルールどおりに機能しない。
- **Proposed Resolution:** `.github/workflows/ci.yml`にシェルテストを実行するジョブを追加し、markdownlintを含むすべての内容のジョブに依存するまとめのジョブ`checks`を追加して、`checks`だけを必須チェックにする。CIを変更するときは、lefthookの変更も要るかを同じPRで確認する（ルールのとおり）。
- **Related:** `.claude/rules/shared/lefthook-ci-placement.md`、`docs/design/specs/greet-script/requirements.md`のREQ-006（そこでは対象外。mainにまだない場合があるためパスのみ記す）
