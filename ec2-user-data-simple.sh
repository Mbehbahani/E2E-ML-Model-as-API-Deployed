#!/bin/bash
set -ex
exec > >(tee /var/log/user-data.log|logger -t user-data -s 2>/dev/console) 2>&1

echo "========================================="
echo "ML Healthcare API Setup - Starting"
echo "========================================="

# Update system
apt-get update -y

# Install Docker
apt-get install -y docker.io

# Start Docker
systemctl start docker
systemctl enable docker

# Give it a moment
sleep 5

# Pull the image (now publicly accessible)
docker pull 780822965578.dkr.ecr.us-east-1.amazonaws.com/ml-healthcare-api:latest

# Run the container
docker run -d \
  --name ml-api \
  --restart unless-stopped \
  -p 8000:8000 \
  780822965578.dkr.ecr.us-east-1.amazonaws.com/ml-healthcare-api:latest

echo "========================================="
echo "Setup Complete!"
echo "Container status:"
docker ps
echo "========================================="
