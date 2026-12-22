output "state_bucket" {
  value = aws_s3_bucket.state.bucket
}

output "state_kms_key_arn" {
  value = module.state_kms.key_arn
}

output "plan_role_arn" {
  value = module.github_roles.plan_role_arn
}

output "apply_role_arn" {
  value = module.github_roles.apply_role_arn
}
