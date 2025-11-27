#!/bin/bash
# EC2 User Data Script for ML Healthcare API using AWS ECR
set -e

echo "==================================="
echo "Setting up ML Healthcare API from ECR"
echo "==================================="

# Update system
apt-get update -y
apt-get upgrade -y

# Install Docker
echo "Installing Docker..."
apt-get install -y docker.io awscli
systemctl start docker
systemctl enable docker

# Add ubuntu user to docker group
usermod -aG docker ubuntu

# Configure AWS CLI for ECR
export AWS_DEFAULT_REGION=us-east-1

# Login to ECR
echo "Logging in to AWS ECR..."
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin 780822965578.dkr.ecr.us-east-1.amazonaws.com

# Pull the Docker image
echo "Pulling Docker image from ECR..."
docker pull 780822965578.dkr.ecr.us-east-1.amazonaws.com/ml-healthcare-api:latest

# Stop any existing container
docker stop ml-api 2>/dev/null || true
docker rm ml-api 2>/dev/null || true

# Run the container
echo "Starting ML API container..."
docker run -d \
  --name ml-api \
  --restart unless-stopped \
  -p 8000:8000 \
  780822965578.dkr.ecr.us-east-1.amazonaws.com/ml-healthcare-api:latest

PUBLIC_IP=$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4)
echo "==================================="
echo "Setup Complete!"
echo "API should be available at:"
echo "http://$PUBLIC_IP:8000"
echo "==================================="
