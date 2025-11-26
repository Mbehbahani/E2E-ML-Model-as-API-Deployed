# Quick Start - Deploy to AWS

## Choose Your Deployment Method

### Method 1: Easiest - Using CloudFormation (Recommended)

1. **Install AWS CLI** (if not installed):
   ```bash
   winget install Amazon.AWSCLI
   ```

2. **Configure AWS**:
   ```bash
   aws configure
   ```

3. **Build and push Docker image**:
   - Edit `deploy-simple.bat` and set your DockerHub username
   - Run: `deploy-simple.bat`

4. **Deploy with CloudFormation**:
   - Edit `deploy-cloudformation.bat` with your key pair name and Docker image
   - Run: `deploy-cloudformation.bat`
   - Get the API URL from the output

### Method 2: Manual EC2 Deployment

1. **Build Docker locally**:
   ```bash
   docker build -t ml-api .
   docker run -p 8000:8000 ml-api
   # Test at http://localhost:8000/docs
   ```

2. **Push to DockerHub**:
   ```bash
   docker tag ml-api your-username/ml-api
   docker login
   docker push your-username/ml-api
   ```

3. **Create EC2 Instance**:
   - Go to AWS Console → EC2
   - Launch Ubuntu 24.04 instance (t2.micro)
   - Open ports: 22, 8000
   - Download key pair (.pem file)

4. **SSH and Deploy**:
   ```bash
   ssh -i your-key.pem ubuntu@<EC2-IP>
   sudo apt update && sudo apt install -y docker.io
   sudo usermod -aG docker ubuntu
   newgrp docker
   docker pull your-username/ml-api
   docker run -d -p 8000:8000 your-username/ml-api
   ```

5. **Access API**: `http://<EC2-IP>:8000/docs`

### Method 3: AWS ECS with Fargate

1. Run `deploy-ecs.bat` (requires AWS CLI configured)
2. Update subnet and security group IDs in the script
3. Access via ECS load balancer URL

## Testing Your Deployment

Once deployed, test the API:
```bash
curl http://<YOUR-IP>:8000/
curl -X POST http://<YOUR-IP>:8000/predict -H "Content-Type: application/json" -d @test-payload.json
```

## Cost Considerations

- **t2.micro EC2**: ~$8-10/month (Free tier: 750 hours/month for 12 months)
- **ECS Fargate**: ~$15-20/month
- **Remember to terminate resources when done!**

## Troubleshooting

- **Docker not found**: Install Docker Desktop for Windows
- **AWS CLI not found**: Install from https://aws.amazon.com/cli/
- **Permission denied**: Check security groups allow port 8000
- **Container not running**: Check logs with `docker logs <container-id>`
