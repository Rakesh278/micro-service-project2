provider "aws" {
  region = var.region
}

# Kubernetes and Helm providers are configured after EKS cluster creation using data sources
