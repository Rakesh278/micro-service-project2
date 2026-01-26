variable "project_name" {
  type    = string
  default = "devops-microservice"
}
variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}
variable "azs" {
  type    = list(string)
  default = ["ap-south-1a", "ap-south-1b"]
}
variable "public_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.1.0/24", "10.0.2.0/24"]
}
variable "private_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.101.0/24", "10.0.102.0/24"]
}
variable "eks_version" {
  type    = string
  default = "1.29"
}
variable "node_instance_type" {
  type    = string
  default = "t3.medium"
}
variable "desired_capacity" {
  type    = number
  default = 2
}
variable "iam_username" {
  type    = string
  default = "devops_user"
}
variable "aws_region" {
  default = "ap-south-1"
}

variable "ecr_repo_name" {
  default = "microservice"
}

variable "account_id" {
  default = "371483153359"
}
variable "map_users" {
  description = "List of IAM users to map into aws-auth"
  type = list(object({
    userarn  = string
    username = string
    groups   = list(string)
  }))
  default = []
}


