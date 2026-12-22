# Replace <account_id> once the prod account exists (bootstrap output: state_bucket).
bucket       = "smartcity-prod-tfstate-000000000000"
key          = "envs/prod/terraform.tfstate"
region       = "ap-south-1"
encrypt      = true
use_lockfile = true # S3-native locking; no DynamoDB table
