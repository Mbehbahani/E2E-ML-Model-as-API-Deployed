# AWS Deployment Guide for ML Healthcare API

## ⚠️ IMPORTANT: This is a TRADITIONAL ML API (Not LLM)
**NO API keys needed!** This uses a trained scikit-learn model (Logistic Regression) that runs locally in the container. You do NOT need:
- ❌ OpenAI API
- ❌ Gemini API  
- ❌ Any LLM service

The model is already trained and saved in `models/has_copy_model.pkl`.

---

## Prerequisites Checklist

✅ Docker installed and running (DONE)
✅ AWS CLI installed (DONE)
⚠️ AWS Account (Free Tier eligible)
⚠️ AWS Credentials configured

---

## Option 1: AWS EC2 (Recommended for Learning)

### Step 1: Configure AWS Credentials

1. **Create AWS Account** (if you don't have one):
   - Go to https://aws.amazon.com
   - Sign up for free tier (requires credit card but won't charge for free tier usage)

2. **Create IAM User**:
   - Go to AWS Console → IAM → Users → Add User
   - Username: `ml-api-deployer`
   - Access type: ✅ Access key - Programmatic access
   - Permissions: Attach `AmazonEC2FullAccess` policy
   - Save the **Access Key ID** and **Secret Access Key**

3. **Configure AWS CLI**:
   ```powershell
   # Refresh PATH to use newly installed AWS CLI
   $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
   
   # Configure AWS
   aws configure
   ```
   Enter when prompted:
   - AWS Access Key ID: [Your Access Key]
   - AWS Secret Access Key: [Your Secret Key]
   - Default region name: `us-east-1` (cheapest region)
   - Default output format: `json`

### Step 2: Create EC2 Key Pair

```powershell
# Create a key pair for SSH access
aws ec2 create-key-pair --key-name ml-api-key --query 'KeyMaterial' --output text | Out-File -Encoding ascii -FilePath ml-api-key.pem

# Set proper permissions (important for SSH)
icacls ml-api-key.pem /inheritance:r
icacls ml-api-key.pem /grant:r "$($env:USERNAME):(R)"
```

### Step 3: Push Docker Image to Docker Hub

```powershell
# Login to Docker Hub (create free account at hub.docker.com)
docker login

# Tag your image with your Docker Hub username
# Replace 'yourusername' with your actual Docker Hub username
docker tag ml-healthcare-api yourusername/ml-healthcare-api:latest

# Push to Docker Hub
docker push yourusername/ml-healthcare-api:latest
```

### Step 4: Deploy to EC2

Run the automated deployment script:
```powershell
.\deploy-to-ec2.ps1 -DockerImage "yourusername/ml-healthcare-api:latest"
```

Or manually:
```powershell
# 1. Create security group
aws ec2 create-security-group --group-name ml-api-sg --description "ML API Security Group"

# 2. Allow inbound traffic
aws ec2 authorize-security-group-ingress --group-name ml-api-sg --protocol tcp --port 22 --cidr 0.0.0.0/0
aws ec2 authorize-security-group-ingress --group-name ml-api-sg --protocol tcp --port 8000 --cidr 0.0.0.0/0

# 3. Launch EC2 instance
aws ec2 run-instances --image-id ami-0c7217cdde317cfec --count 1 --instance-type t2.micro --key-name ml-api-key --security-groups ml-api-sg --user-data file://ec2-user-data.sh

# 4. Get the public IP
aws ec2 describe-instances --filters "Name=instance-state-name,Values=running" --query "Reservations[*].Instances[*].PublicIpAddress" --output text
```

### Step 5: Access Your API

After ~3-5 minutes, your API will be available at:
- API: `http://YOUR-EC2-IP:8000`
- Docs: `http://YOUR-EC2-IP:8000/docs`

---

## Option 2: Railway (Easiest - Free Tier)

Railway offers 500 hours/month free with $5 credit.

### Quick Deploy:

1. **Install Railway CLI**:
   ```powershell
   npm install -g @railway/cli
   # Or download from: https://railway.app/cli
   ```

2. **Login and Deploy**:
   ```powershell
   railway login
   railway init
   railway up
   ```

3. **Add Domain**:
   ```powershell
   railway domain
   ```

Your API will be live at the provided Railway domain!

---

## Option 3: Render (Free Tier)

Render offers free tier for web services.

### Quick Deploy:

1. Push your code to GitHub
2. Go to https://render.com
3. New → Web Service
4. Connect your GitHub repo
5. Settings:
   - **Build Command**: `pip install -r requirements.txt`
   - **Start Command**: `uvicorn api.main:app --host 0.0.0.0 --port $PORT`
6. Deploy!

---

## Option 4: Google Cloud Run (Free Tier)

Free tier: 2 million requests/month

### Quick Deploy:

1. **Install gcloud CLI**: https://cloud.google.com/sdk/docs/install

2. **Deploy**:
   ```powershell
   gcloud auth login
   gcloud config set project YOUR_PROJECT_ID
   gcloud run deploy ml-api --source . --region us-central1 --allow-unauthenticated
   ```

---

## Cost Comparison

| Platform | Free Tier | Monthly Cost (Paid) |
|----------|-----------|---------------------|
| AWS EC2 t2.micro | 750 hrs/month (1 year) | ~$8-10/month |
| Railway | 500 hrs + $5 credit | $5-10/month |
| Render | Always free (with limits) | $7/month |
| Google Cloud Run | 2M requests/month | Pay per use |

---

## Testing Your Deployed API

Once deployed, test with:

```powershell
# Get API status
curl http://YOUR-URL:8000/

# Make a prediction
curl -X POST http://YOUR-URL:8000/predict -H "Content-Type: application/json" -d '{
  "patient_age": 45,
  "claim_amount": 1500.50,
  "region": "North",
  "provider_type": "Hospital",
  "claim_type": "Outpatient"
}'
```

Or visit `http://YOUR-URL:8000/docs` for interactive API documentation.

---

## Common Issues & Solutions

### Issue: AWS CLI not recognized
**Solution**: Restart PowerShell or run:
```powershell
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
```

### Issue: Docker daemon not running
**Solution**: Start Docker Desktop and wait for it to fully initialize.

### Issue: EC2 instance running but API not accessible
**Solution**: 
1. Check security group allows port 8000
2. Wait 3-5 minutes for Docker to pull and start
3. SSH to instance and check logs: `docker logs $(docker ps -q)`

### Issue: Out of memory on t2.micro
**Solution**: The trained model is small, but if issues occur:
- Use t2.small instead (not free tier)
- Or use Railway/Render which auto-scales

---

## Cleanup (Important for AWS)

To avoid charges, delete resources when done:

```powershell
# List running instances
aws ec2 describe-instances --query "Reservations[*].Instances[*].[InstanceId,State.Name]" --output table

# Terminate instance
aws ec2 terminate-instances --instance-ids i-YOUR-INSTANCE-ID

# Delete security group
aws ec2 delete-security-group --group-name ml-api-sg

# Delete key pair
aws ec2 delete-key-pair --key-name ml-api-key
```

---

## Next Steps

1. ✅ Choose your deployment platform (Railway recommended for beginners)
2. ✅ Configure credentials
3. ✅ Deploy using scripts provided
4. ✅ Test your API
5. ✅ Share the API URL!

For questions, check the troubleshooting section or AWS/Railway documentation.
