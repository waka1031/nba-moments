# Lessons Learned

## Terraform ファイル分割
- `required_providers` は `provider.tf` に書く（`main.tf` ではない）
- `main.tf` には `required_version` とモジュール呼び出しを書く
