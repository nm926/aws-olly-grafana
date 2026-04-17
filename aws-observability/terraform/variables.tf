# filepath: terraform/variables.tf
variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "production"
}

variable "grafana_version" {
  description = "Grafana version"
  type        = string
  default     = "10.4"
}

variable "grafana_plugins" {
  description = "List of Grafana plugins to install"
  type        = list(string)
  default = [
    "grafana-cloudwatch-datasource",
    "grafana-piechart-panel",
    "grafana-timeseries-datapoints",
    "grafana-status-panel",
    "grafana-topk-pod-table"
  ]
}

variable "notification_email" {
  description = "Email for SNS notifications"
  type        = string
  default     = "ops-team@example.com"
}

variable "dashboard_name" {
  description = "Name for CloudWatch dashboard"
  type        = string
  default     = "observability-dashboard"
}

variable "alarm_actions_enabled" {
  description = "Enable SNS alarm actions"
  type        = bool
  default     = true
}

variable "create_grafana_workspace" {
  description = "Create new Grafana workspace"
  type        = bool
  default     = true
}

variable "grafana_workspace_name" {
  description = "Existing Grafana workspace name (if not creating new)"
  type        = string
  default     = ""
}

variable "sso_email" {
  description = "SSO email for Grafana access"
  type        = string
  default     = "admin@example.com"
}

variable "sso_type" {
  description = "SSO type (AWS_SSO or SAML)"
  type        = string
  default     = "AWS_SSO"
}

variable "grafana_admin_users" {
  description = "List of admin users for Grafana"
  type        = list(string)
  default     = ["admin@example.com"]
}

variable "notification_template_name" {
  description = "Name for Grafana notification template"
  type        = string
  default     = "cloudwatch-alerts"
}

variable "enable_cloudwatch_logs" {
  description = "Enable CloudWatch log collection"
  type        = bool
  default     = true
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 30
}

variable "alarm_evaluation_periods" {
  description = "Number of periods for alarm evaluation"
  type        = number
  default     = 2
}

variable "alarm_period_seconds" {
  description = "Alarm evaluation period in seconds"
  type        = number
  default     = 300
}