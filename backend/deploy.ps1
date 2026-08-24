# =============================================================================
# Labees API Docker Deployment Script
# =============================================================================
# This script builds, tags, and deploys the Labees API to AWS ECR
# Usage: .\deploy.ps1 -Version "0.0.3" -Environment "staging" [-DryRun]
# =============================================================================

param(
    [Parameter(Mandatory = $true)]
    [string]$Version,
    
    [Parameter(Mandatory = $false)]
    [ValidateSet("staging", "production")]
    [string]$Environment = "staging",
    
    [Parameter(Mandatory = $false)]
    [switch]$DryRun,
    
    [Parameter(Mandatory = $false)]
    [switch]$SkipBuild,
    
    [Parameter(Mandatory = $false)]
    [switch]$Force
)

# =============================================================================
# Configuration
# =============================================================================

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

# ECR Configuration
$ECR_REGISTRY = "343075902843.dkr.ecr.eu-central-1.amazonaws.com"
$ECR_REPOSITORY = "labees/apis"
$AWS_REGION = "eu-central-1"

# Docker Configuration
$DOCKER_REGISTRY = "labees"
$DOCKER_REPOSITORY = "apis"

# Build Context
$BUILD_CONTEXT = "."
$DOCKERFILE_PATH = "Dockerfile"

# =============================================================================
# Functions
# =============================================================================

function Write-Log {
    param(
        [string]$Message,
        [ValidateSet("INFO", "SUCCESS", "WARNING", "ERROR")]
        [string]$Level = "INFO"
    )
    
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $colors = @{
        "INFO"    = "Cyan"
        "SUCCESS" = "Green"
        "WARNING" = "Yellow"
        "ERROR"   = "Red"
    }
    
    Write-Host "[$timestamp] [$Level] $Message" -ForegroundColor $colors[$Level]
}

function Test-Command {
    param([string]$Command)
    
    try {
        Get-Command $Command -ErrorAction Stop | Out-Null
        return $true
    }
    catch {
        return $false
    }
}

function Invoke-SafeCommand {
    param(
        [string]$Command,
        [string]$Description,
        [switch]$DryRun
    )
    
    Write-Log "Executing: $Description" "INFO"
    Write-Log "Command: $Command" "INFO"
    
    if ($DryRun) {
        Write-Log "[DRY RUN] Would execute: $Command" "WARNING"
        return @{ Success = $true; Output = "DRY RUN - Command not executed" }
    }
    
    try {
        $output = Invoke-Expression $Command 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Log "$Description completed successfully" "SUCCESS"
            return @{ Success = $true; Output = $output }
        }
        else {
            Write-Log "$Description failed with exit code: $LASTEXITCODE" "ERROR"
            Write-Log "Output: $output" "ERROR"
            return @{ Success = $false; Output = $output; ExitCode = $LASTEXITCODE }
        }
    }
    catch {
        Write-Log "$Description failed with exception: $($_.Exception.Message)" "ERROR"
        return @{ Success = $false; Output = $_.Exception.Message }
    }
}

function Test-Prerequisites {
    Write-Log "Checking prerequisites..." "INFO"
    
    # Check Docker
    if (-not (Test-Command "docker")) {
        Write-Log "Docker is not installed or not in PATH" "ERROR"
        return $false
    }
    
    # Check AWS CLI
    if (-not (Test-Command "aws")) {
        Write-Log "AWS CLI is not installed or not in PATH" "ERROR"
        return $false
    }
    
    # Check Docker daemon
    $dockerCheck = Invoke-SafeCommand "docker version --format '{{.Server.Version}}'" "Check Docker daemon"
    if (-not $dockerCheck.Success) {
        Write-Log "Docker daemon is not running" "ERROR"
        return $false
    }
    
    # Check AWS credentials
    $awsCheck = Invoke-SafeCommand "aws sts get-caller-identity --output text --query 'Account'" "Check AWS credentials"
    if (-not $awsCheck.Success) {
        Write-Log "AWS credentials not configured or invalid" "ERROR"
        return $false
    }
    
    Write-Log "All prerequisites check passed" "SUCCESS"
    return $true
}

function Get-GitInfo {
    try {
        $gitHash = git rev-parse --short HEAD 2>$null
        $gitBranch = git rev-parse --abbrev-ref HEAD 2>$null
        $gitDirty = if ((git status --porcelain 2>$null).Length -gt 0) { "-dirty" } else { "" }
        
        return @{
            Hash = $gitHash
            Branch = $gitBranch
            Dirty = $gitDirty
            Available = $true
        }
    }
    catch {
        return @{ Available = $false }
    }
}

