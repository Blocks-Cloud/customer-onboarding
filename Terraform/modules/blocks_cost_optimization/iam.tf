############################
# IAM Policies - Step 2 Cost Optimization
############################

############################
# Cross-Account Trust Policy (Shared)
############################

data "aws_iam_policy_document" "blocks_cross_account_trust" {
  statement {
    effect = "Allow"
    principals {
      type        = "AWS"
      identifiers = [local.blocks_customer_access_role_arn]
    }
    actions = ["sts:AssumeRole"]
    condition {
      test     = "StringEquals"
      variable = "sts:ExternalId"
      values   = [var.external_id]
    }
    # Blocks platform egress IPs: AssumeRole is accepted only from these addresses.
    condition {
      test     = "IpAddress"
      variable = "aws:SourceIp"
      values   = ["63.180.91.77/32", "52.58.150.93/32", "63.181.154.255/32"]
    }
  }
  statement {
    effect = "Allow"
    principals {
      type        = "AWS"
      identifiers = [local.blocks_customer_access_role_arn]
    }
    actions = ["sts:TagSession"]
  }
}

############################
# BlocksCostOptimizationWritePolicy
############################

# ==== BEGIN GENERATED IAM POLICIES ====
# Source: iam-policies/policies/
# DO NOT EDIT MANUALLY

############################
# BlocksCostOptimizationWritePolicy
############################

