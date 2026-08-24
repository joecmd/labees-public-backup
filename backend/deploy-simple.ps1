# =============================================================================
# Labees API Simple Deployment Script
# =============================================================================
# This script executes the exact commands you specified with error handling
# Usage: .\deploy-simple.ps1 -Version "0.0.3"
# =============================================================================

param(
    [Parameter(Mandatory = $true)]
    [string]$Version,
    
    [Parameter(Mandatory = $false)]
    [switch]$DryRun,
    
    [Parameter(Mandatory = $false)]
    [switch]$NoCache,
    
    [Parameter(Mandatory = $false)]
    [switch]$DeployToLightsail,
    
    [Parameter(Mandatory = $false)]
    [string]$LightsailService = "labees-api"
)

# Configuration
$ECR_REGISTRY = "343075902843.dkr.ecr.eu-central-1.amazonaws.com"
$ECR_REPOSITORY = "labees/apis"
$LOCAL_REPOSITORY = "labees/apis"

function Write-Step {
    param([string]$Message, [string]$Color = "Cyan")
    Write-Host "`n==> $Message" -ForegroundColor $Color
}

function Invoke-Command {
    param([string]$Command, [string]$Description)
    
    Write-Step $Description
    Write-Host "Command: $Command" -ForegroundColor Gray
    
    if ($DryRun) {
        Write-Host "[DRY RUN] Command not executed" -ForegroundColor Yellow
        return $true
    }
    
    try {
        Invoke-Expression $Command
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✓ Success" -ForegroundColor Green
            return $true
        } else {
            Write-Host "✗ Failed with exit code: $LASTEXITCODE" -ForegroundColor Red
            return $false
        }
    }
    catch {
        Write-Host "✗ Exception: $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

# Main execution
Write-Host "Labees API Deployment Script" -ForegroundColor Green
Write-Host "Version: $Version" -ForegroundColor Cyan
Write-Host "Dry Run: $($DryRun.IsPresent)" -ForegroundColor Cyan
Write-Host "No Cache: $($NoCache.IsPresent)" -ForegroundColor Cyan
Write-Host "Deploy to Lightsail: $($DeployToLightsail.IsPresent)" -ForegroundColor Cyan

# Step 1: Build with multiple tags
$buildCommand = "docker build"
if ($NoCache) { $buildCommand += " --no-cache" }
$buildCommand += " --tag `"$LOCAL_REPOSITORY`:staging-latest`" --tag `"$LOCAL_REPOSITORY`:staging-v$Version`" ."

$buildSuccess = Invoke-Command $buildCommand "Building Docker image with staging tags"

if (-not $buildSuccess) {
    Write-Host "Build failed. Stopping deployment." -ForegroundColor Red
    exit 1
}

# Step 2: Tag for ECR
$tagSuccess = Invoke-Command `
    "docker tag $LOCAL_REPOSITORY`:staging-latest $ECR_REGISTRY/$ECR_REPOSITORY`:v$Version" `
    "Tagging image for ECR (versioned)"

if (-not $tagSuccess) {
    Write-Host "Tagging failed. Stopping deployment." -ForegroundColor Red
    exit 1
}

$tagSuccess = Invoke-Command `
    "docker tag $LOCAL_REPOSITORY`:staging-latest $ECR_REGISTRY/$ECR_REPOSITORY`:latest" `
    "Tagging image for ECR (latest)"

if (-not $tagSuccess) {
    Write-Host "Tagging failed. Stopping deployment." -ForegroundColor Red
    exit 1
}

$tagSuccess = Invoke-Command `
    "docker tag $LOCAL_REPOSITORY`:staging-latest $ECR_REGISTRY/$ECR_REPOSITORY`:latest" `
    "Tagging image for ECR"

if (-not $tagSuccess) {
    Write-Host "Tagging failed. Stopping deployment." -ForegroundColor Red
    exit 1
}

# Step 3: Push to ECR
$pushSuccess = Invoke-Command `
    "docker push $ECR_REGISTRY/$ECR_REPOSITORY`:v$Version" `
    "Pushing versioned image to ECR"

if (-not $pushSuccess) {
    Write-Host "Push failed. Stopping deployment." -ForegroundColor Red
    exit 1
}

$pushSuccess = Invoke-Command `
    "docker push $ECR_REGISTRY/$ECR_REPOSITORY`:latest" `
    "Pushing latest image to ECR"

if (-not $pushSuccess) {
    Write-Host "Push failed. Stopping deployment." -ForegroundColor Red
    exit 1
}

# Step 4: Deploy to Lightsail (optional)
if ($DeployToLightsail) {
    Write-Step "Deploying to AWS Lightsail Container Service" "Yellow"
    
    # Create deployment configuration
    $config = @{
        containers = @{
            app = @{
                image = "$ECR_REGISTRY/$ECR_REPOSITORY`:latest"
                ports = @{ "3001" = "HTTP" }
                environment = @{
                    NODE_ENV = "production"
                    PORT = "3001"
                    # Add your actual environment variables here
                    # DB_URL = "mongodb://your-connection-string"
                    # JWT_SECRET = "your-jwt-secret"
                    # SALT_ROUNDS = "10"
                }
            }
        }
        publicEndpoint = @{
            containerName = "app"
            containerPort = 3001
            healthCheck = @{
                healthyThreshold = 2
                unhealthyThreshold = 2
                timeoutSeconds = 10
                intervalSeconds = 30
                path = "/api/v1/health"
                successCodes = "200"
            }
        }
    }
    
    $configJson = $config | ConvertTo-Json -Depth 10
    $configPath = "lightsail-deployment.json"
    $configJson | Out-File -FilePath $configPath -Encoding UTF8
    
    $deploySuccess = Invoke-Command `
        "aws lightsail create-container-service-deployment --service-name $LightsailService --containers file://$configPath --public-endpoint file://$configPath" `
        "Deploying to Lightsail"
    
    if ($deploySuccess) {
        Write-Host "`n🚀 Lightsail deployment initiated!" -ForegroundColor Green
        Write-Host "Monitor with: aws lightsail get-container-services --service-name $LightsailService" -ForegroundColor Gray
    }
}

Write-Host "`n🎉 Deployment completed successfully!" -ForegroundColor Green
Write-Host "Image available at: $ECR_REGISTRY/$ECR_REPOSITORY`:v$Version" -ForegroundColor Cyan

if ($DeployToLightsail) {
    Write-Host "Lightsail service: $LightsailService" -ForegroundColor Cyan
}
