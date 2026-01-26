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
  stages{
  stage('Workspace Cleanup') {
  steps {
    deleteDir()
  }
  }
    stage('Checkout') { 
      steps {
        checkout scm
      }
    }

    // Bootstrap stage to create S3 + DynamoDB for Terraform backend
    stage('Bootstrap Backend') {
       when {
              changeset "**/*.tf"
            }
      steps {
        withCredentials([[$class: 'AmazonWebServicesCredentialsBinding',
                          credentialsId: 'aws-creds']]) {
          sh '''
            cd terraform/bootstrap
            terraform init -input=false
          '''
        }
      }
    }

    stage('Terraform Init & Apply Infra') {
    when {
              changeset "**/*.tf"
            }
      steps {
        withCredentials([[$class: 'AmazonWebServicesCredentialsBinding',
                          credentialsId: 'aws-creds']]) {
          sh '''
            cd terraform/infra
            terraform init -upgrade -reconfigure -input=false
            terraform providers
            terraform plan -out=tfplan
            terraform apply -auto-approve tfplan
          '''
        }
      }
    }

    stage('Build & Unit Test') {
      steps {
        sh 'mvn -q -f app/pom.xml clean package'
      }
    }

   stage('Login to ECR') {
  steps {
    withCredentials([[$class: 'AmazonWebServicesCredentialsBinding',
                      credentialsId: 'aws-creds']]) {
      script {
        // First init the backend
        sh "cd terraform/infra && terraform init -input=false"

        // Then capture only the output value
        def ECR_REPO = sh(
          script: "cd terraform/infra && terraform output -raw ecr_repo_url",
          returnStdout: true
        ).trim()

        env.ECR_REPO = ECR_REPO

        // Now login with the correct repo URL
        sh """
          aws ecr get-login-password --region ${AWS_DEFAULT_REGION} \
            | docker login --username AWS --password-stdin ${ECR_REPO}
        """
      }
    }
  }
}

    stage('Build Image') {
      steps {
        sh 'docker build -t ${ECR_REPO}:${IMAGE_TAG} app'
      }
    }

    stage('Push Image') {
      steps {
        sh 'docker push ${ECR_REPO}:${IMAGE_TAG}'
      }
    }

    

    stage('Deploy to EKS via Helm') {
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