# Labees API Deployment Scripts

This directory contains PowerShell scripts for deploying the Labees API to AWS ECR.

## Scripts

### 1. `deploy-simple.ps1` - Simple Deployment
Executes the exact commands you specified with basic error handling.

**Usage:**
```powershell
# Deploy version 0.0.3
.\deploy-simple.ps1 -Version "0.0.3"

# Dry run (shows commands without executing)
.\deploy-simple.ps1 -Version "0.0.3" -DryRun
```

**What it does:**
1. `docker build --tag "labees/apis:staging-latest" --tag "labees/apis:staging-v0.0.3" .`
2. `docker tag labees/apis:staging-latest 343075902843.dkr.ecr.eu-central-1.amazonaws.com/labees/apis:v0.0.3`
3. `docker push 343075902843.dkr.ecr.eu-central-1.amazonaws.com/labees/apis:v0.0.3`

### 2. `deploy.ps1` - Advanced Deployment
Comprehensive deployment script with extensive features.

**Usage:**
```powershell
# Basic deployment
.\deploy.ps1 -Version "0.0.3"

# Production deployment
.\deploy.ps1 -Version "0.0.3" -Environment "production"

# Dry run
.\deploy.ps1 -Version "0.0.3" -DryRun

# Skip build (if image already exists)
.\deploy.ps1 -Version "0.0.3" -SkipBuild

# Force deployment without confirmation
.\deploy.ps1 -Version "0.0.3" -Force
```

**Features:**
- Prerequisites checking (Docker, AWS CLI, credentials)
- Git information inclusion in build
- Multiple environment support (staging, production)
- ECR login automation
- Comprehensive error handling and logging
- Dry run mode
- Optional image cleanup
- Build arguments (version, git info, timestamps)
- Deployment summary

### 3. `deploy-config.ps1` - Configuration File
Contains all deployment configuration settings.

## Prerequisites

1. **Docker** - Must be installed and daemon running
2. **AWS CLI** - Must be installed and configured
3. **AWS Credentials** - Must have ECR push permissions
4. **PowerShell** - Windows PowerShell or PowerShell Core

## AWS Setup

Ensure your AWS credentials have the following permissions:
- `ecr:GetAuthorizationToken`
- `ecr:BatchCheckLayerAvailability`
- `ecr:GetDownloadUrlForLayer`
- `ecr:BatchGetImage`
- `ecr:InitiateLayerUpload`
- `ecr:UploadLayerPart`
- `ecr:CompleteLayerUpload`
- `ecr:PutImage`

## Examples

### Quick deployment:
```powershell
.\deploy-simple.ps1 -Version "0.0.3"
```

### Full deployment with confirmation:
```powershell
.\deploy.ps1 -Version "0.0.3" -Environment "staging"
```

### Production deployment:
```powershell
.\deploy.ps1 -Version "1.0.0" -Environment "production" -Force
```

### Test deployment without executing:
```powershell
.\deploy.ps1 -Version "0.0.3" -DryRun
```

## Troubleshooting

1. **Docker daemon not running**: Start Docker Desktop
2. **AWS credentials not configured**: Run `aws configure`
3. **ECR login fails**: Check AWS permissions and region
4. **Build fails**: Check Dockerfile and build context
5. **Push fails**: Ensure ECR repository exists and permissions are correct

## Security Notes

- Never commit AWS credentials to version control
- Use IAM roles in production environments
- Regularly rotate access keys
- Follow principle of least privilege for ECR permissions
