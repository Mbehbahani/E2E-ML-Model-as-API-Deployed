# AWS EC2 Deployment Details

## ⚠️ CURRENT STATUS: TROUBLESHOOTING

**Timestamp**: November 26, 2025  
**AWS Account**: 780822965578  
**Region**: us-east-1  
**Profile**: mohabehb  

## Latest EC2 Instance Details (ACTIVE)
- **Instance ID**: i-075664ab1efbcd59e
- **Public IP**: 98.80.75.48
- **Public DNS**: ec2-98-80-75-48.compute-1.amazonaws.com
- **Instance Type**: t2.micro (Free Tier)
- **AMI**: ami-0c1f44f890950b53c (Ubuntu 24.04)
- **Key Pair**: ml-api-key (saved as ml-api-key.pem)
- **Security Group**: ml-api-sg (sg-06615fe7bead84386)
- **Status**: Running (setup in progress)

## API Access (When Ready)
- **Main API**: http://98.80.75.48:8000
- **API Documentation**: http://98.80.75.48:8000/docs
- **Health Check**: http://98.80.75.48:8000/

## ⚠️ ISSUE: API Not Yet Accessible

The instance is running but the API port is not accessible. This could be due to:
1. Docker container still pulling/starting (659 MB image)
2. User-data script still executing
3. Potential issue with the setup script

## 🔧 TROUBLESHOOTING STEPS

### Step 1: Check Instance in AWS Console
Visit: https://us-east-1.console.aws.amazon.com/ec2/home?region=us-east-1#Instances:

You should see instance: **ML-Healthcare-API-v2** (i-075664ab1efbcd59e)

### Step 2: Wait Longer
Docker needs to pull a 659 MB image. This can take 5-10 minutes depending on AWS network speed.

**Please wait another 5 minutes and try:**
```powershell
curl http://98.80.75.48:8000/
```

### Step 3: Connect via AWS Console (EASIEST METHOD)
1. Go to AWS Console → EC2 → Instances
2. Select instance `i-075664ab1efbcd59e`
3. Click "Connect" button
4. Choose "EC2 Instance Connect"
5. Click "Connect"
6. In the terminal, run:
```bash
sudo docker ps
sudo docker logs ml-api
```

### Step 4: Manual Setup (IF NEEDED)
If automatic setup didn't work, connect via AWS Console (Step 3) and run:

```bash
# Check if Docker is installed
docker --version

# If not, install it
sudo apt-get update
sudo apt-get install -y docker.io
sudo systemctl start docker

# Pull the image
sudo docker pull 780822965578.dkr.ecr.us-east-1.amazonaws.com/ml-healthcare-api:latest

# Run the container
sudo docker run -d --name ml-api --restart unless-stopped -p 8000:8000 780822965578.dkr.ecr.us-east-1.amazonaws.com/ml-healthcare-api:latest

# Check status
sudo docker ps
sudo docker logs ml-api
```

### Step 5: Check User Data Logs
Connect via AWS Console and run:
```bash
# Check if user-data script ran
sudo cat /var/log/cloud-init-output.log | grep -A 20 "ML Healthcare"

# Check user-data log
sudo cat /var/log/user-data.log
```

## Docker Image
- **ECR Repository**: 780822965578.dkr.ecr.us-east-1.amazonaws.com/ml-healthcare-api
- **Image Tag**: latest
- **Repository ARN**: arn:aws:ecr:us-east-1:780822965578:repository/ml-healthcare-api

## Security Configuration
**Security Group Rules**:
- SSH (Port 22): 0.0.0.0/0
- API (Port 8000): 0.0.0.0/0

## SSH Access
```powershell
ssh -i ml-api-key.pem ubuntu@3.87.92.79
```

## Test API (Once Container is Running)
```powershell
# Health check
curl http://98.80.75.48:8000/

# Make a prediction
$body = @{
    patient_age = 45
    claim_amount = 1500.50
    region = "North"
    provider_type = "Hospital"
    claim_type = "Outpatient"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://98.80.75.48:8000/predict" -Method Post -Body $body -ContentType "application/json"
```

## 📊 What Was Successfully Deployed

✅ AWS ECR Repository created and image pushed  
✅ Security Group configured (ports 22, 8000)  
✅ SSH Key Pair created  
✅ EC2 Instance launched (t2.micro)  
✅ IAM Role for EC2-ECR access created  
⏳ Container startup (in progress)  

## 🔍 Current Investigation

The instance is running but the API is not yet accessible on port 8000.

**Most Likely Cause**: Docker is still pulling the 659 MB image from ECR.

**Next Steps**:
1. Wait 5-10 more minutes
2. Use AWS Console → EC2 Instance Connect to check status
3. Run manual setup commands if needed (see Step 4 above)

## IMPORTANT: Cleanup Commands

### Current Active Instance
```powershell
# Terminate instance
aws ec2 terminate-instances --instance-ids i-075664ab1efbcd59e --region us-east-1 --profile mohabehb

# Wait for termination
aws ec2 wait instance-terminated --instance-ids i-075664ab1efbcd59e --region us-east-1 --profile mohabehb

# Delete security group
aws ec2 delete-security-group --group-name ml-api-sg --region us-east-1 --profile mohabehb

# Delete key pair
aws ec2 delete-key-pair --key-name ml-api-key --region us-east-1 --profile mohabehb

# Delete ECR repository
aws ecr delete-repository --repository-name ml-healthcare-api --force --region us-east-1 --profile mohabehb
```

## Cost Information
- **t2.micro**: Free tier eligible (750 hours/month for 12 months)
- **Data Transfer**: First 100 GB out is free
- **ECR Storage**: $0.10 per GB/month (your image is ~0.65 GB = ~$0.065/month)
- **Estimated Monthly Cost**: $0 (within free tier) to ~$8-10 (after free tier)

## Monitoring
- **AWS Console**: https://console.aws.amazon.com/ec2
- **CloudWatch Logs**: Check for system metrics
- **Billing Dashboard**: https://console.aws.amazon.com/billing

## Notes
- The instance will automatically pull the Docker image from ECR on startup
- The container is configured to restart automatically on failure
- Wait 3-5 minutes after instance start for the API to be fully available
- The SSH key (ml-api-key.pem) is saved in the project directory

## Next Steps
1. Wait 3-5 minutes for container startup
2. Test the API at http://3.87.92.79:8000/docs
3. Make predictions using the /predict endpoint
4. Monitor instance via AWS Console
5. **REMEMBER**: Terminate resources when done to avoid charges!
