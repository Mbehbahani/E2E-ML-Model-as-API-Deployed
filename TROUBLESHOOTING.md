# Troubleshooting & Error Solutions

## Common Deployment Errors

### 🔴 Docker Errors

#### Error: "Cannot connect to Docker daemon"
**Cause**: Docker Desktop is not running

**Solution**:
```powershell
# Start Docker Desktop
Start-Process "C:\Program Files\Docker\Docker\Docker Desktop.exe"

# Wait for Docker to start (30-60 seconds)
# Check if running:
docker ps
```

#### Error: "docker: command not found"
**Cause**: Docker not installed or not in PATH

**Solution**:
```powershell
# Check if Docker is installed
Get-Command docker

# If not found, restart PowerShell or update PATH:
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

# If still not found, install Docker Desktop:
# Download from: https://www.docker.com/products/docker-desktop
```

#### Error: "Docker build failed - pip install error"
**Cause**: Network issues or dependency conflicts

**Solution**:
```powershell
# Retry the build
docker build -t ml-healthcare-api . --no-cache

# If it fails, check requirements.txt
# Try building with verbose output:
docker build -t ml-healthcare-api . --progress=plain
```

---

### 🔴 AWS CLI Errors

#### Error: "aws: command not recognized"
**Cause**: AWS CLI not installed or not in PATH

**Solution**:
```powershell
# Check if installed
aws --version

# If not found, install:
winget install Amazon.AWSCLI

# Restart PowerShell OR refresh PATH:
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

# Verify:
aws --version
```

#### Error: "Unable to locate credentials"
**Cause**: AWS credentials not configured

**Solution**:
```powershell
# Configure AWS credentials
aws configure

# You'll need:
# - AWS Access Key ID (from IAM user)
# - AWS Secret Access Key (from IAM user)
# - Default region: us-east-1
# - Output format: json

# Verify:
aws sts get-caller-identity
```

#### Error: "An error occurred (UnauthorizedOperation)"
**Cause**: IAM user lacks necessary permissions

**Solution**:
1. Go to AWS Console → IAM → Users
2. Select your user
3. Add permissions → Attach policies directly
4. Add: `AmazonEC2FullAccess`
5. Try again

---

### 🔴 EC2 Deployment Errors

#### Error: "Invalid key pair name"
**Cause**: Key pair doesn't exist or wrong name

**Solution**:
```powershell
# List existing key pairs
aws ec2 describe-key-pairs --region us-east-1

# Create new key pair
aws ec2 create-key-pair --key-name ml-api-key --region us-east-1 --query 'KeyMaterial' --output text | Out-File -Encoding ascii ml-api-key.pem

# Set permissions
icacls ml-api-key.pem /inheritance:r
icacls ml-api-key.pem /grant:r "$($env:USERNAME):(R)"
```

#### Error: "Security group does not exist"
**Cause**: Security group not created

**Solution**:
```powershell
# Create security group
aws ec2 create-security-group --group-name ml-api-sg --description "ML API Security Group" --region us-east-1

# Add rules
aws ec2 authorize-security-group-ingress --group-name ml-api-sg --protocol tcp --port 22 --cidr 0.0.0.0/0 --region us-east-1
aws ec2 authorize-security-group-ingress --group-name ml-api-sg --protocol tcp --port 8000 --cidr 0.0.0.0/0 --region us-east-1
```

#### Error: "Instance limit exceeded"
**Cause**: AWS free tier or account limits reached

**Solution**:
1. Check your running instances:
   ```powershell
   aws ec2 describe-instances --query "Reservations[*].Instances[*].[InstanceId,State.Name]" --output table
   ```
2. Terminate unused instances:
   ```powershell
   aws ec2 terminate-instances --instance-ids i-xxxxx
   ```
3. Wait a few minutes and try again

#### Error: "API not accessible after deployment"
**Possible Causes & Solutions**:

**1. Docker container not started yet**
```powershell
# Wait 3-5 minutes for initial setup
# Then SSH to check:
ssh -i ml-api-key.pem ubuntu@YOUR-EC2-IP

# Check Docker status
sudo docker ps

# Check logs
sudo docker logs ml-api

# If no container running, check user-data logs:
sudo cat /var/log/cloud-init-output.log
```

**2. Security group not allowing port 8000**
```powershell
# Check security group rules
aws ec2 describe-security-groups --group-names ml-api-sg

# Add port 8000 rule if missing
aws ec2 authorize-security-group-ingress --group-name ml-api-sg --protocol tcp --port 8000 --cidr 0.0.0.0/0
```

**3. Wrong IP address**
```powershell
# Get correct public IP
aws ec2 describe-instances --filters "Name=instance-state-name,Values=running" --query "Reservations[*].Instances[*].[InstanceId,PublicIpAddress,State.Name]" --output table
```

---

### 🔴 Docker Hub Errors

#### Error: "unauthorized: incorrect username or password"
**Cause**: Not logged in to Docker Hub

**Solution**:
```powershell
# Login to Docker Hub
docker login

# Enter your Docker Hub username (not email!)
# Enter your password or access token
```

#### Error: "denied: requested access to the resource is denied"
**Cause**: Trying to push to repository you don't own

**Solution**:
```powershell
# Make sure to tag with YOUR username
docker tag ml-healthcare-api YOUR-DOCKERHUB-USERNAME/ml-healthcare-api:latest

# Then push
docker push YOUR-DOCKERHUB-USERNAME/ml-healthcare-api:latest
```

