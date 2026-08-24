# Labees API Simple Deployment Script

A lightweight PowerShell script for deploying the Labees API Docker image to AWS ECR.

## 🚀 Quick Start

```powershell
# Deploy version 0.0.3
.\deploy-simple.ps1 -Version "0.0.3"
```

## 📋 Prerequisites

Before running the deployment script, ensure you have:

1. **Docker Desktop** - Running and accessible via command line
2. **AWS CLI** - Installed and configured with proper credentials
3. **PowerShell** - Windows PowerShell 5.1 or PowerShell Core 7+

### AWS Configuration

Your AWS credentials must have ECR permissions:
```bash
aws configure
# Enter your AWS Access Key ID, Secret Access Key, and region (eu-central-1)
```

### Docker Setup

Ensure Docker is running:
```powershell
docker version
```

## 🎯 What This Script Does

The script performs these exact steps:

1. **Build Docker Image** with two tags:
   ```
   docker build --tag "labees/apis:staging-latest" --tag "labees/apis:staging-v{VERSION}" .
   ```

2. **Tag for ECR**:
   ```
   docker tag labees/apis:staging-latest 343075902843.dkr.ecr.eu-central-1.amazonaws.com/labees/apis:v{VERSION}
   ```

3. **Push to ECR**:
   ```
   docker push 343075902843.dkr.ecr.eu-central-1.amazonaws.com/labees/apis:v{VERSION}
   ```

## 📖 Usage

### Basic Deployment
```powershell
.\deploy-simple.ps1 -Version "0.0.3"
```

### Dry Run (Preview Commands)
```powershell
.\deploy-simple.ps1 -Version "0.0.3" -DryRun
```
*Shows what commands would be executed without actually running them*

## 📝 Parameters

| Parameter | Required | Description | Example |
|-----------|----------|-------------|---------|
| `-Version` | ✅ Yes | Version tag for the Docker image | `"0.0.3"` |
| `-DryRun` | ❌ No | Preview commands without executing | `-DryRun` |

## 💡 Examples

### Deploy a new version:
```powershell
.\deploy-simple.ps1 -Version "1.0.0"
```

### Test deployment commands:
```powershell
.\deploy-simple.ps1 -Version "1.0.0" -DryRun
```

### Deploy hotfix version:
```powershell
.\deploy-simple.ps1 -Version "0.0.4"
```

## 🔍 Expected Output

```
Labees API Deployment Script
Version: 0.0.3
Dry Run: False

==> Building Docker image with staging tags
Command: docker build --tag "labees/apis:staging-latest" --tag "labees/apis:staging-v0.0.3" .
✓ Success

==> Tagging image for ECR
Command: docker tag labees/apis:staging-latest 343075902843.dkr.ecr.eu-central-1.amazonaws.com/labees/apis:v0.0.3
✓ Success

==> Pushing to ECR
Command: docker push 343075902843.dkr.ecr.eu-central-1.amazonaws.com/labees/apis:v0.0.3
✓ Success

🎉 Deployment completed successfully!
Image available at: 343075902843.dkr.ecr.eu-central-1.amazonaws.com/labees/apis:v0.0.3
```

## ❌ Troubleshooting

### Common Issues

**1. Docker daemon not running**
```
Error: Cannot connect to the Docker daemon
```
**Solution:** Start Docker Desktop

**2. AWS credentials not configured**
```
Error: Unable to locate credentials
```
**Solution:** Run `aws configure` and enter your credentials

**3. ECR login required**
```
Error: no basic auth credentials
```
**Solution:** The script should handle this automatically, but you can manually login:
```powershell
aws ecr get-login-password --region eu-central-1 | docker login --username AWS --password-stdin 343075902843.dkr.ecr.eu-central-1.amazonaws.com
```

**4. Build fails**
```
Error: failed to solve with frontend dockerfile.v0
```
**Solution:** Check if Dockerfile exists and is valid

**5. Permission denied**
```
Error: denied: User: arn:aws:iam::xxx is not authorized to perform: ecr:BatchCheckLayerAvailability
```
**Solution:** Ensure your AWS user has ECR permissions

### Required AWS Permissions

Your AWS user/role needs these permissions:
```json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": [
                "ecr:GetAuthorizationToken",
                "ecr:BatchCheckLayerAvailability",
                "ecr:GetDownloadUrlForLayer",
                "ecr:BatchGetImage",
                "ecr:InitiateLayerUpload",
                "ecr:UploadLayerPart",
                "ecr:CompleteLayerUpload",
                "ecr:PutImage"
            ],
            "Resource": "*"
        }
    ]
}
```

## ⚡ Tips

- Always test with `-DryRun` first
- Use semantic versioning for your tags (e.g., "1.0.0", "1.0.1")
- Keep your AWS credentials secure and never commit them
- The script stops on first error to prevent partial deployments

## 🔗 Related Scripts

- `deploy.ps1` - Advanced deployment script with more features
- `deploy-config.ps1` - Configuration settings
- `DEPLOYMENT.md` - Complete deployment documentation

## 📞 Support

If you encounter issues:
1. Check the troubleshooting section above
2. Verify all prerequisites are met
3. Test with `-DryRun` to see the exact commands
4. Check Docker and AWS CLI are working independently
