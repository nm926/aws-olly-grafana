# filepath: terraform/sns.tf
# ===================================================================
# SNS Topic for Alert Notifications
# ===================================================================

resource "aws_sns_topic" "alerts" {
  name         = "observability-alerts-${var.environment}"
  display_name = "Observability Alerts - ${var.environment}"
  tags         = local.tags
}

# ===================================================================
# SNS Topic Policy
# ===================================================================

resource "aws_sns_topic_policy" "alerts" {
  arn = aws_sns_topic.alerts.arn

  policy = jsonencode({
    Version = "2012-10-17"
    Id      = "observability-alerts-policy"
    Statement = [
      {
        Sid       = "AllowCloudWatchToPublish"
        Effect    = "Allow"
        Principal = {
          Service = "cloudwatch.amazonaws.com"
        }
        Action    = "sns:Publish"
        Resource  = aws_sns_topic.alerts.arn
        Condition = {
          StringEquals = {
            "AWS:SourceAccount" = data.aws_caller_identity.current.account_id
          }
        }
      },
      {
        Sid       = "AllowCrossAccountPublishing"
        Effect    = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action    = ["sns:Publish", "sns:Subscribe"]
        Resource  = aws_sns_topic.alerts.arn
      }
    ]
  })
}

# ===================================================================
# Email Subscription
# ===================================================================

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.notification_email
}

# ===================================================================
# Notification Template (stored as SSM Parameter for Grafana)
# ===================================================================

resource "aws_ssm_parameter" "notification_template" {
  name        = "/observability/notification-template"
  description = "Grafana notification template for CloudWatch alerts"
  type        = "String"
  value       = jsonencode({
    title = "{{ .Status }}: {{ .GroupLabels.alertname }}"
    body  = <<-EOF
      ## {{ .GroupLabels.alertname }}
      
      **Status:** {{ .Status }}
      **Severity:** {{ .GroupLabels.severity }}
      **Time:** {{ .StartsAt }}
      
      {{ range .Alerts }}
      ### {{ .Labels.alertname }}
      - **Instance:** {{ .Labels.instance }}
      - **Metric:** {{ .Labels.metric_name }}
      - **Value:** {{ .Annotations.value }}
      - **Description:** {{ .Annotations.description }}
      {{ end }}
      
      [View in CloudWatch](https://console.aws.amazon.com/cloudwatch/home?region={{ .Labels.region }}#alarmsV2:)
      EOF
  })

  tags = local.tags
}

# ===================================================================
# Notification Template for SMS (optional)
# ===================================================================

resource "aws_ssm_parameter" "sms_template" {
  name        = "/observability/sms-template"
  description = "SMS notification template for critical alerts"
  type        = "String"
  value       = jsonencode({
    title = "[{{ .Status }}] {{ .GroupLabels.alertname }}"
    body  = "Alert: {{ .GroupLabels.alertname }} - Severity: {{ .GroupLabels.severity }}"
  })

  tags = local.tags
}

# ===================================================================
# Chatbot Configuration for Slack (optional)
# ===================================================================

resource "aws_sns_topic_subscription" "slack" {
  count = var.slack_webhook_url != "" ? 1 : 0

  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "https"
  endpoint  = var.slack_webhook_url

  filter_policy_scope = "messageAttributes"
  filter_policy = jsonencode({
    severity = [{ "numeric" : [">=", 3] }]
  })
}

variable "slack_webhook_url" {
  description = "Slack webhook URL for notifications"
  type        = string
  default     = ""
  sensitive   = true
}