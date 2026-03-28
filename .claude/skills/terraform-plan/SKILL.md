---
name: terraform-plan
description: |
  Terraformの安全な検証ワークフロー（fmt → validate → Checkovスキャン → plan）。
  「terraform plan して」「インフラの変更を確認したい」「tfの差分を見せて」「apply前に確認して」
  のような要求で必ず使うこと。Terraformファイルを変更した後や、applyの前に自動的にこのスキルを使うこと。
disable-model-invocation: false
---

# Terraform Validation Workflow

Terraformの変更を安全にレビューするための検証手順。**各ステップでエラーが出たら即停止し、次のステップに進まないこと。**

作業ディレクトリ: `terraform/`（プロジェクトルートからの相対パス。`-chdir=terraform` を使うこと）

---

## Step 1: フォーマット

```bash
terraform -chdir=terraform fmt -recursive
```

- 差分が出た場合はどのファイルが変更されたかユーザーに報告する
- fmt はエラーにならないが、差分があればコミット前に確認を促す

## Step 2: 構文チェック

```bash
terraform -chdir=terraform validate
```

- エラーがあれば **ここで停止**。原因と修正方法を提示する

## Step 3: セキュリティスキャン（Checkov）

aws-terraform MCP の `RunCheckovScan` ツールを使って `terraform/` ディレクトリをスキャンする。

報告する内容:
- CRITICAL / HIGH の問題は必ず列挙する
- MEDIUM 以下は件数のみサマリーで示す
- 自動修正できる項目があれば提案する

問題が多い場合は先に修正を提案し、ユーザーの判断を仰いでから plan に進む。

## Step 4: Plan 生成・レビュー

```bash
terraform -chdir=terraform plan -out=tfplan
```

plan 結果を以下の形式でレポートする:

```
## Terraform Plan サマリー
- 追加: X リソース
- 変更: Y リソース
- 削除: Z リソース（⚠️ 削除がある場合は特に注意喚起）

## 主な変更点
（変更されるリソースを箇条書きで説明）

## 注意事項
（destroyや意図しない変更があれば警告）
```

- **削除（destroy）が含まれる場合は必ずユーザーに確認を求めること**
- コスト影響がある変更（高コストなリソース追加など）があれば言及する
