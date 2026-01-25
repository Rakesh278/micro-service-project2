variable "iam_username" { type = string }
variable "cluster_name" { type = string }
variable "tags" { 
  type = map(string) 
  default = {} 
  }

resource "aws_iam_user" "dev_user" {
  name          = var.iam_username
  force_destroy = true
  tags = var.tags
}

resource "aws_iam_user_policy_attachment" "ecr_push_pull" {
  user       = aws_iam_user.dev_user.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPowerUser"
}

resource "aws_iam_user_policy_attachment" "eks_full_access" {
  user       = aws_iam_user.dev_user.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

# EKS Access Entry (fine-grained access to cluster)
resource "aws_eks_access_entry" "dev_user_access" {
  cluster_name  = var.cluster_name
  principal_arn = aws_iam_user.dev_user.arn
  type          = "STANDARD"
}

resource "aws_eks_access_policy_association" "dev_user_admin" {
  cluster_name = var.cluster_name
  principal_arn = aws_iam_user.dev_user.arn
  access_scope {
    type = "cluster"
  }
  policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
}

output "iam_user_name" { value = aws_iam_user.dev_user.name }
output "iam_user_arn" { value = aws_iam_user.dev_user.arn }
