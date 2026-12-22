output "cluster_name" {
  value = module.eks.name
}

output "kubeconfig_command" {
  value = "aws eks update-kubeconfig --name ${module.eks.name} --region ${var.region}"
}

output "zone_name_servers" {
  description = "Create an NS record for the prod zone in the shared zone with these."
  value       = module.dns.name_servers
}

output "external_secrets_role_arn" {
  value = module.secrets.eso_role_arn
}
