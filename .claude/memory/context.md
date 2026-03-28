# プロジェクトコンテキスト

## 目的
Terraform ハンズオン（学習目的）

## アプリ
NBA 名場面コレクション — 印象に残ったプレーを記録・YouTube URL で保存して見返せる

## アーキテクチャ構成

```
[ CloudFront ]
      ↓
[ S3 (Frontend: React + Vite) ]

[ API Gateway ]
      ↓
[ Lambda (TypeScript + esbuild) ]
      ↓
[ RDS Data API ]
      ↓
[ Aurora Serverless v2 (PostgreSQL) ]
```

## 技術スタック
- **フロントエンド**: React + Vite → S3 + CloudFront
- **バックエンド**: Node.js 22.x + TypeScript + esbuild → Lambda
- **DB**: Aurora Serverless v2 (PostgreSQL) + RDS Data API
- **IaC**: Terraform（環境ディレクトリ分離型）
- **リポジトリ**: モノレポ

## ディレクトリ構成
```
terraform-handson/
├── terraform/
│   ├── environments/
│   │   ├── dev/
│   │   └── prod/
│   └── modules/
├── backend/
│   └── src/handlers/
├── frontend/
│   └── src/
├── .gitignore
├── CLAUDE.md
└── README.md
```
