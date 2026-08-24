#!/bin/bash

# Create ECR repository
aws ecr create-repository --repository-name myapp --image-scanning-configuration scanOnPush=true

# STAGING
aws apprunner create-service \
  --service-name labees-api-staging \
  --source-configuration "ImageRepository={ImageIdentifier=ACCOUNT.dkr.ecr.REGION.amazonaws.com/labees-api:staging-latest,ImageRepositoryType=ECR,ImageConfiguration={Port=3000}}" \
  --instance-configuration "Cpu=1 vCPU,Memory=2 GB"

# PRODUCTION
aws apprunner create-service \
  --service-name labees-api-prod \
  --source-configuration "ImageRepository={ImageIdentifier=ACCOUNT.dkr.ecr.REGION.amazonaws.com/labees-api:prod-latest,ImageRepositoryType=ECR,ImageConfiguration={Port=3000}}" \
  --instance-configuration "Cpu=2 vCPU,Memory=4 GB"
