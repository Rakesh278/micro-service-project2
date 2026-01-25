terraform {
  backend "s3" {
    bucket         = "rakesh-terraform-devops-state-ap-south-1"
    key            = "eks/terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}
