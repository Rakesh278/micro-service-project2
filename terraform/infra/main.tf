locals {
  tags = {
    Project = var.project_name
  }
}

module "vpc" {
  source               = "./modules/vpc"
  vpc_cidr             = var.vpc_cidr
  azs                  = var.azs
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  tags                 = local.tags
}

module "ecr" {
  source    = "./modules/ecr"
  repo_name = "microservice"
  tags      = local.tags
}

module "eks" {
  source             = "./modules/eks"
  cluster_name       = "eks-main"
  eks_version        = var.eks_version
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  node_instance_type = var.node_instance_type
  desired_capacity   = var.desired_capacity
  tags               = local.tags
}

module "iam" {
  source       = "./modules/iam"
  iam_username = var.iam_username
  cluster_name = module.eks.cluster_name
  tags         = local.tags
}

# Configure providers to talk to EKS
# Use the cluster endpoint and certificate from module.eks
provider "kubernetes" {
  host                   = module.eks.cluster_endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.this.certificate_authority[0].data)
  token                  = data.aws_eks_cluster_auth.this.token
}

data "aws_eks_cluster" "this" {
  name = module.eks.cluster_name
  depends_on = [module.eks]
}

data "aws_eks_cluster_auth" "this" {
  name = module.eks.cluster_name
  depends_on = [module.eks]
}

provider "helm" {
  # The nested "kubernetes" block is not supported by the installed helm provider version.
  # Configure the Helm provider to use your kubeconfig (e.g. via KUBECONFIG env var or a local kubeconfig file),
  # or update the provider version to one that supports the nested "kubernetes" configuration.
}
resource "kubernetes_config_map_v1" "aws_auth" {
  metadata {
    name      = "aws-auth"
    namespace = "kube-system"
  }

  data = {
    mapUsers = yamlencode([
      {
        userarn  = "arn:aws:iam::371483153359:user/Rakesh"
        username = "rakesh"
        groups   = ["system:masters"]
      }
    ])
  }
}


