# GitHub Actions CI/CD Setup Guide

This guide will help you set up the GitHub Actions CI/CD pipeline for automated deployment to AWS Lightsail Container Service.

## 🚀 Quick Start

### Prerequisites
- AWS Account with Lightsail Container Service created
- GitHub repository with admin access
- AWS CLI installed and configured locally (for initial setup)

---

## Step 1: AWS IAM Setup (One-time)

### 1.1 Create GitHub OIDC Provider

Run this command in your terminal:

```bash
aws iam create-open-id-connect-provider \
  --url https://token.actions.githubusercontent.com \
  --client-id-list sts.amazonaws.com \
  --thumbprint-list 6938fd4d98bab03faadb97b34396831e3780aea1
```

### 1.2 Create IAM Role

1. Go to AWS IAM Console → Roles → Create role
2. Select "Web identity"
3. Identity provider: `token.actions.githubusercontent.com`
4. Audience: `sts.amazonaws.com`
5. GitHub organization: `devbenho`
6. GitHub repository: `LabeesAPI`
7. Role name: `GitHubActionsArchamdyRole` (or your preferred name)

**Or use AWS CLI:**

Create a file `trust-policy.json`:
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::343075902843:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
        },
        "StringLike": {
          "token.actions.githubusercontent.com:sub": "repo:modsyan/labees:*"
        }
      }
    }
  ]
}
```

Create the role:
```bash
aws iam create-role \
  --role-name GitHubActionsArchamdyRole \
  --assume-role-policy-document file://trust-policy.json
```

```powershell
aws iam create-role `
  --role-name GitHubActionsArchamdyRole `
  --assume-role-policy-document file://trust-policy.json
```


### 1.3 Attach Permissions

Create a file `permissions-policy.json`:
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ECRAccess",
      "Effect": "Allow",
      "Action": [
        "ecr:GetAuthorizationToken",
        "ecr:BatchCheckLayerAvailability",
        "ecr:GetDownloadUrlForLayer",
        "ecr:BatchGetImage",
        "ecr:PutImage",
        "ecr:InitiateLayerUpload",
        "ecr:UploadLayerPart",
        "ecr:CompleteLayerUpload"
      ],
      "Resource": "*"
    },
    {
      "Sid": "LightsailAccess",
      "Effect": "Allow",
      "Action": [
        "lightsail:GetContainerServices",
        "lightsail:CreateContainerServiceDeployment",
        "lightsail:GetContainerServiceDeployments",
        "lightsail:GetContainerLog"
      ],
      "Resource": "arn:aws:lightsail:eu-central-1:343075902843:ContainerService/*"
    }
  ]
}
```

Attach the policy:
```bash
aws iam put-role-policy \
  --role-name GitHubActionsArchamdyRole \
  --policy-name GitHubActionsPolicy \
  --policy-document file://permissions-policy.json
```

```powershell
aws iam put-role-policy `
  --role-name GitHubActionsArchamdyRole `
  --policy-name GitHubActionsPolicy `
  --policy-document file://permissions-policy.json
