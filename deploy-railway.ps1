# Quick Railway Deployment Script
# This script helps you deploy to Railway in minutes

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "ML Healthcare API - Railway Deployment" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Railway is the easiest way to deploy your ML API!" -ForegroundColor Green
Write-Host "  - Free $5 credit (500 hours/month)" -ForegroundColor Yellow
Write-Host "  - Automatic HTTPS" -ForegroundColor Yellow
Write-Host "  - Deploy in 2 minutes" -ForegroundColor Yellow
Write-Host ""

# Check if git is configured
try {
    $gitUser = git config user.name 2>&1
    if ($gitUser) {
        Write-Host "✓ Git configured for: $gitUser" -ForegroundColor Green
    }
} catch {
    Write-Host "⚠ Git not configured. Configuring now..." -ForegroundColor Yellow
    $name = Read-Host "Enter your name"
    $email = Read-Host "Enter your email"
    git config --global user.name "$name"
    git config --global user.email "$email"
    Write-Host "✓ Git configured" -ForegroundColor Green
}

Write-Host ""
Write-Host "Choose deployment method:" -ForegroundColor Cyan
Write-Host "  1. Deploy via GitHub (Recommended - Most user-friendly)" -ForegroundColor Yellow
Write-Host "  2. Deploy via Railway CLI (Direct from local machine)" -ForegroundColor Yellow
Write-Host ""
$choice = Read-Host "Enter choice (1 or 2)"

if ($choice -eq "1") {
    Write-Host ""
    Write-Host "=== Deploying via GitHub ===" -ForegroundColor Cyan
    Write-Host ""
    
    # Check if remote exists
    $remoteUrl = git remote get-url origin 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Step 1: Set up GitHub repository" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Please do the following:" -ForegroundColor White
        Write-Host "  1. Go to https://github.com/new" -ForegroundColor Cyan
        Write-Host "  2. Create a new repository (e.g., 'ml-healthcare-api')" -ForegroundColor Cyan
        Write-Host "  3. DO NOT initialize with README" -ForegroundColor Cyan
        Write-Host "  4. Copy the repository URL (e.g., https://github.com/username/ml-healthcare-api.git)" -ForegroundColor Cyan
        Write-Host ""
        $repoUrl = Read-Host "Enter your GitHub repository URL"
        
        git remote add origin $repoUrl
        Write-Host "✓ Remote added" -ForegroundColor Green
    } else {
        Write-Host "✓ GitHub remote already configured: $remoteUrl" -ForegroundColor Green
    }
    
    Write-Host ""
    Write-Host "Step 2: Pushing code to GitHub..." -ForegroundColor Yellow
    
    # Check if main branch exists
    $currentBranch = git branch --show-current 2>&1
    if ($LASTEXITCODE -ne 0 -or !$currentBranch) {
        git checkout -b main
    }
    
    git add .
    git commit -m "Deploy ML Healthcare API to Railway" -ErrorAction SilentlyContinue
    git push -u origin main
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Code pushed to GitHub" -ForegroundColor Green
    } else {
        Write-Host "⚠ Push failed. You may need to authenticate with GitHub." -ForegroundColor Yellow
        Write-Host "  Try: gh auth login" -ForegroundColor Cyan
    }
    
    Write-Host ""
    Write-Host "Step 3: Deploy on Railway" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Please do the following:" -ForegroundColor White
    Write-Host "  1. Go to https://railway.app" -ForegroundColor Cyan
    Write-Host "  2. Click 'Login' and sign in with GitHub" -ForegroundColor Cyan
    Write-Host "  3. Click 'New Project'" -ForegroundColor Cyan
    Write-Host "  4. Select 'Deploy from GitHub repo'" -ForegroundColor Cyan
    Write-Host "  5. Choose your repository" -ForegroundColor Cyan
    Write-Host "  6. Railway will auto-detect the Dockerfile and deploy!" -ForegroundColor Cyan
    Write-Host "  7. Click on your deployment to get the URL" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Done! Your API will be live at: https://your-app.railway.app" -ForegroundColor Green
    
} elseif ($choice -eq "2") {
    Write-Host ""
    Write-Host "=== Deploying via Railway CLI ===" -ForegroundColor Cyan
    Write-Host ""
    
    # Check if Railway CLI is installed
    try {
        $railwayVersion = railway --version 2>&1
        Write-Host "✓ Railway CLI found: $railwayVersion" -ForegroundColor Green
    } catch {
        Write-Host "Installing Railway CLI..." -ForegroundColor Yellow
        
        # Try npm
        try {
            npm --version | Out-Null
            npm install -g @railway/cli
            Write-Host "✓ Railway CLI installed" -ForegroundColor Green
        } catch {
            Write-Host "⚠ NPM not found. Please install Node.js first:" -ForegroundColor Red
            Write-Host "  Download from: https://nodejs.org" -ForegroundColor Yellow
            Write-Host ""
            Write-Host "OR download Railway CLI directly:" -ForegroundColor Yellow
            Write-Host "  https://railway.app/cli" -ForegroundColor Cyan
            exit 1
        }
    }
    
    Write-Host ""
    Write-Host "Step 1: Login to Railway..." -ForegroundColor Yellow
    railway login
    
    Write-Host ""
    Write-Host "Step 2: Initialize Railway project..." -ForegroundColor Yellow
    railway init
    
    Write-Host ""
    Write-Host "Step 3: Deploying..." -ForegroundColor Yellow
    railway up
    
    Write-Host ""
    Write-Host "Step 4: Setting up domain..." -ForegroundColor Yellow
    railway domain
    
    Write-Host ""
    Write-Host "✓ Deployment complete!" -ForegroundColor Green
    Write-Host ""
    Write-Host "To see your deployment:" -ForegroundColor Yellow
    Write-Host "  railway open" -ForegroundColor Cyan
    Write-Host ""
    
} else {
    Write-Host "Invalid choice. Please run the script again." -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "Need help? Check STEP-BY-STEP-DEPLOYMENT.md" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Green
