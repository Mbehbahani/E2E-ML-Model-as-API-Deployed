#!/bin/bash
set -e

echo "========================================="
echo "Manual Setup - ML Healthcare API"
echo "========================================="

# Update and install Docker
sudo apt-get update -y
sudo apt-get install -y docker.io awscli

# Start Docker
sudo systemctl start docker
sudo systemctl enable docker

# Add ubuntu to docker group
sudo usermod -aG docker ubuntu

# Login to ECR (using instance profile)
aws ecr get-login-password --region us-east-1 | sudo docker login --username AWS --password-stdin 780822965578.dkr.ecr.us-east-1.amazonaws.com

# Pull image
sudo docker pull 780822965578.dkr.ecr.us-east-1.amazonaws.com/ml-healthcare-api:latest

# Stop old container if exists
sudo docker stop ml-api 2>/dev/null || true
sudo docker rm ml-api 2>/dev/null || true

# Run container
sudo docker run -d --name ml-api --restart unless-stopped -p 8000:8000 780822965578.dkr.ecr.us-east-1.amazonaws.com/ml-healthcare-api:latest

echo "========================================="
echo "Setup complete!"
echo "========================================="
