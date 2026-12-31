---
name: aws-terraform
description: Best practices for giving EKS workloads access to AWS with Terraform. Use when adding or changing IAM roles or policies, pod identity, cross-account access, or a data store such as RDS, ElastiCache, S3 or DynamoDB.
paths:
  - "**/*.tf"
---

Follow the repo's existing modules and access pattern first. If it differs from
this guidance, say so, but do not migrate it unless asked. Work from this file and
what you know. Look up only the details you are unsure of, in the AWS or provider
docs.

## Pod access

- Use EKS Pod Identity for new workloads. Give each application its own service
  account and IAM role.
- In the role's trust policy, allow `sts:AssumeRole` and `sts:TagSession` to the
  service `pods.eks.amazonaws.com`. Add `StringEquals` conditions on
  `aws:RequestTag/eks-cluster-arn`, `aws:RequestTag/kubernetes-namespace` and
  `aws:RequestTag/kubernetes-service-account`. Without them, any Pod Identity
  association in the account can use the role.
- Connect the role to the service account with `aws_eks_pod_identity_association`.

## Cross-account access

- Set `target_role_arn` on the association to a role in the resource's account, and
  grant data access on that role, not the pod role. Pod Identity chains the roles,
  so the application needs no code for it.
- Allow `sts:AssumeRole` and `sts:TagSession` on both sides: in the pod role's
  policy for the target role's ARN, and in the target role's trust policy for the
  pod role's ARN.
- Restrict the target's trust policy with `aws:PrincipalTag/` conditions on the
  same three tags. They carry over from the pod's session.

## IAM policies

- Write policies with `aws_iam_policy_document`. List only the actions the code
  calls, and do not attach `*FullAccess` policies. Ask when the calls are unclear.
- Never allow `iam:PassRole` on `*`. Name the roles and set `iam:PassedToService`.
- Pair `ForAllValues` in an `Allow` with a `Null` condition on the same key.
  `ForAllValues` alone passes when the key is missing.
- With a customer managed KMS key, also grant the role `kms:Decrypt`, plus
  `kms:GenerateDataKey` for writes. Across accounts, the key policy must allow the
  role too.

## Data stores

Every store:

- Prefer IAM authentication. If an application must use a password, keep it in
  Secrets Manager and grant `secretsmanager:GetSecretValue` on that one secret.
- With IAM authentication to RDS or ElastiCache, point out what the application must
  do: connect over TLS and generate a new token for each new connection. ElastiCache
  also closes a connection 12 hours after it authenticates.
- Put RDS and ElastiCache in private subnets. Allow ingress on the service port
  from the workload's security group, not from a CIDR range.
- Turn on encryption, backups and deletion protection where the resource leaves
  them off by default.

RDS and Aurora:

- Set `manage_master_user_password = true`. Applications do not use the master user.
  AWS does not support this on an instance that is the source of a read replica, with
  Blue/Green deployments, or for Aurora global databases and cross-Region replicas.
  There, set `password_wo` (`master_password_wo` on a cluster) from an `ephemeral`
  secret.
- Set `iam_database_authentication_enabled = true` and grant `rds-db:connect` on
  `arn:aws:rds-db:<region>:<account>:dbuser:<resource-id>/<db-user>`. The ID is
  `resource_id` on an instance and `cluster_resource_id` on a cluster, not the name.
- Point out the step Terraform does not do: create the database user, with
  `GRANT rds_iam` on PostgreSQL or `AWSAuthenticationPlugin` on MySQL.
- Set `storage_encrypted = true` at creation, since changing it replaces the
  database. Set `backup_retention_period`, which defaults to 0 on an instance. A read
  replica's source needs it above 0.
- On a read replica made with `replicate_source_db`, set
  `iam_database_authentication_enabled` again and grant `rds-db:connect` on the
  replica's own `resource_id`. Create database users on the source. Readers in an
  Aurora cluster need neither, because they share the cluster's setting and ID.

ElastiCache:

- Use Valkey: set `engine = "valkey"` on the cache, the user and the user group. A
  Valkey user group needs no `default` user, so do not add one.
- Create an `aws_elasticache_user` with `authentication_mode { type = "iam" }` and
  identical `user_id` and `user_name`. Attach it through a user group.
- Grant `elasticache:Connect` on both the cache ARN and the user ARN.
- Enable encryption in transit, which IAM authentication requires.

S3:

- Grant object actions on `<bucket>/<prefix>/*` and `s3:ListBucket` on the bucket
  with an `s3:prefix` condition.
- Deny requests without TLS in the bucket policy. Enable versioning for data that
  cannot be recreated.

DynamoDB:

- Grant item actions on the table ARN, and on `<table>/index/<name>` for each index
  queried.
- Enable `point_in_time_recovery` and `deletion_protection_enabled`.
