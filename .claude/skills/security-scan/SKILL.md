---
name: security-scan
description: |
  Terraformコードの包括的なセキュリティスキャン。
  「セキュリティチェックして」「脆弱性を調べて」「IAMポリシーを確認して」
  「暗号化設定を確認して」「セキュリティグループをレビューして」のような
  要求で必ず使うこと。terraform applyの前や、セキュリティ懸念がある変更後に自動的に使うこと。
disable-model-invocation: false
---

# Comprehensive Security Scan

Terraformコード（`terraform/` ディレクトリ）を対象に包括的なセキュリティレビューを実施する。
**各ステップは独立して実施し、問題があっても最後まで全項目をチェックすること。**

---

## Step 1: Checkov スキャン

aws-terraform MCP の `RunCheckovScan` ツールで `terraform/` をスキャンする。

チェック観点:
- CIS AWS Foundations Benchmark
- セキュリティグループの設定
- 暗号化設定（保管時・転送時）
- パブリックアクセス設定

スキャンが失敗した場合はエラー内容を報告し、手動レビュー（Step 2〜4）に進む。

## Step 2: IAM Policy レビュー

`terraform/` 内の IAM 関連ファイルを読み込んでレビューする。

確認項目:
- ワイルドカード（`*`）権限の使用箇所
- `AdministratorAccess` 相当の過剰な権限
- 最小権限の原則に違反しているポリシー
- `Resource: "*"` の不必要な使用

## Step 3: Network Security レビュー

確認項目:
- `0.0.0.0/0` からの ingress（SSH/RDP は特に危険）
- 不要にオープンなポート
- VPC・サブネットの設計（パブリック/プライベートの分離）

## Step 4: 暗号化設定レビュー

確認項目:
- S3 バケットの暗号化・パブリックアクセスブロック
- DynamoDB の暗号化設定
- Lambda の環境変数（センシティブな値のハードコード）
- KMS キーの使用状況

## Step 5: レポート出力

以下のフォーマットで報告する:

```
## セキュリティスキャン結果

### サマリー
- CRITICAL: X 件
- HIGH: Y 件
- MEDIUM: Z 件
- LOW: W 件

### CRITICAL / HIGH の問題
| 深刻度 | 項目 | 対象リソース | 修正方法 |
|--------|------|-------------|---------|
| ...    | ...  | ...         | ...     |

### MEDIUM 以下
（件数のみ。詳細が必要な場合は別途確認）

### 推奨アクション
（優先度順に修正手順を提示）
```
