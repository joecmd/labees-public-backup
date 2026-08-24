# GitHub Actions CI/CD Setup Checklist

Use this checklist to ensure all steps are completed for setting up the CI/CD pipeline.

## ☐ Phase 1: AWS IAM Configuration

### ☐ 1.1 Create GitHub OIDC Provider (if not exists)
```bash
aws iam create-open-id-connect-provider \
  --url https://token.actions.githubusercontent.com \
  --client-id-list sts.amazonaws.com \
  --thumbprint-list 6938fd4d98bab03faadb97b34396831e3780aea1
```

```powershell
aws iam create-open-id-connect-provider `
  --url https://token.actions.githubusercontent.com `
  --client-id-list sts.amazonaws.com `
  --thumbprint-list 6938fd4d98bab03faadb97b34396831e3780aea1
```


**Verification:**
```bash
aws iam list-open-id-connect-providers | grep token.actions.githubusercontent.com
```

```powershell
aws iam list-open-id-connect-providers | Select-String "token.actions.githubusercontent.com"
```

### ☐ 1.2 Create IAM Role Trust Policy
Create file: `trust-policy.json`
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
          "token.actions.githubusercontent.com:sub": "repo:devbenho/LabeesAPI:*"
        }
      }
    }
  ]
}
```

### ☐ 1.3 Create IAM Role
```bash
aws iam create-role \
  --role-name GitHubActionsArchamdyRole \
  --assume-role-policy-document file://trust-policy.json
```

**Note the Role ARN** (you'll need this for GitHub secrets):
```
arn:aws:iam::343075902843:role/GitHubActionsArchamdyRole
```

### ☐ 1.4 Create IAM Permissions Policy
Create file: `permissions-policy.json`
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

### ☐ 1.5 Attach Permissions to Role
```bash
aws iam put-role-policy \
  --role-name GitHubActionsArchamdyRole \
  --policy-name GitHubActionsPolicy \
  --policy-document file://permissions-policy.json
```

**Verification:**
```bash
aws iam get-role --role-name GitHubActionsArchamdyRole
aws iam get-role-policy --role-name GitHubActionsArchamdyRole --policy-name GitHubActionsPolicy
```

---

## ☐ Phase 2: GitHub Repository Secrets

Go to: **GitHub Repository → Settings → Secrets and variables → Actions**

### ☐ 2.1 Add Repository Secrets

Click **New repository secret** for each:

- [ ] `AWS_ROLE_TO_ASSUME`
  - Value: `arn:aws:iam::343075902843:role/GitHubActionsArchamdyRole`

- [ ] `AWS_REGION`
  - Value: `eu-central-1`

- [ ] `ECR_REGISTRY`
  - Value: `343075902843.dkr.ecr.eu-central-1.amazonaws.com`

- [ ] `ECR_REPOSITORY`
  - Value: `labees/apis`

- [ ] `LIGHTSAIL_SERVICE_NAME`
  - Value: `labees-api`

**Verification:** All 5 secrets should appear in the secrets list

---

## ☐ Phase 3: GitHub Environments

Go to: **GitHub Repository → Settings → Environments**

### ☐ 3.1 Create Staging Environment

- [ ] Click **New environment**
- [ ] Name: `staging`
- [ ] Click **Configure environment**
- [ ] **No protection rules** (leave unchecked)
- [ ] Click **Add secret** for each:

  - [ ] `STAGING_DB_URL`
    - Value: Your staging MongoDB connection string

  - [ ] `STAGING_JWT_SECRET`
    - Value: Your staging JWT secret (generate a strong random string)

  - [ ] `STAGING_ADMIN_EMAIL`
    - Value: Your staging admin email

  - [ ] `STAGING_ADMIN_PASSWORD`
    - Value: Your staging admin password

**Verification:** 4 secrets should appear under staging environment

### ☐ 3.2 Create Production Environment

- [ ] Click **New environment**
- [ ] Name: `production`
- [ ] Click **Configure environment**
- [ ] **Enable "Required reviewers"**
  - [ ] Add yourself and/or team members (at least 1)
- [ ] **Deployment branches**
  - [ ] Select "Selected branches"
  - [ ] Add rule: `main`
- [ ] Click **Add secret** for each:

  - [ ] `PRODUCTION_DB_URL`
    - Value: Your production MongoDB connection string

  - [ ] `PRODUCTION_JWT_SECRET`
    - Value: Your production JWT secret (generate a strong random string)

  - [ ] `PRODUCTION_ADMIN_EMAIL`
    - Value: Your production admin email

  - [ ] `PRODUCTION_ADMIN_PASSWORD`
    - Value: Your production admin password

**Verification:** 4 secrets should appear under production environment

---

## ☐ Phase 4: Verify Lightsail Service

### ☐ 4.1 Check if Lightsail Service Exists
```bash
aws lightsail get-container-services --service-name labees-api
```

### ☐ 4.2 If Service Doesn't Exist, Create It
```bash
aws lightsail create-container-service \
  --service-name labees-api \
  --power nano \
  --scale 1
