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