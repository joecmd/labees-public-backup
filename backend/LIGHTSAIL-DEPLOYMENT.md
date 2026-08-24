# 🚀 Lightsail Deployment Guide

## Quick Deployment Commands

### 1. Build, Push and Deploy to Lightsail (All-in-One)
```powershell
.\deploy-simple.ps1 -Version "0.0.9" -NoCache -DeployToLightsail
```

### 2. Build and Push Only (Manual Lightsail Deploy)
```powershell
.\deploy-simple.ps1 -Version "0.0.9" -NoCache
```

### 3. Test Deployment (Dry Run)
```powershell
.\deploy-simple.ps1 -Version "0.0.9" -NoCache -DeployToLightsail -DryRun
```

## Manual Lightsail Deployment

If you prefer manual control:

### 1. Create Container Service (One-time setup)
```bash
aws lightsail create-container-service \
  --service-name labees-api \
  --power nano \
  --scale 1
```

### 2. Deploy to Lightsail
```bash
aws lightsail create-container-service-deployment \
  --service-name labees-api \
  --containers file://lightsail-config.json \
  --public-endpoint file://lightsail-config.json
```

### 3. Monitor Deployment
```bash
aws lightsail get-container-services --service-name labees-api
```

## Troubleshooting

### Check Container Logs
```bash
aws lightsail get-container-log \
  --service-name labees-api \
  --container-name app
```

### Check Service Status
```bash
aws lightsail get-container-services --service-name labees-api --query 'containerServices[0].state'
```

### Update Environment Variables
Edit `lightsail-config.json` and redeploy:
```json
{
  "environment": {
    "NODE_ENV": "production",
    "PORT": "3001",
    "DB_URL": "your-mongodb-connection-string",
    "JWT_SECRET": "your-jwt-secret"
  }
}
```

## Key Fixes Applied

✅ **Server Startup**: Added proper Express server initialization with `0.0.0.0` binding
✅ **Health Check**: Optimized `/api/v1/health` endpoint with database connectivity check
✅ **Graceful Shutdown**: Added SIGTERM/SIGINT handlers
✅ **Port Configuration**: Consistent port 3001 usage
✅ **Extended Start Period**: 60 seconds for database connection and initialization
✅ **Comprehensive Logging**: Better startup and error logging
✅ **Lightsail Integration**: Automated deployment to Lightsail Container Service

## Expected Startup Logs

When working correctly, you should see:
```
Starting Labees API server...
Connecting to database...
✓ Database connected successfully
Running database seeders...
✓ Database seeders completed
Initializing i18n...
✓ i18n initialized successfully
✓ Server is running on port 3001
✓ Health check available at: http://localhost:3001/api/v1/health
✓ Environment: production
🚀 Labees API is ready to accept connections!
```

## Health Check Response

The health endpoint `/api/v1/health` now returns:
```json
{
  "status": "success",
  "message": "API is running",
  "timestamp": "2025-09-09T01:00:00.000Z",
  "version": "0.1.0",
  "uptime": 120.5,
  "environment": "production",
  "database": {
    "status": "connected",
    "latency": "15ms"
  },
  "system": {
    "memory": {
      "used": 45,
      "total": 128
    },
    "nodejs": "v20.17.0",
    "platform": "linux"
  },
  "latency": "18ms"
}
```
