# PowerShell Script for Deploying ML API to AWS EC2
# Usage: .\deploy-to-ec2.ps1 -DockerImage "yourusername/ml-healthcare-api:latest"

param(
    [Parameter(Mandatory=$true)]
    [string]$DockerImage,
    
    [string]$KeyName = "ml-api-key",
    [string]$SecurityGroup = "ml-api-sg",
    [string]$InstanceType = "t2.micro",
    [string]$Region = "us-east-1"
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "ML Healthcare API - AWS EC2 Deployment" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Refresh PATH to ensure AWS CLI is available
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

# Check AWS CLI
try {
    $awsVersion = aws --version 2>&1
    Write-Host "✓ AWS CLI found: $awsVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ AWS CLI not found. Please install it first." -ForegroundColor Red
    Write-Host "  Run: winget install Amazon.AWSCLI" -ForegroundColor Yellow
    exit 1
}

# Check AWS credentials
try {
    $identity = aws sts get-caller-identity 2>&1 | ConvertFrom-Json
    Write-Host "✓ AWS credentials configured for account: $($identity.Account)" -ForegroundColor Green
} catch {
    Write-Host "✗ AWS credentials not configured." -ForegroundColor Red
    Write-Host "  Run: aws configure" -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "Step 1: Creating/Checking Key Pair..." -ForegroundColor Yellow

# Check if key pair exists
$keyExists = aws ec2 describe-key-pairs --key-names $KeyName --region $Region 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "  Creating new key pair: $KeyName" -ForegroundColor Cyan
    aws ec2 create-key-pair --key-name $KeyName --region $Region --query 'KeyMaterial' --output text | Out-File -Encoding ascii -FilePath "$KeyName.pem"
    
    # Set proper permissions
    icacls "$KeyName.pem" /inheritance:r | Out-Null
    icacls "$KeyName.pem" /grant:r "$($env:USERNAME):(R)" | Out-Null
    
    Write-Host "  ✓ Key pair created and saved to $KeyName.pem" -ForegroundColor Green
} else {
    Write-Host "  ✓ Key pair already exists: $KeyName" -ForegroundColor Green
}

Write-Host ""
Write-Host "Step 2: Creating/Checking Security Group..." -ForegroundColor Yellow

# Check if security group exists
$sgExists = aws ec2 describe-security-groups --group-names $SecurityGroup --region $Region 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "  Creating security group: $SecurityGroup" -ForegroundColor Cyan
    aws ec2 create-security-group --group-name $SecurityGroup --description "ML API Security Group" --region $Region | Out-Null
    
    # Allow SSH (port 22)
    Write-Host "  Adding SSH rule (port 22)..." -ForegroundColor Cyan
    aws ec2 authorize-security-group-ingress --group-name $SecurityGroup --protocol tcp --port 22 --cidr 0.0.0.0/0 --region $Region | Out-Null
    
    # Allow API (port 8000)
    Write-Host "  Adding API rule (port 8000)..." -ForegroundColor Cyan
    aws ec2 authorize-security-group-ingress --group-name $SecurityGroup --protocol tcp --port 8000 --cidr 0.0.0.0/0 --region $Region | Out-Null
    
    Write-Host "  ✓ Security group created with SSH and API access" -ForegroundColor Green
} else {
    Write-Host "  ✓ Security group already exists: $SecurityGroup" -ForegroundColor Green
}

Write-Host ""
Write-Host "Step 3: Preparing User Data Script..." -ForegroundColor Yellow

# Create user data script with Docker image variable
$userData = @"
#!/bin/bash
set -e
echo "Setting up ML Healthcare API..."
apt-get update -y
apt-get install -y docker.io
systemctl start docker
systemctl enable docker
usermod -aG docker ubuntu

echo "Pulling Docker image: $DockerImage"
docker pull $DockerImage

docker stop ml-api 2>/dev/null || true
docker rm ml-api 2>/dev/null || true

echo "Starting ML API container..."
docker run -d --name ml-api --restart unless-stopped -p 8000:8000 $DockerImage

PUBLIC_IP=`$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4)
echo "Setup complete! API available at: http://`$PUBLIC_IP:8000"
"@

$userData | Out-File -Encoding ascii -FilePath "user-data-temp.sh"

Write-Host "  ✓ User data script prepared" -ForegroundColor Green

