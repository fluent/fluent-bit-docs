---
description: Send logs to Amazon OpenSearch Service
---

# OpenSearch

{% hint style="info" %}
**Supported event types:** `logs` `traces`
{% endhint %}

The _OpenSearch_ output plugin lets you ingest your records into an [OpenSearch](https://opensearch.org/) database. The following instructions assume you have an operational OpenSearch service running in your environment.

## Configuration parameters

This plugin supports the following parameters:

| Key | Description | Default |
| :--- | :----------- | :------- |
| `aws_auth` | Enable AWS Sigv4 Authentication for Amazon OpenSearch Service. | `Off` |
| `aws_external_id` | External ID for the AWS IAM Role specified with `aws_role_arn`. | _none_ |
| `aws_profile` | AWS profile name. | `default` |
| `aws_region` | Specify the AWS region for Amazon OpenSearch Service. | _none_ |
| `aws_role_arn` | AWS IAM Role to assume to put records to your Amazon cluster. | _none_ |
| `aws_service_name` | Service name to be used in AWS Sigv4 signature. For integration with Amazon OpenSearch Serverless, set to `aoss`. See [Fluent Bit and Amazon OpenSearch Serverless](#fluent-bit-and-amazon-opensearch-serverless) for more information. | `es` |
| `aws_sts_endpoint` | Specify the custom STS endpoint to be used with STS API for Amazon OpenSearch Service. | _none_ |
| `buffer_size` | Specify the buffer size used to read the response from the OpenSearch HTTP service. Use for debugging purposes where it's required to read full responses. The response size grows depending of the number of records inserted. Set this value to `False` to set an unlimited amount of memory. Otherwise set the value according to the [Unit Size](../../administration/configuring-fluent-bit.md#unit-sizes) specification. | `512k` |
| `compress` | Set payload compression mechanism. Allowed value: `gzip`. Enabling compression reduces network bandwidth usage but might increase CPU usage. | _none_ |
| `current_time_index` | Use current time for index generation instead of message record. | `Off` |
| `drop_unrecoverable_records` | Drop log records that the `_bulk` API rejects with an unrecoverable error instead of retrying them. Doesn't apply to trace records. Enabling this option causes data loss. See [Bulk retries](#bulk-retries). Supported in v5.1.3 or later. | `Off` |
| `generate_id` | When enabled, generate `_id` for outgoing records. This prevents duplicate records when retrying. See [Bulk retries](#bulk-retries). | `Off` |
| `host` | IP address or hostname of the target OpenSearch instance. | `127.0.0.1` |
| `http_passwd` | Password for user defined in `http_user`. | _none_ |
| `http_user` | Optional username credential for HTTP basic authentication. | _none_ |
| `id_key` | If set, `_id` will be the value of the key from incoming record and `generate_id` option is ignored. | _none_ |
| `include_tag_key` | When enabled, append the `Tag` name to the record. | `Off` |
| `index` | Index name, supports [Record Accessor syntax](../../administration/configuring-fluent-bit/classic-mode/record-accessor.md) from 2.0.5 or later. | `fluent-bit` |
| `logstash_dateformat` | Time format, based on [strftime](https://man7.org/linux/man-pages/man3/strftime.3.html), to generate the second part of the `index` name. | `%Y.%m.%d` |
| `logstash_format` | Enable Logstash format compatibility. This option takes a boolean value: `True`/`False`, `On`/`Off`. | `Off` |
| `logstash_prefix` | When `logstash_format` is enabled, the index name is composed using a prefix and the date. For example, if `logstash_prefix` is equal to `mydata` your index will become `mydata-YYYY.MM.DD`. The last string appended belongs to the date when the data is being generated. | `logstash` |
| `logstash_prefix_key` | When included, the value of the key in the record will be evaluated as key reference and overrides `logstash_prefix` for index generation. If the key/value isn't found in the record then the `logstash_prefix` option will act as a fallback. The parameter is expected to be a [record accessor](../../administration/configuring-fluent-bit/classic-mode/record-accessor.md). | _none_ |
| `logstash_prefix_separator` | Set a separator between `logstash_prefix` and the date. | `-` |
| `path` | OpenSearch accepts new data on HTTP query path `/_bulk`. It's possible to serve OpenSearch behind a reverse proxy on a sub-path. This option defines such path on the Fluent Bit side. It adds a path prefix in the indexing HTTP POST URI. | _none_ |
| `pipeline` | OpenSearch lets you set up filters called pipelines. This option defines which pipeline the database should use. For performance reasons, it's strongly suggested to do parsing and filtering on Fluent Bit side, avoid pipelines. | _none_ |
| `port` | TCP port of the target OpenSearch instance. | `9200` |
| `replace_dots` | When enabled, replace field name dots (`.`) with underscores (`_`). | `Off` |
| `suppress_type_name` | When enabled, mapping types is removed and the `type` option is ignored. OpenSearch 2.0 and later no longer support mapping types, so this should be set to `On` for these versions. | `Off` |
| `tag_key` | When `include_tag_key` is enabled, this property defines the key name for the tag. | `flb-key` |
| `time_key` | When `logstash_format` is enabled, each record will get a new timestamp field. The `time_key` property defines the name of that field. | `@timestamp` |
| `time_key_format` | When `logstash_format` is enabled, this property defines the format of the timestamp. | `%Y-%m-%dT%H:%M:%S` |
| `time_key_nanos` | When `logstash_format` is enabled, enabling this property sends nanosecond precision timestamps. | `Off` |
| `trace_error` | Log diagnostics whenever a bulk request doesn't fully succeed, either because OpenSearch reported failed operations or because Fluent Bit couldn't interpret the bulk response. Logs the request payload at `debug` level and the OpenSearch response at `error` level. | `Off` |
| `trace_output` | When enabled, print the OpenSearch API calls to stdout (for diagnostics only). | `Off` |
| `type` | Type name. This option is ignored if `suppress_type_name` is enabled. | `_doc` |
| `workers` | The number of [workers](../../administration/multithreading.md#outputs) to perform flush operations for this output. | `0` |
| `write_operation` | Operation to use to write in bulk requests. | `create` |

The parameters `index` and `type` can be confusing if you are new to OpenSearch. If you have used a common relational database before, they can be compared to the `database` and `table` concepts. Also see [the FAQ](#frequently-asked-questions).

{% hint style="info" %}

In YAML configuration, quote any [strftime](https://man7.org/linux/man-pages/man3/strftime.3.html) format value that begins with `%`, such as `logstash_dateformat` and `time_key_format`. YAML treats `%` as a reserved character, so an unquoted value like `logstash_dateformat: %Y.%m.%d` fails to parse. Use `logstash_dateformat: "%Y.%m.%d"` instead.

{% endhint %}

### TLS / SSL

The OpenSearch output plugin supports TLS/SSL. For more details about the properties available and general configuration, see [TLS/SSL](../../administration/transport-security.md).

### `write_operation`

The `write_operation` can be any of:

| Operation          | Description                                                                                           |
| ------------------ | ----------------------------------------------------------------------------------------------------- |
| `create` (default) | Adds new data - if the data already exists (based on its id), the op is skipped.                      |
| `index`            | New data is added while existing data (based on its id) is replaced (reindexed).                      |
| `update`           | Updates existing data (based on its id). If no data is found, the op is skipped.                      |
| `upsert`           | Known as `merge` or `insert` if the data doesn't exist. Updates if the data exists (based on its id). |

{% hint style="info" %}

`Id_Key` or `Generate_ID` is required for `update` and `upsert`.

{% endhint %}

### Bulk retries

Fluent Bit sends records to the OpenSearch `_bulk` API in batches. OpenSearch can accept some documents in a batch while rejecting others, and reports this with an HTTP `200` response that contains `"errors": true` and a per-document `status` in the `items` array.

When this happens, Fluent Bit inspects each item and rebuilds the payload so that it contains only the documents that weren't accepted. If any documents remain after this filtering, the flush is retried and the next attempt sends that reduced payload instead of the original batch. If no documents remain, Fluent Bit treats the flush as successful and doesn't retry it. Documents that OpenSearch already accepted aren't sent again, which limits duplicates caused by partial failures. This filtering is always active and has no configuration option, but `drop_unrecoverable_records` controls what happens to the documents that remain. It applies to log records. Trace records use the previous behavior, where any reported error retries the whole batch.

A document counts as accepted when its `status` is in the `2xx` range. A `409` conflict also counts as accepted, for every write operation.

By default, every log document that wasn't accepted stays in the retry payload, including documents OpenSearch rejected for a reason that won't change on a later attempt, such as a mapping conflict. These documents are retried like any other failure, subject to the [`Retry_Limit`](../../administration/scheduling-and-retries.md) set for the output. In Fluent Bit version 5.1.3 and greater, you can set `drop_unrecoverable_records` to `On` to drop them instead of retrying them. Fluent Bit then treats a failed document as unrecoverable when its `status` is in the `4xx` range, except for `408`, `409`, and `429`. The `408` and `429` statuses, and every `5xx` status, are still retried. A `409` conflict is never dropped, because it counts as accepted for every write operation. When every failed document in a batch is dropped this way, nothing remains to send, so Fluent Bit treats the flush as successful instead of retrying it. Because the option acts on the per-document bulk response, it has no effect on trace records.

In v5.2 or later, an HTTP `429` response for the whole request, or for log records, a `429` status for any document in a `_bulk` response, is a throttle signal. If [throttling](../../administration/scheduling-and-retries.md#throttling) is enabled for the output, Fluent Bit pauses the output for a cooldown, honors any `Retry-After` value in the response, and then sends the remaining documents in the retry payload again. Otherwise, Fluent Bit retries these responses like other failures, subject to `Retry_Limit`. With `Retry_Limit` set to `no_retries`, the documents aren't sent again in either case. Fluent Bit discards the chunk, or moves it to the [Dead Letter Queue](../../administration/dead-letter-queue.md) if that's enabled. The Dead Letter Queue receives the original chunk, including documents that OpenSearch already accepted when a bulk request partially succeeded. Replaying that chunk can create duplicates, so deduplicate the documents or use an idempotent replay strategy, for example a stable `_id` set with `generate_id` or `id_key`.

Fluent Bit version 5.1.3 and greater logs an error summary whenever a bulk response reports failures. The summary reports how many documents failed, the status, type, and reason of the first error, and how many documents Fluent Bit is retrying. When `drop_unrecoverable_records` is enabled and documents were dropped, the summary also reports the dropped count, and those documents are added to the output's dropped records metric.

{% hint style="warning" %}

Enabling `drop_unrecoverable_records` discards the rejected documents permanently. Use it when repeated retries of documents OpenSearch won't accept are causing a backlog, and you accept losing those documents.

{% endhint %}

If Fluent Bit can't interpret the bulk response, it logs `invalid OpenSearch bulk response` and retries the entire batch. Set `trace_error` to `On` to log the request and response for diagnosis. Because a batch can still be re-sent in full in this case, set `generate_id` or `id_key` so that every document carries a stable, unique `_id` across attempts. What a repeated write then does depends on `write_operation`. With `create`, OpenSearch rejects the duplicate with a `409` conflict, which Fluent Bit counts as accepted. With `index`, `update`, or `upsert`, OpenSearch applies the write again, and these operations aren't inherently no-ops, so choose an `_id` scheme and a write operation that make a repeated write safe for your data.

{% hint style="info" %}

A successful bulk response can be larger than `buffer_size`, in which case Fluent Bit reads only part of it. The batch is still treated as complete when the truncated response shows a top-level `"errors": false`. Otherwise the batch is retried in full. Increase `buffer_size` if you send large batches.

{% endhint %}

### Index name formatting

Fluent Bit builds the index name for each record as follows:

- When `logstash_format` is `on`, the index name is the prefix, then `logstash_prefix_separator`, then the record's time in UTC formatted with `logstash_dateformat`. When `current_time_index` is `on`, the current time is used. If `logstash_dateformat` is empty, the name ends with the separator, such as `logstash-`.
- The prefix is `logstash_prefix`, unless `logstash_prefix_key` is set and the record has a value for it. Fluent Bit uses that value only if it isn't empty and contains no line breaks, double quotes, backslashes, or other control characters, and it uses only the first 128 bytes. Otherwise, it uses `logstash_prefix`.
- When `logstash_format` and `current_time_index` are `off` and `index` contains a [record accessor](../../administration/configuring-fluent-bit/classic-mode/record-accessor.md) pattern, the index name comes from the record. If the record doesn't have a key from the pattern, that part of the name is empty. If the value contains line breaks, double quotes, backslashes, or other control characters, Fluent Bit uses the `index` setting as written, including the pattern.
- Otherwise, when `logstash_format` is `off`, Fluent Bit formats `index` with [strftime](https://man7.org/linux/man-pages/man3/strftime.3.html) using the current time in UTC, unless `generate_id` is `on` and `current_time_index` is `off`. In that case, it uses `index` as written. If `id_key` is set and `current_time_index` is `off`, records that have a string `id_key` value also use `index` as written. Fluent Bit still formats `index` once for each chunk in that case, so the chunk is dropped if `index` can't be formatted, even when every record has an `id_key` value.

A name that Fluent Bit formats can be at most 255 bytes. If a Logstash-format name doesn't fit, Fluent Bit tries again with `-` as the separator. If the name still doesn't fit, a non-empty `logstash_dateformat` formats to an empty string, or `index` formats to an empty name or one longer than 255 bytes, Fluent Bit logs `could not format Logstash index` or `could not format Index`. It then drops the whole chunk, including records whose index names are valid, without retrying it. A name used as written, or one from a record accessor pattern, isn't checked.

## Get started

To insert records into an OpenSearch service, you can run the plugin from the command line or through the configuration file.

### Command line

The OpenSearch plugin can read the parameters from the command line in two ways, through the `-p` argument (property) or by setting them directly through the service URI. The URI format is the following:

```text
es://host:port/index/type
```

Using the format specified, start Fluent Bit through:

```shell
fluent-bit -i cpu -t cpu -o es://192.168.2.3:9200/my_index/my_type \
  -o stdout -m '*'
```

which is similar to do:

```shell
fluent-bit -i cpu -t cpu -o opensearch -p Host=192.168.2.3 -p Port=9200 \
  -p Index=my_index -p Type=my_type -o stdout -m '*'
```

### Configuration file

In your main configuration file append the following:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:
  inputs:
    - name: cpu
      tag: cpu

  outputs:
    - name: opensearch
      match: '*'
      host: 192.168.2.3
      port: 9200
      index: my_index
      type: my_type
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[INPUT]
  Name cpu
  Tag  cpu

[OUTPUT]
  Name  opensearch
  Match *
  Host  192.168.2.3
  Port  9200
  Index my_index
  Type  my_type
```

{% endtab %}
{% endtabs %}

## About OpenSearch field names

Some input plugins can generate messages where the field names contain dots (`.`). The OpenSearch plugin replaces them with an underscore (`_`):

```text
{"cpu0.p_cpu"=>17.000000}
```

becomes

```text
{"cpu0_p_cpu"=>17.000000}
```

## Frequently asked questions

### `Logstash_Prefix_Key`

The following snippet demonstrates using the namespace name as extracted by the
`kubernetes` filter as `logstash` prefix:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:

  outputs:
    - name: opensearch
      match: '*'
      # ...
      logstash_prefix: logstash
      logstash_prefix_key: $kubernetes['namespace_name']
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[OUTPUT]
  Name opensearch
  Match *
  # ...
  Logstash_Prefix logstash
  Logstash_Prefix_Key $kubernetes['namespace_name']
  # ...
```

{% endtab %}
{% endtabs %}

For records that don't have the field `kubernetes.namespace_name`, the default prefix, `logstash` will be used.

### Fluent Bit and Amazon OpenSearch Service

The Amazon OpenSearch Service adds an extra security layer where HTTP requests must be signed with AWS Sigv4. This plugin supports Amazon OpenSearch Service with IAM Authentication.

For details about how AWS credentials are fetched, see [AWS credentials](../../administration/aws-credentials.md).

Example configuration:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:

  outputs:
    - name: opensearch
      match: '*'
      host: vpc-test-domain-ke7thhzoo7jawsrhmm6mb7ite7y.us-west-2.es.amazonaws.com
      port: 443
      index: my_index
      type: my_type
      aws_auth: on
      aws_region: us-west-2
      tls: on
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[OUTPUT]
  Name  opensearch
  Match *
  Host  vpc-test-domain-ke7thhzoo7jawsrhmm6mb7ite7y.us-west-2.es.amazonaws.com
  Port  443
  Index my_index
  Type  my_type
  AWS_Auth On
  AWS_Region us-west-2
  Tls     On
```

{% endtab %}
{% endtabs %}

Notice that the `Port` is set to `443`, `tls` is enabled, and `AWS_Region` is set.

{% hint style="info" %}

For Amazon OpenSearch Service running OpenSearch 2.0 or later, ensure `Suppress_Type_Name` is set to `On`.

{% endhint %}

### Action/metadata contains an unknown parameter type

Similar to Elastic Cloud, OpenSearch in version 2.0 and later needs to have the type option removed by setting `Suppress_Type_Name On`.

Without this you will see errors like:

```text
{"error":{"root_cause":[{"type":"illegal_argument_exception","reason":"Action/metadata line [1] contains an unknown parameter [_type]"}],"type":"illegal_argument_exception","reason":"Action/metadata line [1] contains an unknown parameter [_type]"},"status":400}
```

### Fluent Bit and Amazon OpenSearch serverless

Amazon OpenSearch Serverless is an offering that eliminates your need to manage OpenSearch clusters. All existing Fluent Bit OpenSearch output plugin options work with OpenSearch Serverless. For Fluent Bit, you must specify the service name as `aoss` (Amazon OpenSearch Serverless) when you enable `AWS_Auth`:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:

  outputs:
    - name: opensearch
      match: '*'
      host: vpc-test-domain-ke7thhzoo7jawsrhmm6mb7ite7y.us-west-2.es.amazonaws.com
      port: 443
      index: my_index
      type: my_type
      aws_auth: on
      aws_region: <aws-region>
      aws_service_name: aoss
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[OUTPUT]
  Name  opensearch
  Match *
  Host  vpc-test-domain-ke7thhzoo7jawsrhmm6mb7ite7y.us-west-2.es.amazonaws.com
  Port  443
  Index my_index
  Type  my_type
  AWS_Auth On
  AWS_Region <aws-region>
  AWS_Service_Name aoss
```

{% endtab %}
{% endtabs %}

#### Data access permissions

When sending logs to OpenSearch Serverless, your AWS IAM entity needs [OpenSearch Serverless Data Access permissions](https://docs.aws.amazon.com/opensearch-service/latest/developerguide/serverless-data-access.html). Give your IAM entity the following data access permissions to your serverless collection:

```text
aoss:CreateIndex
aoss:UpdateIndex
aoss:WriteDocument
```

With data access permissions, IAM policies aren't needed to access the collection.

### Issues with the OpenSearch cluster

The Fluent Bit service might generate errors without any additional detail in the logs to explain the source of the issue, even with the service's `log_level` attribute set to [Debug](https://docs.fluentbit.io/manual/administration/configuring-fluent-bit/classic-mode/configuration-file).

For example, in this scenario the logs show that a connection was successfully established with the OpenSearch domain, and yet an error is still returned:

```text
...
[2023/07/10 19:26:00] [debug] [http_client] not using http_proxy for header
[2023/07/10 19:26:00] [debug] [output:opensearch:opensearch.5] Signing request with AWS Sigv4
[2023/07/10 19:26:00] [debug] [aws_credentials] Requesting credentials from the EC2 provider..
[2023/07/10 19:26:00] [debug] [output:opensearch:opensearch.5] HTTP Status=200 URI=/_bulk
[2023/07/10 19:26:00] [debug] [upstream] KA connection #137 to [MY_OPENSEARCH_DOMAIN]:443 is now available
[2023/07/10 19:26:00] [debug] [out flush] cb_destroy coro_id=1746
[2023/07/10 19:26:00] [debug] [task] task_id=2 reached retry-attempts limit 5/5
[2023/07/10 19:26:00] [error] [engine] chunk '7578-1689017013.184552017.flb' cannot be retried: task_id=2, input=tail.6 > output=opensearch.5
[2023/07/10 19:26:00] [debug] [task] destroy task=0x7fd1cc4d5ad0 (task_id=2)
...
```

This behavior could be indicative of a hard-to-detect issue with index shard usage in the OpenSearch domain. Although OpenSearch index shards and disk space are related, they're not directly tied to one another. OpenSearch domains are limited to 1,000 index shards per data node, regardless of the size of the nodes. Shard usage isn't proportional to disk usage. An individual index shard can hold anywhere from a few kilobytes to dozens of gigabytes of data.

Depending on index creation and shard allocation configuration in the OpenSearch domain, all the available index shards could be used before the data nodes run out of disk space. This can result in additional disk-related performance issues (nodes crashing, data corruption, or the dashboard going offline). The primary issue that arises when a domain is out of available index shards is that new indexes can no longer be created (although logs can still be added to existing indexes).

When that happens, the Fluent Bit OpenSearch output can show confusing behavior. For example:

- Errors suddenly appear (outputs were previously working and there were no changes to the Fluent Bit configuration when the errors began)
- Errors aren't consistently occurring (some logs are still reaching the OpenSearch domain)
- The Fluent Bit service logs show errors, but without any detail as to the root cause

If any of those symptoms are present, consider using the OpenSearch domain's API endpoints to troubleshoot possible shard issues.

Running this command will show both the shard count and disk usage on all the nodes in the domain.

```text
GET _cat/allocation?v
```

Index creation issues can appear if any hot data nodes have around 1,000 shards. Creation issues can also occur if the total number of shards spread across hot and ultra warm data nodes in the cluster is greater than 1,000 times the total number of nodes. For example, in a cluster with six nodes, the maximum shard count would be `6000`.

Alternately, running this command to manually create a new index will return an explicit error related to shard count if the maximum has been exceeded:

```text
PUT <index-name>
```

There are multiple ways to resolve excessive shard usage in an OpenSearch domain. Deleting or combining indexes, adding more data nodes to the cluster, or updating the domain's index creation and sharding strategy can resolve this issue. Consult the OpenSearch documentation for more information about how to use these strategies.