# IAM Policy: Cost Optimization Write Permissions
# Grants Blocks execution permissions for purchasing RIs/Savings Plans,
# managing budgets, alarms, Cost Optimization Hub enrollment, and AWS Organizations management
data "aws_iam_policy_document" "blocks_cost_optimization_write" {
  # Reserved Instance Purchases - Allows purchasing, modifying, and exchanging RIs
  # Services: EC2, RDS, ElastiCache, Redshift, OpenSearch, MemoryDB, DynamoDB, CloudFront, MediaConvert, MediaConnect, SageMaker
  statement {
    sid    = "SavingsPlansAndRIsWrite"
    effect = "Allow"
    actions = [
      "ec2:PurchaseReservedInstancesOffering",
      "ec2:ModifyReservedInstances",
      "ec2:AcceptReservedInstancesExchangeQuote",
      "ec2:DeleteQueuedReservedInstances",
      "ec2:PurchaseHostReservation",
      "rds:PurchaseReservedDBInstancesOffering",
      "elasticache:PurchaseReservedCacheNodesOffering",
      "redshift:PurchaseReservedNodeOffering",
      "redshift:AcceptReservedNodeExchange",
      "es:PurchaseReservedInstanceOffering",
      "memorydb:PurchaseReservedNodesOffering",
      "dynamodb:PurchaseReservedCapacityOfferings",
      "cloudfront:CreateSavingsPlan",
      "ec2:PurchaseCapacityBlock",
      "mediaconvert:CreateQueue",
      "mediaconvert:UpdateQueue",
      "mediaconnect:PurchaseOffering",
      "sagemaker:CreateTrainingPlan",
    ]
    resources = [
      "*",
    ]
  }

  # Organization Management - Tag organization resources and read the organization structure
  # Services: Organizations
  statement {
    sid    = "OrgManagementWrite"
    effect = "Allow"
    actions = [
      "organizations:TagResource",
      "organizations:UntagResource",
      "organizations:ListRoots",
      "organizations:ListOrganizationalUnitsForParent",
      "organizations:ListParents",
    ]
    resources = [
      "*",
    ]
  }

  # Organizations - Enable trusted access for CloudTrail only, which creating the organization trail requires. Blocks cannot enable trusted access for any other service with this role. The stack's own setup Lambda enables the other services Step 2 needs at deploy time
  # Services: Organizations, CloudTrail
  statement {
    sid    = "EnableCloudTrailServiceAccess"
    effect = "Allow"
    actions = [
      "organizations:EnableAWSServiceAccess",
    ]
    resources = [
      "*",
    ]
    condition {
      test     = "StringEquals"
      variable = "organizations:ServicePrincipal"
      values   = ["cloudtrail.amazonaws.com"]
    }
  }

  # Move accounts between the organization root and the BlocksOptimization OU only (puts a Blocks-managed account back into the OU). MoveAccount authorizes the account, its source parent and its destination parent, so no other OU can be a source or destination. IAM cannot tell source from destination, so a move from the OU to the root is also allowed
  # Services: Organizations
  statement {
    sid    = "MoveAccountWithinBlocksOU"
    effect = "Allow"
    actions = [
      "organizations:MoveAccount",
    ]
    resources = [
      "arn:${local.partition}:organizations::${local.account_id}:account/o-*/*",
      "arn:${local.partition}:organizations::${local.account_id}:root/o-*/${local.move_account_root_id}",
      "arn:${local.partition}:organizations::${local.account_id}:ou/o-*/${local.move_account_ou_id}",
    ]
  }

  # Governance & Monitoring - Anomaly detection, commitment analysis and service quotas. No AWS Budgets write is granted: Blocks cannot create, change or delete budgets, and the Budget Action APIs are not granted either.
  # Services: Cost Explorer, Billing, Account, Service Quotas, IAM
  statement {
    sid    = "GovernanceWrite"
    effect = "Allow"
    actions = [
      "ce:CreateAnomalyMonitor",
      "ce:CreateAnomalySubscription",
      "ce:UpdateAnomalyMonitor",
      "ce:UpdateAnomalySubscription",
      "ce:StartCommitmentPurchaseAnalysis",
      "ce:StartSavingsPlansPurchaseRecommendationGeneration",
      "servicequotas:RequestServiceQuotaIncrease",
      "servicequotas:GetServiceQuota",
      "servicequotas:ListServiceQuotas",
      "servicequotas:GetRequestedServiceQuotaChange",
      "servicequotas:ListRequestedServiceQuotaChangeHistory",
      "servicequotas:GetAWSDefaultServiceQuota",
      "servicequotas:ListAWSDefaultServiceQuotas",
      "iam:SimulatePrincipalPolicy",
    ]
    resources = [
      "*",
    ]
  }

  # Service Quotas - Create service-linked role for Service Quotas functionality
  # Services: IAM
  statement {
    sid    = "ServiceQuotasServiceLinkedRole"
    effect = "Allow"
    actions = [
      "iam:CreateServiceLinkedRole",
    ]
    resources = [
      "arn:aws:iam::*:role/aws-service-role/servicequotas.amazonaws.com/*",
    ]
    condition {
      test     = "StringEquals"
      variable = "iam:AWSServiceName"
      values   = ["servicequotas.amazonaws.com"]
    }
  }

  # Support - Open a support case to request an Organizations account-quota increase when the org has no headroom for a Blocks-managed account (requires Business/Enterprise support plan; the permission is inert on Basic/Developer plans). Reading cases back is denied by the data-protection policy
  # Services: Support
  statement {
    sid    = "SupportCaseWrite"
    effect = "Allow"
    actions = [
      "support:CreateCase",
    ]
    resources = [
      "*",
    ]
  }

  # Cost Allocation Tags - Activate tags and trigger backfill (management account only)
  # Services: Cost Explorer
  statement {
    sid    = "CostAllocationTagsWrite"
    effect = "Allow"
    actions = [
      "ce:UpdateCostAllocationTagsStatus",
      "ce:ListCostAllocationTags",
      "ce:StartCostAllocationTagBackfill",
      "ce:ListCostAllocationTagBackfillHistory",
    ]
    resources = [
      "*",
    ]
  }

  # Data Exports - Create a CUR 2.0 export and read the CUR 2.0 table definition. Limited to the COST_AND_USAGE_REPORT table. Creating an export cannot change an existing one; Blocks creates one export, blocks-cur-data-<id>, which writes to the Blocks CUR bucket
  # Services: BCM Data Exports
  statement {
    sid    = "DataExportsCreate"
    effect = "Allow"
    actions = [
      "bcm-data-exports:CreateExport",
      "bcm-data-exports:GetTable",
    ]
    resources = [
      "arn:aws:bcm-data-exports:*:*:table/COST_AND_USAGE_REPORT",
      "arn:aws:bcm-data-exports:*:*:export/*",
    ]
  }

  # Data Exports - Read, update and delete only the export Blocks created (name starts with blocks-cur-data-). Exports you created yourself cannot be changed or deleted with this role. UpdateExport is also checked against the table, so the CUR 2.0 table is listed
  # Services: BCM Data Exports
  statement {
    sid    = "DataExportsManageBlocksExport"
    effect = "Allow"
    actions = [
      "bcm-data-exports:GetExport",
      "bcm-data-exports:UpdateExport",
      "bcm-data-exports:DeleteExport",
    ]
    resources = [
      "arn:aws:bcm-data-exports:*:*:export/blocks-cur-data-*",
      "arn:aws:bcm-data-exports:*:*:table/COST_AND_USAGE_REPORT",
    ]
  }

  # Data Exports - ListExports has no resource to limit it to. cur:PutReportDefinition is the one legacy Cost and Usage Report action AWS requires for bcm-data-exports:CreateExport on the CUR 2.0 table; it cannot modify or delete an existing report definition, and no other cur: action is granted
  # Services: BCM Data Exports, Cost and Usage Report
  statement {
    sid    = "DataExportsListAndCurDependency"
    effect = "Allow"
    actions = [
      "bcm-data-exports:ListExports",
      "cur:PutReportDefinition",
    ]
    resources = [
      "*",
    ]
  }

  # CloudWatch Alarms - Create and manage Blocks-prefixed alarms only
  # Services: CloudWatch
  statement {
    sid    = "CloudWatchWrite"
    effect = "Allow"
    actions = [
      "cloudwatch:PutMetricAlarm",
      "cloudwatch:DeleteAlarms",
      "cloudwatch:EnableAlarmActions",
      "cloudwatch:DisableAlarmActions",
    ]
    resources = [
      "arn:${local.partition}:cloudwatch:*:${local.account_id}:alarm:Blocks-*",
    ]
  }

  # Compute Optimizer - Full write access for optimization recommendations
  # Services: Compute Optimizer
  statement {
    sid    = "ComputeOptimizerWrite"
    effect = "Allow"
    actions = [
      "compute-optimizer:*",
    ]
    resources = [
      "*",
    ]
  }

  # Cost Optimization Hub - Create service-linked role for opt-in
  # Services: IAM, Cost Optimization Hub
  statement {
    sid    = "CostOptimizationHubOptIn"
    effect = "Allow"
    actions = [
      "iam:CreateServiceLinkedRole",
    ]
    resources = [
      "arn:aws:iam::*:role/aws-service-role/cost-optimization-hub.bcm.amazonaws.com/AWSServiceRoleForCostOptimizationHub",
    ]
    condition {
      test     = "StringLike"
      variable = "iam:AWSServiceName"
      values   = ["cost-optimization-hub.bcm.amazonaws.com"]
    }
  }

  # Cost Optimization Hub - Update service-linked role policy
  # Services: IAM
  statement {
    sid    = "CostOptimizationHubPolicy"
    effect = "Allow"
    actions = [
      "iam:PutRolePolicy",
    ]
    resources = [
      "arn:aws:iam::*:role/aws-service-role/cost-optimization-hub.bcm.amazonaws.com/AWSServiceRoleForCostOptimizationHub",
    ]
  }

  # Cost Optimization Hub - Update enrollment status
  # Services: Cost Optimization Hub
  statement {
    sid    = "CostOptimizationHubUpdateStatus"
    effect = "Allow"
    actions = [
      "cost-optimization-hub:UpdateEnrollmentStatus",
    ]
    resources = [
      "*",
    ]
  }

  # CUR Bucket Management - Create and configure CUR S3 bucket (management account only)
  # Services: S3
  statement {
    sid    = "CURBucketManagement"
    effect = "Allow"
    actions = [
      "s3:CreateBucket",
      "s3:DeleteBucket",
      "s3:PutBucketVersioning",
      "s3:PutBucketPolicy",
      "s3:DeleteBucketPolicy",
      "s3:PutBucketPublicAccessBlock",
      "s3:PutEncryptionConfiguration",
      "s3:PutLifecycleConfiguration",
      "s3:PutBucketOwnershipControls",
    ]
    resources = [
      "arn:aws:s3:::blocks-cur-data-*",
    ]
  }

  # CloudTrail Blocks trail management - Create and manage the Blocks organization CloudTrail trail (blocks-org-trail-*) for EventBridge event delivery; PutEventSelectors scopes the Blocks trail to management write events (BLO-3417). Scoped to blocks-org-trail-* so Blocks cannot reconfigure customer trails (BLO-4870)
  # Services: CloudTrail
  statement {
    sid    = "CloudTrailBlocksTrailManagement"
    effect = "Allow"
    actions = [
      "cloudtrail:CreateTrail",
      "cloudtrail:StartLogging",
      "cloudtrail:UpdateTrail",
      "cloudtrail:PutEventSelectors",
    ]
    resources = [
      "arn:${local.partition}:cloudtrail:*:*:trail/blocks-org-trail-*",
    ]
  }

  # CloudTrail - Create service-linked role (AWSServiceRoleForCloudTrail) required when creating an organization trail
  # Services: IAM, CloudTrail
  statement {
    sid    = "CloudTrailServiceLinkedRole"
    effect = "Allow"
    actions = [
      "iam:CreateServiceLinkedRole",
    ]
    resources = [
      "arn:aws:iam::*:role/aws-service-role/cloudtrail.amazonaws.com/AWSServiceRoleForCloudTrail",
    ]
    condition {
      test     = "StringLike"
      variable = "iam:AWSServiceName"
      values   = ["cloudtrail.amazonaws.com"]
    }
  }

}

