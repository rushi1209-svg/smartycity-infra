resource "aws_route53_zone" "this" {
  #checkov:skip=CKV2_AWS_39:Deferred, review before production: query logging adds cost and there is no traffic yet.
  #checkov:skip=CKV2_AWS_38:Deferred, review before production: DNSSEC needs its own change, a mistake takes the domain offline.
  count = var.create_zone ? 1 : 0
  name  = var.zone_name
  tags  = var.tags
}

data "aws_route53_zone" "existing" {
  count        = var.create_zone ? 0 : 1
  name         = var.zone_name
  private_zone = false
}

locals {
  zone_id = var.create_zone ? aws_route53_zone.this[0].zone_id : data.aws_route53_zone.existing[0].zone_id
}

resource "aws_route53_record" "this" {
  for_each        = var.records
  zone_id         = local.zone_id
  name            = each.key
  type            = each.value.type
  ttl             = each.value.alias == null ? each.value.ttl : null
  records         = each.value.alias == null ? each.value.records : null
  allow_overwrite = true

  dynamic "alias" {
    for_each = each.value.alias == null ? [] : [each.value.alias]
    content {
      name                   = alias.value.name
      zone_id                = alias.value.zone_id
      evaluate_target_health = alias.value.evaluate_target_health
    }
  }
}
