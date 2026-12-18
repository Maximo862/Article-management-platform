terraform {
  backend "s3" {
    bucket       = "maximo-terraform-state-626537716663"
    key          = "bindin-gg/terraform.tfstate"
    region       = "us-east-2"
    use_lockfile = true
  }
}