resource "aws_iam_policy" "blocks_cost_optimization_write" {
  name        = "BlocksCostOptimizationWritePolicy-${var.customer_resource_id}"
  description = "Used by Blocks.cloud. Must remain in place for Blocks to function correctly. Email support@blocks.cloud for assistance. Grants execution permissions for cost optimization actions including purchasing Savings Plans, RIs, and managing accounts."
  policy      = data.aws_iam_policy_document.blocks_cost_optimization_write.json
  tags        = local.common_tags
}

############################
# BlocksCustomReadPolicy
############################

# IAM Policy: Custom Read Permissions
# Custom read permissions for Blocks cost optimization not covered by AWS managed policies
# Note: Most read permissions come from AWS managed policies (ReadOnlyAccess, etc.)
data "aws_iam_policy_document" "blocks_custom_read" {
  # Invoicing & Tax - Combined read access for BlocksCustomReadPolicy
  # Services: AWS Invoicing, AWS Tax Settings
  statement {
    sid    = "InvoicingTaxRead"
    effect = "Allow"
    actions = [
      "invoicing:BatchGetInvoiceProfile",
      "tax:GetTaxRegistration",
      "taxsettings:Get*",
      "taxsettings:List*",
    ]
    resources = [
      "*",
    ]
  }

  # Commitment purchases - Read access for RI and Savings Plans analysis
  # Services: Cost Explorer, Redshift, CloudFront, SageMaker
  statement {
    sid    = "CommitmentReads"
    effect = "Allow"
    actions = [
      "redshift:GetReservedNodeExchangeConfigurationOptions",
      "sagemaker:SearchTrainingPlanOfferings",
    ]
    resources = [
      "*",
    ]
  }

  # Savings Plans - Trigger and retrieve purchase recommendations
  # Services: Cost Explorer
  statement {
    sid    = "SavingsPlansRecommendationGeneration"
    effect = "Allow"
    actions = [
      "ce:StartSavingsPlansPurchaseRecommendationGeneration",
    ]
    resources = [
      "*",
    ]
  }

  # BCM Data Exports - Read access for CUR 2.0 export configurations
  # Services: BCM Data Exports
  statement {
    sid    = "DataExportsRead"
    effect = "Allow"
    actions = [
      "bcm-data-exports:GetExport",
      "bcm-data-exports:GetExecution",
      "bcm-data-exports:GetTable",
      "bcm-data-exports:ListExports",
      "bcm-data-exports:ListExecutions",
      "bcm-data-exports:ListTables",
      "bcm-data-exports:ListTagsForResource",
    ]
    resources = [
      "*",
    ]
  }

  # Trusted Advisor - Full access for cost optimization, security, and performance recommendations (available to all accounts)
  # Services: Trusted Advisor
  statement {
    sid    = "TrustedAdvisorFullRead"
    effect = "Allow"
    actions = [
      "trustedadvisor:*",
    ]
    resources = [
      "*",
    ]
  }

  # Trusted Advisor - Legacy API read access (requires Business/Enterprise support plan, fails gracefully on Basic/Developer plans)
  # Services: Support
  statement {
    sid    = "TrustedAdvisorLegacyRead"
    effect = "Allow"
    actions = [
      "support:DescribeTrustedAdvisorChecks",
      "support:DescribeTrustedAdvisorCheckResult",
      "support:DescribeTrustedAdvisorCheckSummaries",
    ]
    resources = [
      "*",
    ]
  }

  # Compute Optimizer - Full access for rightsizing and resource optimization recommendations
  # Services: Compute Optimizer
  statement {
    sid    = "ComputeOptimizerFullAccess"
    effect = "Allow"
    actions = [
      "compute-optimizer:*",
    ]
    resources = [
      "*",
    ]
  }

  # Cost Optimization Hub - Full access for centralized cost optimization recommendations across accounts
  # Services: Cost Optimization Hub
  statement {
    sid    = "CostOptimizationHubFullAccess"
    effect = "Allow"
    actions = [
      "cost-optimization-hub:*",
    ]
    resources = [
      "*",
    ]
  }

  # ACO Automation - Update enrollment configuration for Compute Optimizer
  # Services: ACO Automation
  statement {
    sid    = "AcoAutomationUpdateEnrollmentConfiguration"
    effect = "Allow"
    actions = [
      "aco-automation:UpdateEnrollmentConfiguration",
    ]
    resources = [
      "*",
    ]
  }

}

