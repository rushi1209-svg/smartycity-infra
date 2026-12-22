output "kms_key_arn" {
  description = "Use as prod's replica_kms_key_arn."
  value       = module.kms.key_arn
}

output "backup_vault_arn" {
  description = "Use as prod's backup copy destination."
  value       = aws_backup_vault.this.arn
}

output "replica_bucket_arn" {
  description = "Use as prod's replica_bucket_arn."
  value       = module.replica_bucket.bucket_arn
}
