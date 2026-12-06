pipeline {
    agent any
    tools {
        maven 'Maven 3.9.16'
    }
    options {
        skipDefaultCheckout(true)
    }

    stages {
        stage('Checkout Source Code') {
            steps {
                checkout scm
            }
        }

        stage('Build Application') {
            steps {
                bat 'mvn clean compile'
            }
        }

        stage('Unit Testing') {
            steps {
                bat 'mvn test'
            }
            post {
                always {
                    junit 'target/surefire-reports/*.xml'
                }
            }
        }

        stage('Package Application') {
            steps {
                bat 'mvn package -DskipTests'
                archiveArtifacts artifacts: 'target/*.jar',
                                 fingerprint: true
            }
        }
         stage('Build Docker Image') {
            steps {
                					bat'"C:/Users/CBrom/AppData/Local/Programs/DockerDesktop/resources/bin/docker.exe" version'
                	bat'"C:/Users/CBrom/AppData/Local/Programs/DockerDesktop/resources/bin/docker.exe" build -t study-spot-finder:final .'
            }
        }
        stage('Terraform Deployment') {
            steps {
                dir('terraform') {
                    bat 'C:/terraform/terraform.exe init -input=false'
                    bat 'C:/terraform/terraform.exe validate'
                    bat 'C:/terraform/terraform.exe plan -input=false -replace=docker_container.study_spot -out=deployment.tfplan'
                    bat 'C:/terraform/terraform.exe apply -input=false -auto-approve deployment.tfplan'
                }
                sleep time: 30, unit: 'SECONDS'
            }
        }
 stage('Automated Load Testing') {
            steps {
                bat 'powershell -NoProfile -ExecutionPolicy Bypass -File scripts/load-test.ps1 -Url http://localhost:8086 -Requests 100 -Workers 4'
            }
            post {
                always {
                    archiveArtifacts artifacts: 'load-test-results.csv',
                                     allowEmptyArchive: true
                }
            }
        }
    }

    post {
        success {
            echo 'Pipeline completed successfully!'
        }
        failure {
            echo 'Pipeline failed. Review the console output.'
        }
    }
}