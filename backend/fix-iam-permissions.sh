# Run this command to add the missing IAM permissions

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
