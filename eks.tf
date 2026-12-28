module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.31"

  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version

  cluster_endpoint_public_access = true

  enable_cluster_creator_admin_permissions = true

  authentication_mode = "API_AND_CONFIG_MAP"

  # Use EKS-managed add-ons
  bootstrap_self_managed_addons = false

  cluster_addons = {
    vpc-cni = {
      most_recent    = true
      before_compute = true
    }

    kube-proxy = {
      most_recent = true
    }

    coredns = {
      most_recent = true
    }
  }

  # KMS encryption
  create_kms_key = true

  # CloudWatch control plane logging
  create_cloudwatch_log_group            = true
  cloudwatch_log_group_retention_in_days = 90

  cluster_enabled_log_types = [
    "api",
    "audit",
    "authenticator"
  ]

  # Bastion administrator access
  access_entries = {
    bastion-admin = {
      principal_arn = aws_iam_role.bastion.arn
      type          = "STANDARD"

      policy_associations = {
        admin = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

          access_scope = {
            type = "cluster"
          }
        }
      }
    }
  }

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  # OIDC provider for IRSA
  enable_irsa = true

  eks_managed_node_group_defaults = {
    ami_type = "AL2023_x86_64_STANDARD"
  }

  eks_managed_node_groups = {
    (var.nodegroup_name) = {
      instance_types = var.node_instance_types
      capacity_type  = "ON_DEMAND"

      min_size     = var.node_min_size
      max_size     = var.node_max_size
      desired_size = var.node_desired_size

      disk_size = var.node_volume_size

      create_launch_template     = false
      use_custom_launch_template = false

      remote_access = {
        ec2_ssh_key               = var.key_pair_name
        source_security_group_ids = [aws_security_group.bastion_sg.id]
      }

      labels = {
        role = "worker"
      }

      tags = {
        Name = "${var.cluster_name}-eks-node"
      }
    }
  }

  # Allow bastion to reach Kubernetes API
  cluster_security_group_additional_rules = {
    ingress_from_bastion = {
      description              = "Allow bastion to access EKS API"
      protocol                 = "tcp"
      from_port                = 443
      to_port                  = 443
      type                     = "ingress"
      source_security_group_id = aws_security_group.bastion_sg.id
    }
  }

  tags = {
    Name = var.cluster_name
  }
}
