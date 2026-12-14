# Illustrative identifiers: in the real accounts these come from the network stack's outputs.
environment        = "production"
app_version        = "v1.0.0"
cluster_arn        = "arn:aws:ecs:eu-west-1:222222222222:cluster/ledgerly-production"
private_subnet_ids = ["subnet-0a1prod00000000001", "subnet-0b2prod00000000002", "subnet-0c3prod00000000003"]
security_group_ids = ["sg-0prod0000000000001"]
target_group_arn   = "arn:aws:elasticloadbalancing:eu-west-1:222222222222:targetgroup/ledgerly-api-prd/0123456789abcdef"
execution_role_arn = "arn:aws:iam::222222222222:role/ledgerly-api-execution"
task_role_arn      = "arn:aws:iam::222222222222:role/ledgerly-api-task"
kms_key_arn        = "arn:aws:kms:eu-west-1:222222222222:key/00000000-0000-4000-8000-000000000002"
