resource "aws_cloudwatch_metric_alarm" "ecs_cpu" {
  alarm_name          = "article-management-high-cpu"
  alarm_description   = "ECS CPU utilization is above 80%"
  comparison_operator = "GreaterThanThreshold"
  alarm_actions       = [aws_sns_topic.alerts.arn]

  namespace   = "AWS/ECS"
  metric_name = "CPUUtilization"
  statistic   = "Average"

  period             = 60
  evaluation_periods = 3
  threshold          = 80

  treat_missing_data = "missing"

  dimensions = {
    ClusterName = var.cluster_name
    ServiceName = var.service_name
  }
}

resource "aws_cloudwatch_metric_alarm" "ecs_memory" {
  alarm_name          = "article-management-high-memory"
  comparison_operator = "GreaterThanThreshold"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  statistic = "Average"

  namespace   = "AWS/ECS"
  metric_name = "MemoryUtilization"

  period             = 120
  evaluation_periods = 3
  threshold          = 80

  dimensions = {
    ClusterName = var.cluster_name
    ServiceName = var.service_name
  }
}

resource "aws_cloudwatch_metric_alarm" "unhealthy_targets" {
  alarm_name          = "article-management-unhealthy-targets"
  alarm_description   = "One or more backend targets are unhealthy"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  namespace   = "AWS/ApplicationELB"
  metric_name = "UnHealthyHostCount"
  statistic   = "Maximum"

  period             = 60
  evaluation_periods = 2
  threshold          = 1

  treat_missing_data = "missing"

  dimensions = {
    LoadBalancer = var.alb_arn_suffix
    TargetGroup  = var.target_group_arn_suffix
  }

  alarm_actions = [aws_sns_topic.alerts.arn]
}

resource "aws_cloudwatch_metric_alarm" "HTTPCode_Target_5XX_Count" {
  alarm_name          = "article-management-error-targets"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  namespace   = "AWS/ApplicationELB"
  metric_name = "HTTPCode_Target_5XX_Count"
  statistic   = "Sum"

  period             = 60
  evaluation_periods = 2
  threshold          = 1

  treat_missing_data = "notBreaching"

  dimensions = {
    LoadBalancer = var.alb_arn_suffix
    TargetGroup  = var.target_group_arn_suffix
  }

  alarm_actions = [aws_sns_topic.alerts.arn]
}


resource "aws_sns_topic" "alerts" {
  name = "article-management-alerts"
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn

  protocol = "email"
  endpoint = var.alert_email
}

resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "article-management-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6

        properties = {
          title  = "ECS CPU utilization"
          region = "us-east-2"
          period = 60
          stat   = "Average"

          metrics = [
            [
              "AWS/ECS", "CPUUtilization",
              "ClusterName", var.cluster_name,
              "ServiceName", var.service_name
            ]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6

        properties = {
          title  = "ECS Memory utilization"
          region = "us-east-2"
          period = 60
          stat   = "Average"

          metrics = [
            [
              "AWS/ECS", "MemoryUtilization",
              "ClusterName", var.cluster_name,
              "ServiceName", var.service_name
            ]
          ]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6

        properties = {
          title  = "HTTP Requests"
          region = "us-east-2"
          period = 60
          stat   = "Sum"

          metrics = [
            [
              "AWS/ApplicationELB", "RequestCount",
              "LoadBalancer", var.alb_arn_suffix
            ]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 6
        width  = 12
        height = 6

        properties = {
          title  = "HTTP 5XX Errors"
          region = "us-east-2"
          period = 60
          stat   = "Sum"

          metrics = [
            [
              "AWS/ApplicationELB", "HTTPCode_Target_5XX_Count",
              "LoadBalancer", var.alb_arn_suffix,
              "TargetGroup", var.target_group_arn_suffix
            ],
            [
              "AWS/ApplicationELB", "HTTPCode_ELB_5XX_Count",
              "LoadBalancer", var.alb_arn_suffix
            ]
          ]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 12
        width  = 12
        height = 6

        properties = {
          title  = "Target Response Time (p95)"
          region = "us-east-2"
          period = 60
          stat   = "p95"

          metrics = [
            [
              "AWS/ApplicationELB", "TargetResponseTime",
              "LoadBalancer", var.alb_arn_suffix,
              "TargetGroup", var.target_group_arn_suffix
            ]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 12
        width  = 12
        height = 6

        properties = {
          title  = "Target Health"
          region = "us-east-2"
          period = 60

          metrics = [
            [
              "AWS/ApplicationELB", "HealthyHostCount",
              "LoadBalancer", var.alb_arn_suffix,
              "TargetGroup", var.target_group_arn_suffix,
              { stat = "Minimum" }
            ],
            [
              "AWS/ApplicationELB", "UnHealthyHostCount",
              "LoadBalancer", var.alb_arn_suffix,
              "TargetGroup", var.target_group_arn_suffix,
              { stat = "Maximum" }
            ]
          ]
        }
      }
    ]
  })
}