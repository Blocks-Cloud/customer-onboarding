# ==== BEGIN GENERATED IAM POLICIES ====
# Source: iam-policies/policies/
# DO NOT EDIT MANUALLY

############################
# BlocksEstimationsCustomReadPolicy
############################

# IAM Policy: Custom Read Permissions for Cost Estimations
# Custom read permissions the Blocks cost estimate needs on top of the AWS managed policies
# Note: Most read permissions come from AWS managed policies attached to the role. The statements below add reads that job-function/ViewOnlyAccess (the Step 1 CloudFormation base policy) does not grant; only the cost-optimization-hub wildcards overlap with it, in part.
data "aws_iam_policy_document" "blocks_estimations_custom_read" {
  # IAM - Blocks checks after deployment that this role has the permissions it needs and that no SCP or permissions boundary blocks them. Limited to the Blocks read role itself, so it cannot simulate any other user or role
  # Services: IAM
  statement {
    sid    = "IamPolicySimulationOwnRole"
    effect = "Allow"
    actions = [
      "iam:SimulatePrincipalPolicy",
    ]
    resources = [
      "arn:aws:iam::*:role/BlocksEstimationsReadRole-*",
    ]
  }

  # Metadata reads the Step 1 cost scanner and savings-gap scan call that job-function/ViewOnlyAccess (the Step 1 CloudFormation base policy) does not include
  # Services: Cost Explorer, Resource Groups Tagging, ElastiCache, OpenSearch Serverless, OpenSearch, MSK, Redshift, Kinesis, S3, CloudTrail, EFS, CloudWatch, Amazon MQ
  statement {
    sid    = "CostScannerMetadataReads"
    effect = "Allow"
    actions = [
      "ce:GetCommitmentPurchaseAnalysis",
      "tag:GetResources",
      "elasticache:ListTagsForResource",
      "aoss:ListCollections",
      "aoss:BatchGetCollection",
      "aoss:ListTagsForResource",
      "es:DescribeReservedInstances",
      "kafka:DescribeCluster",
      "kafka:DescribeClusterV2",
      "kafka:ListClustersV2",
      "redshift:DescribeReservedNodes",
      "kinesis:DescribeStreamSummary",
      "s3:GetBucketVersioning",
      "s3:GetBucketTagging",
      "s3:GetReplicationConfiguration",
      "s3:GetBucketObjectLockConfiguration",
      "cloudtrail:GetTrailStatus",
      "cloudtrail:GetEventSelectors",
      "elasticfilesystem:DescribeLifecycleConfiguration",
      "cloudwatch:DescribeAlarms",
      "mq:ListBrokers",
      "mq:DescribeBroker",
    ]
    resources = [
      "*",
    ]
  }

  # Cost Explorer - Savings Plans purchase analysis and recommendations, plus coverage and utilization of existing Savings Plans
  # Services: Cost Explorer
  statement {
    sid    = "CommitmentAnalysisAndRecommendations"
    effect = "Allow"
    actions = [
      "ce:StartCommitmentPurchaseAnalysis",
      "ce:ListCommitmentPurchaseAnalyses",
      "ce:StartSavingsPlansPurchaseRecommendationGeneration",
      "ce:ListSavingsPlansPurchaseRecommendationGeneration",
      "ce:GetSavingsPlansPurchaseRecommendation",
      "ce:GetSavingsPlansCoverage",
      "ce:GetSavingsPlansUtilization",
      "ce:GetSavingsPlansUtilizationDetails",
    ]
    resources = [
      "*",
    ]
  }

  # S3 - Bucket configuration discovery for cost optimization
  # Services: S3
  statement {
    sid    = "S3BucketDiscovery"
    effect = "Allow"
    actions = [
      "s3:GetBucketLocation",
      "s3:GetLifecycleConfiguration",
      "s3:GetIntelligentTieringConfiguration",
      "s3:GetBucketLogging",
    ]
    resources = [
      "*",
    ]
  }

  # OpenSearch/Elasticsearch - Domain discovery for cost analysis (es: prefix covers all managed domains)
  # Services: Amazon OpenSearch Service
  statement {
    sid    = "OpenSearchDomainDiscovery"
    effect = "Allow"
    actions = [
      "es:DescribeDomain",
      "es:DescribeDomains",
      "es:DescribeDomainConfig",
      "es:ListTags",
    ]
    resources = [
      "*",
    ]
  }

  # Pricing API - Full read access for cost calculations
  # Services: Pricing
  statement {
    sid    = "PricingRead"
    effect = "Allow"
    actions = [
      "pricing:Get*",
      "pricing:DescribeServices",
      "pricing:ListPriceLists",
    ]
    resources = [
      "*",
    ]
  }

  # ELB - Listener rule discovery for load balancer analysis
  # Services: Elastic Load Balancing
  statement {
    sid    = "LoadBalancerRulesDiscovery"
    effect = "Allow"
    actions = [
      "elasticloadbalancing:DescribeRules",
    ]
    resources = [
      "*",
    ]
  }

  # CloudFormation - Stack event and resource discovery for deployment debugging
  # Services: CloudFormation
  statement {
    sid    = "CloudFormationDeploymentDiscovery"
    effect = "Allow"
    actions = [
      "cloudformation:DescribeStackEvents",
      "cloudformation:DescribeStackResources",
    ]
    resources = [
      "*",
    ]
  }

  # Trusted Advisor - Read-only access (Get/List) for cost optimization recommendations
  # Services: Trusted Advisor
  statement {
    sid    = "TrustedAdvisorReadOnly"
    effect = "Allow"
    actions = [
      "trustedadvisor:Get*",
      "trustedadvisor:List*",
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

  # Service Quotas - Read the Organizations account quota (L-E619E033) so Blocks can tell you in advance whether your organization has room for the accounts the Step 2 billing transfer creates. Step 1 creates nothing. GetAWSDefaultServiceQuota is the fallback: GetServiceQuota returns NoSuchResourceException until an applied override exists
  # Services: Service Quotas
  statement {
    sid    = "OrganizationsAccountQuotaRead"
    effect = "Allow"
    actions = [
      "servicequotas:GetServiceQuota",
      "servicequotas:GetAWSDefaultServiceQuota",
    ]
    resources = [
      "*",
    ]
  }

  # Compute Optimizer - Get-only read access for rightsizing and resource optimization recommendations
  # Services: Compute Optimizer
  statement {
    sid    = "ComputeOptimizerGetRead"
    effect = "Allow"
    actions = [
      "compute-optimizer:Get*",
    ]
    resources = [
      "*",
    ]
  }

  # Cost Optimization Hub - Read-only access (Get/List) for centralized cost optimization recommendations
  # Services: Cost Optimization Hub
  statement {
    sid    = "CostOptimizationHubReadOnly"
    effect = "Allow"
    actions = [
      "cost-optimization-hub:Get*",
      "cost-optimization-hub:List*",
    ]
    resources = [
      "*",
    ]
  }

  # Application Auto Scaling - Scalable targets and scaling policy discovery for rightsizing analysis
  # Services: Application Auto Scaling
  statement {
    sid    = "ApplicationAutoScalingDiscovery"
    effect = "Allow"
    actions = [
      "application-autoscaling:DescribeScalableTargets",
      "application-autoscaling:DescribeScalingPolicies",
    ]
    resources = [
      "*",
    ]
  }

  # AWS Backup - Read vault access policies for cost optimization analysis. Backup plan rules (retention, cold-storage transitions) and backup selections are read through the AWS managed base policy (ViewOnlyAccess or ReadOnlyAccess).
  # Services: AWS Backup
  statement {
    sid    = "BackupPlanAndVaultDiscovery"
    effect = "Allow"
    actions = [
      "backup:GetBackupVaultAccessPolicy",
    ]
    resources = [
      "*",
    ]
  }

}

resource "aws_iam_policy" "blocks_estimations_custom_read" {
  name        = "BlocksEstimationsCustomReadPolicy-${var.customer_resource_id}"
  description = "Custom read permissions for Blocks cost estimations not covered by AWS managed policies"
  policy      = data.aws_iam_policy_document.blocks_estimations_custom_read.json
  tags        = local.common_tags
}

############################
# BlocksEstimationsDataProtectionPolicy
############################

# ============================================================================
# IAM Managed Policy: Data Protection Policy (Step 1 - Cost Estimations)
# Explicit Deny Policy - Explicit IAM Deny Controls for Data Protection
# ============================================================================
# IAM evaluation: Explicit Deny > Allow > Implicit Deny (denies always win)
# Coverage: secrets, communications, documents, databases, search, storage,
# analytics, logs, identity, code, deployment config, ML, GenAI, speech,
# instance access, Lightsail, and additional sensitive operations.
# Step 1 only: also denies security findings (DenySecurityFindings), which
# Step 2 keeps readable.
# Note: Step 1 has no S3 CUR exception (CUR access lives in Step 2 only).
# Several comments below name AWS-managed ReadOnlyAccess as the policy that grants the denied
# actions. That is the base policy of the Step 1 Terraform module. The Step 1 CloudFormation
# templates attach job-function/ViewOnlyAccess instead, which grants fewer of them, but not none:
# as of ViewOnlyAccess v49 it grants the bedrock:GetAgent* and bedrock:GetFlow* reads and several
# lex:Get* reads, so those denies are in effect there too. The others those comments name
# (dynamodb:PartiQLSelect, the OpenSearch and Kendra data planes, bedrock:GetPrompt, the AgentCore
# memory and event reads and transcribe:Get*) are not in ViewOnlyAccess; there the denies are cover
# in case AWS adds the actions to it later.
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

  # TIER 5: Storage Content (Complete S3 deny - no CUR exception in Step 1)
  statement {
    sid    = "DenyS3DataAccess"
    effect = "Deny"
    actions = [
      "s3:GetObject",
      "s3:GetObjectVersion",
      "s3:GetObjectTorrent",
    ]
    resources = [
      "*",
    ]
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

  # TIER 9: Deployment configuration - same reason as the Lambda denies in DenyCodeAccess: these calls return environment variables, build specs, layer code links or instance logs, which can carry secrets. Inventory stays readable through ec2:DescribeInstances, autoscaling:Describe*, elasticbeanstalk:DescribeEnvironments and codebuild:ListProjects.
  statement {
    sid    = "DenyDeploymentConfigSecrets"
    effect = "Deny"
    actions = [
      "elasticbeanstalk:DescribeConfigurationSettings",
      "elasticbeanstalk:RequestEnvironmentInfo",
      "elasticbeanstalk:RetrieveEnvironmentInfo",
      "amplify:*",
      "codebuild:BatchGet*",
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

  # Step 1 only: security findings, vulnerability reports, audit evidence and identity-directory contents. Cost estimation never needs them, so Step 1 denies them. Configuration metadata (for example security group rules) and Trusted Advisor checks, which Blocks uses for cost recommendations, stay readable. Step 2 keeps them readable because Blocks actively helps with security there.
  statement {
    sid    = "DenySecurityFindings"
    effect = "Deny"
    actions = [
      "guardduty:*",
      "inspector:*",
      "inspector2:*",
      "securityhub:*",
      "macie2:*",
      "detective:*",
      "access-analyzer:*",
      "auditmanager:*",
      "securityagent:*",
      "shield:*",
      "fms:*",
    ]
    resources = [
      "*",
    ]
  }

}

resource "aws_iam_policy" "blocks_data_protection" {
  name        = "BlocksEstimationsDataProtectionPolicy-${var.customer_resource_id}"
  description = "Comprehensive 11-tier data protection policy with 100+ explicit denies across secrets, communications, documents, databases, search data plane, storage, analytics, logs, identity, code, ML/GenAI, and instance access. Provides explicit IAM deny controls ensuring Blocks cannot access customer sensitive data during cost estimations."
  policy      = data.aws_iam_policy_document.blocks_data_protection.json
  tags        = local.common_tags
}

# ==== END GENERATED IAM POLICIES ====

############################
# IAM Role: Blocks Estimations Read Role
# Cross-account role assumed by Blocks for cost analysis
############################

# Fixed at first apply, so later applies never move the expiry.
resource "time_static" "access_start" {}

locals {
  # The read roles' trust policy stops allowing AssumeRole 90 days after deployment.
  access_expires_at = timeadd(time_static.access_start.rfc3339, "2160h")
}

resource "aws_iam_role" "blocks_estimations_read_role" {
  name                 = "BlocksEstimationsReadRole-${var.customer_resource_id}"
  description          = "Used by Blocks.cloud to analyze cost savings. Access expires 90 days after deployment unless you upgrade to step 2. Email support@blocks.cloud for assistance."
  max_session_duration = 3600
  tags = merge(local.common_tags, {
    Purpose = "CostAnalysis"
  })

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = local.blocks_customer_access_role_arn
        }
        Action = "sts:AssumeRole"
        Condition = {
          StringEquals = {
            "sts:ExternalId" = var.external_id
          }
          DateLessThan = {
            "aws:CurrentTime" = local.access_expires_at
          }
          # Blocks platform egress IPs: AssumeRole is accepted only from these addresses.
          IpAddress = {
            "aws:SourceIp" = ["63.180.91.77/32", "52.58.150.93/32", "63.181.154.255/32"]
          }
        }
      },
      {
        Effect = "Allow"
        Principal = {
          AWS = local.blocks_customer_access_role_arn
        }
        Action = "sts:TagSession"
      }
    ]
  })
}

