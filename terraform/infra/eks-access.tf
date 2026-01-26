resource "aws_eks_access_entry" "rakesh" {
  cluster_name  = "eks-main"
  principal_arn = "arn:aws:iam::371483153359:user/Rakesh"
  type          = "STANDARD"
}

resource "aws_eks_access_policy_association" "rakesh_admin" {
  cluster_name  = "eks-main"
  principal_arn = aws_eks_access_entry.rakesh.principal_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }
}
