# IAM Role Permission Fix

Your IAM role `GitHubActionsArchamdyRole` is missing the required Lightsail permissions.

## Quick Fix Command

Run this command to add the missing permissions:

```bash
aws iam put-role-policy \
  --role-name GitHubActionsArchamdyRole \
  --policy-name GitHubActionsLightsailPolicy \
  --policy-document '{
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
        "Resource": "*"
      }
    ]
  }'
```

## Verify the Policy Was Applied

```bash
aws iam get-role-policy \
  --role-name GitHubActionsArchamdyRole \
  --policy-name GitHubActionsLightsailPolicy
```

## What This Fixes

This adds the following permissions to your role:
- ✅ `lightsail:GetContainerServices` - Check deployment status
- ✅ `lightsail:CreateContainerServiceDeployment` - Create deployments (already working)
- ✅ `lightsail:GetContainerServiceDeployments` - View deployment history
- ✅ `lightsail:GetContainerLog` - View container logs

## After Applying

Once you apply this policy, the GitHub Actions workflow will be able to:
1. Monitor deployment progress
2. Get the service URL automatically
3. Verify health checks automatically
4. Show deployment status in real-time

## Alternative: Use AWS Console

If you prefer using the AWS Console:

1. Go to **IAM Console** → **Roles**
2. Find and click on `GitHubActionsArchamdyRole`
3. Click **Add permissions** → **Create inline policy**
4. Switch to **JSON** tab
5. Paste the policy document above (the JSON part only)
6. Name it: `GitHubActionsLightsailPolicy`
7. Click **Create policy**

## Note

The workflow has been updated to continue even without these permissions, but adding them will provide better visibility into your deployments.