# Policy attachments for BlocksEstimationsReadRole
resource "aws_iam_role_policy_attachment" "blocks_estimations_read_role_data_protection" {
  role       = aws_iam_role.blocks_estimations_read_role.name
  policy_arn = aws_iam_policy.blocks_data_protection.arn
}

resource "aws_iam_role_policy_attachment" "blocks_estimations_read_role_custom_read" {
  role       = aws_iam_role.blocks_estimations_read_role.name
  policy_arn = aws_iam_policy.blocks_estimations_custom_read.arn
}

resource "aws_iam_role_policy_attachment" "blocks_estimations_read_role_managed" {
  for_each = toset([
    "arn:${local.partition}:iam::aws:policy/ReadOnlyAccess",
    "arn:${local.partition}:iam::aws:policy/AWSBillingReadOnlyAccess",
    "arn:${local.partition}:iam::aws:policy/AWSOrganizationsReadOnlyAccess",
    "arn:${local.partition}:iam::aws:policy/AWSAccountManagementReadOnlyAccess",
    "arn:${local.partition}:iam::aws:policy/AWSSavingsPlansReadOnlyAccess",
  ])
  role       = aws_iam_role.blocks_estimations_read_role.name
  policy_arn = each.value
}

############################
# IAM Role: Blocks Estimations Notifier Role
# Used to send notifications to Blocks SQS queue
############################

resource "aws_iam_role" "blocks_estimations_notifier_role" {
  name        = "BlocksEstimationsNotifierRole-${var.customer_resource_id}"
  description = "Used by Blocks.cloud to send deployment notifications. Must remain in place for Blocks to function correctly."

  # Trusts this account's root: any principal here whose IAM policy allows sts:AssumeRole
  # on this role can assume it, including the Terraform runner that sends the notification
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = "arn:${local.partition}:iam::${local.account_id}:root"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = merge(local.common_tags, {
    Purpose = "Onboarding"
  })
}

resource "aws_iam_role_policy" "blocks_estimations_notifier_policy" {
  name = "BlocksEstimationsNotifierPolicy-${var.customer_resource_id}"
  role = aws_iam_role.blocks_estimations_notifier_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "AllowSendMessageToBlocksQueue"
        Effect   = "Allow"
        Action   = "sqs:SendMessage"
        Resource = "arn:${local.partition}:sqs:us-east-1:${var.blocks_account_id}:Blocks-Onboarding-Queue"
      }
    ]
  })
}

