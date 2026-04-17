# filepath: terraform/outputs.tf
# Grafana Outputs
output "grafana_workspace_endpoint" {
  description = "Grafana workspace endpoint"
  value       = try(aws_grafana_workspace.this[0].endpoint, "")
}

output "grafana_workspace_arn" {
  description = "Grafana workspace ARN"
  value       = try(aws_grafana_workspace.this[0].arn, "")
}

output "grafana_workspace_id" {
  description = "Grafana workspace ID"
  value       = try(aws_grafana_workspace.this[0].id, "")
}

output "grafana_workspace_name" {
  description = "Grafana workspace name"
  value       = try(aws_grafana_workspace.this[0].name, "")
}

# CloudWatch Outputs
output "cloudwatch_dashboard_name" {
  description = "CloudWatch dashboard name"
  value       = aws_cloudwatch_dashboard.main.dashboard_name
}

output "cloudwatch_dashboard_arn" {
  description = "CloudWatch dashboard ARN"
  value       = "arn:aws:cloudwatch:${var.aws_region}:${data.aws_caller_identity.current.account_id}:dashboard/${aws_cloudwatch_dashboard.main.dashboard_name}"
}

# SNS Outputs
output "sns_topic_arn" {
  description = "SNS topic ARN for alerts"
  value       = aws_sns_topic.alerts.arn
}

output "sns_topic_name" {
  description = "SNS topic name"
  value       = aws_sns_topic.alerts.name
}

# IAM Outputs
output "grafana_role_arn" {
  description = "IAM role ARN for Grafana"
  value       = try(aws_iam_role.grafana_role[0].arn, "")
}

output "grafana_role_name" {
  description = "IAM role name for Grafana"
  value       = try(aws_iam_role.grafana_role[0].name, "")
}

# Account Info
output "account_id" {
  description = "AWS Account ID"
  value       = data.aws_caller_identity.current.account_id
}

output "current_region" {
  description = "Current AWS Region"
  value       = data.aws_region.current.name
}

# Alarm ARNs
output "alarm_arns" {
  description = "Map of alarm ARNs"
  value       = { for k, v in aws_cloudwatch_metric_alarm.alarms : k => v.arn }
}