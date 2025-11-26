# Complete AWS Setup & Deployment Steps

## 🎯 What You Need to Know

**This is NOT an LLM/AI chatbot!** This is a traditional machine learning API that predicts healthcare claims using a pre-trained scikit-learn model. No API keys needed!

---

## 📋 Current Status

✅ Docker installed and working  
✅ AWS CLI installed  
✅ Docker image built successfully  
⚠️ Need to configure AWS credentials  
⚠️ Need to choose deployment platform  

---

## 🚀 Quick Start (Recommended: Railway - Easiest)

### Option 1: Railway (FREE - 500 hours/month)

**Why Railway?**
- ✅ Completely free to start ($5 credit)
- ✅ No credit card required initially
- ✅ Automatic HTTPS
- ✅ Deploy in 2 minutes
- ✅ No server management

**Steps:**

1. **Create Railway Account**:
   - Go to https://railway.app
   - Sign up with GitHub (recommended)

2. **Deploy from GitHub** (Easiest):
   ```powershell
   # First, push your code to GitHub
   cd d:\Railway\2bigPro\1starter\E2E-ML-Model-as-API-Deployed
   git remote add origin https://github.com/YOUR-USERNAME/ml-healthcare-api.git
   git push -u origin main
   ```
   
   Then:
   - Go to Railway dashboard
   - Click "New Project" → "Deploy from GitHub repo"
   - Select your repository
   - Railway auto-detects Dockerfile and deploys!
   - Get your URL from the "Deployments" tab

3. **OR Deploy with Railway CLI**:
   ```powershell
   # Install Railway CLI
   npm install -g @railway/cli
   
   # Or download from: https://railway.app/cli
   
   # Login and deploy
   railway login
   railway init
   railway up
   
   # Get your URL
   railway domain
   ```

**Done!** Your API will be live at: `https://your-app.railway.app`

---

## 🐳 Option 2: Render (FREE Forever)

**Why Render?**
- ✅ Free tier available forever
- ✅ Automatic HTTPS
- ✅ No credit card required
- ✅ Easy GitHub integration

**Steps:**

1. **Push to GitHub** (if not already done):
   ```powershell
   cd d:\Railway\2bigPro\1starter\E2E-ML-Model-as-API-Deployed
   git init
   git add .
   git commit -m "Initial commit"
   git remote add origin https://github.com/YOUR-USERNAME/ml-healthcare-api.git
   git push -u origin main
   ```

2. **Deploy on Render**:
   - Go to https://render.com
   - Sign up with GitHub
   - Click "New" → "Web Service"
   - Connect your GitHub repository
   - Render auto-detects the Dockerfile
   - Click "Create Web Service"

**Done!** Your API will be live at: `https://your-app.onrender.com`

---

## ☁️ Option 3: AWS EC2 (For Learning AWS)

**Why AWS EC2?**
- ✅ Free tier: 750 hours/month for 12 months
- ✅ Learn AWS cloud platform
- ✅ Full control over server
- ⚠️ Requires credit card
- ⚠️ More complex setup

### Prerequisites

