terraform {
  required_version = "~> 1.14"
}

module "frontend" {
  source      = "../../modules/frontend"
  project     = "nba-moments"
  environment = "dev"
  allowed_ips = var.allowed_ips
}
