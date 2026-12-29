output "secret_arns" {
  description = "Secret ARN by secret name."
  value       = { for k, s in aws_secretsmanager_secret.this : k => s.arn }
}

output "eso_role_arn" {
  description = "ARN of the External Secrets Operator role. null when create_eso_role is false."
  value       = try(aws_iam_role.eso[0].arn, null)
}