1. **Create AWS Account**:
   - Go to https://aws.amazon.com
   - Click "Create an AWS Account"
   - Follow signup process (requires credit card, but free tier won't charge you)
   - Verify email and phone

2. **Create IAM User** (for programmatic access):
   
   **Step-by-step in AWS Console:**
   
   a. Log in to AWS Console
   
   b. Search for "IAM" in the top search bar → Click "IAM"
   
   c. Left sidebar → Click "Users" → Click "Create user"
   
   d. **User details:**
      - User name: `ml-api-deployer`
      - Click "Next"
   
   e. **Set permissions:**
      - Select "Attach policies directly"
      - Search for and check: `AmazonEC2FullAccess`
      - Click "Next"
   
   f. **Review and create:**
      - Click "Create user"
   
   g. **Create access key:**
      - Click on the user you just created
      - Go to "Security credentials" tab
      - Scroll down to "Access keys"
      - Click "Create access key"
      - Select "Command Line Interface (CLI)"
      - Check "I understand..." checkbox
      - Click "Next" → "Create access key"
      - **IMPORTANT**: Copy the "Access key" and "Secret access key"
      - Download the CSV file (you can't see the secret key again!)
      - Click "Done"

3. **Configure AWS CLI**:
   
   Open PowerShell:
   ```powershell
   # Refresh PATH to use AWS CLI
   $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
   
   # Configure AWS
   aws configure
   ```
   
   When prompted, enter:
   ```
   AWS Access Key ID [None]: YOUR_ACCESS_KEY_FROM_STEP_2
   AWS Secret Access Key [None]: YOUR_SECRET_KEY_FROM_STEP_2
   Default region name [None]: us-east-1
   Default output format [None]: json
   ```

4. **Verify Configuration**:
   ```powershell
   aws sts get-caller-identity
   ```
   You should see your account info!

### Deployment Steps

**Method A: Automated Script (Easiest)**

1. **Push Docker Image to Docker Hub**:
   ```powershell
   # Create account at https://hub.docker.com if you don't have one
   
   # Login
   docker login
   # Enter your Docker Hub username and password
   
   # Tag the image
   docker tag ml-healthcare-api YOUR-DOCKERHUB-USERNAME/ml-healthcare-api:latest
   
   # Push to Docker Hub
   docker push YOUR-DOCKERHUB-USERNAME/ml-healthcare-api:latest
   ```

2. **Run Deployment Script**:
   ```powershell
   cd d:\Railway\2bigPro\1starter\E2E-ML-Model-as-API-Deployed
   
   # Deploy!
   .\deploy-to-ec2.ps1 -DockerImage "YOUR-DOCKERHUB-USERNAME/ml-healthcare-api:latest"
   ```

3. **Wait and Access**:
   - Script will show you the public IP
   - Wait 3-5 minutes for Docker to download and start
   - Visit: `http://YOUR-EC2-IP:8000/docs`

**Method B: Manual AWS Console**

1. **Launch EC2 Instance**:
   
   a. AWS Console → Search "EC2" → Click "EC2"
   
   b. Click "Launch instance" (orange button)
   
   c. **Name and tags:**
      - Name: `ML-Healthcare-API`
   
   d. **Application and OS Images:**
      - Select "Ubuntu"
      - Choose "Ubuntu Server 24.04 LTS"
      - Architecture: 64-bit (x86)
   
   e. **Instance type:**
      - Select `t2.micro` (Free tier eligible)
   
   f. **Key pair:**
      - Click "Create new key pair"
      - Key pair name: `ml-api-key`
      - Key pair type: RSA
      - Private key file format: .pem
      - Click "Create key pair" (downloads .pem file)
   
   g. **Network settings:**
      - Click "Edit"
      - Auto-assign public IP: Enable
      - Firewall (security groups): Create new
      - Security group name: `ml-api-sg`
      - Add rules:
        - Rule 1: SSH | Port 22 | Source: 0.0.0.0/0
        - Rule 2: Custom TCP | Port 8000 | Source: 0.0.0.0/0
   
   h. **Configure storage:**
      - 8 GB gp3 (default is fine)
   
   i. **Advanced details:**
      - Scroll down to "User data"
      - Paste this script (replace YOUR-DOCKERHUB-USERNAME):
      ```bash
      #!/bin/bash
      set -e
      apt-get update -y
      apt-get install -y docker.io
      systemctl start docker
      systemctl enable docker
      usermod -aG docker ubuntu
      docker pull YOUR-DOCKERHUB-USERNAME/ml-healthcare-api:latest
      docker run -d --name ml-api --restart unless-stopped -p 8000:8000 YOUR-DOCKERHUB-USERNAME/ml-healthcare-api:latest
      ```
   
   j. **Launch:**
      - Click "Launch instance"
      - Wait for "Instance state" to show "Running"
      - Click on the instance ID
      - Copy the "Public IPv4 address"

2. **Access Your API**:
   - Wait 3-5 minutes for setup to complete
   - Visit: `http://YOUR-PUBLIC-IP:8000`
   - API Docs: `http://YOUR-PUBLIC-IP:8000/docs`

3. **Verify (Optional)**:
   ```powershell
   # SSH to your instance (use the key pair you downloaded)
   ssh -i "path\to\ml-api-key.pem" ubuntu@YOUR-PUBLIC-IP
   
   # Check if Docker is running
   docker ps
   
   # Check container logs
   docker logs ml-api
   ```

### Important: Cleanup to Avoid Charges

**When you're done testing:**

1. **AWS Console Method**:
   - EC2 Dashboard → Instances
   - Select your instance
   - Instance state → Terminate instance

2. **CLI Method**:
   ```powershell
   aws ec2 terminate-instances --instance-ids YOUR-INSTANCE-ID
   ```

---

## 🧪 Testing Your Deployed API

Once deployed (any platform), test with:

### Browser:
- Visit: `http://YOUR-URL/docs`
- Try the interactive API documentation

### PowerShell:
```powershell
# Test health endpoint
curl http://YOUR-URL/

# Make a prediction
$body = @{
    patient_age = 45
    claim_amount = 1500.50
    region = "North"
    provider_type = "Hospital"
    claim_type = "Outpatient"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://YOUR-URL/predict" -Method Post -Body $body -ContentType "application/json"
```

---

## 📊 Platform Comparison

| Feature | Railway | Render | AWS EC2 |
|---------|---------|--------|---------|
| **Difficulty** | ⭐ Easiest | ⭐⭐ Easy | ⭐⭐⭐⭐ Advanced |
| **Setup Time** | 2 minutes | 5 minutes | 15-30 minutes |
| **Free Tier** | $5 credit + 500hrs | Forever free (limited) | 750hrs/12mo |
| **Credit Card** | Not required initially | Not required | Required |
| **HTTPS** | ✅ Automatic | ✅ Automatic | ❌ Manual setup |
| **Custom Domain** | ✅ Easy | ✅ Easy | ⚠️ Requires setup |
| **Best For** | Quick demos | Personal projects | Learning AWS |

---

## ❌ Common Errors & Solutions

### Error: "Docker login failed"
**Solution**: Create account at https://hub.docker.com first

### Error: "AWS CLI not recognized"
**Solution**: 
```powershell
# Restart PowerShell OR run:
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
```

### Error: "EC2 instance running but API not accessible"
**Solutions**:
1. Wait 3-5 minutes for Docker to download
2. Check security group allows port 8000
3. SSH to instance: `ssh -i ml-api-key.pem ubuntu@IP`
4. Check logs: `docker logs ml-api`

### Error: "Access Denied" on AWS
**Solution**: Make sure IAM user has `AmazonEC2FullAccess` policy

### Error: "Railway build failed"
**Solution**: Make sure `requirements.txt` and `Dockerfile` are in root directory

---

## 💡 My Recommendation

**For you, I recommend Railway:**
1. ✅ Easiest to set up
2. ✅ No AWS complexity
3. ✅ Free to start
4. ✅ Perfect for testing/learning
5. ✅ Can upgrade later if needed

**Steps:**
1. Push code to GitHub
2. Connect to Railway
3. Deploy in 1 click
4. Get instant HTTPS URL

**If you want to learn AWS:** Follow the EC2 guide above, but remember to terminate the instance when done!

---

## 🆘 Need Help?

If you encounter any issues:
1. Check the error message carefully
2. Verify all prerequisites are met
3. Try the "Common Errors" section above
4. For AWS issues: Check IAM permissions
5. For Docker issues: Restart Docker Desktop

---

## ✅ Next Steps

1. Choose your platform (Railway recommended)
2. Follow the steps for that platform
3. Deploy your API
4. Test it works
5. Share the URL!

Good luck! 🚀