resource "aws_iam_policy" "blocks_custom_read" {
  name        = "BlocksCustomReadPolicy-${var.customer_resource_id}"
  description = "Custom read permissions for Blocks cost optimization not covered by AWS managed policies"
  policy      = data.aws_iam_policy_document.blocks_custom_read.json
  tags        = local.common_tags
}

############################
# BlocksDataProtectionPolicy
############################

# ============================================================================
# IAM Managed Policy: Data Protection Policy (Step 2 - Cost Optimization)
# Explicit Deny Policy - Explicit IAM Deny Controls for Data Protection
# ============================================================================
# IAM evaluation: Explicit Deny > Allow > Implicit Deny (denies always win)
# Coverage: secrets, communications, documents, databases, search, storage,
# analytics, logs, identity, code, ML, instance access, and additional
# sensitive operations.
# Note: Step 2 allows CUR bucket access (blocks-cur-data-*/cur2/*).
# ============================================================================
data "aws_iam_policy_document" "blocks_data_protection" {
  # TIER 1: Secrets & Credentials
  statement {
    sid    = "DenySecretsAndCredentials"
    effect = "Deny"
    actions = [
      "secretsmanager:GetSecretValue",
      "secretsmanager:BatchGetSecretValue",
      "secretsmanager:ListSecretVersionIds",
      "secretsmanager:GetResourcePolicy",
      "secretsmanager:DescribeSecret",
      "ssm:GetParameter",
      "ssm:GetParameters",
      "ssm:GetParameterHistory",
      "ssm:GetParametersByPath",
      "acm-pca:GetCertificate",
      "acm-pca:GetCertificateAuthorityCertificate",
      "kms:Decrypt",
      "kms:Encrypt",
      "kms:GenerateDataKey",
      "kms:ReEncrypt*",
      "glue:GetConnection",
      "glue:GetConnections",
    ]
    resources = [
      "*",
    ]
  }

  # TIER 2: Communications (Emails, Messages, SMS)
  statement {
    sid    = "DenyCommunicationsData"
    effect = "Deny"
    actions = [
      "workmail:*",
      "ses:List*",
      "ses:Get*",
      "ses:Describe*",
      "mobiletargeting:Get*",
      "mobiletargeting:List*",
      "sms-voice:*",
      "chime:GetMessage*",
      "chime:GetConversation*",
      "chime:ListMessages",
      "connect:GetContactAttributes",
      "connect:DescribeContact",
      "connect:SearchContacts",
      "connect:ListContactReferences",
      "connect:ListContactEvaluations",
      "connect:DescribeContactEvaluation",
      "connect:ListRealtimeContactAnalysisSegments",
      "connect:ListRealtimeContactAnalysisSegmentsV2",
      "connect:GetFederationToken",
      "sns:GetSMSAttributes",
      "sns:ListPlatformApplications",
      "sns:GetPlatformApplicationAttributes",
      "sns:ListEndpointsByPlatformApplication",
      "sns:GetEndpointAttributes",
      "sns:ListPhoneNumbersOptedOut",
      "sns:ListOriginationNumbers",
      "sns:ListSMSSandboxPhoneNumbers",
      "sns:GetSMSSandboxAccountStatus",
      "sns:CheckIfPhoneNumberIsOptedOut",
      "sns:ListSubscriptions",
      "sns:ListSubscriptionsByTopic",
      "sns:GetSubscriptionAttributes",
    ]
    resources = [
      "*",
    ]
  }

  # TIER 3: Documents & Collaboration
  statement {
    sid    = "DenyDocumentsAccess"
    effect = "Deny"
    actions = [
      "workdocs:GetDocument",
      "workdocs:GetDocumentVersion",
      "workspaces:DescribeWorkspacesConnectionStatus",
      "workspaces:DescribeWorkspaceSnapshots",
    ]
    resources = [
      "*",
    ]
  }

  # TIER 4: Database Content. dynamodb:PartiQLSelect is the PartiQL path to the same items as GetItem/Query/Scan and is granted by AWS-managed ReadOnlyAccess.
  statement {
    sid    = "DenyDatabaseContentAccess"
    effect = "Deny"
    actions = [
      "dynamodb:GetItem",
      "dynamodb:BatchGetItem",
      "dynamodb:Query",
      "dynamodb:Scan",
      "dynamodb:GetRecords",
      "dynamodb:GetShardIterator",
      "rds:DownloadDBLogFilePortion",
      "rds:DownloadCompleteDBLogFile",
      "rds-data:*",
      "redshift-data:*",
      "dynamodb:PartiQLSelect",
    ]
    resources = [
      "*",
    ]
  }

  # TIER 4: Search data plane - HTTP reads against OpenSearch/Elasticsearch domains return index documents. Not granted by any Blocks statement; inherited from AWS-managed ReadOnlyAccess, so an explicit Deny is the only way to close it. Cost analysis needs the control plane only (see statements/read/opensearch.json).
  # Services: Amazon OpenSearch Service, Amazon OpenSearch Serverless
  statement {
    sid    = "DenyOpenSearchDataPlane"
    effect = "Deny"
    actions = [
      "es:ESHttpGet",
      "es:ESHttpHead",
      "es:ESHttpPost",
      "aoss:APIAccessAll",
    ]
    resources = [
      "*",
    ]
  }

  # TIER 4: Enterprise search data plane. kendra:Query is granted by AWS-managed ReadOnlyAccess and returns DocumentExcerpt text out of the customer's index - the same class of exposure as the OpenSearch data plane above. GetQuerySuggestions returns query strings derived from real end-user searches. kendra:Retrieve is not in ReadOnlyAccess today and is denied as forward cover. Cost analysis reads DescribeIndex/ListIndices/ListDataSources metadata (edition, capacity units, storage) instead; of these, job-function/ViewOnlyAccess (the Step 1 CloudFormation base policy) grants only ListDataSources.
  # Services: Amazon Kendra
  statement {
    sid    = "DenyEnterpriseSearchDataPlane"
    effect = "Deny"
    actions = [
      "kendra:Query",
      "kendra:Retrieve",
      "kendra:GetQuerySuggestions",
    ]
    resources = [
      "*",
    ]
  }

  # TIER 5: Storage Content - S3 with CUR exception
  statement {
    sid    = "DenyS3DataAccessExceptCURBucket"
    effect = "Deny"
    actions = [
      "s3:GetObject",
      "s3:GetObjectVersion",
      "s3:GetObjectTorrent",
    ]
    resources = [
      "*",
    ]
    condition {
      test     = "ArnNotLike"
      variable = "aws:ResourceArn"
      values   = ["arn:aws:s3:::blocks-cur-data-*/cur2/*"]
    }
  }

  # TIER 5: File systems and backups. GetRecoveryPointRestoreMetadata is denied because it returns the metadata required to restore a recovery point, which can reveal the contents and layout of protected data; cost analysis reads backup plan and vault configuration instead.
  statement {
    sid    = "DenyFileSystemAndBackupAccess"
    effect = "Deny"
    actions = [
      "backup:GetRecoveryPointRestoreMetadata",
    ]
    resources = [
      "*",
    ]
  }

  # TIER 5: EBS direct APIs read the raw block contents of snapshots - i.e. the volume data itself, including anything on the root filesystem. Snapshot cost analysis reads ec2:DescribeSnapshots metadata (size, age, source volume) and never the blocks. ListSnapshotBlocks/ListChangedBlocks are denied alongside GetSnapshotBlock because they enumerate the block indices and tokens that GetSnapshotBlock consumes.
  # Services: EBS direct APIs
  statement {
    sid    = "DenyEBSDirectSnapshotDataAccess"
    effect = "Deny"
    actions = [
      "ebs:GetSnapshotBlock",
      "ebs:ListSnapshotBlocks",
      "ebs:ListChangedBlocks",
    ]
    resources = [
      "*",
    ]
  }

  # TIER 6: Analytics Query Results
  statement {
    sid    = "DenyAnalyticsQueryResults"
    effect = "Deny"
    actions = [
      "athena:GetQueryResults",
      "athena:GetQueryResultsStream",
      "glue:GetTable",
      "glue:GetPartition",
      "glue:GetPartitions",
    ]
    resources = [
      "*",
    ]
  }

  # TIER 7: Logs - deny direct log reads and all Logs Insights queries. StartQuery and GetQueryResults are denied on every log group: GetQueryResults takes only a query ID and cannot be scoped to a log group, so it would return the results of any query, including ones the customer's own staff run. Nothing Blocks runs uses Logs Insights in a customer account (the Container Insights exception from BLO-1021 is gone).
  statement {
    sid    = "DenyLogEventsAccess"
    effect = "Deny"
    actions = [
      "logs:GetLogEvents",
      "logs:FilterLogEvents",
      "logs:GetLogRecord",
      "logs:StartLiveTail",
      "logs:StartQuery",
      "logs:GetQueryResults",
      "logs:DescribeQueries",
    ]
    resources = [
      "*",
    ]
  }

  # TIER 8: User Directories & Identity - user pools, directories, IAM Identity Center users and groups, and the ListUsers calls of QuickSight, Connect, Chime, Amazon MQ and Transfer Family, which return staff names, emails and group membership
  statement {
    sid    = "DenyUserDirectoryAccess"
    effect = "Deny"
    actions = [
      "cognito-identity:*",
      "cognito-idp:*",
      "cognito-sync:*",
      "ds:DescribeUsers",
      "iam:GetSSHPublicKey",
      "iam:GetServiceSpecificCredential",
      "iam:GetLoginProfile",
      "identitystore:*",
      "identitystore-auth:*",
      "sso-directory:*",
      "quicksight:ListUsers",
      "connect:ListUsers",
      "chime:ListUsers",
      "mq:ListUsers",
      "transfer:ListUsers",
    ]
    resources = [
      "*",
    ]
  }

  # TIER 9: Code & Artifacts - blocks retrieval of source code, container image layers, package assets, Lambda function definitions and Lambda layers (GetLayerVersion* covers GetLayerVersion, GetLayerVersionByArn and GetLayerVersionPolicy; the first two return a download link for the layer code). cloudformation:GetTemplate returns the full template body, infrastructure code that can carry hardcoded secrets; stack metadata (DescribeStacks/ListStackResources) stays readable. The Lambda actions cover both direct reads and listing, since ListFunctions and ListVersionsByFunction also return FunctionConfiguration with Environment.Variables. ecs:DescribeTaskDefinition is not denied by this policy: the ECS Fargate rightsizing detector reads the task-level cpu/memory from it. The Step 1 CloudFormation templates deny it, together with ecs:DescribeTasks, in the read role's inline BlocksStep1Guardrails policy, and skip ECS Fargate rightsizing until Step 2.
  statement {
    sid    = "DenyCodeAccess"
    effect = "Deny"
    actions = [
      "codecommit:GetFile",
      "codecommit:GetFolder",
      "codecommit:GetBlob",
      "codecommit:GitPull",
      "codeartifact:GetPackageVersionAsset",
      "codeartifact:ReadFromRepository",
      "ecr:BatchGetImage",
      "ecr:GetDownloadUrlForLayer",
      "lambda:GetFunction",
      "lambda:GetFunctionConfiguration",
      "lambda:ListFunctions",
      "lambda:ListVersionsByFunction",
      "lambda:GetLayerVersion*",
      "lambda:ListLayerVersions",
      "cloudformation:GetTemplate",
    ]
    resources = [
      "*",
    ]
  }

  # TIER 10: Machine Learning Data
  statement {
    sid    = "DenyMachineLearningData"
    effect = "Deny"
    actions = [
      "sagemaker:DescribeModelPackage",
      "sagemaker:DescribeTrainingJob",
      "rekognition:DetectFaces",
      "rekognition:SearchFaces*",
      "comprehend:DetectPiiEntities",
    ]
    resources = [
      "*",
    ]
  }

  # TIER 10: Generative AI content. Not granted by any Blocks statement; inherited from the role's AWS-managed base policy, so an explicit Deny is the only way to close it. That base policy is ReadOnlyAccess, except in the Step 1 CloudFormation templates, which attach job-function/ViewOnlyAccess; ViewOnlyAccess also grants the bedrock:GetAgent* and bedrock:GetFlow* reads denied here. GetPrompt returns the stored prompt template text (customer IP, frequently with embedded few-shot examples containing real data) and is matched exactly, so the cost-relevant GetPromptRouter stays readable. GetAgent* covers GetAgent/GetAgentVersion, which return the agent instruction plus promptOverrideConfiguration.basePromptTemplate - effectively the system prompt, which commonly carries internal business rules - as well as GetAgentActionGroup (tool/API schemas) and GetAgentCollaborator (collaborationInstruction). GetFlow* covers flow definitions, whose prompt nodes embed inline prompt text. The agentcore memory and event reads return stored end-user conversation content verbatim. bedrock:Retrieve* (Retrieve, RetrieveAndGenerate) returns document chunks out of the customer knowledge base; it is not in ReadOnlyAccess today and is denied as forward cover. Prefix wildcards are deliberate: they also close equivalents AWS adds later. Cost analysis reads model, throughput and job metadata instead - GetFoundationModel, Get/ListProvisionedModelThroughputs, ListAgents/ListPrompts/ListKnowledgeBases and GetModelInvocationJob (verified: returns only S3 pointers, never request content) all stay allowed.
  # Services: Amazon Bedrock, Amazon Bedrock AgentCore
  statement {
    sid    = "DenyGenAIContentAccess"
    effect = "Deny"
    actions = [
      "bedrock:GetPrompt",
      "bedrock:GetAgent*",
      "bedrock:GetFlow*",
      "bedrock:Retrieve*",
      "bedrock-agentcore:*MemoryRecord*",
      "bedrock-agentcore:*Event*",
    ]
    resources = [
      "*",
    ]
  }

  # TIER 10: Speech and conversational content. AWS-managed ReadOnlyAccess grants transcribe:Get*/List* and lex:Get* (job-function/ViewOnlyAccess, the Step 1 CloudFormation base policy, grants no Transcribe action, but does grant several lex:Get* reads, GetUtterancesView and GetBotChannelAssociations among them), and those Get families are content reads end to end, so they are denied as families rather than enumerated. Several of them hand out content via a URL the S3 object deny cannot reach: GetTranscriptionJob/GetMedicalTranscriptionJob/GetCallAnalyticsJob/GetMedicalScribeJob return Transcript.TranscriptFileUri (also RedactedTranscriptFileUri, ClinicalDocumentUri), which per the API model is a temporary pre-signed URI into a service-managed bucket whenever the job ran without OutputBucketName - fetched over plain HTTPS with no IAM evaluation at all. The same applies to DownloadUri on GetVocabulary/GetMedicalVocabulary/GetVocabularyFilter, to lex GetExport.url and to lex v2 DescribeExport.downloadUrl. lex GetUtterancesView.utterances and GetSession (messages, sessionAttributes, dialogAction) return end-user conversation text verbatim, GetBotChannelAssociation(s).botConfiguration carries channel integration credentials, and the lex v2 analytics reads (ListAggregatedUtterances, ListUtteranceAnalyticsData, ListSessionAnalyticsData) return utterance and session content - those three are not in ReadOnlyAccess today and are denied as forward cover. Cost analysis reads inventory instead: ListTranscriptionJobs, ListVocabularies, lex ListBots/ListBotVersions/DescribeBot are not denied. ReadOnlyAccess grants them; ViewOnlyAccess does not, so the Step 1 CloudFormation role cannot call them.
  # Services: Amazon Transcribe, Amazon Lex, Amazon Lex V2
  statement {
    sid    = "DenySpeechAndConversationContent"
    effect = "Deny"
    actions = [
      "transcribe:Get*",
      "lex:Get*",
      "lex:DescribeExport",
      "lex:ListAggregatedUtterances",
      "lex:List*AnalyticsData",
    ]
    resources = [
      "*",
    ]
  }

  # TIER 11: Instance Access. DescribeInstanceAttribute (Attribute=userData), GetLaunchTemplateData, DescribeLaunchTemplateVersions (LaunchTemplateData.UserData) and autoscaling DescribeLaunchConfigurations (UserData) all return user-data, a common location for bootstrap secrets/credentials; cost/rightsizing reads instance configuration via DescribeInstances instead. Console output, console screenshots and password data expose live instance state and Windows administrator credentials, none of which cost analysis needs. SSM Run Command invocations (GetCommandInvocation; ListCommand* covers ListCommands and ListCommandInvocations) return command text and output from instances.
  statement {
    sid    = "DenyInstanceAccess"
    effect = "Deny"
    actions = [
      "ec2:DescribeInstanceAttribute",
      "ec2:GetConsoleOutput",
      "ec2:GetConsoleScreenshot",
      "ec2:GetPasswordData",
      "ec2:GetLaunchTemplateData",
      "ec2:DescribeLaunchTemplateVersions",
      "autoscaling:DescribeLaunchConfigurations",
      "ssm:GetCommandInvocation",
      "ssm:ListCommand*",
    ]
    resources = [
      "*",
    ]
  }

  statement {
    sid    = "DenyLightsailContentAccess"
    effect = "Deny"
    actions = [
      "lightsail:GetContainerServices",
      "lightsail:GetContainerServiceDeployments",
      "lightsail:GetRelationalDatabaseLogEvents",
      "lightsail:GetRelationalDatabaseLogStreams",
    ]
    resources = [
      "*",
    ]
  }

  # Additional sensitive operations: message and execution payloads, support case text and attachments, and request-level telemetry (X-Ray traces and trace summaries, WAF sampled requests, Performance Insights full SQL text). pi:DescribeDimensionKeys stays allowed: Blocks groups database load by wait event and application with it and never keeps SQL text, user or host.
  statement {
    sid    = "DenyOtherSensitiveOperations"
    effect = "Deny"
    actions = [
      "sqs:ReceiveMessage",
      "kinesis:GetRecords",
      "apigateway:GET",
      "states:GetExecutionHistory",
      "states:DescribeExecution",
      "support:DescribeCases",
      "support:DescribeCommunications",
      "support:DescribeAttachment",
      "xray:BatchGetTraces",
      "xray:GetTrace*",
      "wafv2:GetSampledRequests",
      "waf-regional:GetSampledRequests",
      "waf:GetSampledRequests",
      "pi:GetDimensionKeyDetails",
    ]
    resources = [
      "*",
    ]
  }

}