function Build-DockerImage {
    param(
        [string]$Version,
        [string]$Environment,
        [hashtable]$GitInfo,
        [switch]$DryRun
    )
    
    Write-Log "Starting Docker build process..." "INFO"
    
    # Generate tags
    $localTags = @(
        "$DOCKER_REGISTRY/${DOCKER_REPOSITORY}:${Environment}-latest",
        "$DOCKER_REGISTRY/${DOCKER_REPOSITORY}:${Environment}-v${Version}"
    )
    
    # Build command with multiple tags
    $tagArgs = ($localTags | ForEach-Object { "--tag $_" }) -join " "
    
    # Build arguments
    $buildArgs = @()
    if ($GitInfo.Available) {
        $buildArgs += "--build-arg GIT_COMMIT=$($GitInfo.Hash)$($GitInfo.Dirty)"
        $buildArgs += "--build-arg GIT_BRANCH=$($GitInfo.Branch)"
    }
    $buildArgs += "--build-arg VERSION=$Version"
    $buildArgs += "--build-arg ENVIRONMENT=$Environment"
    $buildArgs += "--build-arg BUILD_DATE=$(Get-Date -Format 'yyyy-MM-ddTHH:mm:ssZ')"
    
    $buildCommand = "docker build $($buildArgs -join ' ') $tagArgs $BUILD_CONTEXT"
    
    $result = Invoke-SafeCommand $buildCommand "Build Docker image" -DryRun:$DryRun
    
    if ($result.Success) {
        Write-Log "Docker image built successfully with tags:" "SUCCESS"
        $localTags | ForEach-Object { Write-Log "  - $_" "INFO" }
        return @{ Success = $true; Tags = $localTags }
    }
    else {
        return @{ Success = $false; Error = $result.Output }
    }
}

function Push-ToECR {
    param(
        [string]$Version,
        [string]$Environment,
        [array]$LocalTags,
        [switch]$DryRun
    )
    
    Write-Log "Starting ECR push process..." "INFO"
    
    # ECR Login
    $loginResult = Invoke-SafeCommand "aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin $ECR_REGISTRY" "ECR Login" -DryRun:$DryRun
    if (-not $loginResult.Success) {
        return @{ Success = $false; Error = "ECR login failed: $($loginResult.Output)" }
    }
    
    # Generate ECR tags
    $ecrTags = @(
        "$ECR_REGISTRY/$ECR_REPOSITORY:v$Version",
        "$ECR_REGISTRY/$ECR_REPOSITORY:$Environment-latest",
        "$ECR_REGISTRY/$ECR_REPOSITORY:$Environment-v$Version"
    )
    
    # Tag for ECR
    foreach ($ecrTag in $ecrTags) {
        $tagResult = Invoke-SafeCommand "docker tag $($LocalTags[0]) $ecrTag" "Tag for ECR: $ecrTag" -DryRun:$DryRun
        if (-not $tagResult.Success) {
            return @{ Success = $false; Error = "Failed to tag for ECR: $($tagResult.Output)" }
        }
    }
    
    # Push to ECR
    foreach ($ecrTag in $ecrTags) {
        $pushResult = Invoke-SafeCommand "docker push $ecrTag" "Push to ECR: $ecrTag" -DryRun:$DryRun
        if (-not $pushResult.Success) {
            return @{ Success = $false; Error = "Failed to push to ECR: $($pushResult.Output)" }
        }
    }
    
    Write-Log "Successfully pushed to ECR with tags:" "SUCCESS"
    $ecrTags | ForEach-Object { Write-Log "  - $_" "INFO" }
    
    return @{ Success = $true; Tags = $ecrTags }
}

function Cleanup-LocalImages {
    param(
        [array]$Tags,
        [switch]$DryRun
    )
    
    Write-Log "Cleaning up local images..." "INFO"
    
    foreach ($tag in $Tags) {
        $cleanupResult = Invoke-SafeCommand "docker rmi $tag" "Remove local image: $tag" -DryRun:$DryRun
        if ($cleanupResult.Success) {
            Write-Log "Removed local image: $tag" "SUCCESS"
        }
        else {
            Write-Log "Failed to remove local image: $tag (this is non-critical)" "WARNING"
        }
    }
}

