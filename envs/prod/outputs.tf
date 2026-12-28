output "cluster_name" {
  description = "Name of the prod EKS cluster."
  value       = module.eks.name
}

output "kubeconfig_command" {
  description = "Command that writes a kubeconfig entry for the prod cluster."
  value       = "aws eks update-kubeconfig --name ${module.eks.name} --region ${var.region}"
}

output "zone_name_servers" {
  description = "Create an NS record for the prod zone in the shared zone with these."
  value       = module.dns.name_servers
}

output "external_secrets_role_arn" {
  description = "IAM role ARN assumed by External Secrets Operator to read Secrets Manager."
  value       = module.secrets.eso_role_arn
}
