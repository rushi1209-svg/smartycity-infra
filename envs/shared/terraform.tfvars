# --- placeholders: fill in when the account and region plan are decided ---
region        = "ap-south-1"
account_id    = "000000000000"
account_alias = "shared"

# One ECR repository per microservice (the 24 services go here).
ecr_repositories = ["user-service"]

# Workload account ids that may pull images.
ecr_pull_account_ids = ["000000000000"]

# Set to "ap-south-2" to replicate images to the DR region.
dr_region = null

domain_name = "smartcity.example.com"