function Show-Summary {
    param(
        [string]$Version,
        [string]$Environment,
        [array]$LocalTags,
        [array]$ECRTags,
        [hashtable]$GitInfo,
        [switch]$DryRun
    )
    
    Write-Log "==============================================================================" "INFO"
    Write-Log "DEPLOYMENT SUMMARY" "SUCCESS"
    Write-Log "==============================================================================" "INFO"
    Write-Log "Version: $Version" "INFO"
    Write-Log "Environment: $Environment" "INFO"
    Write-Log "Dry Run: $($DryRun.IsPresent)" "INFO"
    
    if ($GitInfo.Available) {
        Write-Log "Git Branch: $($GitInfo.Branch)" "INFO"
        Write-Log "Git Commit: $($GitInfo.Hash)$($GitInfo.Dirty)" "INFO"
    }
    
    Write-Log "" "INFO"
    Write-Log "Local Tags Created:" "INFO"
    $LocalTags | ForEach-Object { Write-Log "  - $_" "INFO" }
    
    Write-Log "" "INFO"
    Write-Log "ECR Tags:" "INFO"
    $ECRTags | ForEach-Object { Write-Log "  - $_" "INFO" }
    
    Write-Log "==============================================================================" "INFO"
}

# =============================================================================
# Main Execution
# =============================================================================

function Main {
    try {
        Write-Log "==============================================================================" "INFO"
        Write-Log "LABEES API DEPLOYMENT SCRIPT" "SUCCESS"
        Write-Log "==============================================================================" "INFO"
        Write-Log "Version: $Version" "INFO"
        Write-Log "Environment: $Environment" "INFO"
        Write-Log "Dry Run: $($DryRun.IsPresent)" "INFO"
        Write-Log "Skip Build: $($SkipBuild.IsPresent)" "INFO"
        Write-Log "==============================================================================" "INFO"
        
        # Check prerequisites
        if (-not (Test-Prerequisites)) {
            Write-Log "Prerequisites check failed. Exiting." "ERROR"
            exit 1
        }
        
        # Get Git information
        $gitInfo = Get-GitInfo
        if ($gitInfo.Available) {
            Write-Log "Git info: $($gitInfo.Branch)@$($gitInfo.Hash)$($gitInfo.Dirty)" "INFO"
        }
        else {
            Write-Log "Git information not available" "WARNING"
        }
        
        # Confirmation prompt (unless Force is specified)
        if (-not $Force -and -not $DryRun) {
            $confirmation = Read-Host "Continue with deployment? (y/N)"
            if ($confirmation -ne "y" -and $confirmation -ne "Y") {
                Write-Log "Deployment cancelled by user" "WARNING"
                exit 0
            }
        }
        
        $localTags = @()
        
        # Build Docker image
        if (-not $SkipBuild) {
            $buildResult = Build-DockerImage -Version $Version -Environment $Environment -GitInfo $gitInfo -DryRun:$DryRun
            if (-not $buildResult.Success) {
                Write-Log "Docker build failed: $($buildResult.Error)" "ERROR"
                exit 1
            }
            $localTags = $buildResult.Tags
        }
        else {
            Write-Log "Skipping Docker build (--SkipBuild specified)" "WARNING"
            $localTags = @(
                "$DOCKER_REGISTRY/${DOCKER_REPOSITORY}:${Environment}-latest",
                "$DOCKER_REGISTRY/${DOCKER_REPOSITORY}:${Environment}-v${Version}"
            )
        }
        
        # Push to ECR
        $ecrResult = Push-ToECR -Version $Version -Environment $Environment -LocalTags $localTags -DryRun:$DryRun
        if (-not $ecrResult.Success) {
            Write-Log "ECR push failed: $($ecrResult.Error)" "ERROR"
            exit 1
        }
        
        # Show summary
        Show-Summary -Version $Version -Environment $Environment -LocalTags $localTags -ECRTags $ecrResult.Tags -GitInfo $gitInfo -DryRun:$DryRun
        
        # Optional cleanup
        if (-not $DryRun) {
            $cleanup = Read-Host "Clean up local images? (y/N)"
            if ($cleanup -eq "y" -or $cleanup -eq "Y") {
                Cleanup-LocalImages -Tags ($localTags + $ecrResult.Tags) -DryRun:$DryRun
            }
        }
        
        Write-Log "Deployment completed successfully!" "SUCCESS"
        
    }
    catch {
        Write-Log "Deployment failed with error: $($_.Exception.Message)" "ERROR"
        Write-Log "Stack trace: $($_.ScriptStackTrace)" "ERROR"
        exit 1
    }
}

# Execute main function
Main
