# filepath: terraform/cloudwatch.tf
# ===================================================================
# CloudWatch Metrics & Alarms
# ===================================================================

# ===================================================================
# EC2 Basic Metrics
# ===================================================================

resource "aws_cloudwatch_metric_alarm" "ec2_cpu_utilization_high" {
  alarm_name          = "${var.environment}-ec2-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.alarm_evaluation_periods
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = var.alarm_period_seconds
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "EC2 CPU utilization is above 80%"
  alarm_actions       = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []
  ok_actions          = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []

  dimensions = {
    InstanceId = "i-placeholder"  # Update with actual instance IDs
  }

  tags = merge(local.tags, { AlarmType = "EC2" })
}

resource "aws_cloudwatch_metric_alarm" "ec2_cpu_utilization_low" {
  alarm_name          = "${var.environment}-ec2-cpu-low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = var.alarm_evaluation_periods
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = var.alarm_period_seconds
  statistic           = "Average"
  threshold           = 20
  alarm_description   = "EC2 CPU utilization is below 20%"
  alarm_actions       = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []
  ok_actions          = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []

  dimensions = {
    InstanceId = "i-placeholder"
  }

  tags = merge(local.tags, { AlarmType = "EC2" })
}

# ===================================================================
# EC2 Status Check Alarms
# ===================================================================

resource "aws_cloudwatch_metric_alarm" "ec2_status_check_failed" {
  alarm_name          = "${var.environment}-ec2-status-check"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "StatusCheckFailed"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Maximum"
  threshold           = 0
  alarm_description   = "EC2 instance status check failed"
  alarm_actions       = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []

  dimensions = {
    InstanceId = "i-placeholder"
  }

  tags = merge(local.tags, { AlarmType = "EC2" })
}

# ===================================================================
# Memory Utilization (requires CloudWatch Agent)
# ===================================================================

resource "aws_cloudwatch_metric_alarm" "ec2_memory_utilization_high" {
  alarm_name          = "${var.environment}-ec2-memory-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.alarm_evaluation_periods
  metric_name         = "mem_used_percent"
  namespace           = "CWAgent"
  period              = var.alarm_period_seconds
  statistic           = "Average"
  threshold           = 85
  alarm_description   = "EC2 memory utilization is above 85%"
  alarm_actions       = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []
  ok_actions          = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []

  dimensions = {
    InstanceId = "i-placeholder"
    ImageId    = "*"
    InstanceType = "*"
  }

  tags = merge(local.tags, { AlarmType = "EC2" })
}

# ===================================================================
# Disk Utilization
# ===================================================================

resource "aws_cloudwatch_metric_alarm" "ec2_disk_utilization_high" {
  alarm_name          = "${var.environment}-ec2-disk-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.alarm_evaluation_periods
  metric_name         = "disk_used_percent"
  namespace           = "CWAgent"
  period              = var.alarm_period_seconds
  statistic           = "Average"
  threshold           = 90
  alarm_description   = "EC2 disk utilization is above 90%"
  alarm_actions       = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []
  ok_actions          = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []

  dimensions = {
    InstanceId = "i-placeholder"
    path       = "/"
  }

  tags = merge(local.tags, { AlarmType = "EC2" })
}

# ===================================================================
# RDS Metrics (if applicable)
# ===================================================================

resource "aws_cloudwatch_metric_alarm" "rds_cpu_high" {
  alarm_name          = "${var.environment}-rds-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.alarm_evaluation_periods
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = var.alarm_period_seconds
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "RDS CPU utilization is above 80%"
  alarm_actions       = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []
  ok_actions          = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []

  dimensions = {
    DBInstanceIdentifier = "placeholder-db"
  }

  tags = merge(local.tags, { AlarmType = "RDS" })
}

resource "aws_cloudwatch_metric_alarm" "rds_connections_high" {
  alarm_name          = "${var.environment}-rds-connections-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.alarm_evaluation_periods
  metric_name         = "DatabaseConnections"
  namespace           = "AWS/RDS"
  period              = var.alarm_period_seconds
  statistic           = "Maximum"
  threshold           = 80
  alarm_description   = "RDS connections are high"
  alarm_actions       = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []
  ok_actions          = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []

  dimensions = {
    DBInstanceIdentifier = "placeholder-db"
  }

  tags = merge(local.tags, { AlarmType = "RDS" })
}