```

**Verification:**
```bash
aws lightsail get-container-services \
  --service-name labees-api \
  --query 'containerServices[0].state' \
  --output text
```
Should return: `READY` or `RUNNING`

---

## ☐ Phase 5: Test Staging Deployment

### ☐ 5.1 Commit and Push to Staging Branch
```bash
git checkout staging
git pull origin staging
echo "# CI/CD Test" >> README.md
git add README.md
git commit -m "test: trigger CI/CD pipeline"
git push origin staging
```

### ☐ 5.2 Monitor Workflow
- [ ] Go to **GitHub → Actions** tab
- [ ] Find "Deploy to Staging" workflow
- [ ] Click on the running workflow
- [ ] Watch each step complete

**Expected steps:**
1. ✅ Checkout code
2. ✅ Configure AWS credentials
3. ✅ Login to ECR
4. ✅ Build and push Docker image
5. ✅ Deploy to Lightsail
6. ✅ Wait for deployment
7. ✅ Verify health check

### ☐ 5.3 Verify Deployment
```bash
# Get service URL
URL=$(aws lightsail get-container-services \
  --service-name labees-api \
  --query 'containerServices[0].url' \
  --output text)

echo "Service URL: https://$URL"

# Test health endpoint
curl https://$URL/api/v1/health
```

**Expected response:**
```json
{
  "status": "success",
  "message": "API is running",
  "environment": "staging"
}
```

---

## ☐ Phase 6: Test Production Deployment (Optional)

### ☐ 6.1 Merge to Main Branch
```bash
git checkout main
git pull origin main
git merge staging
git push origin main
```

### ☐ 6.2 Approve Deployment
- [ ] Go to **GitHub → Actions** tab
- [ ] Find "Deploy to Production" workflow
- [ ] Wait for workflow to reach approval step
- [ ] Click **Review deployments**
- [ ] Select `production` environment
- [ ] Click **Approve and deploy**

### ☐ 6.3 Monitor Deployment
- [ ] Watch workflow complete
- [ ] Verify all steps pass

### ☐ 6.4 Verify Production Deployment
```bash
# Get service URL
URL=$(aws lightsail get-container-services \
  --service-name labees-api \
  --query 'containerServices[0].url' \
  --output text)

# Test health endpoint
curl https://$URL/api/v1/health
```

---

## ☐ Phase 7: Final Verification

### ☐ 7.1 Check ECR Images
```bash
aws ecr describe-images \
  --repository-name labees/apis \
  --region eu-central-1 \
  --query 'imageDetails[*].imageTags' \
  --output table
```

**Should see tags like:**
- `staging-latest`
- `staging-v1a2b3c4`
- `v1a2b3c4`

### ☐ 7.2 Check Lightsail Deployments
```bash
aws lightsail get-container-service-deployments \
  --service-name labees-api
```

### ☐ 7.3 Review Workflow Runs
- [ ] Go to **GitHub → Actions** tab
- [ ] Verify both staging and production workflows are listed
- [ ] Check that workflows completed successfully

---

## ☐ Phase 8: Documentation Review

- [ ] Read `GITHUB-ACTIONS-SETUP.md`
- [ ] Read `.github/workflows/README.md`
- [ ] Read `CICD-IMPLEMENTATION-SUMMARY.md`
- [ ] Bookmark troubleshooting section

---

## 🎉 Setup Complete!

Once all checkboxes are checked, your CI/CD pipeline is fully operational!

### What Happens Now:

**Staging:**
- Push to `staging` branch → Auto-deploy (no approval)

**Production:**
- Push to `main` branch → Wait for approval → Deploy

### Quick Commands:

```bash
# Deploy to staging
git checkout staging && git push origin staging

# Deploy to production
git checkout main && git push origin main
# (then approve in GitHub Actions UI)

# Check deployment status
aws lightsail get-container-services --service-name labees-api

# View logs
aws lightsail get-container-log --service-name labees-api --container-name app
```

---

## 📞 Need Help?

If you encounter issues:
1. Check `.github/workflows/README.md` troubleshooting section
2. Review workflow logs in GitHub Actions
3. Check Lightsail container logs
4. Verify all secrets are configured correctly

---

## 🔄 Maintenance

### Regular Tasks:
- [ ] Review and rotate secrets quarterly
- [ ] Monitor GitHub Actions usage
- [ ] Update IAM policies as needed
- [ ] Review deployment logs weekly

### When to Update:
- [ ] When adding new environment variables
- [ ] When changing AWS resources
- [ ] When updating Node.js version
- [ ] When changing deployment regions
