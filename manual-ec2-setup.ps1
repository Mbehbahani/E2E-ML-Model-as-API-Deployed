# Manual EC2 Setup Script
# Run this if automatic deployment didn't work

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Manual EC2 Setup for ML API" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$instanceIp = "3.87.92.79"
$region = "us-east-1"
$ecrUri = "780822965578.dkr.ecr.us-east-1.amazonaws.com/ml-healthcare-api:latest"

# Create setup script
$setupScript = @'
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
'@

$setupScript | Out-File -Encoding UTF8 -FilePath "setup-ec2-manual.sh"

Write-Host "Setup script created: setup-ec2-manual.sh" -ForegroundColor Green
Write-Host ""
Write-Host "To manually setup the EC2 instance:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Upload the script to EC2:" -ForegroundColor Cyan
Write-Host "   scp -i ml-api-key.pem setup-ec2-manual.sh ubuntu@$instanceIp`:~/" -ForegroundColor White
Write-Host ""
Write-Host "2. Connect to EC2:" -ForegroundColor Cyan  
Write-Host "   ssh -i ml-api-key.pem ubuntu@$instanceIp" -ForegroundColor White
Write-Host ""
Write-Host "3. Run the setup script:" -ForegroundColor Cyan
Write-Host "   chmod +x setup-ec2-manual.sh" -ForegroundColor White
Write-Host "   ./setup-ec2-manual.sh" -ForegroundColor White
Write-Host ""
Write-Host "4. Check container status:" -ForegroundColor Cyan
Write-Host "   sudo docker ps" -ForegroundColor White
Write-Host "   sudo docker logs ml-api" -ForegroundColor White
Write-Host ""
Write-Host "OR use AWS Systems Manager Session Manager (no SSH key needed):" -ForegroundColor Yellow
Write-Host "   aws ssm start-session --target i-021e0d6a284343cfb --profile mohabehb" -ForegroundColor White
Write-Host ""
