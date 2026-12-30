# 完了の処理の E2E が使う計画

Spec: N/A（my-city の E2E が完了の処理を流すためだけに置く計画で、設計は無い）

my-city の `test/e2e/flow-routing.full.e2e.test.ts` が、この計画の完了の処理を City の流れ（`implement`）に渡し、計画を `docs/design/plans/completed/` へ移す PR が開く事を確かめる。その PR は E2E の後片付けで閉じるので、この計画は `active/` に残り続ける。

この計画を指す PR は無い。そのため `plan-completion` の判定のスクリプトはこの計画を完了とも印の抜けとも数えず、ほかの E2E の結果を変えない。

## 作業

- [x] 置くだけで、作業は無い

## Decision Log

- 2026-12-29: my-city の flow-routing の計画の E2E のために置いた
  - 書き写さない: my-city の E2E のためにこの計画を置いた経緯だけで、恒久的な決定や教訓ではなく、ほかのドキュメントに残す内容が無い