Write-Host ""
Write-Host "Step 4: Launching EC2 Instance..." -ForegroundColor Yellow
Write-Host "  Instance Type: $InstanceType" -ForegroundColor Cyan
Write-Host "  Region: $Region" -ForegroundColor Cyan
Write-Host "  Docker Image: $DockerImage" -ForegroundColor Cyan

# Get latest Ubuntu 24.04 AMI
$amiId = aws ec2 describe-images `
    --owners 099720109477 `
    --filters "Name=name,Values=ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*" `
    --query 'sort_by(Images, &CreationDate)[-1].ImageId' `
    --output text `
    --region $Region

Write-Host "  Using AMI: $amiId (Ubuntu 24.04)" -ForegroundColor Cyan

# Launch instance
$instanceInfo = aws ec2 run-instances `
    --image-id $amiId `
    --count 1 `
    --instance-type $InstanceType `
    --key-name $KeyName `
    --security-groups $SecurityGroup `
    --user-data file://user-data-temp.sh `
    --region $Region `
    --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=ML-Healthcare-API}]' | ConvertFrom-Json

$instanceId = $instanceInfo.Instances[0].InstanceId

Write-Host "  ✓ Instance launched: $instanceId" -ForegroundColor Green

# Clean up temp file
Remove-Item "user-data-temp.sh" -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "Step 5: Waiting for instance to start..." -ForegroundColor Yellow
Write-Host "  This may take 1-2 minutes..." -ForegroundColor Cyan

aws ec2 wait instance-running --instance-ids $instanceId --region $Region

Write-Host "  ✓ Instance is running!" -ForegroundColor Green

Write-Host ""
Write-Host "Step 6: Getting instance details..." -ForegroundColor Yellow

$instanceDetails = aws ec2 describe-instances `
    --instance-ids $instanceId `
    --region $Region `
    --query 'Reservations[0].Instances[0]' | ConvertFrom-Json

$publicIp = $instanceDetails.PublicIpAddress
$publicDns = $instanceDetails.PublicDnsName

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "DEPLOYMENT SUCCESSFUL!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Instance ID:     $instanceId" -ForegroundColor Cyan
Write-Host "Public IP:       $publicIp" -ForegroundColor Cyan
Write-Host "Public DNS:      $publicDns" -ForegroundColor Cyan
Write-Host ""
Write-Host "API Endpoints:" -ForegroundColor Yellow
Write-Host "  Main:          http://$publicIp:8000" -ForegroundColor Cyan
Write-Host "  Docs:          http://$publicIp:8000/docs" -ForegroundColor Cyan
Write-Host ""
Write-Host "IMPORTANT: Wait 3-5 minutes for Docker to pull and start the container." -ForegroundColor Yellow
Write-Host ""
Write-Host "SSH Access:" -ForegroundColor Yellow
Write-Host "  ssh -i $KeyName.pem ubuntu@$publicIp" -ForegroundColor Cyan
Write-Host ""
Write-Host "To check container status:" -ForegroundColor Yellow
Write-Host "  ssh -i $KeyName.pem ubuntu@$publicIp 'docker ps'" -ForegroundColor Cyan
Write-Host "  ssh -i $KeyName.pem ubuntu@$publicIp 'docker logs ml-api'" -ForegroundColor Cyan
Write-Host ""
Write-Host "To stop the instance (to avoid charges):" -ForegroundColor Yellow
Write-Host "  aws ec2 stop-instances --instance-ids $instanceId --region $Region" -ForegroundColor Cyan
Write-Host ""
Write-Host "To terminate the instance (delete permanently):" -ForegroundColor Yellow
Write-Host "  aws ec2 terminate-instances --instance-ids $instanceId --region $Region" -ForegroundColor Cyan
Write-Host ""
Write-Host "========================================" -ForegroundColor Green

# Save deployment info
$deploymentInfo = @{
    Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    InstanceId = $instanceId
    PublicIp = $publicIp
    PublicDns = $publicDns
    DockerImage = $DockerImage
    Region = $Region
    KeyName = $KeyName
} | ConvertTo-Json

$deploymentInfo | Out-File -Encoding utf8 -FilePath "deployment-info.json"
Write-Host "Deployment info saved to deployment-info.json" -ForegroundColor Green
Write-Host ""
