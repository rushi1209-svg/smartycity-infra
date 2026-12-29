output "plan_role_arn" {
  description = "ARN of the read-only role used by terraform plan."
  value       = aws_iam_role.plan.arn
}

output "apply_role_arn" {
  description = "ARN of the role used by terraform apply."
  value       = aws_iam_role.apply.arn
}