resource "aws_iam_policy" "blocks_data_protection" {
  name        = "BlocksDataProtectionPolicy-${var.customer_resource_id}"
  description = "Comprehensive 11-tier data protection policy with 100+ explicit denies across secrets, communications, documents, databases, search data plane, storage, analytics, logs, identity, code, ML/GenAI, and instance access. Provides explicit IAM deny controls ensuring Blocks cannot access customer sensitive data."
  policy      = data.aws_iam_policy_document.blocks_data_protection.json
  tags        = local.common_tags
}

# ==== END GENERATED IAM POLICIES ====

############################
# IAM Roles
############################

############################
# BlocksExecutionRole
############################

resource "aws_iam_role" "blocks_execution_role" {
  name                 = "BlocksExecutionRole-${var.customer_resource_id}"
  description          = "Used by Blocks.cloud to execute cost optimization actions. Must remain in place for Blocks to function correctly. Email support@blocks.cloud for assistance."
  max_session_duration = 3600
  assume_role_policy   = data.aws_iam_policy_document.blocks_cross_account_trust.json

  tags = merge(local.common_tags, {
    Purpose = "CostOptimization"
  })
}

# Write permissions for cost optimization actions
resource "aws_iam_role_policy_attachment" "blocks_execution_write" {
  role       = aws_iam_role.blocks_execution_role.name
  policy_arn = aws_iam_policy.blocks_cost_optimization_write.arn
}

