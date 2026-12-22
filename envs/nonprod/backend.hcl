# Replace <account_id> and region once the nonprod account exists (bootstrap output: state_bucket).
bucket       = "smartcity-nonprod-tfstate-000000000000"
key          = "envs/nonprod/terraform.tfstate"
region       = "ap-south-1"
encrypt      = true
use_lockfile = true # S3-native locking; no DynamoDB table