resource "aws_cloudwatch_metric_alarm" "rds_storage_low" {
  alarm_name          = "${var.environment}-rds-storage-low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = var.alarm_evaluation_periods
  metric_name         = "FreeStorageSpace"
  namespace           = "AWS/RDS"
  period              = var.alarm_period_seconds
  statistic           = "Average"
  threshold           = 1024  # MB
  alarm_description   = "RDS storage space is low"
  alarm_actions       = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []

  dimensions = {
    DBInstanceIdentifier = "placeholder-db"
  }

  tags = merge(local.tags, { AlarmType = "RDS" })
}

# ===================================================================
# Application Load Balancer Metrics
# ===================================================================

resource "aws_cloudwatch_metric_alarm" "alb_target_response_time_high" {
  alarm_name          = "${var.environment}-alb-response-time-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.alarm_evaluation_periods
  metric_name         = "TargetResponseTime"
  namespace           = "AWS/ApplicationELB"
  period              = var.alarm_period_seconds
  statistic           = "p95"
  threshold           = 1
  alarm_description   = "ALB target response time is above 1 second"
  alarm_actions       = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []
  ok_actions          = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []

  dimensions = {
    LoadBalancer = "placeholder-alb"
  }

  tags = merge(local.tags, { AlarmType = "ALB" })
}

resource "aws_cloudwatch_metric_alarm" "alb_target_5xx_errors" {
  alarm_name          = "${var.environment}-alb-5xx-errors"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "Target5xxCount"
  namespace           = "AWS/ApplicationELB"
  period              = 60
  statistic           = "Sum"
  threshold           = 10
  alarm_description   = "ALB is returning 5xx errors"
  alarm_actions       = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []

  dimensions = {
    LoadBalancer = "placeholder-alb"
  }

  tags = merge(local.tags, { AlarmType = "ALB" })
}

resource "aws_cloudwatch_metric_alarm" "alb_target_unhealthy_hosts" {
  alarm_name          = "${var.environment}-alb-unhealthy-hosts"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "UnhealthyHostCount"
  namespace           = "AWS/ApplicationELB"
  period              = var.alarm_period_seconds
  statistic           = "Maximum"
  threshold           = 0
  alarm_description   = "ALB has unhealthy target hosts"
  alarm_actions       = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []

  dimensions = {
    LoadBalancer = "placeholder-alb"
  }

  tags = merge(local.tags, { AlarmType = "ALB" })
}

# ===================================================================
# Lambda Metrics
# ===================================================================

resource "aws_cloudwatch_metric_alarm" "lambda_errors" {
  alarm_name          = "${var.environment}-lambda-errors"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "Errors"
  namespace           = "AWS/Lambda"
  period              = 60
  statistic           = "Sum"
  threshold           = 5
  alarm_description   = "Lambda function is experiencing errors"
  alarm_actions       = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []

  dimensions = {
    FunctionName = "placeholder-function"
  }

  tags = merge(local.tags, { AlarmType = "Lambda" })
}

resource "aws_cloudwatch_metric_alarm" "lambda_throttles" {
  alarm_name          = "${var.environment}-lambda-throttles"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "Throttles"
  namespace           = "AWS/Lambda"
  period              = 60
  statistic           = "Sum"
  threshold           = 5
  alarm_description   = "Lambda function is being throttled"
  alarm_actions       = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []

  dimensions = {
    FunctionName = "placeholder-function"
  }

  tags = merge(local.tags, { AlarmType = "Lambda" })
}

resource "aws_cloudwatch_metric_alarm" "lambda_duration_high" {
  alarm_name          = "${var.environment}-lambda-duration-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.alarm_evaluation_periods
  metric_name         = "Duration"
  namespace           = "AWS/Lambda"
  period              = var.alarm_period_seconds
  statistic           = "p95"
  threshold           = 3000  # ms
  alarm_description   = "Lambda function duration is high"
  alarm_actions       = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []
  ok_actions          = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []

  dimensions = {
    FunctionName = "placeholder-function"
  }

  tags = merge(local.tags, { AlarmType = "Lambda" })
}

# ===================================================================
# ECS/EKS Container Insights Metrics
# ===================================================================

