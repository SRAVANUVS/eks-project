aws_region   = "ap-southeast-1"
project_name = "raham"

# Bastion configuration
bastion_ami_id           = "ami-00e5edbec5592db7b"
bastion_instance_type    = "m7i-flex.large"
bastion_root_volume_size = 30

key_pair_name    = "myekskp"
ssh_allowed_cidr = "REPLACE_WITH_YOUR_PUBLIC_IP/32"

# VPC configuration
vpc_cidr = "10.0.0.0/16"

azs = [
  "ap-southeast-1a",
  "ap-southeast-1b",
  "ap-southeast-1c"
]

public_subnet_cidrs = [
  "10.0.1.0/24",
  "10.0.2.0/24",
  "10.0.3.0/24"
]

private_subnet_cidrs = [
  "10.0.101.0/24",
  "10.0.102.0/24",
  "10.0.103.0/24"
]

# EKS configuration
cluster_name    = "raham-cluster-2"
cluster_version = "1.35"

# Managed node group
nodegroup_name      = "raham-cluster-2-ng-1"
node_instance_types = ["m7i-flex.large"]

node_volume_size  = 20
node_desired_size = 2
node_min_size     = 1
node_max_size     = 3


