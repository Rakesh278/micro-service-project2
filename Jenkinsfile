pipeline {
  agent any
  environment {
    AWS_DEFAULT_REGION = 'ap-south-1'
    ECR_REPO = 'your-account-id.dkr.ecr.ap-south-1.amazonaws.com/microservice'
    IMAGE_TAG = '1.0.0'
  }
  options {
    timestamps()
    disableConcurrentBuilds()
  }
  triggers {
    // Configure GitHub webhook to trigger; pipeline will filter to main branch
  }
  stages {
    stage('Checkout') {
      steps {
        checkout scm
      }
    }
    stage('Build & Unit Test') {
      when { branch 'main' }
      steps {
        sh 'mvn -q -f app/pom.xml clean package'
      }
    }
    stage('Login to ECR') {
      when { branch 'main' }
      steps {
        sh 'aws --version'
        sh 'aws ecr get-login-password --region ${AWS_DEFAULT_REGION} | docker login --username AWS --password-stdin ${ECR_REPO}'
      }
    }
    stage('Build Image') {
      when { branch 'main' }
      steps {
        sh 'docker build -t ${ECR_REPO}:${IMAGE_TAG} app'
      }
    }
    stage('Push Image') {
      when { branch 'main' }
      steps {
        sh 'docker push ${ECR_REPO}:${IMAGE_TAG}'
      }
    }
    stage('Deploy to EKS via Helm') {
      when { branch 'main' }
      steps {
        sh 'aws eks update-kubeconfig --name eks-main --region ${AWS_DEFAULT_REGION}'
        sh 'helm upgrade --install microservice helm/microservice --set image.repository=${ECR_REPO} --set image.tag=${IMAGE_TAG}'
        sh 'kubectl rollout status deploy/microservice --timeout=120s'
      }
    }
  }
  post {
    failure {
      echo 'Build or deploy failed.'
    }
    success {
      echo 'Deployment successful.'
    }
  }
}
