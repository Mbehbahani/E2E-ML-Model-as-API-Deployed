#!/usr/bin/env bash
# EC2 User Data Script for ML Healthcare API
# This script runs when the EC2 instance first boots

set -e

echo "==================================="
echo "Setting up ML Healthcare API"
echo "==================================="

# Update system
apt-get update -y
apt-get upgrade -y

# Install Docker
echo "Installing Docker..."
apt-get install -y docker.io
systemctl start docker
systemctl enable docker

# Add ubuntu user to docker group
usermod -aG docker ubuntu

# Pull and run the Docker container
echo "Pulling Docker image..."
DOCKER_IMAGE="${DOCKER_IMAGE:-yourusername/ml-healthcare-api:latest}"
docker pull "$DOCKER_IMAGE"

# Stop any existing container
docker stop ml-api 2>/dev/null || true
docker rm ml-api 2>/dev/null || true

# Run the container
echo "Starting ML API container..."
docker run -d \
  --name ml-api \
  --restart unless-stopped \
  -p 8000:8000 \
  "$DOCKER_IMAGE"

echo "==================================="
echo "Setup Complete!"
echo "API should be available at:"
echo "http://$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4):8000"
echo "==================================="
