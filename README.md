## DevOps Microservice Project (AWS + Terraform + EKS + Jenkins + Docker)

## Overview
A single Java microservice deployed on AWS EKS. Infrastructure is provisioned via Terraform (VPC with public/private subnets, IGW, NATGW; EKS; ECR; IAM user + EKS access). CI/CD uses Jenkins to build Docker image on **push to main** and deploy with Helm.

## Prerequisites
- Terraform >= 1.5
- AWS CLI
- kubectl, helm
- Jenkins with Docker and AWS CLI available; GitHub webhook configured.

## Terraform Deployment
```bash
cd terraform
terraform init
terraform apply -auto-approve
```
Outputs will include ECR repository URL and EKS cluster endpoint.

## Build & Push
Jenkins pipeline builds when code is pushed to **main** branch. Ensure Jenkins has AWS credentials and Docker.

## Helm Deploy
Pipeline runs:
```bash
aws eks update-kubeconfig --name eks-main --region ap-south-1
helm upgrade --install microservice helm/microservice --set image.repository=<ECR_URL> --set image.tag=1.0.0
```

## Access
Service type is **LoadBalancer** deployed in public subnets, accessible via the ELB DNS name. Nodes in private subnets use **NAT Gateway** for outbound (ECR pulls, updates). IGW provides internet ingress to the load balancer.

# Sample