# Read permissions - using AWS managed policies for broad coverage
resource "aws_iam_role_policy_attachment" "blocks_execution_data_protection" {
  role       = aws_iam_role.blocks_execution_role.name
  policy_arn = aws_iam_policy.blocks_data_protection.arn
}

resource "aws_iam_role_policy_attachment" "blocks_execution_managed" {
  for_each = toset([
    "arn:${local.partition}:iam::aws:policy/ReadOnlyAccess",
    "arn:${local.partition}:iam::aws:policy/AWSSavingsPlansFullAccess",
    "arn:${local.partition}:iam::aws:policy/AWSBillingReadOnlyAccess",
    # Additional AWS managed policies not covered by ReadOnlyAccess
    "arn:${local.partition}:iam::aws:policy/AWSOrganizationsReadOnlyAccess",
    "arn:${local.partition}:iam::aws:policy/SecurityAudit"
  ])
  role       = aws_iam_role.blocks_execution_role.name
  policy_arn = each.value
}

resource "aws_iam_role_policy_attachment" "blocks_execution_custom" {
  role       = aws_iam_role.blocks_execution_role.name
  policy_arn = aws_iam_policy.blocks_custom_read.arn
}

############################
# BlocksReadRole
############################

resource "aws_iam_role" "blocks_read_role" {
  name                 = "BlocksReadRole-${var.customer_resource_id}"
  description          = "Read-only role for Blocks.cloud cost analysis and monitoring. Must remain in place for Blocks to function correctly. Email support@blocks.cloud for assistance."
  max_session_duration = 3600
  assume_role_policy   = data.aws_iam_policy_document.blocks_cross_account_trust.json

  tags = merge(local.common_tags, {
    Purpose  = "CostOptimization"
    RoleType = "ReadOnly"
  })
}

