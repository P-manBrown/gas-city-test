# シェルスクリプトのテストがCIで走らず、必須のチェックになっていない

- **Status:** Open
- **Priority:** Medium
- **Category:** Test
- **Area:** .github/workflows/ci.yml, scripts/
- **Detected:** 2027-01-01
- **Description:** .claude/rules/shared/lefthook-ci-placement.md は、テストをCIに入れ、まとめ役のジョブ checks だけを必須のチェックにすると決めている。しかし今の .github/workflows/ci.yml には markdownlint のジョブしか無く、checks のジョブも無い。そのため scripts/greet.test.sh などのシェルスクリプトのテストはCIで走らない。
- **Impact:** シェルスクリプトを壊す変更がテストを通らないままマージされうる。テストは手元で走らせた時にしか効かず、必須のチェックが決まりどおりに1つにまとまっていない。
- **Proposed Resolution:** CIのワークフローに scripts/ 以下のシェルスクリプトのテスト（*.test.sh）を走らせるジョブを足し、まとめ役のジョブ checks を作って、checks だけを必須のチェックにする。同じPRで lefthook にも要るかを確かめる。
- **Related:** PR #302（greet-script、scripts/greet.sh と scripts/greet.test.sh を足す。CIへのつなぎ込みは範囲外とした）, docs/design/specs/greet-script/
