# Stores the bootstrap's own state in the bucket it creates (the bucket already exists, so this is safe).
# The root stack uses cloudfront-site/terraform.tfstate.
terraform {
  backend "s3" {
    bucket       = "joaoportfolio-site-terraform-state"
    key          = "bootstrap/terraform.tfstate"
    region       = "eu-west-1"
    encrypt      = true
    use_lockfile = true
  }
}
