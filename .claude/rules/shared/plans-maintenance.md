---
paths:
  - "docs/design/plans/**/*.md"
---

# plans運用方針

## 構成

- planファイルの先頭（見出しの直後）に`Spec:`行を置き、そのplanが基づく設計のディレクトリのパスをリポジトリの根から書く
- 設計が無いplanは`Spec: N/A`と書き、同じ行に続けて設計が無い理由を書く
- `Decision Log`の節を持つ
- mainへのマージ後でないと確かめられない項目があるplanは、`Post-merge Checks`の節を持つ。そういう項目が無いplanには、この節を作らない

## 保存ルール

- planは`docs/design/plans/active/<slug>.md`に置く
- 設計（spec）は`docs/design/specs/<slug>/`のディレクトリに置く
- ファイル名・ディレクトリ名は、内容が分かる英語kebab-caseにする
- 内容は日本語で記述する

## 各セクションの用途

- `Post-merge Checks`: mainにマージされた後でないと確かめられない項目だけを書く。完了の処理での判定と記録は`plan-completion` skillに従う
- `Decision Log`: 決定事項とその理由を記録する。設計判断があれば、ユーザーの同意の有無にかかわらず、決めた事と理由を書く。エージェントが作業の途中で判断に迷って自分で決めた場合も含める。次の作業に移る前にその場で追記する

## PRとの対応

- planとPRの対応は、PR本文のRelated DocumentsのPlan行で持つ。印の書き方は`plan-completion` skillに従う
- 別のplanの作業は、できるだけそのplanのブランチで行う
- 別のplanの作業をした、または自分の作業が別のplanに影響してそのplanを更新したら、そのPRのRelated Documentsに、そのplanを指すPlan行を足す
