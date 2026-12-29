pipeline {
    agent { label 'ecommerce-agent' }

    options {
        disableConcurrentBuilds()
        timeout(time: 90, unit: 'MINUTES')
    }

    environment {
        CI = 'true'
        JAVA_HOME = "${env.JDK17_HOME}"
        PATH = "${env.JDK17_HOME}/bin:${env.PATH}"
        JAVA_TOOL_OPTIONS = '-XX:ActiveProcessorCount=2 -XX:TieredStopAtLevel=1'
    }
triggers {
    pollSCM('H/2 * * * *')
}

    stages {
        stage('Check Environment') {
            steps {
                sh '''
                    git --version
                    java -version
                    mvn -version
                    node --version
                    npm --version
                    test -f frontend/package-lock.json
                '''
            }
        }

        stage('Backend') {
            steps {
                script {
                    // Un seul service à la fois pour limiter la mémoire utilisée.
                    for (def name in ['Config', 'Discovery', 'Gateway', 'Auth', 'Product',
                                      'Cart', 'Order', 'Payment', 'Notification']) {
                        stage("${name}-service") {
                            catchError(buildResult: 'FAILURE', stageResult: 'FAILURE', catchInterruptions: false) {
                                dir("${name}-service/${name}-service") {
                                    try {
                                        sh 'mvn -B -U -ntp clean verify -DfailIfNoTests=true'
                                    } finally {
                                        junit testResults: 'target/surefire-reports/TEST-*.xml',
                                              allowEmptyResults: true
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        stage('Angular') {
            steps {
                dir('frontend') {
                    sh '''
                        npm ci --no-audit --no-fund --prefer-offline --maxsockets=4 --fetch-retries=4
                        npm run build
                        test -s dist/novastore-auth/browser/index.html
                    '''
                }
            }
        }
    }

    post {
        success { echo 'Les neuf services et Angular ont été compilés avec succès.' }
        failure { echo 'Consulter les étapes en échec et les rapports JUnit.' }
    }
}
