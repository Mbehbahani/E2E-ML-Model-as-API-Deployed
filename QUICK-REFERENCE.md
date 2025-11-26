# 🎯 Quick Reference Card

## 1-Minute Summary

**What**: ML Healthcare API (predicts claim attributes)  
**Model**: Scikit-learn Logistic Regression (NO API keys needed!)  
**Status**: ✅ Ready to deploy  

---

## Fastest Deployment (2 minutes)

### Railway (Recommended)
```powershell
# 1. Push to GitHub
git init
git add .
git commit -m "Deploy"
git remote add origin https://github.com/USERNAME/REPO.git
git push -u origin main

# 2. Go to railway.app → Login with GitHub → Deploy from GitHub → Select repo
# 3. Done! Get URL from Railway dashboard
```

---

## AWS EC2 Deployment (15 minutes)

### Prerequisites
```powershell
# Configure AWS (one-time)
aws configure
# Enter: Access Key, Secret Key, us-east-1, json
```

### Deploy
```powershell
# 1. Push to Docker Hub
docker login
docker tag ml-healthcare-api USERNAME/ml-healthcare-api:latest
docker push USERNAME/ml-healthcare-api:latest

# 2. Deploy to EC2
.\deploy-to-ec2.ps1 -DockerImage "USERNAME/ml-healthcare-api:latest"

# 3. Wait 5 minutes, then visit: http://YOUR-IP:8000/docs
```

---

## Test Your API

```powershell
# Health check
curl http://YOUR-URL/

# Predict
curl -X POST http://YOUR-URL/predict -H "Content-Type: application/json" -d '{
  "patient_age": 45,
  "claim_amount": 1500.50,
  "region": "North",
  "provider_type": "Hospital",
  "claim_type": "Outpatient"
}'
```

---

## Quick Commands

```powershell
# Build Docker
docker build -t ml-healthcare-api .

# Run locally
docker run -p 8000:8000 ml-healthcare-api

# Check running containers
docker ps

# View logs
docker logs ml-api

# List EC2 instances
aws ec2 describe-instances --query "Reservations[*].Instances[*].[InstanceId,PublicIpAddress,State.Name]" --output table

# Terminate EC2 (important!)
aws ec2 terminate-instances --instance-ids i-xxxxx
```

---

## Common Errors

| Error | Fix |
|-------|-----|
| AWS CLI not found | Restart PowerShell |
| Docker not running | Start Docker Desktop |
| Port 8000 in use | `docker stop $(docker ps -q)` |
| Model missing | `python models/train_model.py` |

---

## Documentation

- Full guide: `STEP-BY-STEP-DEPLOYMENT.md`
- AWS details: `AWS-DEPLOYMENT-GUIDE.md`
- Errors: `TROUBLESHOOTING.md`
- Summary: `DEPLOYMENT-SUMMARY.md`

---

## Platforms

| Platform | Time | Cost | Difficulty |
|----------|------|------|------------|
| Railway | 2 min | Free | ⭐ Easy |
| Render | 5 min | Free | ⭐⭐ Easy |
| AWS EC2 | 15 min | Free tier | ⭐⭐⭐⭐ Hard |

---

## My Recommendation

1. Start with **Railway** (easiest)
2. Test your API
3. Try **AWS EC2** (learn cloud)
4. Remember to **terminate EC2** when done!

**Good luck! 🚀**
