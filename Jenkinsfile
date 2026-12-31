pipeline {
    agent { label 'fa23-bai-003-linux' }

    triggers { githubPush() }

    options { disableConcurrentBuilds() }

    environment {
        IMAGE_TAG   = "${env.BUILD_NUMBER}"
        DOCKER_TEST = "portal-test-${env.BUILD_NUMBER}"
        COMPOSE_TEST = "portal-compose-test-${env.BUILD_NUMBER}"
    }

    stages {
        stage('Docker Info') {
            steps {
                sh 'docker version'
                sh 'docker compose version'
            }
        }

        stage('Build') {
            steps {
                sh 'rm -rf reports && mkdir reports'
                sh 'docker build -t assignment-portal:$IMAGE_TAG .'
            }
        }

        stage('Test with Docker') {
            steps {
                sh 'docker run --name $DOCKER_TEST assignment-portal:$IMAGE_TAG python -m pytest tests -v -p no:cacheprovider --junitxml=/tmp/results.xml -o junit_suite_name=docker-run'
            }
            post {
                always {
                    sh 'docker cp $DOCKER_TEST:/tmp/results.xml reports/docker-run.xml || true'
                    sh 'docker rm -f $DOCKER_TEST || true'
                }
            }
        }

        stage('Test with Compose') {
            steps {
                sh 'docker compose run --name $COMPOSE_TEST test python -m pytest tests -v -p no:cacheprovider --junitxml=/tmp/results.xml -o junit_suite_name=compose-test'
            }
            post {
                always {
                    sh 'docker cp $COMPOSE_TEST:/tmp/results.xml reports/compose-test.xml || true'
                    sh 'docker rm -f $COMPOSE_TEST || true'
                }
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub-creds', usernameVariable: 'DH_USER', passwordVariable: 'DH_TOKEN')]) {
                    sh '''
                        set +x
                        export DOCKER_CONFIG="$(mktemp -d)"
                        trap 'docker logout > /dev/null 2>&1 || true; rm -rf "$DOCKER_CONFIG"' EXIT
                        echo "$DH_TOKEN" | docker login -u "$DH_USER" --password-stdin
                        docker tag assignment-portal:$IMAGE_TAG "$DH_USER/assignment-portal:$GIT_COMMIT"
                        docker push "$DH_USER/assignment-portal:$GIT_COMMIT"
                        echo "Pushed tag: $GIT_COMMIT"
                    '''
                }
            }
        }

        stage('Deploy') {
            steps {
                sh 'docker compose up -d --no-build portal'
            }
        }

        stage('Health Check') {
            steps {
                sh 'docker compose up -d --no-build --wait --wait-timeout 90 portal'
                sh '''docker compose exec -T portal python -c "import urllib.request; print('HTTP', urllib.request.urlopen('http://127.0.0.1:5000/', timeout=5).status)"'''
                sh 'docker compose ps'
            }
        }
    }

    post {
        always {
            junit testResults: 'reports/*.xml', allowEmptyResults: true
        }
    }
}
