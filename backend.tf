terraform {
  backend "s3" {
    bucket       = "sravan2611-project-zomato-tfstate"
    key          = "eks/raham-cluster-2/terraform.tfstate"
    region       = "ap-southeast-1"
    encrypt      = true
    use_lockfile = true
  }
}
