variable "repo_name" { type = string }
variable "tags" { 
  type = map(string) 
  default = { Name = "devops-microservice" }
 }

resource "aws_ecr_repository" "this" {
  name                 = var.repo_name
  image_tag_mutability = "MUTABLE"
  image_scanning_configuration { scan_on_push = true }
  tags = var.tags
}

output "repository_url" { value = aws_ecr_repository.this.repository_url }
