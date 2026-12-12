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
| `endpoint` | Custom endpoint for the S3 Tables data plane API. By default, Fluent Bit builds the endpoint from the account ID in `table_arn` and the Region in the `region` parameter, not from the Region in the ARN: `<account-id>.putrows.s3tables-data.<region>.api.aws`. If you don't set `endpoint`, startup fails when the account ID field of `table_arn` isn't 12 digits. The value can be `host`, `host:port`, `https://host[:port]`, or an IPv6 address, optionally in brackets. The port defaults to `443`. A value that starts with `http://` or contains a path is rejected, because the connection always uses HTTPS. | _none_ |
| `external_id` | External ID for the STS API. Use this option with `role_arn` if your role requires an external ID. | _none_ |
| `max_payload_size` | Maximum size of the payload in a single `PutRows` request. The maximum is `52428800` bytes (50 MiB), which is the API limit. Size suffixes are decimal, so `48M` is 48,000,000 bytes. Fluent Bit splits larger chunks into multiple requests, and drops a chunk that contains a single record larger than this value. Fluent Bit allocates a buffer of this size for each flush, so memory use grows with this value and with the number of `workers`. | `48M` |
| `max_records_per_request` | Maximum number of rows in a single `PutRows` request. Accepts values from `1` to `100000`, which is the API limit. Fluent Bit splits larger chunks into multiple requests. | `100000` |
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
  Table_Arn  arn:aws:s3tables:us-east-1:111122223333:bucket/my-table-bucket/table/11111111-2222-3333-4444-555555555555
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

If the table uses server-side encryption with an AWS Key Management Service (AWS KMS) key, the key policy must also allow the `putrows.s3tables.amazonaws.com` service principal to use `kms:GenerateDataKey` and `kms:Decrypt` on that key. Otherwise, S3 Tables can't write the rows. See [Setting up PutRows](https://docs.aws.amazon.com/AmazonS3/latest/userguide/s3-tables-putrows-setting-up.html) in the AWS documentation.

## Map records to table columns

The plugin sends each Fluent Bit record as a JSON object, so the table schema must accept every key in the record.

- Keys must match column names exactly, including case.
- A record that has a key that isn't a column in the table causes the request to fail.
- If a record doesn't have a key for an optional column, the column is stored as `null`. If the column has a write-default value, the default is stored instead of `null`.
- A required column without a write-default must be in every record. A request that has a record without it fails with a `400` error that the plugin doesn't retry.
- A key that contains a period (`.`) is a literal column name, not a path into a nested column.
- A nested map in a record maps to a `struct` or `map` column, and an array maps to a `list` column.
- A `timestamp` column requires a string without a time zone, for example `2026-01-15T13:45:30`. A `timestamptz` column requires a string that ends with `Z` or has an offset, for example `2026-01-15T13:45:30Z`.

The plugin doesn't add a timestamp to records. If the table has a timestamp column, add it with the [Lua filter](../filters/lua.md) or a [processor](../processors/filters.md). The following example replaces each record with a new record that has only an `event_ts` key and a `message` key, which holds the value of `log`, the key that the `tail` input sets. All other keys are dropped, including keys that match columns in the table, so add any other columns that you need to the new record. The table needs an `event_ts` column of type `timestamp` (without a time zone) and a `message` column of type `string`.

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
  Table_Arn  arn:aws:s3tables:us-east-1:111122223333:bucket/my-table-bucket/table/11111111-2222-3333-4444-555555555555
