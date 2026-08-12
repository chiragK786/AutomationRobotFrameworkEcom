pipeline {
    agent any

    parameters {
        choice(
            name: 'SUITE',
            choices: ['smoke', 'regression', 'all', 'e2e', 'negative'],
            description: 'Which tagged suite to execute'
        )
        choice(
            name: 'BROWSER',
            choices: ['chrome', 'firefox'],
            description: 'Browser for SeleniumLibrary'
        )
        booleanParam(
            name: 'HEADLESS',
            defaultValue: true,
            description: 'Run browser headless (recommended on CI agents)'
        )
    }

    environment {
        PYTHONUNBUFFERED = '1'
        // Override config/settings.yaml values for this build
        BROWSER = "${params.BROWSER}"
        HEADLESS = "${params.HEADLESS}"
    }

    options {
        timestamps()
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '20', artifactNumToKeepStr: '10'))
        timeout(time: 45, unit: 'MINUTES')
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Setup Python') {
            steps {
                sh '''
                    python3 -m venv .venv
                    . .venv/bin/activate
                    pip install --upgrade pip
                    pip install -r requirements.txt
                '''
            }
        }

        stage('Prepare reports folder') {
            steps {
                sh 'mkdir -p reports/screenshots'
            }
        }

        stage('Run Robot tests') {
            steps {
                script {
                    def tagArgs = ''
                    switch (params.SUITE) {
                        case 'smoke':
                            tagArgs = '--include smoke'
                            break
                        case 'e2e':
                            tagArgs = '--include e2e'
                            break
                        case 'negative':
                            tagArgs = '--include negative'
                            break
                        case 'regression':
                            tagArgs = '--include regression'
                            break
                        default:
                            tagArgs = ''
                    }

                    // variablefile lets CI override browser/headless without editing YAML
                    sh """
                        . .venv/bin/activate
                        robot \\
                          --outputdir reports \\
                          --variable BROWSER:${params.BROWSER} \\
                          --variable HEADLESS:${params.HEADLESS} \\
                          --loglevel INFO \\
                          --xunit xunit.xml \\
                          --reporttitle "SauceDemo Ecom Automation Report" \\
                          --logtitle "SauceDemo Execution Log" \\
                          ${tagArgs} \\
                          tests/
                    """
                }
            }
            post {
                always {
                    // Publish Robot Framework HTML report / log / output.xml
                    robot(
                        outputPath: 'reports',
                        outputFileName: 'output.xml',
                        reportFileName: 'report.html',
                        logFileName: 'log.html',
                        passThreshold: 90.0,
                        unstableThreshold: 75.0,
                        onlyCritical: false
                    )
                    junit allowEmptyResults: true, testResults: 'reports/xunit.xml'
                    archiveArtifacts artifacts: 'reports/**/*', fingerprint: true, allowEmptyArchive: true
                }
            }
        }
    }

    post {
        success {
            echo 'Suite finished green — HTML report archived under reports/'
        }
        unstable {
            echo 'Some cases failed (unstable). Check Robot report.html in build artifacts.'
        }
        failure {
            echo 'Pipeline failed. Open log.html from artifacts for stack traces and screenshots.'
        }
        cleanup {
            cleanWs(deleteDirs: true, notFailBuild: true)
        }
    }
}
