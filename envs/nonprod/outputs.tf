output "cluster_name" {
  description = "Name of the nonprod EKS cluster."
  value       = module.eks.name
}

output "vpc_id" {
  description = "ID of the nonprod VPC."
  value       = module.vpc.vpc_id
}

output "cluster_endpoint" {
  description = "API server endpoint of the nonprod EKS cluster."
  value       = module.eks.endpoint
}

output "kubeconfig_command" {
  description = "Command that writes a kubeconfig entry for the nonprod cluster."
  value       = "aws eks update-kubeconfig --name ${module.eks.name} --region ${var.region}"
}
