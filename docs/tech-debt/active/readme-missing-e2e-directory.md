# README.mdがe2e/ディレクトリの中身と書き込む主体を説明していない

- **Status:** Open
- **Priority:** Low
- **Category:** Documentation
- **Area:** README.md, e2e/
- **Detected:** 2026-12-30
- **Description:** `e2e/`はmainに存在し、ランごとのサブディレクトリ（`8ef10a/`・`b71683/`）に`a.md`・`b.md`・`x.md`・`x-2.md`が入っている。これらは試しの実行ごとに`p-man-brown-test[bot]`が`test: e2e/<id>/<file>.md`のcommit（PR経由）で追加している。一方`README.md`は、リポジトリの目的と種のcommitしか説明しておらず、`e2e/`が何を置く場所か、誰（何）が書き込むかが書かれていない
- **Impact:** 初めて読む人が`e2e/`を不要なゴミ、または手で編集してよいものと誤解し、誤って消したり編集したりする恐れがある。READMEの「試しのPRとブランチは1回ごとにcloseして削除する」という記述とも、mainに残り続ける`e2e/`の実態が食い違っていて、運用の理解を妨げる
- **Proposed Resolution:** `README.md`に`e2e/`の節を足し、(1) 試しの実行ごとに作られるサブディレクトリを置く場所である事、(2) 書き込むのはテスト用のbotで、人は手で編集しない事、(3) 残す・消すの方針、を書く。あわせて、既存の「PRとブランチはcloseして削除する」の記述との関係を整理する
- **Related:** gctest-6e7bbf-debt