# Read permissions - using AWS managed policies for broad coverage
resource "aws_iam_role_policy_attachment" "blocks_read_data_protection" {
  role       = aws_iam_role.blocks_read_role.name
  policy_arn = aws_iam_policy.blocks_data_protection.arn
}

resource "aws_iam_role_policy_attachment" "blocks_read_managed" {
  for_each = toset([
    "arn:${local.partition}:iam::aws:policy/ReadOnlyAccess",
    "arn:${local.partition}:iam::aws:policy/AWSBillingReadOnlyAccess",
    # Additional AWS managed policies not covered by ReadOnlyAccess
    "arn:${local.partition}:iam::aws:policy/AWSSavingsPlansReadOnlyAccess",
    "arn:${local.partition}:iam::aws:policy/AWSOrganizationsReadOnlyAccess",
    "arn:${local.partition}:iam::aws:policy/SecurityAudit"
  ])
  role       = aws_iam_role.blocks_read_role.name
  policy_arn = each.value
}

resource "aws_iam_role_policy_attachment" "blocks_read_custom" {
  role       = aws_iam_role.blocks_read_role.name
  policy_arn = aws_iam_policy.blocks_custom_read.arn
}

############################
# MajorTomReadRole
############################

resource "aws_iam_role" "majortom_read_role" {
  name                 = "MajorTomReadRole-${var.customer_resource_id}"
  description          = "Read-only AI role for Blocks.cloud cost analysis and monitoring. Must remain in place for MajorTom to function correctly."
  max_session_duration = 3600
  assume_role_policy   = data.aws_iam_policy_document.blocks_cross_account_trust.json

  tags = merge(local.common_tags, {
    Purpose  = "CostOptimization"
    RoleType = "AI-ReadOnly"
  })
}

