output "secret_arns" {
  value = { for k, s in aws_secretsmanager_secret.this : k => s.arn }
}

output "eso_role_arn" {
  value = try(aws_iam_role.eso[0].arn, null)
}
