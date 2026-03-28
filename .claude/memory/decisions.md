# 設計判断

## 2026-03-25: アーキテクチャ構成決定
- フロントエンド: CloudFront + S3
- バックエンド: API Gateway → Lambda → RDS Data API → Aurora Serverless v2 (PostgreSQL)
- DynamoDB ではなく RDS (PostgreSQL) を選択

## 2026-03-25: ディレクトリ構成決定
- モノレポ構成（terraform / backend / frontend を同一リポジトリ）
- Terraform は環境ごとにディレクトリ分離（environments/dev, environments/prod）
- モジュール構成は後で決定

## 2026-03-25: 技術選定
- バックエンド: Node.js 22.x + TypeScript + esbuild
- フロントエンド: React + Vite

## 2026-03-26: アプリ変更
- NBA 名場面コレクション（名場面のCRUD + YouTube埋め込み + 一覧表示）
- 観戦記録は手入力が面倒なため却下。外部API依存も避ける方針
