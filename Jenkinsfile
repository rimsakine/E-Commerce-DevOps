pipeline {

    agent {
        label 'ecommerce-agent'
    }

    options {
        disableConcurrentBuilds()
        timeout(time: 30, unit: 'MINUTES')
    }

    stages {

        stage('Welcome') {
            steps {
                echo 'Bienvenue dans E-Commerce DevOps CI'
                echo 'Demarrage du pipeline Jenkins'
            }
        }

        stage('Check Environment') {
            steps {
                sh '''
                    echo "=== Git ==="
                    git --version

                    echo "=== Java ==="
                    java -version

                    echo "=== Maven avec Java 17 ==="
                    JAVA_HOME="$JDK17_HOME" mvn -version

                    echo "=== Node.js ==="
                    node --version

                    echo "=== npm ==="
                    npm --version
                '''
            }
        }

        stage('Check Project Structure') {
            steps {
                sh '''
                    pwd
                    ls -la

                    test -f Auth-service/Auth-service/pom.xml
                    test -f Product-service/Product-service/pom.xml
                    test -f frontend/package.json

                    echo "Structure du projet validee"
                '''
            }
        }
    }

    post {
        success {
            echo 'Pipeline execute avec succes'
        }

        failure {
            echo 'Echec du pipeline'
        }

        always {
            echo 'Fin du pipeline CI'
        }
    }
}