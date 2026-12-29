output "node_role_arn" {
  description = "ARN of the IAM role shared by the nodes."
  value       = aws_iam_role.node.arn
}

output "node_group_names" {
  description = "Names of the managed node groups."
  value       = keys(aws_eks_node_group.this)
}