```

{% endtab %}
{% endtabs %}

## Request limits and batching

A single `PutRows` request can contain up to 50 MiB of data and 100,000 rows, and its rows can have at most 1,000 distinct partition values. See [S3 Tables quotas](https://docs.aws.amazon.com/AmazonS3/latest/userguide/s3-tables-regions-quotas.html) in the AWS documentation. Fluent Bit uses `max_payload_size` and `max_records_per_request` to split a chunk into several requests. The `max_records_per_request` option can't be higher than the row limit, and its default is `100000`. Fluent Bit doesn't split requests by partition value. If the rows of one request can span more than 1,000 partition values, set `max_records_per_request` to `1000` or less, which increases the number of requests for each chunk. S3 Tables rejects a request that goes over these limits, and if the error isn't retried, Fluent Bit drops the chunk as described in the following paragraphs. The plugin includes a CRC32 checksum with every request.

S3 Tables accepts or rejects a request as a whole. A request that has a validation error, such as an unknown column or a value that doesn't match the column type, is rejected with an HTTP `400` status and none of its rows are written.

If a request fails with an error that the plugin doesn't retry, the plugin stops sending the chunk. Requests for the rest of the chunk aren't sent, rows from earlier requests for the same chunk are already in the table, and Fluent Bit discards the chunk immediately or moves it to the [Dead Letter Queue](../../administration/dead-letter-queue.md) if you enable it. A chunk is dropped in the same way when it contains a single record larger than `max_payload_size`, or a record that isn't a map.

## Retries and delivery guarantees

The plugin retries a chunk using the [Fluent Bit retry mechanism](../../administration/scheduling-and-retries.md) in the following cases:

- S3 Tables returns HTTP status `408`, `409`, `429`, `500`, `502`, `503`, or `504`.
- S3 Tables returns a `400` or `403` response that the AWS authentication error check matches. This includes expired or invalid credentials and also `AccessDenied`, so a missing IAM permission is retried too. Fluent Bit refreshes the credentials at most once every 60 seconds, and signs the retried request with them.
- The `200` response reports an `acceptedRows` value lower than the number of rows sent.
- The request fails before a response is received.

The plugin doesn't retry other errors, including `400` validation errors, because retrying can't fix them.

Delivery is at-least-once only while Fluent Bit keeps retrying a chunk. The default `Retry_Limit` is `1`. After the retries run out, Fluent Bit discards the chunk, or moves it to the [Dead Letter Queue](../../administration/dead-letter-queue.md) if you enable it. The records of the requests that S3 Tables didn't accept aren't written. A missing IAM permission is retried in this way until the retries run out. To keep records through an outage, set `Retry_Limit` to cover the expected outage duration or enable the Dead Letter Queue.

Fluent Bit can write rows more than once in these cases:

- A chunk is split into several requests and a later request has a retryable failure. Fluent Bit retries the whole chunk, so rows from the earlier requests are written again. Those rows also stay in the table when the chunk later runs out of retries, and replaying that chunk from the Dead Letter Queue writes them again.
- A response is lost after S3 Tables accepted the request. This includes the immediate resend that `auto_retry_requests` does.
- The `200` response reports an `acceptedRows` value lower than the number of rows sent, and Fluent Bit retries the whole chunk.

Include a unique key in your records and remove duplicates when you query the table.

## Networking

`PutRows` traffic reaches S3 Tables through the Amazon S3 gateway VPC endpoint. S3 Tables doesn't support interface VPC endpoints for `PutRows`. See [Access S3 Tables from a VPC](https://docs.aws.amazon.com/AmazonS3/latest/userguide/s3-tables-VPC.html) in the AWS documentation.

The plugin always connects over HTTPS. Setting `tls` to `on` fails startup with a `does not support TLS` error, because the plugin manages its TLS settings itself. The `tls.verify`, `tls.verify_hostname`, `tls.ca_file`, `tls.ca_path`, `tls.crt_file`, `tls.key_file`, `tls.min_version`, and `tls.max_version` options apply to the `PutRows` connection. `tls.verify` affects only the `PutRows` connection. Connections to the STS API always verify the server certificate, and check the host name when `tls.verify_hostname` is `on`.

## Monitor and change the table schema

S3 Tables buffers rows before it commits them to the table, so rows might not be visible to queries immediately. To check the state of the write channel for a table, use the `GetChannel` API. Calling `GetChannel` requires the `s3tables:GetChannel` permission, which the plugin itself doesn't need. See [Monitoring PutRows](https://docs.aws.amazon.com/AmazonS3/latest/userguide/s3-tables-putrows-monitoring.html) in the AWS documentation.

S3 Tables blocks schema changes while the table has rows that it accepted but hasn't committed yet. With continuous writes, a schema change can therefore be refused. To change the schema of a table that Fluent Bit writes to, follow these steps:

1. Stop the applications that produce the records, and then stop Fluent Bit. While it stops, Fluent Bit keeps sending pending chunks for up to the `grace` period set in the `service` section, which is `5` seconds by default. Chunks that are still pending after that, such as chunks waiting for a retry, are lost if they're buffered only in memory. To keep them, use [filesystem buffering](../../pipeline/buffering.md#filesystem-buffering-hybrid), so Fluent Bit sends them after the restart, or increase `grace`.
1. Wait until the buffered rows are committed. Call `GetChannel` and wait until `approximateNumberOfBufferedRows` is `0`. The value is weakly consistent. If `GetChannel` returns a `404` `NotFoundException` for the correct table ARN, `PutRows` hasn't written to the table yet, so no rows are buffered and you can continue.
1. Change the table schema. If S3 Tables refuses the change because rows are still buffered, wait and retry it.
1. Update the Fluent Bit configuration and the producers so that the record keys match the new schema.
1. Wait a few seconds. S3 Tables recognizes the new schema within a few seconds, and it can validate requests against the old schema during that time.
1. Start Fluent Bit, and then start the producers. If you use the [Tail](../inputs/tail.md) input, set its `db` option so that it continues from the saved file offsets. Without `db`, Tail starts at the end of each file and skips lines that it hadn't read before Fluent Bit stopped.

Fluent Bit can still hold records that were created with the old keys, for example in chunks that are waiting for a retry or stored on disk, and a record with a key that isn't a column fails with a `400` error that the plugin doesn't retry. To keep these records valid, change the schema in a compatible order:

- **Add a column**: Add the column as an optional column, or give it a write-default value. A required column without a write-default rejects every record that doesn't have the key. After the new schema is recognized, update Fluent Bit to add the key.
- **Remove a column**: Make the column optional, or give it a write-default value, and wait for the new schema to be recognized. Then update Fluent Bit to stop adding the key. A required column without a write-default rejects every record that doesn't have the key, so records are lost if you stop sending the key first. Drop the column only after no record with the old key can still be in Fluent Bit.
- **Rename a column**: Add the new column as described for adding a column, and make the old column optional or give it a write-default value. After the new schema is recognized, update Fluent Bit to use the new key. Drop the old column only after no record with the old key can still be in Fluent Bit. Rows that are already in the table keep their values in the old column, so copy the values to the new column before you drop the old one. Queries that use the new name don't return the earlier values until you do.

## Worker support

The plugin supports [workers](../../administration/multithreading.md#outputs), and uses one worker by default. To increase throughput, add workers one at a time and evaluate throughput after each change. Each worker can hold a buffer of up to `max_payload_size` bytes while it sends a chunk.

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
  Table_Arn  arn:aws:s3tables:us-east-1:111122223333:bucket/my-table-bucket/table/11111111-2222-3333-4444-555555555555
  Workers    2
```

{% endtab %}
{% endtabs %}
