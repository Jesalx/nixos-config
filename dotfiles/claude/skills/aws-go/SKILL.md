---
name: aws-go
description: Best practices for Go code that calls AWS. Use when writing or changing Go code that uses the AWS SDK, or that connects to RDS (Postgres, MySQL) or ElastiCache (Valkey).
paths:
  - "**/*.go"
---

Follow the repo's existing clients and wrappers first. If they differ from this
guidance, say so, but do not migrate them unless asked. Work from this file and what
you know. Look up only the details you are unsure of, in the AWS docs.

## SDK and credentials

- Use `aws-sdk-go-v2`. Version 1 no longer receives updates.
- Call `config.LoadDefaultConfig` once at startup, create each service client once
  and share it. Clients are safe for concurrent use.
- Let the default credential chain find the pod's role. Do not call `AssumeRole` for a
  role that Pod Identity already provides, including one in another account.
- Set deadlines with `context`. The SDK already makes up to three attempts per call,
  so do not wrap calls in another retry loop. Tune the client's retryer instead.
- Match errors with `errors.AsType` against the service's `types` package, or
  `smithy.APIError` for codes without a type.

## RDS and Aurora

- With IAM authentication, build a token with `feature/rds/auth` for each new
  connection, in the pool's connect hook. A token built once at startup works until
  it expires after 15 minutes, then every new connection fails.
- Sign for the real `host:port` of the endpoint, not a CNAME or a local tunnel.
- Require TLS and verify the server against the RDS CA bundle.

## ElastiCache

- With IAM authentication, connect over TLS and supply the token through the
  client's credentials callback, so each new connection gets a fresh one. Tokens
  expire after 15 minutes.
- The server closes a connection 12 hours after it authenticates. Set the client's
  maximum connection lifetime below that.
- The SDK has no token helper, so build the token with its SigV4 signer. A wrong
  detail shows up only as a failed login.

## S3

- Stream object bodies instead of reading them into memory, and always close a
  `GetObject` body.
- For large objects, use `feature/s3/transfermanager`. It replaces the deprecated
  `feature/s3/manager`.

## DynamoDB

- Build expressions with `feature/dynamodb/expression` and convert items with
  `feature/dynamodb/attributevalue`.
- Guard read-modify-write updates and creates with a condition expression, and
  handle `ConditionalCheckFailedException` as an expected result.
- Batch calls can succeed partially. Retry `UnprocessedItems` or `UnprocessedKeys`
  with backoff until none remain.
- Prefer `Query` to `Scan`. A filter expression does not reduce the capacity read.
