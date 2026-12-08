---
description: Send logs to Amazon S3 Tables using the PutRows API
---

# Amazon S3 Tables

The _Amazon S3 Tables_ output plugin writes records directly into an [Amazon S3 Tables](https://aws.amazon.com/s3/features/tables/) Apache Iceberg table using the `PutRows` API. Fluent Bit sends rows to S3 Tables as newline-delimited JSON (NDJSON), and S3 Tables commits them to the table without a separate ingestion service.

Fluent Bit sends every record as one row. Each key in a record must match a column name in the destination table. Column names are case-sensitive.

See [AWS credentials](../../administration/aws-credentials.md) for details on how AWS credentials are fetched.

## Configuration parameters

This plugin uses the following configuration parameters:

| Key | Description | Default |
| --- | ----------- | ------- |
| `auto_retry_requests` | Immediately retry failed requests to AWS services once. This option doesn't affect the normal Fluent Bit retry mechanism with backoff. Instead, it enables an immediate retry with no delay for networking errors, which can help improve throughput when there are transient networking issues. | `true` |
| `endpoint` | Custom endpoint for the S3 Tables data plane API. By default, Fluent Bit derives the endpoint from the account ID and Region in `table_arn`: `<account-id>.putrows.s3tables-data.<region>.api.aws`. | _none_ |
| `external_id` | External ID for the STS API. Use this option with `role_arn` if your role requires an external ID. | _none_ |
| `max_payload_size` | Maximum size of the payload in a single `PutRows` request. Accepts size suffixes, for example `48M`. The maximum accepted value is `50M`, which is the API limit. Fluent Bit splits larger chunks into multiple requests. | `48M` |
| `max_records_per_request` | Maximum number of rows in a single `PutRows` request. Accepts values from `1` to `500000`, which is the API limit. Fluent Bit splits larger chunks into multiple requests. | `500000` |
| `profile` | AWS profile name to use. | _none_ |
| `region` | The AWS Region of the table. Required. | _none_ |
| `role_arn` | ARN of an IAM role to assume, for example for cross-account access. | _none_ |
| `sts_endpoint` | Custom endpoint for the STS API. | _none_ |
| `table_arn` | ARN of the destination table, in the form `arn:aws:s3tables:<region>:<account-id>:bucket/<table-bucket>/table/<table-id>`. Required. This must be a table ARN, not a table bucket ARN. | _none_ |
| `workers` | The number of [workers](../../administration/multithreading.md#outputs) to perform flush operations for this output. | `1` |

## Get started

To send records into an S3 table, create a table bucket, a namespace, and a table whose columns match the keys of your records, then configure the plugin with the table ARN.

### Command line

The plugin reads parameters from the command line through the `-p` argument (property).

```shell
fluent-bit -i dummy -o s3tables \
  -p region=us-east-1 \
  -p table_arn=arn:aws:s3tables:us-east-1:111122223333:bucket/my-table-bucket/table/11111111-2222-3333-4444-555555555555 \
  -m '*'
```

### Configuration file

The following example sends records that have `message` and `source` keys to a table with `message` and `source` string columns.

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:
  inputs:
    - name: dummy
      dummy: '{"message":"hello","source":"example"}'

  outputs:
    - name: s3tables
      match: '*'
      region: us-east-1
      table_arn: arn:aws:s3tables:us-east-1:111122223333:bucket/my-table-bucket/table/11111111-2222-3333-4444-555555555555
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[INPUT]
  Name   dummy
  Dummy  {"message":"hello","source":"example"}

[OUTPUT]
  Name       s3tables
  Match      *
  Region     us-east-1
  Table_ARN  arn:aws:s3tables:us-east-1:111122223333:bucket/my-table-bucket/table/11111111-2222-3333-4444-555555555555
```

{% endtab %}
{% endtabs %}

### Permissions

The following AWS IAM permissions are required to use this plugin. Scope the `Resource` to the destination table ARN. `PutRows` doesn't have a separate IAM action.

```json
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Action": [
      "s3tables:GetTableData",
      "s3tables:PutTableData",
      "s3tables:GetTableMetadataLocation",
      "s3tables:UpdateTableMetadataLocation"
    ],
    "Resource": "arn:aws:s3tables:us-east-1:111122223333:bucket/my-table-bucket/table/11111111-2222-3333-4444-555555555555"
  }]
}
```

## Map records to table columns

The plugin sends each Fluent Bit record as a JSON object, so the table schema must accept every key in the record.

- Keys must match column names exactly, including case.
- A record that has a key that isn't a column in the table causes the request to fail.
- A column that is optional and missing from a record is stored as `null`.
- A `timestamp` column requires a string without a time zone, for example `2026-01-15T13:45:30`. A `timestamptz` column requires a string that ends with `Z` or has an offset, for example `2026-01-15T13:45:30Z`.

The plugin doesn't add a timestamp to records. If the table has a timestamp column, add it with the [Lua filter](../filters/lua.md) or a [processor](../processors/filters.md). The following example adds an `event_ts` column and removes keys that the table doesn't have.

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:
  inputs:
    - name: tail
      path: /var/log/app/*.log
      tag: app

  filters:
    - name: lua
      match: app
      call: enrich
      code: |
        function enrich(tag, timestamp, record)
          local new_record = {}
          new_record["event_ts"] = os.date("!%Y-%m-%dT%H:%M:%S", timestamp)
          new_record["message"] = record["log"]
          return 1, timestamp, new_record
        end

  outputs:
    - name: s3tables
      match: app
      region: us-east-1
      table_arn: arn:aws:s3tables:us-east-1:111122223333:bucket/my-table-bucket/table/11111111-2222-3333-4444-555555555555
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[INPUT]
  Name  tail
  Path  /var/log/app/*.log
  Tag   app

[FILTER]
  Name   lua
  Match  app
  Call   enrich
  Code   function enrich(tag, timestamp, record) local new_record = {} new_record["event_ts"] = os.date("!%Y-%m-%dT%H:%M:%S", timestamp) new_record["message"] = record["log"] return 1, timestamp, new_record end

[OUTPUT]
  Name       s3tables
  Match      app
  Region     us-east-1
  Table_ARN  arn:aws:s3tables:us-east-1:111122223333:bucket/my-table-bucket/table/11111111-2222-3333-4444-555555555555
```

