# Illustrative identifiers: in the real accounts these come from the network stack's outputs.
environment        = "staging"
app_version        = "v1.0.0"
cluster_arn        = "arn:aws:ecs:eu-west-1:111111111111:cluster/ledgerly-staging"
private_subnet_ids = ["subnet-0a1staging0000001", "subnet-0b2staging0000002"]
security_group_ids = ["sg-0staging000000001"]
target_group_arn   = "arn:aws:elasticloadbalancing:eu-west-1:111111111111:targetgroup/ledgerly-api-stg/0123456789abcdef"
execution_role_arn = "arn:aws:iam::111111111111:role/ledgerly-api-execution"
task_role_arn      = "arn:aws:iam::111111111111:role/ledgerly-api-task"
kms_key_arn        = "arn:aws:kms:eu-west-1:111111111111:key/00000000-0000-4000-8000-000000000001"
