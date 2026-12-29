output "zone_id" {
  description = "ID of the hosted zone."
  value       = local.zone_id
}

output "zone_name" {
  description = "DNS name of the hosted zone."
  value       = var.zone_name
}

output "name_servers" {
  description = "Delegate to these from the parent zone (empty when the zone already existed)."
  value       = var.create_zone ? aws_route53_zone.this[0].name_servers : []
}
