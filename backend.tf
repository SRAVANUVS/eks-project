terraform {
  backend "s3" {
    bucket       = "sravan2611-project-zomato-tfstate"
    key          = "eks/raham-cluster-1/terraform.tfstate"
    region       = "ap-southeast-1"
    encrypt      = true
    use_lockfile = true # Terraform 1.10+ native S3 locking
  }
}