---

### 🔴 Railway Errors

#### Error: "Railway CLI not found"
**Cause**: Railway CLI not installed

**Solution**:
```powershell
# Install via npm
npm install -g @railway/cli

# OR download standalone installer
# https://railway.app/cli
```

#### Error: "Not authenticated"
**Cause**: Not logged in to Railway

**Solution**:
```powershell
railway login
# This will open browser for authentication
```

#### Error: "Build failed"
**Cause**: Missing files or incorrect configuration

**Solution**:
1. Ensure `Dockerfile` is in root directory
2. Ensure `requirements.txt` is in root directory
3. Check Railway build logs for specific error
4. Make sure all model files are committed to git

---

### 🔴 Git/GitHub Errors

#### Error: "remote: Repository not found"
**Cause**: Repository URL is wrong or doesn't exist

**Solution**:
```powershell
# Check current remote
git remote -v

# Remove wrong remote
git remote remove origin

# Add correct remote
git remote add origin https://github.com/YOUR-USERNAME/YOUR-REPO.git
```

#### Error: "Permission denied (publickey)"
**Cause**: SSH key not configured

**Solution**:
```powershell
# Use HTTPS instead of SSH
git remote set-url origin https://github.com/YOUR-USERNAME/YOUR-REPO.git

# OR setup SSH key:
# https://docs.github.com/en/authentication/connecting-to-github-with-ssh
```

#### Error: "Updates were rejected"
**Cause**: Local repository behind remote

**Solution**:
```powershell
# Pull latest changes first
git pull origin main --rebase

# Then push
git push origin main
```

---

### 🔴 Model/Data Errors

#### Error: "FileNotFoundError: models/has_copy_model.pkl"
**Cause**: Model file missing

**Solution**:
```powershell
# Check if model exists
Test-Path models/has_copy_model.pkl

# If False, train the model:
cd d:\Railway\2bigPro\1starter\E2E-ML-Model-as-API-Deployed

# Generate data
python scripts/generate_data.py

# Clean data
python etl/clean_data.py

# Feature engineering
python models/feature_engineering.py

# Train model
python models/train_model.py

# Rebuild Docker image
docker build -t ml-healthcare-api .
```

---

### 🔴 Port Conflicts

#### Error: "Port 8000 is already in use"
**Cause**: Another service using port 8000

**Solution**:
```powershell
# Find process using port 8000
Get-NetTCPConnection -LocalPort 8000 | Select-Object OwningProcess | Get-Process

# Stop the process or use different port:
docker run -p 8080:8000 ml-healthcare-api

# Then access at: http://localhost:8080
```

---

### 🔴 Windows-Specific Issues

#### Error: "Execution policy" errors in PowerShell
**Solution**:
```powershell
# Allow script execution (run as Administrator)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Then run your script again
```

#### Error: Line endings causing script failures
**Cause**: Windows uses CRLF, Linux uses LF

**Solution**:
```powershell
# Convert files to LF (for user-data.sh)
git config --global core.autocrlf false

# Or use a text editor to change line endings
```

---

## Diagnostic Commands

### Check Docker Status
```powershell
# Docker version
docker --version

# List running containers
docker ps

# List all containers
docker ps -a

# List images
docker images

# Check Docker logs
docker logs ml-api
```

### Check AWS Configuration
```powershell
# AWS CLI version
aws --version

# Current identity
aws sts get-caller-identity

# List EC2 instances
aws ec2 describe-instances --output table

# List security groups
aws ec2 describe-security-groups --output table
```

### Check Network Connectivity
```powershell
# Test if API is responding
curl http://localhost:8000

# Test EC2 instance
Test-NetConnection -ComputerName YOUR-EC2-IP -Port 8000

# Test with curl (more verbose)
curl -v http://YOUR-EC2-IP:8000
```

### Check File Permissions
```powershell
# Check PEM file permissions (should only have your user)
icacls ml-api-key.pem
```

---

## Getting More Help

### View Logs

**Docker Logs:**
```powershell
docker logs ml-api
docker logs ml-api --tail 100
docker logs ml-api --follow
```

**EC2 Logs (SSH required):**
```powershell
# SSH to instance
ssh -i ml-api-key.pem ubuntu@YOUR-EC2-IP

# View cloud-init logs
sudo cat /var/log/cloud-init-output.log

# View Docker logs
sudo docker logs ml-api
```

**Railway Logs:**
```powershell
railway logs
```

---

## Still Stuck?

1. **Check error message carefully** - Often contains the solution
2. **Search error on Google/StackOverflow**
3. **Check platform-specific documentation**:
   - AWS: https://docs.aws.amazon.com
   - Railway: https://docs.railway.app
   - Docker: https://docs.docker.com
4. **Verify prerequisites** are all installed
5. **Try the simplest deployment first** (Railway)

---

## Quick Reset

If everything is broken, start fresh:

```powershell
# Stop all Docker containers
docker stop $(docker ps -aq)

# Remove all containers
docker rm $(docker ps -aq)

# Remove images (optional)
docker rmi ml-healthcare-api

# Rebuild
cd d:\Railway\2bigPro\1starter\E2E-ML-Model-as-API-Deployed
docker build -t ml-healthcare-api .

# Try local first
docker run -p 8000:8000 ml-healthcare-api
```

Then visit http://localhost:8000 to verify it works locally before deploying.
