# Terraform state in Cloudflare R2 (S3-compatible) — keeps the record of the AWS
# stack entirely off AWS. R2 credentials are NOT stored here; pass them at init:
#
#   terraform init \
#     -backend-config="access_key=$R2_ACCESS_KEY" \
#     -backend-config="secret_key=$R2_SECRET_KEY"

terraform {
  backend "s3" {
    bucket = "nullcanvas-tfstate"
    key    = "aws-stack/terraform.tfstate"
    region = "auto"

    endpoints = {
      s3 = "https://505dc3a26828d1c7a7451ebad6bf9074.r2.cloudflarestorage.com"
    }

    # R2 is not real AWS S3: use path-style addressing and skip AWS-only checks.
    use_path_style              = true
    skip_credentials_validation = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_s3_checksum            = true

    # S3-native state locking, no DynamoDB (requires Terraform >= 1.10).
    use_lockfile = true
  }
}
