output "cluster_name" {
  value = module.eks.name
}

output "kubeconfig_command" {
  value = "aws eks update-kubeconfig --name ${module.eks.name} --region ${var.region}"
}
