variable "hexagate_api_token" {
  description = "API token for Hexagate authentication"
  type        = string
  sensitive   = true
}

variable "hexagate_api_url" {
  description = "Hexagate API URL"
  type        = string
  default     = "https://api.hexagate.com/api/v2"
}

variable "slack_webhook_url" {
  description = "Slack webhook URL for notifications"
  type        = string
  sensitive   = true
}