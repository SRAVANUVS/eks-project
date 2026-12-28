import {
  to = module.eks.module.kms.aws_kms_alias.this["cluster"]
  id = "alias/eks/raham-cluster-1"
}

import {
  to = module.eks.aws_cloudwatch_log_group.this[0]
  id = "/aws/eks/raham-cluster-1/cluster"
}
