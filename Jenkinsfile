pipeline {
  agent any
  environment {
    AWS_DEFAULT_REGION = 'ap-south-1'
    IMAGE_TAG = '1.0.0'
  }
  options {
    timestamps()
    disableConcurrentBuilds()
  }
  stages {
    stage('Checkout') {
      steps {
        checkout scm
      }
    }

    stage('Terraform Init & Apply Infra') {
      when { branch 'origin/feature' } // run infra on origin/feature branch
      steps {
        withCredentials([[$class: 'AmazonWebServicesCredentialsBinding',
                          credentialsId: 'aws-creds']]) {
          sh '''
            cd infra
            terraform init -input=false
            terraform plan -out=tfplan
            terraform apply -auto-approve tfplan
          '''
        }
      }
    }

    stage('Build & Unit Test') {
      when { branch 'origin/feature' }
      steps {
        sh 'mvn -q -f app/pom.xml clean package'
      }
    }

    stage('Login to ECR') {
      when { branch 'origin/feature' }
      steps {
        withCredentials([[$class: 'AmazonWebServicesCredentialsBinding',
                          credentialsId: 'aws-creds']]) {
          script {
            def ECR_REPO = sh(
              script: "cd infra && terraform output -raw ecr_repo_url",
              returnStdout: true
            ).trim()
            env.ECR_REPO = ECR_REPO  // save for later stages
            sh """
              aws ecr get-login-password --region ${AWS_DEFAULT_REGION} \
                | docker login --username AWS --password-stdin ${ECR_REPO}
            """
          }
        }
      }
    }

    stage('Build Image') {
      when { branch 'origin/feature' }
      steps {
        sh 'docker build -t ${ECR_REPO}:${IMAGE_TAG} app'
      }
    }

    stage('Push Image') {
      when { branch 'origin/feature' }
      steps {
        sh 'docker push ${ECR_REPO}:${IMAGE_TAG}'
      }
    }

    stage('Deploy to EKS via Helm') {
      when { branch 'origin/feature' }
      steps {
        withCredentials([[$class: 'AmazonWebServicesCredentialsBinding',
                          credentialsId: 'aws-creds']]) {
          sh """
            aws eks update-kubeconfig --name eks-main --region ${AWS_DEFAULT_REGION}
            helm upgrade --install microservice helm/microservice \
              --set image.repository=${ECR_REPO} --set image.tag=${IMAGE_TAG}
            kubectl rollout status deploy/microservice --timeout=120s
          """
        }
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
