# Replace <account_id> once the shared account exists (bootstrap output: state_bucket).
bucket       = "smartcity-shared-tfstate-000000000000"
key          = "envs/shared/terraform.tfstate"
region       = "ap-south-1"
encrypt      = true
use_lockfile = true # S3-native locking; no DynamoDB table
