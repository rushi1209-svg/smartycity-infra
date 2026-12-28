output "ecr_repository_urls" {
  description = "Repository URLs of the ECR repositories, keyed by service."
  value       = module.ecr.repository_urls
}

output "zone_name_servers" {
  description = "Delegate the domain to these at the registrar."
  value       = module.dns.name_servers
}

output "artifacts_bucket" {
  description = "ID of the shared build-artifacts S3 bucket."
  value       = module.artifacts.bucket_id
}
