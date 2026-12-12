pipeline {
  agent any

  options {
    timestamps()
    disableConcurrentBuilds()
  }

  environment {
    // Jenkins "Secret text" credentials (refresh them after every lab restart)
    AWS_ACCESS_KEY_ID     = credentials('aws-access-key-id')
    AWS_SECRET_ACCESS_KEY = credentials('aws-secret-access-key')
    AWS_SESSION_TOKEN     = credentials('aws-session-token')
    AWS_DEFAULT_REGION    = 'us-east-1'

    IMAGE_REPO = 'retail-ui'
    IMAGE_TAG  = "${BUILD_NUMBER}"
    EKS_CLUSTER = 'eks-shopops'
    K8S_NAMESPACE = 'retail'
    K8S_DEPLOYMENT = 'ui'
    K8S_CONTAINER = 'ui'
  }

  stages {

    stage('Initialize AWS') {
      steps {
        script {
          env.AWS_ACCOUNT_ID = sh(
            script: 'aws sts get-caller-identity --query Account --output text',
            returnStdout: true
          ).trim()
          env.ECR_REGISTRY = "${env.AWS_ACCOUNT_ID}.dkr.ecr.${env.AWS_DEFAULT_REGION}.amazonaws.com"
          env.IMAGE_URI = "${env.ECR_REGISTRY}/${env.IMAGE_REPO}:${env.IMAGE_TAG}"
        }
      }
    }

    stage('Build Docker Image') {
      steps {
        sh '''
          test -f src/ui/Dockerfile
          docker build -t ${IMAGE_URI} src/ui
        '''
      }
    }

    stage('Trivy Security Scan') {
      steps {
        sh '''
          mkdir -p /var/lib/jenkins/tmp /var/lib/jenkins/trivy-cache
          export TMPDIR=/var/lib/jenkins/tmp
          trivy image --cache-dir /var/lib/jenkins/trivy-cache --scanners vuln \
            --severity HIGH,CRITICAL --exit-code 0 \
            ${ECR_REGISTRY}/retail-ui:${BUILD_NUMBER}
        '''
      }
    }

    stage('Push to Amazon ECR') {
      steps {
        sh '''
          aws ecr describe-repositories --repository-names ${IMAGE_REPO} >/dev/null 2>&1 \
            || aws ecr create-repository --repository-name ${IMAGE_REPO}

          aws ecr get-login-password --region ${AWS_DEFAULT_REGION} \
            | docker login --username AWS --password-stdin ${ECR_REGISTRY}

          docker push ${IMAGE_URI}
          docker tag ${IMAGE_URI} ${ECR_REGISTRY}/${IMAGE_REPO}:latest
          docker push ${ECR_REGISTRY}/${IMAGE_REPO}:latest
        '''
      }
    }

    stage('Deploy to Amazon EKS') {
      steps {
        sh '''
          aws eks update-kubeconfig --name ${EKS_CLUSTER} --region ${AWS_DEFAULT_REGION}
          kubectl get nodes

          kubectl set image deployment/${K8S_DEPLOYMENT} \
            ${K8S_CONTAINER}=${IMAGE_URI} -n ${K8S_NAMESPACE}

          kubectl rollout status deployment/${K8S_DEPLOYMENT} \
            -n ${K8S_NAMESPACE} --timeout=300s
        '''
      }
    }
  }

  post {
    always {
      sh '''
        docker rmi ${IMAGE_URI} || true
        docker image prune -f || true
      '''
      cleanWs()
    }
    success {
      echo "Deployed ${env.IMAGE_URI} to ${env.EKS_CLUSTER}"
    }
    failure {
      echo 'Build failed. Check the failing stage log above.'
    }
  }
}
