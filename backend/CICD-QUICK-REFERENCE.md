# CI/CD Quick Reference

Quick commands and procedures for daily use of the GitHub Actions CI/CD pipeline.

## 🚀 Deploy Commands

### Deploy to Staging (Auto)
```bash
git checkout staging
git pull origin staging
git merge develop  # or your feature branch
git push origin staging
```
✅ Deploys automatically, no approval needed

### Deploy to Production (Manual Approval)
```bash
git checkout main
git pull origin main
git merge staging
git push origin main
```
⚠️ Then approve in GitHub Actions UI

### Manual Trigger (Any Environment)
1. Go to **GitHub → Actions**
2. Select workflow (Staging or Production)
3. Click **Run workflow**
4. Select branch
5. (Optional) Enter version
6. Click **Run workflow**

---

## 📊 Check Status

### View Workflow Status
```
https://github.com/devbenho/LabeesAPI/actions
```

### Check Lightsail Service
```bash
aws lightsail get-container-services --service-name labees-api
```

### Get Service URL
```bash
aws lightsail get-container-services \
  --service-name labees-api \
  --query 'containerServices[0].url' \
  --output text
```

### Test Health Endpoint
```bash
URL=$(aws lightsail get-container-services \
  --service-name labees-api \
  --query 'containerServices[0].url' \
  --output text)

curl https://$URL/api/v1/health
```

### View Container Logs
```bash
aws lightsail get-container-log \
  --service-name labees-api \
  --container-name app \
  --start-time $(date -u -d '10 minutes ago' +%s) \
  --end-time $(date -u +%s)
```

---

## 🔄 Rollback

### Option 1: Redeploy Previous Commit
```bash
# Find previous commit SHA
git log --oneline -10

# Trigger workflow with that SHA
# Go to GitHub Actions → Run workflow → Enter SHA as version
```

### Option 2: Use PowerShell Script
```powershell
.\deploy.ps1 -Version "previous-version" -Environment "production"
```

---

## 🐛 Common Issues

### Workflow Stuck on Approval
**Solution:** Go to GitHub Actions → Click workflow → Review deployments → Approve

### Deployment Failed
**Check logs:**
```bash
# Workflow logs
GitHub → Actions → Click failed workflow → View logs

# Container logs
aws lightsail get-container-log --service-name labees-api --container-name app
```

### Health Check Failed
**Verify:**
```bash
# Check service status
aws lightsail get-container-services --service-name labees-api

# Check logs
aws lightsail get-container-log --service-name labees-api --container-name app
```

---

## 📝 Secrets Reference

### Repository Secrets
- `AWS_ROLE_TO_ASSUME`
- `AWS_REGION`
- `ECR_REGISTRY`
- `ECR_REPOSITORY`
- `LIGHTSAIL_SERVICE_NAME`

### Staging Environment Secrets
- `STAGING_DB_URL`
- `STAGING_JWT_SECRET`
- `STAGING_ADMIN_EMAIL`
- `STAGING_ADMIN_PASSWORD`

### Production Environment Secrets
- `PRODUCTION_DB_URL`
- `PRODUCTION_JWT_SECRET`
- `PRODUCTION_ADMIN_EMAIL`
- `PRODUCTION_ADMIN_PASSWORD`

---

## 🏷️ Image Tags

Each deployment creates:
- `{env}-latest` (e.g., `staging-latest`)
- `{env}-v{version}` (e.g., `staging-v1a2b3c4`)
- `v{version}` (e.g., `v1a2b3c4`)

View tags:
```bash
aws ecr describe-images \
  --repository-name labees/apis \
  --region eu-central-1 \
  --query 'imageDetails[*].imageTags' \
  --output table
```

---

## ⏱️ Typical Times

- Docker build: ~3-5 min
- ECR push: ~1-2 min
- Lightsail deploy: ~3-5 min
- **Total: ~8-12 min**

---

## 📚 Full Documentation

- **Setup Guide:** `GITHUB-ACTIONS-SETUP.md`
- **Full Docs:** `.github/workflows/README.md`
- **Summary:** `CICD-IMPLEMENTATION-SUMMARY.md`
- **Checklist:** `CICD-SETUP-CHECKLIST.md`
