provider "aws" {
  region = var.aws_region
}

# Kubernetes and Helm providers are configured after EKS cluster creation using data sources
