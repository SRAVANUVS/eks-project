#!/bin/bash

set -euxo pipefail

export DEBIAN_FRONTEND=noninteractive

# Update Ubuntu
apt-get update -y

# Install required packages
apt-get install -y \
  curl \
  unzip \
  tar \
  gzip \
  jq \
  git \
  ca-certificates

# Install AWS CLI v2
cd /tmp

curl -fsSL \
  "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" \
  -o "awscliv2.zip"

unzip -q awscliv2.zip

./aws/install

rm -rf aws awscliv2.zip

# Install kubectl
curl -fsSLo kubectl \
  "https://dl.k8s.io/release/v1.35.0/bin/linux/amd64/kubectl"

install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl

rm -f kubectl

# Install eksctl
curl -fsSL \
  "https://github.com/eksctl-io/eksctl/releases/latest/download/eksctl_Linux_amd64.tar.gz" \
  -o eksctl.tar.gz

tar -xzf eksctl.tar.gz -C /tmp

install -o root -g root -m 0755 /tmp/eksctl /usr/local/bin/eksctl

rm -f /tmp/eksctl /tmp/eksctl.tar.gz

# Install Helm
curl -fsSL \
  https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 \
  | bash

# Verify installations
aws --version
kubectl version --client
eksctl version
helm version

# Wait for EKS cluster to become ACTIVE
cluster_status=""

for retry_count in $(seq 1 60); do

  cluster_status=$(aws eks describe-cluster \
    --region "${aws_region}" \
    --name "${cluster_name}" \
    --query "cluster.status" \
    --output text 2>/dev/null || true)

  if [ "$cluster_status" = "ACTIVE" ]; then
    break
  fi

  sleep 15

done

if [ "$cluster_status" != "ACTIVE" ]; then
  echo "EKS cluster did not become ACTIVE"
  exit 1
fi

# Create kubeconfig directory
mkdir -p /home/ubuntu/.kube

chown -R ubuntu:ubuntu /home/ubuntu/.kube

# Configure kubectl for ubuntu user
sudo -u ubuntu -H env AWS_DEFAULT_REGION="${aws_region}" \
  aws eks update-kubeconfig \
  --region "${aws_region}" \
  --name "${cluster_name}" \
  --kubeconfig /home/ubuntu/.kube/config

# Configure Ubuntu user's shell
echo 'export KUBECONFIG=$HOME/.kube/config' >> /home/ubuntu/.bashrc

echo 'alias k=kubectl' >> /home/ubuntu/.bashrc

chown ubuntu:ubuntu /home/ubuntu/.bashrc

echo "Bastion bootstrap completed successfully"
