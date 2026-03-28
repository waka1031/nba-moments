variable "project" {
  description = "Project identifier used for resource naming and tagging"
  type        = string
  default     = "nba-moments"
}

variable "environment" {
  description = "Deployment environment (e.g., dev, prod)"
  type        = string
}

variable "allowed_ips" {
  description = "List of IP addresses allowed to access the CloudFront distribution"
  type        = list(string)
  default     = []
}
