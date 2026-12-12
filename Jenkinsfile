// Build -> Trivy scan -> Push ECR -> Deploy EKS -> verify rollout (service: ui)
pipeline {
  agent any
  triggers { githubPush() }            // GitHub webhook -> http://<jenkins-ip>:8080/github-webhook/
  options { timestamps() }

  // Learner Lab: LabRole is READ-ONLY on ECR, so pushes use the student's session credentials,
  // stored in Jenkins (Manage Jenkins > Credentials, kind "Secret text"). Never in Git.
  // They change every lab session: update the 3 secrets after each "Start Lab".
  environment {
    AWS_ACCESS_KEY_ID     = credentials('aws-access-key-id')
    AWS_SECRET_ACCESS_KEY = credentials('aws-secret-access-key')
    AWS_SESSION_TOKEN     = credentials('aws-session-token')
    AWS_REGION  = 'us-east-1'
    CLUSTER     = 'eks-shopops'
    NAMESPACE   = 'retail'
    AWS_ACCOUNT = sh(script: 'aws sts get-caller-identity --query Account --output text', returnStdout: true).trim()
    ECR_REGISTRY = "${AWS_ACCOUNT}.dkr.ecr.${AWS_REGION}.amazonaws.com"
    ECR_REPO     = "${ECR_REGISTRY}/retail-ui"
  }

  stages {
    stage('Build Docker Image') {
      steps { sh 'docker build -t ${ECR_REPO}:${BUILD_NUMBER} src/ui' }
    }
    stage('Trivy Security Scan') {
      steps { sh 'trivy image --severity HIGH,CRITICAL --exit-code 0 ${ECR_REPO}:${BUILD_NUMBER}' }
    }
    stage('Push to Amazon ECR') {
      steps {
        sh '''
          aws ecr get-login-password --region ${AWS_REGION} | docker login --username AWS --password-stdin ${ECR_REGISTRY}
          docker push ${ECR_REPO}:${BUILD_NUMBER}
        '''
      }
    }
    stage('Deploy to Amazon EKS') {
      steps {
        sh '''
          aws eks update-kubeconfig --name ${CLUSTER} --region ${AWS_REGION}
          kubectl set image deployment/ui ui=${ECR_REPO}:${BUILD_NUMBER} -n ${NAMESPACE}
          kubectl rollout status deployment/ui -n ${NAMESPACE} --timeout=180s
        '''
      }
    }
  }
  post { always { cleanWs() } }
}
