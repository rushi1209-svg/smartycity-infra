# DR runs in the PROD account but its own region. The state bucket still lives in the prod
# account's bootstrap region (ap-south-1), so region below is the bucket's, not DR's.
bucket       = "smartcity-prod-tfstate-000000000000"
key          = "envs/dr/terraform.tfstate"
region       = "ap-south-1"
encrypt      = true
use_lockfile = true # S3-native locking; no DynamoDB table
