# AWS Deployment Guide

## Prerequisites Setup

### 1. Install AWS CLI (Windows)
```bash
# Download and install from: https://awscli.amazonaws.com/AWSCLIV2.msi
# Or use winget:
winget install Amazon.AWSCLI
```

### 2. Configure AWS Credentials
```bash
aws configure
# Enter your:
# - AWS Access Key ID
# - AWS Secret Access Key
# - Default region (e.g., us-east-1)
# - Default output format (json)
```

## Deployment Options

### Option A: Deploy to AWS EC2 (Recommended for this project)

#### Step 1: Create EC2 Instance
```bash
# Run the provided script
.\deploy-ec2.bat
```

#### Step 2: SSH and Deploy
```bash
# SSH to your instance (use Git Bash on Windows)
ssh -i your-key.pem ubuntu@<EC2-PUBLIC-IP>

# Install Docker
sudo apt update
sudo apt install -y docker.io
sudo usermod -aG docker ubuntu
newgrp docker

# Pull and run your Docker image
docker pull <your-dockerhub-username>/project-ml-api
docker run -d -p 8000:8000 <your-dockerhub-username>/project-ml-api
```

### Option B: Deploy to AWS ECS with Fargate

#### Step 1: Build and Push to ECR
```bash
.\deploy-ecs.bat
```

#### Step 2: Access your API
```bash
# Get the load balancer URL from ECS console
http://<load-balancer-url>:8000/docs
```

## Quick Local Test First

```bash
# Build Docker image
docker build -t ml-api .

# Run locally
docker run -p 8000:8000 ml-api

# Test at http://localhost:8000/docs
```
