output "cluster_name" {
  description = "Name of the DR EKS cluster."
  value       = module.eks.name
}

output "kubeconfig_command" {
  description = "Command that writes a kubeconfig entry for the DR cluster."
  value       = "aws eks update-kubeconfig --name ${module.eks.name} --region ${var.region}"
}

output "replica_bucket_arn" {
  description = "Put into envs/prod terraform.tfvars as dr_replica_bucket_arn."
  value       = module.dr.replica_bucket_arn
}

output "dr_kms_key_arn" {
  description = "Put into envs/prod terraform.tfvars as dr_kms_key_arn."
  value       = module.dr.kms_key_arn
}

output "backup_vault_arn" {
  description = "ARN of the AWS Backup vault that holds DR recovery points."
  value       = module.dr.backup_vault_arn
}
