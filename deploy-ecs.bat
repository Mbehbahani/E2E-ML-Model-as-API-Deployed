@echo off
echo ========================================
echo AWS ECS Deployment Script
echo ========================================

set AWS_REGION=us-east-1
set ECR_REPO_NAME=ml-api-repo
set CLUSTER_NAME=ml-api-cluster
set SERVICE_NAME=ml-api-service

echo Step 1: Creating ECR Repository...
aws ecr create-repository --repository-name %ECR_REPO_NAME% --region %AWS_REGION% 2>nul

echo Step 2: Getting ECR login...
for /f "tokens=*" %%i in ('aws ecr get-login-password --region %AWS_REGION%') do set ECR_PASSWORD=%%i
for /f "tokens=*" %%i in ('aws sts get-caller-identity --query Account --output text') do set AWS_ACCOUNT_ID=%%i

set ECR_URI=%AWS_ACCOUNT_ID%.dkr.ecr.%AWS_REGION%.amazonaws.com/%ECR_REPO_NAME%

echo Step 3: Docker login to ECR...
echo %ECR_PASSWORD% | docker login --username AWS --password-stdin %AWS_ACCOUNT_ID%.dkr.ecr.%AWS_REGION%.amazonaws.com

echo Step 4: Building Docker image...
docker build -t %ECR_REPO_NAME% .

echo Step 5: Tagging image...
docker tag %ECR_REPO_NAME%:latest %ECR_URI%:latest

echo Step 6: Pushing to ECR...
docker push %ECR_URI%:latest

echo Step 7: Creating ECS Cluster...
aws ecs create-cluster --cluster-name %CLUSTER_NAME% --region %AWS_REGION%

echo Step 8: Registering task definition...
aws ecs register-task-definition --cli-input-json file://ecs-task-definition.json --region %AWS_REGION%

echo Step 9: Creating ECS Service...
aws ecs create-service --cluster %CLUSTER_NAME% --service-name %SERVICE_NAME% --task-definition ml-api-task --desired-count 1 --launch-type FARGATE --network-configuration "awsvpcConfiguration={subnets=[subnet-xxxxx],securityGroups=[sg-xxxxx],assignPublicIp=ENABLED}" --region %AWS_REGION%

echo ========================================
echo Deployment Complete!
echo Check AWS ECS Console for service URL
echo ========================================
pause