resource "aws_iam_role_policy_attachment" "majortom_read_data_protection" {
  role       = aws_iam_role.majortom_read_role.name
  policy_arn = aws_iam_policy.blocks_data_protection.arn
}

resource "aws_iam_role_policy_attachment" "majortom_read_managed" {
  for_each = toset([
    "arn:${local.partition}:iam::aws:policy/ReadOnlyAccess",
    "arn:${local.partition}:iam::aws:policy/AWSBillingReadOnlyAccess",
    # Additional AWS managed policies not covered by ReadOnlyAccess
    "arn:${local.partition}:iam::aws:policy/AWSSavingsPlansReadOnlyAccess",
    "arn:${local.partition}:iam::aws:policy/AWSOrganizationsReadOnlyAccess",
    "arn:${local.partition}:iam::aws:policy/SecurityAudit"
  ])
  role       = aws_iam_role.majortom_read_role.name
  policy_arn = each.value
}

resource "aws_iam_role_policy_attachment" "majortom_read_blocks_custom" {
  role       = aws_iam_role.majortom_read_role.name
  policy_arn = aws_iam_policy.blocks_custom_read.arn
}

############################
# BlocksOptimizationNotifierRole
############################

data "aws_iam_policy_document" "blocks_notifier_assume" {
  # Allow EventBridge to assume this role for event-based notifications
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }

  # Allow the current account to assume this role (for Terraform local-exec notifications)
  statement {
    effect = "Allow"
    principals {
      type        = "AWS"
      identifiers = ["arn:${local.partition}:iam::${local.account_id}:root"]
    }
    actions = ["sts:AssumeRole"]
  }
}

data "aws_iam_policy_document" "blocks_notifier_permissions" {
  statement {
    sid    = "SendToBlocksSQS"
    effect = "Allow"
    actions = [
      "sqs:SendMessage"
    ]
    resources = [local.blocks_sqs_arn]
  }
}

resource "aws_iam_role" "blocks_optimization_notifier_role" {
  name               = "BlocksOptimizationNotifierRole-${var.customer_resource_id}"
  description        = "Used by Blocks.cloud to notify about deployment events. Must remain in place for Blocks to function correctly. Email support@blocks.cloud for assistance."
  assume_role_policy = data.aws_iam_policy_document.blocks_notifier_assume.json

  tags = merge(local.common_tags, {
    Purpose = "EventNotification"
  })
}

resource "aws_iam_role_policy" "blocks_notifier_permissions" {
  name   = "SendToBlocksSQS"
  role   = aws_iam_role.blocks_optimization_notifier_role.id
  policy = data.aws_iam_policy_document.blocks_notifier_permissions.json
}

############################
# BlocksEventBridgeCrossAccountRole
############################

data "aws_iam_policy_document" "blocks_event_forwarding_assume" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

data "aws_iam_policy_document" "blocks_event_forwarding_permissions" {
  statement {
    sid    = "PutEventsToBlocksBus"
    effect = "Allow"
    actions = [
      "events:PutEvents"
    ]
    resources = [local.blocks_event_bus_arn]
  }
}

resource "aws_iam_role" "blocks_event_bridge_cross_account_role" {
  name               = "BlocksEventBridgeCrossAccountRole-${var.customer_resource_id}"
  description        = "Used by Blocks.cloud to forward CloudTrail events to Blocks for change detection. Must remain in place for Blocks to function correctly. Email support@blocks.cloud for assistance."
  assume_role_policy = data.aws_iam_policy_document.blocks_event_forwarding_assume.json

  tags = merge(local.common_tags, {
    Purpose = "EventForwarding"
  })
}

resource "aws_iam_role_policy" "blocks_event_forwarding_permissions" {
  name   = "PutEventsToBlocksBus"
  role   = aws_iam_role.blocks_event_bridge_cross_account_role.id
  policy = data.aws_iam_policy_document.blocks_event_forwarding_permissions.json
}