resource "aws_cloudwatch_metric_alarm" "ecs_cpu_utilization_high" {
  alarm_name          = "${var.environment}-ecs-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.alarm_evaluation_periods
  metric_name         = "CPUUtilization"
  namespace           = "ECS/ContainerInsights"
  period              = var.alarm_period_seconds
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "ECS service CPU utilization is above 80%"
  alarm_actions       = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []
  ok_actions          = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []

  dimensions = {
    ClusterName = "placeholder-cluster"
    ServiceName = "placeholder-service"
  }

  tags = merge(local.tags, { AlarmType = "ECS" })
}

resource "aws_cloudwatch_metric_alarm" "ecs_memory_utilization_high" {
  alarm_name          = "${var.environment}-ecs-memory-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.alarm_evaluation_periods
  metric_name         = "MemoryUtilization"
  namespace           = "ECS/ContainerInsights"
  period              = var.alarm_period_seconds
  statistic           = "Average"
  threshold           = 85
  alarm_description   = "ECS service memory utilization is above 85%"
  alarm_actions       = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []
  ok_actions          = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []

  dimensions = {
    ClusterName = "placeholder-cluster"
    ServiceName = "placeholder-service"
  }

  tags = merge(local.tags, { AlarmType = "ECS" })
}

# ===================================================================
# DynamoDB Metrics
# ===================================================================

resource "aws_cloudwatch_metric_alarm" "dynamodb_throttle_events" {
  alarm_name          = "${var.environment}-dynamodb-throttles"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "ThrottledRequests"
  namespace           = "AWS/DynamoDB"
  period              = 60
  statistic           = "Sum"
  threshold           = 10
  alarm_description   = "DynamoDB is experiencing throttle events"
  alarm_actions       = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []

  dimensions = {
    TableName = "placeholder-table"
  }

  tags = merge(local.tags, { AlarmType = "DynamoDB" })
}

resource "aws_cloudwatch_metric_alarm" "dynamodb_consumed_read_capacity" {
  alarm_name          = "${var.environment}-dynamodb-read-capacity"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.alarm_evaluation_periods
  metric_name         = "ConsumedReadCapacityUnits"
  namespace           = "AWS/DynamoDB"
  period              = var.alarm_period_seconds
  statistic           = "Maximum"
  threshold           = 80
  alarm_description   = "DynamoDB read capacity is high"
  alarm_actions       = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []
  ok_actions          = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []

  dimensions = {
    TableName = "placeholder-table"
  }

  tags = merge(local.tags, { AlarmType = "DynamoDB" })
}

# ===================================================================
# SQS Metrics
# ===================================================================

resource "aws_cloudwatch_metric_alarm" "sqs_queue_depth" {
  alarm_name          = "${var.environment}-sqs-queue-depth"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.alarm_evaluation_periods
  metric_name         = "ApproximateNumberOfMessagesVisible"
  namespace           = "AWS/SQS"
  period              = var.alarm_period_seconds
  statistic           = "Maximum"
  threshold           = 1000
  alarm_description   = "SQS queue depth is high"
  alarm_actions       = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []
  ok_actions          = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []

  dimensions = {
    QueueName = "placeholder-queue"
  }

  tags = merge(local.tags, { AlarmType = "SQS" })
}

resource "aws_cloudwatch_metric_alarm" "sqs_oldest_message" {
  alarm_name          = "${var.environment}-sqs-oldest-message"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.alarm_evaluation_periods
  metric_name         = "ApproximateAgeOfOldestMessage"
  namespace           = "AWS/SQS"
  period              = var.alarm_period_seconds
  statistic           = "Maximum"
  threshold           = 300  # seconds
  alarm_description   = "SQS oldest message age is high"
  alarm_actions       = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []

  dimensions = {
    QueueName = "placeholder-queue"
  }

  tags = merge(local.tags, { AlarmType = "SQS" })
}

# ===================================================================
# CloudWatch Dashboard
# ===================================================================

resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = var.dashboard_name

  dashboard_body = jsonencode({
    widgets = [
      # EC2 CPU Widget
      {
        type = "metric"
        properties = {
          title = "EC2 CPU Utilization"
          period = 300
          stat  = "Average"
          region = var.aws_region
          metrics = [
            ["AWS/EC2", "CPUUtilization", "InstanceId", "i-placeholder"],
            [".", ".", "InstanceId", "i-placeholder"]
          ]
          legend = { position = "bottom" }
        }
      },
      # EC2 Status Check Widget
      {
        type = "metric"
        properties = {
          title = "EC2 Status Checks"
          period = 60
          stat  = "Maximum"
          region = var.aws_region
          metrics = [
            ["AWS/EC2", "StatusCheckFailed", "InstanceId", "i-placeholder"],
            ["AWS/EC2", "InstanceStatusFailed", "InstanceId", "i-placeholder"],
            ["AWS/EC2", "SystemStatusFailed", "InstanceId", "i-placeholder"]
          ]
        }
      },
      # RDS Widget
      {
        type = "metric"
        properties = {
          title = "RDS Metrics"
          period = 300
          stat  = "Average"
          region = var.aws_region
          metrics = [
            ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", "placeholder-db"],
            ["AWS/RDS", "DatabaseConnections", ".", "."],
            ["AWS/RDS", "FreeStorageSpace", ".", "."]
          ]
        }
      },
      # ALB Widget
      {
        type = "metric"
        properties = {
          title = "Application Load Balancer"
          period = 300
          stat  = "Average"
          region = var.aws_region
          metrics = [
            ["AWS/ApplicationELB", "TargetResponseTime", "LoadBalancer", "placeholder-alb"],
            ["AWS/ApplicationELB", "RequestCount", ".", "."],
            ["AWS/ApplicationELB", "Target5xxCount", ".", "."]
          ]
        }
      },
      # Lambda Widget
      {
        type = "metric"
        properties = {
          title = "Lambda Metrics"
          period = 60
          stat  = "Sum"
          region = var.aws_region
          metrics = [
            ["AWS/Lambda", "Invocations", "FunctionName", "placeholder-function"],
            ["AWS/Lambda", "Errors", ".", "."],
            ["AWS/Lambda", "Throttles", ".", "."]
          ]
        }
      },
      # ECS Widget
      {
        type = "metric"
        properties = {
          title = "ECS Container Insights"
          period = 300
          stat  = "Average"
          region = var.aws_region
          metrics = [
            ["ECS/ContainerInsights", "CPUUtilization", "ClusterName", "placeholder-cluster", "ServiceName", "placeholder-service"],
            ["ECS/ContainerInsights", "MemoryUtilization", ".", ".", ".", "."]
          ]
        }
      },
      # SQS Widget
      {
        type = "metric"
        properties = {
          title = "SQS Queue Metrics"
          period = 300
          stat  = "Maximum"
          region = var.aws_region
          metrics = [
            ["AWS/SQS", "ApproximateNumberOfMessagesVisible", "QueueName", "placeholder-queue"],
            ["AWS/SQS", "ApproximateAgeOfOldestMessage", ".", "."]
          ]
        }
      }
    ]
  })
}

# ===================================================================
# CloudWatch Log Group for Application Logs
# ===================================================================

resource "aws_cloudwatch_log_group" "application_logs" {
  count = var.enable_cloudwatch_logs ? 1 : 0

  name              = "/aws/application/${var.environment}"
  retention_in_days = var.log_retention_days
  kms_key_id        = aws_kms_key.cloudwatch_logs.arn

  tags = local.tags
}

resource "aws_kms_key" "cloudwatch_logs" {
  description             = "KMS key for CloudWatch logs"
  deletion_window_in_days = 10
  enable_key_rotation     = true

  tags = local.tags
}

resource "aws_kms_alias" "cloudwatch_logs" {
  name          = "alias/cloudwatch-logs-${var.environment}"
  target_key_id = aws_kms_key.cloudwatch_logs.key_id
}

# ===================================================================
# Composite Alarm
# ===================================================================

resource "aws_cloudwatch_composite_alarm" "critical_system_health" {
  alarm_name        = "${var.environment}-critical-system-health"
  alarm_description = "Critical system health - triggers when multiple critical alarms fire"
  actions_enabled   = var.alarm_actions_enabled

  alarm_rule = join(" OR ", [
    "ALARM(${aws_cloudwatch_metric_alarm.ec2_status_check_failed.alarm_name})",
    "ALARM(${aws_cloudwatch_metric_alarm.rds_cpu_high.alarm_name})",
    "ALARM(${aws_cloudwatch_metric_alarm.alb_target_5xx_errors.alarm_name})"
  ])

  alarm_actions = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []
  ok_actions    = var.alarm_actions_enabled ? [aws_sns_topic.alerts.arn] : []
}

# ===================================================================
# Alarm Collection for outputs
# ===================================================================

resource "aws_cloudwatch_metric_alarm" "alarms" {
  # This is a placeholder to create the alarms map
  # Individual alarms are defined above
  count = 0
  name  = "placeholder"
}