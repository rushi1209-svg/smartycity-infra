# WAF request logs. CLOUDFRONT-scoped web ACLs can only log to us-east-1, so the log
# group and its key live there too.
module "log_kms" {
  source                = "../kms"
  alias                 = "${var.name}-waf-logs"
  description           = "WAF log encryption (${var.name})"
  allow_cloudwatch_logs = true
  tags                  = var.tags

  providers = {
    aws = aws.us_east_1
  }
}

resource "aws_cloudwatch_log_group" "waf" {
  provider          = aws.us_east_1
  name              = "aws-waf-logs-${var.name}-edge" # WAF requires the aws-waf-logs- prefix
  retention_in_days = var.waf_log_retention_days
  kms_key_id        = module.log_kms.key_arn
  tags              = var.tags
}

resource "aws_wafv2_web_acl_logging_configuration" "this" {
  provider                = aws.us_east_1
  resource_arn            = aws_wafv2_web_acl.this.arn
  log_destination_configs = [aws_cloudwatch_log_group.waf.arn]

  # Keep credentials out of the logs.
  redacted_fields {
    single_header {
      name = "authorization"
    }
  }
  redacted_fields {
    single_header {
      name = "cookie"
    }
  }
}
