# =============================================================================
# Deployment Configuration
# =============================================================================

# AWS ECR Configuration
$Config = @{
    ECR = @{
        Registry = "343075902843.dkr.ecr.eu-central-1.amazonaws.com"
        Repository = "labees/apis"
        Region = "eu-central-1"
    }
    
    Docker = @{
        LocalRepository = "labees/apis"
        BuildContext = "."
        Dockerfile = "Dockerfile"
    }
    
    Environments = @{
        staging = @{
            ECRTag = "v{VERSION}"
            LocalTags = @("staging-latest", "staging-v{VERSION}")
        }
        production = @{
            ECRTag = "v{VERSION}"
            LocalTags = @("production-latest", "production-v{VERSION}")
        }
    }
}

# Export configuration
$Config
