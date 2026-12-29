output "state_bucket" {
  description = "Name of the S3 bucket that holds Terraform state. Goes into each env's backend.hcl."
  value       = aws_s3_bucket.state.bucket
}

output "state_kms_key_arn" {
  description = "ARN of the KMS key that encrypts the state bucket."
  value       = module.state_kms.key_arn
}

output "plan_role_arn" {
  description = "ARN of the read-only role CI assumes to run terraform plan."
  value       = module.github_roles.plan_role_arn
}

output "apply_role_arn" {
  description = "ARN of the role CI assumes to run terraform apply."
  value       = module.github_roles.apply_role_arn
}
