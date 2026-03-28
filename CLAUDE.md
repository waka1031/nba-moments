# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## セッション開始時に必ず読むこと
- @.claude/memory/progress.md
- @.claude/memory/decisions.md
- @.claude/memory/context.md

## プロジェクト概要
NBA 名場面コレクションアプリ。Terraform ハンズオン（学習目的）。
CloudFront + S3 (React) / API Gateway + Lambda (TypeScript) + Aurora Serverless v2 (PostgreSQL)。

## 重要な方針
- **主目的は Terraform の学習**。アプリ実装はあくまで題材
- リソース作成は**聞かれたものの最小限**にとどめる。先回りして関連リソースを追加しない
- ユーザーが学習しやすいよう、段階的に構築する

## よく使うコマンド

```bash
# Terraform（変更後は fmt → validate → plan の順で実行）
terraform -chdir=terraform/environments/dev fmt
terraform -chdir=terraform/environments/dev validate
terraform -chdir=terraform/environments/dev plan
terraform -chdir=terraform/environments/dev apply

# バックエンド
cd backend && npm run build
cd backend && npm test
cd backend && npm run lint

# フロントエンド
cd frontend && npm run dev
cd frontend && npm run build
cd frontend && npm run lint
```

---

## Terraform 規約

### スキル（自動化ツール）
- **`/terraform-plan`** — Terraform 変更時の検証ワークフロー。`fmt → validate → Checkov スキャン → plan` を一括実行する。Terraform ファイルを変更した後や apply の前に必ず使うこと。
- **`/security-scan`** — Terraform コードの包括的なセキュリティスキャン。IAM ポリシー、暗号化設定、セキュリティグループ等を検査する。セキュリティ懸念がある変更後に使うこと。

### 基本ルール
- Terraform ファイル変更後は `/terraform-plan` スキルを実行する
- セキュリティに関わる変更後は `/security-scan` スキルを実行する
- `terraform plan` の差分を確認してから `apply` を提案すること
- **既存リソースの変更（destroy 含む）は必ずユーザーに確認を取る**

### ディレクトリ構成
- `terraform/environments/dev/` — dev 環境のルート設定
- `terraform/environments/prod/` — prod 環境のルート設定
- `terraform/modules/` — 再利用可能なモジュール群
- 環境ごとに state を完全分離する

### モジュール設計
- モジュール間の依存は outputs / variables で疎結合に保つ
- すべての変数に `description` と `type` を必ず記述する
- センシティブな値は `sensitive = true` を付与する
- デフォルト値は dev 環境向けに設定する

### 命名規則
| 対象 | 規則 | 例 |
|------|------|----|
| AWS リソース | `nba-moments-{env}-{service}` | `nba-moments-dev-lambda` |
| ローカル変数 | snake_case | `lambda_arn` |
| モジュール呼び出し名 | サービス名そのまま | `module "lambda"` |
| ファイル名 | `main.tf`, `variables.tf`, `outputs.tf` | — |

### スタイル
- `terraform fmt` に準拠（自動フォーマット）
- リソースブロック内の順序: `count/for_each` → 必須引数 → オプション引数 → `tags` → `lifecycle`
- `tags` は必ず `Name`, `Environment`, `Project` を含める
- ハードコードされたAMI ID、ARN、アカウントIDは禁止（変数 or data source を使う）

---

## TypeScript 規約（バックエンド: Lambda）

### 基本ルール
- strict モード有効（`tsconfig.json` で `"strict": true`）
- ESLint + Prettier で自動フォーマット
- ビルドは esbuild（バンドル + ミニファイ）

### ディレクトリ構成
```
backend/
├── src/
│   ├── handlers/        # Lambda ハンドラー（エントリポイント）
│   ├── services/        # ビジネスロジック
│   ├── repositories/    # DB アクセス（RDS Data API 呼び出し）
│   └── types/           # 型定義
├── tests/
├── package.json
└── tsconfig.json
```

### コーディングスタイル
- ハンドラーは薄く保つ（リクエスト解析 → サービス呼び出し → レスポンス生成のみ）
- ビジネスロジックは `services/` に切り出す
- DB アクセスは `repositories/` に集約する
- 環境変数は Lambda の環境変数から取得（ハードコード禁止）
- エラーハンドリングは try/catch + 適切な HTTP ステータスコードで返却
- `any` 型は使用禁止。やむを得ない場合は `unknown` + 型ガード
- RDS Data API クライアントはモジュールレベルで初期化（コールドスタート対策）

### 命名規則
| 対象 | 規則 | 例 |
|------|------|----|
| ファイル名 | camelCase | `momentService.ts` |
| 関数 | camelCase | `getMomentById()` |
| 型・インターフェース | PascalCase | `Moment`, `CreateMomentRequest` |
| 定数 | UPPER_SNAKE_CASE | `TABLE_NAME` |
| 変数 | camelCase | `momentList` |

---

## React 規約（フロントエンド）

### 基本ルール
- Vite でビルド
- TypeScript 必須
- ESLint + Prettier で自動フォーマット

### ディレクトリ構成
```
frontend/
├── src/
│   ├── components/      # 再利用可能な UI コンポーネント
│   ├── pages/           # ページコンポーネント（ルーティング対応）
│   ├── hooks/           # カスタムフック
│   ├── api/             # API クライアント
│   ├── types/           # 型定義
│   └── App.tsx
├── public/
├── package.json
├── tsconfig.json
└── vite.config.ts
```

### コーディングスタイル
- 関数コンポーネント + hooks のみ（class コンポーネント禁止）
- コンポーネントは1ファイル1コンポーネント
- Props は必ず型定義する
- API 呼び出しはカスタムフック or `api/` に集約（コンポーネント内に直接書かない）
- 状態管理は React 標準（useState / useReducer / useContext）で十分。外部ライブラリは必要になるまで入れない

### 命名規則
| 対象 | 規則 | 例 |
|------|------|----|
| コンポーネント | PascalCase | `MomentCard.tsx` |
| フック | camelCase（use 接頭辞） | `useMoments.ts` |
| ページ | PascalCase | `MomentListPage.tsx` |
| 型 | PascalCase | `Moment`, `MomentFormProps` |
| CSS モジュール | camelCase | `momentCard.module.css` |

---

## 共通ルール

### Git
- コミットメッセージは日本語 OK
- ブランチ戦略: `main` + feature ブランチ
- `.gitignore` でビルド成果物・node_modules・.terraform・tfstate を除外

### セキュリティ
- シークレットは絶対にコードにハードコードしない
- IAM ポリシーは最小権限の原則
- S3 バケットはパブリックアクセスブロック有効（CloudFront 経由のみ）
- Aurora はプライベートサブネットに配置