```

---

## Step 2: GitHub Secrets Configuration

### 2.1 Repository Secrets

Go to your GitHub repository → **Settings** → **Secrets and variables** → **Actions** → **New repository secret**

Add these secrets:

| Secret Name | Value |
|-------------|-------|
| `AWS_ROLE_TO_ASSUME` | `arn:aws:iam::343075902843:role/GitHubActionsArchamdyRole` |
| `AWS_REGION` | `eu-central-1` |
| `ECR_REGISTRY` | `343075902843.dkr.ecr.eu-central-1.amazonaws.com` |
| `ECR_REPOSITORY` | `labees/apis` |
| `LIGHTSAIL_SERVICE_NAME` | `labees-api` |

### 2.2 Environment Setup

#### Create Staging Environment

1. Go to **Settings** → **Environments** → **New environment**
2. Name: `staging`
3. Click **Configure environment**
4. **No protection rules needed** (auto-deploy)
5. Add environment secrets:

| Secret Name | Value |
|-------------|-------|
| `STAGING_DB_URL` | Your staging MongoDB connection string |
| `STAGING_JWT_SECRET` | Your staging JWT secret |
| `STAGING_ADMIN_EMAIL` | Your staging admin email |
| `STAGING_ADMIN_PASSWORD` | Your staging admin password |

#### Create Production Environment

1. Go to **Settings** → **Environments** → **New environment**
2. Name: `production`
3. Click **Configure environment**
4. **Enable "Required reviewers"** → Add yourself and/or team members
5. **Deployment branches** → Select "Selected branches" → Add `main`
6. Add environment secrets:

| Secret Name | Value |
|-------------|-------|
| `PRODUCTION_DB_URL` | Your production MongoDB connection string |
| `PRODUCTION_JWT_SECRET` | Your production JWT secret |
| `PRODUCTION_ADMIN_EMAIL` | Your production admin email |
| `PRODUCTION_ADMIN_PASSWORD` | Your production admin password |

---

## Step 3: Verify Lightsail Service

Ensure your Lightsail Container Service exists:

```bash
aws lightsail get-container-services --service-name labees-api
```

```powershell
aws lightsail get-container-services --service-name labees-api-staging
```

If it doesn't exist, create it:

```bash
aws lightsail create-container-service \
  --service-name labees-api \
  --power nano \
  --scale 1
```

---

## Step 4: Test the Pipeline

### Test Staging Deployment

1. Create a test commit on the `staging` branch:
   ```bash
   git checkout staging
   echo "# Test" >> README.md
   git add README.md
   git commit -m "test: trigger staging deployment"
   git push origin staging
   ```

2. Go to **Actions** tab in GitHub
3. Watch the "Deploy to Staging" workflow run
4. Verify deployment completes successfully

### Test Production Deployment (Optional)

1. Merge to `main` branch:
   ```bash
   git checkout main
   git merge staging
   git push origin main
   ```

2. Go to **Actions** tab in GitHub
3. The "Deploy to Production" workflow will wait for approval
4. Click **Review deployments** → Select `production` → **Approve and deploy**
5. Watch the deployment complete

---

## Step 5: Verify Deployment

### Get Service URL

```bash
URL=$(aws lightsail get-container-services \
  --service-name labees-api \
  --query 'containerServices[0].url' \
  --output text)

echo "Service URL: https://$URL"
```

### Test Health Endpoint

```bash
curl https://$URL/api/v1/health
```

Expected response:
```json
{
  "status": "success",
  "message": "API is running",
  "timestamp": "2026-01-17T...",
  "version": "...",
  "environment": "staging"
}
```

---

## 🎉 You're Done!

Your CI/CD pipeline is now set up. Here's what happens automatically:

### Staging
- ✅ Push to `staging` branch → Auto-deploy to staging
- ✅ No approval needed
- ✅ ~8-10 minutes deployment time

### Production
- ✅ Push to `main` branch → Waits for approval
- ✅ Manual approval required
- ✅ ~8-10 minutes deployment time (after approval)

---

## 📚 Next Steps

- Read the full documentation: [.github/workflows/README.md](.github/workflows/README.md)
- Set up branch protection rules for `main` and `staging`
- Configure Slack/Discord notifications (optional)
- Add monitoring and alerting (optional)

---

## 🐛 Troubleshooting

### "Error: Could not assume role"
- Verify `AWS_ROLE_TO_ASSUME` secret is correct
- Check IAM role trust policy includes your repository
- Ensure OIDC provider exists

### "Error: Repository not found"
- Check repository name in IAM trust policy matches exactly
- Verify organization/username is correct

### "Deployment timeout"
- Check Lightsail service exists and is running
- Verify container has enough resources (consider upgrading from nano)
- Check application logs for startup errors

---

## 📞 Support

For detailed troubleshooting, see [.github/workflows/README.md](.github/workflows/README.md)
