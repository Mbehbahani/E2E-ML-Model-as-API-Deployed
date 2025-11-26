# Complete Setup and Deployment Guide

## Current Status
✅ Repository cloned
✅ Docker installed
⚠️ Docker Desktop not running
⚠️ AWS CLI not installed

## Step-by-Step Deployment

### Step 1: Start Docker Desktop
1. Open Docker Desktop application
2. Wait for it to fully start (whale icon in system tray should be steady)

### Step 2: Install AWS CLI
```bash
# Download and install from:
https://awscli.amazonaws.com/AWSCLIV2.msi

# Or use winget:
winget install Amazon.AWSCLI
```

### Step 3: Configure AWS Credentials
```bash
aws configure
# Enter your AWS credentials from IAM console
```

### Step 4: Test Docker Build Locally
```bash
cd d:\Railway\2bigPro\1starter\E2E-ML-Model-as-API-Deployed
docker build -t ml-api .
docker run -p 8000:8000 ml-api
```
Visit: http://localhost:8000/docs

### Step 5: Deploy to AWS (Choose One)

#### Option A: CloudFormation (Automated - Easiest)
1. Create EC2 Key Pair in AWS Console
2. Push image to DockerHub:
   ```bash
   docker tag ml-api YOUR-USERNAME/ml-api
   docker login
   docker push YOUR-USERNAME/ml-api
   ```
3. Edit `deploy-cloudformation.bat`:
   - Set KEY_NAME to your key pair name
   - Set DOCKER_IMAGE to YOUR-USERNAME/ml-api
4. Run: `deploy-cloudformation.bat`

#### Option B: Manual EC2
1. Push to DockerHub (see above)
2. AWS Console → EC2 → Launch Instance:
   - Ubuntu 24.04
   - t2.micro (free tier)
   - Create/select key pair
   - Security group: Allow ports 22, 8000
3. SSH to instance:
   ```bash
   ssh -i your-key.pem ubuntu@<EC2-IP>
   sudo apt update && sudo apt install -y docker.io
   sudo usermod -aG docker ubuntu
   newgrp docker
   docker pull YOUR-USERNAME/ml-api
   docker run -d -p 8000:8000 YOUR-USERNAME/ml-api
   ```

#### Option C: AWS ECS/Fargate
1. Edit `deploy-ecs.bat` with your AWS region
2. Run: `deploy-ecs.bat`
3. Update subnet/security group IDs when prompted

### Step 6: Test Your Deployment
```bash
# Replace <IP> with your EC2 public IP or load balancer URL
curl http://<IP>:8000/
# Or visit in browser: http://<IP>:8000/docs
```

## Quick Commands Reference

```bash
# Build locally
docker build -t ml-api .

# Run locally
docker run -p 8000:8000 ml-api

# Push to DockerHub
docker tag ml-api username/ml-api
docker push username/ml-api

# Deploy with CloudFormation
deploy-cloudformation.bat

# Check AWS resources
aws ec2 describe-instances
aws cloudformation describe-stacks
```

## Cleanup (Stop Charges)

```bash
# Delete CloudFormation stack
aws cloudformation delete-stack --stack-name ml-api-stack

# Or manually terminate EC2 instance in AWS Console
```

## Estimated Costs
- **Free Tier**: t2.micro EC2 (750 hours/month for 12 months)
- **After Free Tier**: ~$8-10/month for t2.micro
- **ECS Fargate**: ~$15-20/month

## Need Help?
- Docker not starting: Restart Docker Desktop
- AWS CLI errors: Run `aws configure` again
- Port 8000 blocked: Check security group rules in AWS Console
- Container crashes: Check logs with `docker logs <container-id>`
