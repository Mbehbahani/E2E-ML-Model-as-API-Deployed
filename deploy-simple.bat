@echo off
echo ========================================
echo Simple AWS Deployment - Build and Push to DockerHub
echo ========================================

set DOCKERHUB_USERNAME=your-dockerhub-username
set IMAGE_NAME=project-ml-api

echo Step 1: Building Docker image...
docker build -t %IMAGE_NAME% .

echo Step 2: Tagging image...
docker tag %IMAGE_NAME%:latest %DOCKERHUB_USERNAME%/%IMAGE_NAME%:latest

echo Step 3: Login to DockerHub...
docker login

echo Step 4: Pushing to DockerHub...
docker push %DOCKERHUB_USERNAME%/%IMAGE_NAME%:latest

echo ========================================
echo Image pushed to DockerHub!
echo Now deploy to EC2:
echo 1. Launch EC2 instance (Ubuntu, open port 8000)
echo 2. SSH: ssh -i your-key.pem ubuntu@EC2-IP
echo 3. Install Docker: sudo apt update ^&^& sudo apt install -y docker.io
echo 4. Run: docker pull %DOCKERHUB_USERNAME%/%IMAGE_NAME%
echo 5. Run: docker run -d -p 8000:8000 %DOCKERHUB_USERNAME%/%IMAGE_NAME%
echo ========================================
pause
