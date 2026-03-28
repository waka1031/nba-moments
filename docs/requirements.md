# 要件定義書: NBA 名場面コレクション

## 1. プロジェクト概要

### 1.1 目的
Terraform ハンズオンの学習教材として、AWS 上に Serverless REST API を構築する。
題材として NBA 名場面コレクションアプリを開発し、インフラ構築からアプリ実装までを一気通貫で学ぶ。

### 1.2 スコープ
- AWS インフラの Terraform による構築・管理
- バックエンド API の実装
- フロントエンド UI の実装

---

## 2. システム構成

### 2.1 アーキテクチャ

```
[ CloudFront ]
      ↓
[ S3 (Frontend) ]

[ API Gateway ]
      ↓
[ Lambda ]
      ↓
[ RDS Data API ]
      ↓
[ Aurora Serverless v2 (PostgreSQL) ]
```

### 2.2 技術スタック

| レイヤー | 技術 |
|---------|------|
| フロントエンド | React + Vite |
| 静的ホスティング | S3 + CloudFront |
| API | API Gateway (HTTP API) |
| バックエンド | Node.js 22.x + TypeScript + esbuild |
| データベース | Aurora Serverless v2 (PostgreSQL) |
| DB 接続 | RDS Data API |
| IaC | Terraform（環境ディレクトリ分離型） |

### 2.3 ディレクトリ構成

```
terraform-handson/
├── terraform/
│   ├── environments/
│   │   ├── dev/
│   │   └── prod/
│   └── modules/
├── backend/
│   └── src/
│       └── handlers/
├── frontend/
│   └── src/
├── docs/
├── .gitignore
├── CLAUDE.md
└── README.md
```

### 2.4 環境

| 環境 | 用途 |
|------|------|
| dev | 開発・動作確認 |
| prod | 本番（将来対応） |

---

## 3. 機能要件

### 3.1 MVP（初期リリース）

| # | 機能 | 概要 |
|---|------|------|
| F-001 | 名場面の登録 | 印象に残ったプレーを記録する（選手・チーム・日付・メモ・YouTube URL） |
| F-002 | 名場面の一覧 | 登録した名場面を新しい順にカード形式で一覧表示する |
| F-003 | 名場面の詳細 | 選択した名場面の全情報を表示する（動画埋め込み含む） |
| F-004 | 名場面の編集 | 登録済みの名場面を修正する |
| F-005 | 名場面の削除 | 不要な名場面を削除する |

### 3.2 将来拡張（MVP 後）

| # | 機能 | 概要 |
|---|------|------|
| F-006 | 選手で絞り込み | 特定選手の名場面だけ表示する |
| F-007 | チームで絞り込み | 特定チームの名場面だけ表示する |
| F-008 | シーズン別表示 | シーズンごとにグループ化して表示する |
| F-009 | タグ付け | 「ダンク」「ブザービーター」等のタグで分類する |

---

## 4. 画面一覧

### 4.1 MVP

| # | 画面名 | パス | 概要 | 対応機能ID |
|---|--------|------|------|-----------|
| S-001 | 名場面一覧 | / | 名場面をカード形式で一覧表示。各カードから詳細・削除が可能 | F-002, F-005 |
| S-002 | 名場面登録 | /moments/new | フォーム入力で新規登録。登録後は一覧に遷移 | F-001 |
| S-003 | 名場面詳細 | /moments/{id} | 全情報 + YouTube 動画埋め込み表示 | F-003 |
| S-004 | 名場面編集 | /moments/{id}/edit | フォームで編集。更新後は詳細に遷移 | F-004 |

### 4.2 画面遷移

```
[一覧 S-001]
  ├─ 「新規登録」ボタン → [登録 S-002] → 登録完了 → [一覧 S-001]
  ├─ カードクリック    → [詳細 S-003]
  │                      ├─ 「編集」ボタン → [編集 S-004] → 更新完了 → [詳細 S-003]
  │                      └─ 「戻る」      → [一覧 S-001]
  └─ 「削除」ボタン    → 確認ダイアログ → 削除完了 → [一覧 S-001]
```

---

## 5. API 設計

### 5.1 エンドポイント一覧

| メソッド | パス | 機能 | 対応機能ID |
|---------|------|------|-----------|
| POST | /moments | 名場面を登録 | F-001 |
| GET | /moments | 名場面の一覧取得 | F-002 |
| GET | /moments/{id} | 名場面の詳細取得 | F-003 |
| PUT | /moments/{id} | 名場面を更新 | F-004 |
| DELETE | /moments/{id} | 名場面を削除 | F-005 |

### 5.2 リクエスト/レスポンス例

#### POST /moments（登録）

リクエスト:
```json
{
  "title": "レブロンの逆転ダンク",
  "player": "LeBron James",
  "team": "Los Angeles Lakers",
  "moment_date": "2026-03-20",
  "youtube_url": "https://www.youtube.com/watch?v=xxxxx",
  "comment": "第4Q残り30秒、同点からのアリウープ。会場が揺れた"
}
```

レスポンス:
```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "title": "レブロンの逆転ダンク",
  "player": "LeBron James",
  "team": "Los Angeles Lakers",
  "moment_date": "2026-03-20",
  "youtube_url": "https://www.youtube.com/watch?v=xxxxx",
  "comment": "第4Q残り30秒、同点からのアリウープ。会場が揺れた",
  "created_at": "2026-03-20T15:30:00Z",
  "updated_at": "2026-03-20T15:30:00Z"
}
```

#### GET /moments（一覧）

レスポンス:
```json
{
  "moments": [
    {
      "id": "550e8400-e29b-41d4-a716-446655440000",
      "title": "レブロンの逆転ダンク",
      "player": "LeBron James",
      "team": "Los Angeles Lakers",
      "moment_date": "2026-03-20",
      "youtube_url": "https://www.youtube.com/watch?v=xxxxx",
      "comment": "第4Q残り30秒、同点からのアリウープ。会場が揺れた",
      "created_at": "2026-03-20T15:30:00Z",
      "updated_at": "2026-03-20T15:30:00Z"
    }
  ]
}
```

---

## 6. データ設計

### 6.1 moments テーブル

| カラム | 型 | 制約 | 説明 |
|--------|-----|------|------|
| id | UUID | PK, DEFAULT gen_random_uuid() | 一意識別子 |
| title | VARCHAR(200) | NOT NULL | 名場面のタイトル |
| player | VARCHAR(100) | NOT NULL | 選手名 |
| team | VARCHAR(100) | NOT NULL | チーム名 |
| moment_date | DATE | NOT NULL | プレーの日付 |
| youtube_url | VARCHAR(500) | | YouTube 動画 URL |
| comment | TEXT | | 感想・メモ |
| created_at | TIMESTAMP WITH TIME ZONE | NOT NULL, DEFAULT now() | 作成日時 |
| updated_at | TIMESTAMP WITH TIME ZONE | NOT NULL, DEFAULT now() | 更新日時 |

---

## 7. 非機能要件

| 項目 | 内容 |
|------|------|
| 認証 | なし（MVP では対象外） |
| 可用性 | 個人利用のため SLA なし |
| パフォーマンス | Lambda メモリ 128〜256MB |
| コスト | 最小構成（Aurora Serverless v2） |
| セキュリティ | HTTPS (CloudFront)、IAM 最小権限 |
| 環境分離 | Terraform ディレクトリ分離で dev / prod を管理 |
