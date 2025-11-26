@echo off
echo ========================================
echo AWS CloudFormation Deployment
echo ========================================

set STACK_NAME=ml-api-stack
set KEY_NAME=your-key-pair-name
set DOCKER_IMAGE=your-dockerhub-username/project-ml-api

echo Creating CloudFormation stack...
aws cloudformation create-stack ^
  --stack-name %STACK_NAME% ^
  --template-body file://cloudformation-template.yaml ^
  --parameters ParameterKey=KeyName,ParameterValue=%KEY_NAME% ParameterKey=DockerImage,ParameterValue=%DOCKER_IMAGE%

echo Waiting for stack creation...
aws cloudformation wait stack-create-complete --stack-name %STACK_NAME%

echo Getting outputs...
aws cloudformation describe-stacks --stack-name %STACK_NAME% --query "Stacks[0].Outputs"

echo ========================================
echo Deployment Complete!
echo ========================================
pause
