# filepath: terraform/grafana.tf
# ===================================================================
# AWS Managed Grafana Workspace
# ===================================================================

resource "aws_grafana_workspace" "this" {
  count = var.create_grafana_workspace ? 1 : 0

  name         = "observability-grafana-${var.environment}"
  description  = "AWS Managed Grafana for CloudWatch observability"
  account_access_type      = "CURRENT_ACCOUNT"
  authentication_providers = [var.sso_type]
  data_sources            = ["CLOUDWATCH"]

  notification_destinations {
    type = "SNS"
    arn  = aws_sns_topic.alerts.arn
  }

  # SAML configuration for SSO (if SAML type)
  dynamic "saml_configuration" {
    for_each = var.sso_type == "SAML" ? [1] : []
    content {
      assertion_attributes = {
        email    = "email"
        login    = "login"
        name     = "name"
        groups   = "groups"
      }
      idp_metadata_url = var.saml_idp_metadata_url
      role_values      = ["admin", "editor", "viewer"]
    }
  }

  logging {
    log_group_name = aws_cloudwatch_log_group.grafana_logs.name
    log_level      = "INFO"
  }

  tags = local.tags
}

# Use existing workspace if specified
data "aws_grafana_workspace" "existing" {
  count = var.create_grafana_workspace ? 0 : 1
  name  = var.grafana_workspace_name
}

# ===================================================================
# CloudWatch Log Group for Grafana
# ===================================================================

resource "aws_cloudwatch_log_group" "grafana_logs" {
  name              = "/aws/grafana/${var.environment}"
  retention_in_days = var.log_retention_days
  tags              = local.tags
}

# ===================================================================
# IAM Role for Grafana to access CloudWatch
# ===================================================================

resource "aws_iam_role" "grafana_role" {
  count = var.create_grafana_workspace ? 1 : 0

  name = "grafana-cloudwatch-role-${var.environment}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "grafana.${var.aws_region}.amazonaws.com"
        }
      }
    ]
  })

  tags = local.tags
}

resource "aws_iam_role_policy_attachment" "grafana_cloudwatch_read" {
  count = var.create_grafana_workspace ? 1 : 0

  role       = aws_iam_role.grafana_role[0].name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchReadOnlyAccess"
}

resource "aws_iam_role_policy_attachment" "grafana_logs" {
  count = var.create_grafana_workspace ? 1 : 0

  role       = aws_iam_role.grafana_role[0].name
  policy_arn = aws_iam_policy.grafana_log_policy[0].arn
}

resource "aws_iam_policy" "grafana_log_policy" {
  count = var.create_grafana_workspace ? 1 : 0

  name = "grafana-log-policy-${var.environment}"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams",
          "logs:GetLogEvents",
          "logs:FilterLogEvents"
        ]
        Effect   = "Allow"
        Resource = "arn:aws:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:log-group:*"
      }
    ]
  })

  tags = local.tags
}

# ===================================================================
# Grafana API Key for CI/CD (optional)
# ===================================================================

resource "aws_grafana_workspace_api_key" "deploy_key" {
  count = var.create_grafana_workspace ? 1 : 0

  key_name        = "terraform-deploy-key"
  key_role        = "ADMIN"
  seconds_to_live = 3600
  workspace_id    = aws_grafana_workspace.this[0].id
}

# ===================================================================
# CloudFormation Custom Resource for Plugin Installation
# ===================================================================

# Lambda execution role for custom resource
resource "aws_iam_role" "lambda_cfn_role" {
  count = var.create_grafana_workspace ? 1 : 0

  name = "lambda-cfn-grafana-plugins-${var.environment}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.${var.aws_region}.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_policy" "lambda_cfn_policy" {
  count = var.create_grafana_workspace ? 1 : 0

  name = "lambda-cfn-policy-${var.environment}"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "grafana:UpdateWorkspace",
          "grafana:DescribeWorkspace",
          "grafana:ListPlugins"
        ]
        Resource = aws_grafana_workspace.this[0].arn
      },
      {
        Effect = "Allow"
        Action = [
          "cloudformation:CreateStack",
          "cloudformation:UpdateStack",
          "cloudformation:DescribeStacks",
          "cloudformation:DeleteStack"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:log-group:/aws/lambda/*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_cfn_attach" {
  count = var.create_grafana_workspace ? 1 : 0

  role       = aws_iam_role.lambda_cfn_role[0].name
  policy_arn = aws_iam_policy.lambda_cfn_policy[0].arn
}

# CloudFormation stack for plugin installation
resource "aws_cloudformation_stack" "grafana_plugins" {
  count = var.create_grafana_workspace ? 1 : 0

  name = "grafana-plugins-${var.environment}"

  template_body = file("${path.module}/../cloudformation/grafana-plugins.yaml")

  parameters = {
    GrafanaWorkspaceId = aws_grafana_workspace.this[0].id
    PluginList         = join(",", var.grafana_plugins)
  }

  capabilities = ["CAPABILITY_IAM"]

  tags = local.tags
}