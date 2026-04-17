# filepath: terraform/iam.tf
# ===================================================================
# IAM Roles and Policies for Observability
# ===================================================================

# ===================================================================
# CloudWatch Agent IAM Role (for custom metrics)
# ===================================================================

resource "aws_iam_role" "cloudwatch_agent" {
  name = "cloudwatch-agent-role-${var.environment}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.${var.aws_region}.amazonaws.com"
        }
      }
    ]
  })

  tags = local.tags
}

resource "aws_iam_policy" "cloudwatch_agent_policy" {
  name = "cloudwatch-agent-policy-${var.environment}"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "cloudwatch:PutMetricData",
          "cloudwatch:PutMetricDataBatch"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]
        Resource = "arn:aws:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:log-group:*"
      },
      {
        Effect = "Allow"
        Action = [
          "ssm:GetParameter",
          "ssm:GetParameters"
        ]
        Resource = "arn:aws:ssm:${var.aws_region}:${data.aws_caller_identity.current.account_id}:parameter/AmazonCloudWatch-*"
      }
    ]
  })

  tags = local.tags
}

resource "aws_iam_role_policy_attachment" "cloudwatch_agent_attach" {
  role       = aws_iam_role.cloudwatch_agent.name
  policy_arn = aws_iam_policy.cloudwatch_agent_policy.arn
}

# ===================================================================
# Grafana Service Linked Role (if needed)
# ===================================================================

resource "aws_iam_servicelinked_role" "grafana" {
  count = var.create_grafana_workspace ? 1 : 0

  aws_service_name = "grafana.${var.aws_region}.amazonaws.com"
  description      = "Service linked role for AWS Managed Grafana"
}

# ===================================================================
# Cross-account IAM Role (for multi-account setup)
# ===================================================================

resource "aws_iam_role" "cross_account_monitoring" {
  count = var.enable_cross_account ? 1 : 0

  name = "cross-account-monitoring-${var.environment}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          AWS = var.monitoring_account_id
        }
        Condition = {
          StringEquals = {
            "sts:ExternalId" = var.external_id
          }
        }
      }
    ]
  })

  tags = local.tags
}

resource "aws_iam_policy" "cross_account_monitoring_policy" {
  count = var.enable_cross_account ? 1 : 0

  name = "cross-account-monitoring-policy-${var.environment}"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "cloudwatch:Describe*",
          "cloudwatch:Get*",
          "cloudwatch:List*"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "logs:Describe*",
          "logs:Get*",
          "logs:FilterLogEvents"
        ]
        Resource = "arn:aws:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:log-group:*"
      }
    ]
  })

  tags = local.tags
}

resource "aws_iam_role_policy_attachment" "cross_account_monitoring_attach" {
  count = var.enable_cross_account ? 1 : 0

  role       = aws_iam_role.cross_account_monitoring[0].name
  policy_arn = aws_iam_policy.cross_account_monitoring_policy[0].arn
}

variable "enable_cross_account" {
  description = "Enable cross-account monitoring role"
  type        = bool
  default     = false
}

variable "monitoring_account_id" {
  description = "Monitoring account ID for cross-account access"
  type        = string
  default     = ""
}

variable "external_id" {
  description = "External ID for cross-account role"
  type        = string
  default     = ""
}

# ===================================================================
# GitHub Actions IAM User/Role
# ===================================================================

resource "aws_iam_role" "github_actions" {
  name = "github-actions-observability-${var.environment}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Federated = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/${var.github_oidc_provider}"
        }
        Condition = {
          StringLike = {
            "oidc:sub" = "repo:${var.github_org}/${var.github_repo}:*"
          }
        }
      }
    ]
  })

  tags = local.tags
}

resource "aws_iam_policy" "github_actions_policy" {
  name = "github-actions-observability-policy-${var.environment}"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "cloudwatch:Describe*",
          "cloudwatch:Get*",
          "cloudwatch:List*",
          "cloudwatch:PutDashboard",
          "cloudwatch:PutMetricAlarm",
          "cloudwatch:DeleteDashboards",
          "cloudwatch:DeleteAlarms"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "sns:ListTopics",
          "sns:ListSubscriptions",
          "sns:Publish"
        ]
        Resource = aws_sns_topic.alerts.arn
      },
      {
        Effect = "Allow"
        Action = [
          "grafana:*"
        ]
        Resource = var.create_grafana_workspace ? aws_grafana_workspace.this[0].arn : "*"
      },
      {
        Effect = "Allow"
        Action = [
          "iam:PassRole"
        ]
        Resource = aws_iam_role.grafana_role[*].arn
      },
      {
        Effect = "Allow"
        Action = [
          "ssm:GetParameter",
          "ssm:PutParameter"
        ]
        Resource = "arn:aws:ssm:${var.aws_region}:${data.aws_caller_identity.current.account_id}:parameter/observability/*"
      }
    ]
  })

  tags = local.tags
}

resource "aws_iam_role_policy_attachment" "github_actions_attach" {
  role       = aws_iam_role.github_actions.name
  policy_arn = aws_iam_policy.github_actions_policy.arn
}

variable "github_org" {
  description = "GitHub organization name"
  type        = string
  default     = ""
}

variable "github_repo" {
  description = "GitHub repository name"
  type        = string
  default     = ""
}

variable "github_oidc_provider" {
  description = "GitHub OIDC provider ARN"
  type        = string
  default     = ""
}