{% endtab %}
{% endtabs %}

## Request limits and batching

A single `PutRows` request can contain up to 50 MiB of data and 500,000 rows. Fluent Bit uses `max_payload_size` and `max_records_per_request` to split a chunk into several requests that stay under these limits. The plugin includes a CRC32 checksum with every request.

S3 Tables accepts or rejects a request as a whole. A request that has a validation error, such as an unknown column or a value that doesn't match the column type, is rejected with an HTTP `400` status and none of its rows are written.

## Retries and delivery guarantees

The plugin retries a chunk using the [Fluent Bit retry mechanism](../../administration/scheduling-and-retries.md) in the following cases:

- S3 Tables returns HTTP status `408`, `409`, `429`, `500`, `502`, `503`, or `504`.
- S3 Tables returns an authentication error, such as an expired token. Fluent Bit refreshes the credentials and signs the retried request with them.
- The `200` response reports an `acceptedRows` value lower than the number of rows sent.
- The request fails before a response is received.

The plugin doesn't retry other errors, including `400` validation errors, because retrying can't fix them.

Delivery is at-least-once only while Fluent Bit keeps retrying a chunk. The default `Retry_Limit` is `1`. After the retries run out, Fluent Bit discards the chunk, or moves it to the [Dead Letter Queue](../../administration/dead-letter-queue.md) if you enable it, so its records aren't written. To keep records through an outage, set `Retry_Limit` to cover the expected outage duration or enable the Dead Letter Queue.

If Fluent Bit splits a chunk into several requests and a later request has a retryable failure, Fluent Bit retries the whole chunk, and rows from the earlier requests can be written more than once. The rows of an earlier request stay in the table even when the chunk later runs out of retries and is discarded or moved to the Dead Letter Queue, and replaying that chunk from the Dead Letter Queue writes those rows again. Include a unique key in your records and remove duplicates when you query the table.

## Networking

`PutRows` traffic reaches S3 Tables through the Amazon S3 gateway VPC endpoint. S3 Tables doesn't support interface VPC endpoints for `PutRows`. See [Access S3 Tables from a VPC](https://docs.aws.amazon.com/AmazonS3/latest/userguide/s3-tables-VPC.html) in the AWS documentation.

## Monitor and change the table schema

S3 Tables buffers rows before it commits them to the table, so rows might not be visible to queries immediately. To check the state of the write channel for a table, use the `GetChannel` API. See [Monitoring PutRows](https://docs.aws.amazon.com/AmazonS3/latest/userguide/s3-tables-putrows-monitoring.html) in the AWS documentation.

To change the table schema, follow these steps in order:

1. Pause the applications that produce the records, and stop the writes to Fluent Bit.
1. Wait until every input has read all the data that was written before the previous step, or stop the input. For example, a [Tail](../inputs/tail.md) input reads existing files at its own pace, so check that it has reached the end of each monitored file. An input that still has unread data emits those records after the schema change, with the old keys.
1. Wait for filters that hold records to flush them. For the [multiline](../filters/multiline-stacktrace.md) filter, wait at least the `flush_ms` value, which defaults to `2000` milliseconds.
1. Wait until Fluent Bit has sent all pending chunks. A chunk that is waiting for a retry still has the old schema, and if it is retried after the change it can fail with a `400` error that the plugin doesn't retry, so Fluent Bit discards it.
1. Wait for S3 Tables to commit the buffered rows.
1. Change the table schema.
1. Wait a few seconds. S3 Tables recognizes the new schema within a few seconds, and it can validate requests against the old schema during that time.
1. Update the producers and any filters or processors that rename or add record keys, so that the record keys match the new column names. A record that has a key that isn't a column fails with a `400` error.
1. Resume the producers and any input that you stopped.

### Worker support

The plugin supports [workers](../../administration/multithreading.md#outputs). Start without workers, evaluate throughput, and then add workers one at a time until you reach your target throughput.

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:
  outputs:
    - name: s3tables
      match: '*'
      region: us-east-1
      table_arn: arn:aws:s3tables:us-east-1:111122223333:bucket/my-table-bucket/table/11111111-2222-3333-4444-555555555555
      workers: 2
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[OUTPUT]
  Name       s3tables
  Match      *
  Region     us-east-1
  Table_ARN  arn:aws:s3tables:us-east-1:111122223333:bucket/my-table-bucket/table/11111111-2222-3333-4444-555555555555
  Workers    2
```

{% endtab %}
{% endtabs %}
