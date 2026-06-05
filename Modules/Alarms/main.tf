# This alarm measures 4xx errors in the CDN
# Additional alarms can be included in a production environment
resource "aws_cloudwatch_metric_alarm" "alarm" {
  alarm_name = "4xx_alarm"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods = 1
  metric_name = "4xxErrorRate"
  namespace = "AWS/Cloudfront"
  period = 300
  statistic = "Average"
  threshold = 0.05
  
  dimensions = {
    DistributionId = var.main_distribution_id
    Region = "Global"
  }
  
  alarm_actions = [aws_sns_topic.alarm.arn]
}

resource "aws_sns_topic" "alarm" {
  name = "4xx_alarm"
}

# Sends notification to admin's email
resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alarm.arn
  protocol = "email"
  endpoint = var.email_address
}