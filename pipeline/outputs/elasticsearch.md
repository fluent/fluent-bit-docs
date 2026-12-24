---
description: Send logs to Elasticsearch (including Amazon OpenSearch Service)
---

# Elasticsearch

The _Elasticsearch_ (`es`) output plugin lets you ingest your records into an [Elasticsearch](https://www.elastic.co) database. To use this plugin, you must have an operational Elasticsearch service running in your environment.

In Fluent Bit 5.1 and later, `elasticsearch` is accepted as an alias for the plugin name `es`. Both `name: es` and `name: elasticsearch` load this output plugin. The alias applies only to output plugins. The [Elasticsearch input plugin](../inputs/elasticsearch.md) is named `elasticsearch` and is unaffected.

## Configuration parameters

| Key | Description | Default |
| :--- | :--- | :--- |
| `aws_auth` | Enable AWS Sigv4 Authentication for Amazon OpenSearch Service. | `Off` |
| `aws_external_id` | External ID for the AWS IAM Role specified with `aws_role_arn`. | _none_ |
| `aws_profile` | AWS profile name. | _none_ |
| `aws_region` | Specify the AWS region for Amazon OpenSearch Service. | _none_ |
| `aws_role_arn` | AWS IAM Role to assume to put records to your Amazon cluster. | _none_ |
| `aws_service_name` | Service name to use in AWS Sigv4 signature. For integration with Amazon OpenSearch Serverless, set to `aoss`. See [Amazon OpenSearch Serverless](opensearch.md) for more information. | `es` |
| `aws_sts_endpoint` | Specify the custom STS endpoint to be used with STS API for Amazon OpenSearch Service. | _none_ |
| `buffer_size` | Specify the buffer size used to read the response from the Elasticsearch HTTP service. Use for debugging purposes where required to read full responses. Response size grows depending of the number of records inserted. To use an unlimited amount of memory, set this value to `False`. Otherwise set the value according to the [Unit Size](../../administration/configuring-fluent-bit.md#unit-sizes). | `512k` |
| `cloud_auth` | Specify the credentials to use to connect to Elastic's Elasticsearch Service running on Elastic Cloud. | _none_ |
| `cloud_id` | If using Elastic's Elasticsearch Service you can specify the `cloud_id` of the cluster running. The string has the format `<deployment_name>:<base64_info>`. Once decoded, the `base64_info` string has the format `<deployment_region>$<elasticsearch_hostname>$<kibana_hostname>`. | _none_ |
| `compress` | Set payload compression mechanism. Option available is `gzip`. | _none_ |
| `current_time_index` | Use current time for index generation instead of message record. | `Off` |
| `drop_unrecoverable_records` | Drop records that the `_bulk` API rejects with an unrecoverable error instead of retrying them. Enabling this option causes data loss. See [Bulk retries](#bulk-retries). Supported in v5.1.3 or later. | `Off` |
| `generate_id` | When enabled, generate `_id` for outgoing records. This prevents duplicate records when retrying ES. See [Bulk retries](#bulk-retries). | `Off` |
| `host` | IP address or hostname of the target Elasticsearch instance. | `127.0.0.1` |
| `http_api_key` | API key for authenticating with Elasticsearch. Must be `base64` encoded. If `http_user` or `cloud_auth` are defined, this parameter is ignored. | _none_ |
| `http_passwd` | Password for user defined in `http_user`. | _none_ |
| `http_user` | Optional username credential for Elastic X-Pack access. | _none_ |
| `id_key` | If set, `_id` will be the value of the key from the incoming record and `generate_id` option is ignored. | _none_ |
| `include_tag_key` | When enabled, appends the Tag name to the record. | `Off` |
| `index` | Index name. | `fluent-bit` |
| `logstash_dateformat` | Time format based on [strftime](https://man7.org/linux/man-pages/man3/strftime.3.html) to generate the second part of the Index name. | `%Y.%m.%d` |
| `logstash_format` | Enable Logstash format compatibility. This option takes a Boolean value: `True/False`, `On/Off`. | `Off` |
| `logstash_prefix` | When `logstash_format` is enabled, the Index name is composed using a prefix and the date. For example, if `logstash_prefix` is equal to `mydata` your index will become `mydata-YYYY.MM.DD`. The last string appended belongs to the date when the data is being generated. | `logstash` |
| `logstash_prefix_key` | When included, the value of the key in the record is evaluated as a key reference and overrides `logstash_prefix` for index generation. If the key/value isn't found in the record then the `logstash_prefix` option acts as a fallback. The parameter is expected to be a [record accessor](../../administration/configuring-fluent-bit/classic-mode/record-accessor.md). | _none_ |
| `logstash_prefix_separator` | Set a separator between `logstash_prefix` and date. | `-` |
| `path` | Elasticsearch accepts new data on HTTP query path `/_bulk`. You can also serve Elasticsearch behind a reverse proxy on a sub-path. Define the path by adding a path prefix in the indexing HTTP POST URI. | _none_ |
| `pipeline` | Define which pipeline the database should use. For performance reasons, it's strongly suggested to do parsing and filtering on Fluent Bit side, and avoid pipelines. | _none_ |
| `port` | TCP port of the target Elasticsearch instance. | `9200` |
| `replace_dots` | When enabled, replace field name dots with underscore. Required by Elasticsearch 2.0-2.3. | `Off` |
| `suppress_type_name` | When enabled, mapping types is removed and `type` option is ignored. Elasticsearch 8.0.0 or higher [no longer supports mapping types](https://www.elastic.co/docs/manage-data/data-store/mapping/removal-of-mapping-types). | `Off` |
| `tag_key` | When `include_tag_key` is enabled, this property defines the key name for the tag. | `flb-key` |
| `target_index` | When included: destination index will be rendered using this record accessor syntax. If any field in the record accessor expression isn't found in the record, the value of `Index` setting is used. | _none_ |
| `time_key` | When `logstash_format` is enabled, each record will get a new timestamp field. The `time_key` property defines the name of that field. | `@timestamp` |
| `time_key_format` | When `logstash_format` is enabled, this property defines the format of the timestamp. | `%Y-%m-%dT%H:%M:%S` |
| `time_key_nanos` | When `logstash_format` is enabled, enabling this property sends nanosecond precision timestamps. | `Off` |
| `trace_error` | Log diagnostics whenever a bulk request doesn't fully succeed, either because Elasticsearch reported failed operations or because Fluent Bit couldn't interpret the bulk response. Logs the request payload at `debug` level and the Elasticsearch response at `error` level. | `Off` |
| `trace_output` | Print all Elasticsearch API request payloads to `stdout` for diagnostics. | `Off` |
| `type` | Type name. | `_doc` |
| `upstream` | Path to an upstream configuration file that defines multiple Elasticsearch nodes. When set, Fluent Bit sends each flush to the next node in round-robin order and ignores `host`, `port`, and the host from `cloud_id`. See [Upstream servers](#upstream-servers). Supported in v5.1 or later. | _none_ |
| `workers` | The number of [workers](../../administration/multithreading.md#outputs) to perform flush operations for this output. | `2` |
| `write_operation` | Operation type for records. Can be any of: `create`, `index`, `update`, `upsert`. | `create` |

If you have used a common relational database, the parameters `index` and `type` can be compared to the `database` and `table` concepts.

{% hint style="info" %}

In YAML configuration, quote any [strftime](https://man7.org/linux/man-pages/man3/strftime.3.html) format value that begins with `%`, such as `logstash_dateformat` and `time_key_format`. YAML treats `%` as a reserved character, so an unquoted value like `logstash_dateformat: %Y.%m.%d` fails to parse. Use `logstash_dateformat: "%Y.%m.%d"` instead.

{% endhint %}

### TLS / SSL

The Elasticsearch output plugin supports TLS/SSL. For more details about the properties available and general configuration, see [TLS/SSL](../../administration/transport-security.md).

### `write_operation`

The `write_operation` can be any of:

| Operation | Description                                                                              |
| --------- | ---------------------------------------------------------------------------------------- |
| `create`  | Adds new data. If the data already exists (based on its id), the op is skipped.          |
| `index`   | New data is added while existing data (based on its id) is replaced (reindexed).         |
| `update`  | Updates existing data (based on its id). If no data is found, the op is skipped.         |
| `upsert`  | Merge or insert if the data doesn't exist, updates if the data exists (based on its id). |

{% hint style="info" %}

`Id_Key` or `Generate_ID` is required for `update` and `upsert`.

{% endhint %}

### Bulk retries

Fluent Bit sends records to the Elasticsearch `_bulk` API in batches. Elasticsearch can accept some documents in a batch while rejecting others, and reports this with an HTTP `200` response that contains `"errors": true` and a per-document `status` in the `items` array.

In v5.1.2 or later, when this happens, Fluent Bit inspects each item and rebuilds the payload so that it contains only the documents that weren't accepted. If any documents remain after this filtering, the flush is retried and the next attempt sends that reduced payload instead of the original batch. If no documents remain, Fluent Bit treats the flush as successful and doesn't retry it. Documents that Elasticsearch already accepted aren't sent again, which limits duplicates caused by partial failures. This filtering is always active and has no configuration option, but `drop_unrecoverable_records` controls what happens to the documents that remain.

In v5.1.0 and v5.1.1, Fluent Bit treats a `_bulk` response as successful if any document in it was accepted. The documents that failed aren't retried and are lost. Upgrade to v5.1.2 or later to retry them.

A document counts as accepted when its `status` is in the `2xx` range. A `409` conflict also counts as accepted, but only for the `create` operation, where the conflict confirms the document already exists. A `409` returned for any other operation is treated as a failure and retried.

By default, every document that wasn't accepted stays in the retry payload, including documents Elasticsearch rejected for a reason that won't change on a later attempt, such as a mapping conflict. These documents are retried like any other failure, subject to the [`Retry_Limit`](../../administration/scheduling-and-retries.md) set for the output. In Fluent Bit version 5.1.3 and greater, you can set `drop_unrecoverable_records` to `On` to drop them instead of retrying them. Fluent Bit then treats a failed document as unrecoverable when its `status` is in the `4xx` range, except for `408`, `409`, and `429`. The `408` and `429` statuses, and every `5xx` status, are still retried. A `409` conflict is never dropped: with the `create` operation it counts as accepted, and with any other operation it's retried. When every failed document in a batch is dropped this way, nothing remains to send, so Fluent Bit treats the flush as successful instead of retrying it.

In v5.2 or later, an HTTP `429` response for the whole request, or a `429` status for any document in a `_bulk` response, is a throttle signal. If [throttling](../../administration/scheduling-and-retries.md#throttling) is enabled for the output, Fluent Bit pauses the output for a cooldown, honors any `Retry-After` value in the response, and then sends the remaining documents in the retry payload again. Otherwise, Fluent Bit retries these responses like other failures, subject to `Retry_Limit`. With `Retry_Limit` set to `no_retries`, the documents aren't sent again in either case. Documents that aren't sent again are discarded, or moved to the [Dead Letter Queue](../../administration/dead-letter-queue.md) if that's enabled.

Fluent Bit version 5.1.3 and greater logs an error summary whenever a bulk response reports failures. The summary reports how many documents failed, the status, type, and reason of the first error, and how many documents Fluent Bit is retrying. When `drop_unrecoverable_records` is enabled and documents were dropped, the summary also reports the dropped count, and those documents are added to the output's dropped records metric.

{% hint style="warning" %}

Enabling `drop_unrecoverable_records` discards the rejected documents permanently. Use it when repeated retries of documents Elasticsearch won't accept are causing a backlog, and you accept losing those documents.

{% endhint %}

If Fluent Bit can't interpret the bulk response, it logs `invalid Elasticsearch bulk response` and retries the entire batch. Set `trace_error` to `On` to log the request and response for diagnosis. Because a batch can still be re-sent in full in this case, set `generate_id` or `id_key` so that every document carries a stable, unique `_id` across attempts. What a repeated write then does depends on `write_operation`. With `create`, Elasticsearch rejects the duplicate with a `409` conflict, which Fluent Bit counts as accepted. With `index`, `update`, or `upsert`, Elasticsearch applies the write again, and these operations aren't inherently no-ops, so choose an `_id` scheme and a write operation that make a repeated write safe for your data.

{% hint style="info" %}

A successful bulk response can be larger than `buffer_size`, in which case Fluent Bit reads only part of it. The batch is still treated as complete when the truncated response shows a top-level `"errors": false`. Otherwise the batch is retried in full. Increase `buffer_size` if you send large batches.

{% endhint %}

### Index name formatting

Fluent Bit builds the index name for each record as follows:

- When `logstash_format` is `on`, the index name is the prefix, then `logstash_prefix_separator`, then the record's time in UTC formatted with `logstash_dateformat`. When `current_time_index` is `on`, the current time is used. If `logstash_dateformat` is empty, the name ends with the separator, such as `logstash-`.
- The prefix is `logstash_prefix`, unless `logstash_prefix_key` is set and the record has a value for it. Fluent Bit uses that value only if it isn't empty and contains no line breaks, double quotes, backslashes, or other control characters, and it uses only the first 128 bytes. Otherwise, it uses `logstash_prefix`.
- When `logstash_format` is `off`, Fluent Bit formats `index` with [strftime](https://man7.org/linux/man-pages/man3/strftime.3.html) using the current time in UTC, unless `generate_id` is `on` and `current_time_index` is `off`. In that case, it uses `index` as written. If `id_key` is set and `current_time_index` is `off`, records that have a string `id_key` value also use `index` as written. Fluent Bit still formats `index` once for each chunk in that case, so the chunk is dropped if `index` can't be formatted, even when every record has an `id_key` value.

A name that Fluent Bit formats can be at most 255 bytes. If a Logstash-format name doesn't fit, Fluent Bit tries again with `-` as the separator. If the name still doesn't fit, a non-empty `logstash_dateformat` formats to an empty string, or `index` formats to an empty name or one longer than 255 bytes, Fluent Bit logs `could not format Logstash index` or `could not format Index`. It then drops the whole chunk, including records whose index names are valid, without retrying it. A name used as written isn't checked.

### Upstream servers

In v5.1 or later, the `upstream` parameter points the output at an upstream configuration file instead of a single `host` and `port`. The file defines a list of nodes, and Fluent Bit sends each flush to the next node in round-robin order. The file can use the classic format, with one `[UPSTREAM]` section and one `[NODE]` section for each node, or the YAML format, with an `upstream_servers` section. For the file format and the per-node TLS settings, see [Upstream servers (YAML)](../../administration/configuring-fluent-bit/yaml/upstream-servers-section.md) or [Upstream servers (classic)](../../administration/configuring-fluent-bit/classic-mode/upstream-servers.md).

When `upstream` is set, `host`, `port`, and the host from `cloud_id` are ignored. Fluent Bit stops at startup if the file can't be loaded or doesn't define any nodes. Configure TLS in each node's definition. Define one upstream group in each file.

In v5.2 or later, a relative `upstream` path is resolved from the directory of the main configuration file first, and from the working directory if the file isn't found there. Earlier versions check the working directory first. Use an absolute path to avoid ambiguity.

A node can also set any of the following parameters. A value set on a node applies to requests sent to that node, and the output's value is used for any parameter the node doesn't set:

- Index and document: `index`, `type`, `logstash_format`, `logstash_prefix`, `logstash_prefix_key`, `logstash_prefix_separator`, `logstash_dateformat`, `current_time_index`, `suppress_type_name`, `replace_dots`, `generate_id`, `id_key`, `write_operation`.
- Request: `path`, `pipeline`, `compress`, `buffer_size`.
- Authentication: `http_user`, `http_passwd`, `http_api_key`.
- AWS: `aws_auth`, `aws_region`, `aws_service_name`, `aws_sts_endpoint`, `aws_profile`, `aws_role_arn`, `aws_external_id`.

All other parameters, including `cloud_auth`, apply to every node and can't be set for each node.

When you use per-node settings, keep these behaviors in mind:

- Fluent Bit stops at startup if a node sets an invalid value for `logstash_format`, `replace_dots`, `suppress_type_name`, `current_time_index`, `generate_id`, `aws_auth`, `id_key`, or `logstash_prefix_key`.
- Enabling `aws_auth` on the output requires `aws_region` on the output, even if every node sets its own `aws_region`. Enabling `aws_auth` only on a node requires `aws_region` on that node or the output. Otherwise, Fluent Bit stops at startup.
- If the output sets `write_operation` to `update` or `upsert`, the output must also set `id_key` or `generate_id`, or Fluent Bit stops at startup. A node's `id_key` doesn't satisfy this check.
- Node values for `buffer_size` and `write_operation` aren't validated at startup. If a node sets `write_operation` to `update` or `upsert`, make sure `id_key` or `generate_id` is set for that node or the output.
- On a node, any `compress` value other than `gzip` turns compression off for that node.
- Credentials resolve key by key. If `http_user` is set on the node or the output, Fluent Bit uses basic authentication, and a node's `http_api_key` has no effect.
- A node doesn't inherit `aws_role_arn` or `aws_external_id` from the output, and the output's role isn't used in upstream mode. To assume a role for a node with `aws_auth` enabled, set `aws_role_arn`, and `aws_external_id` if the role requires it, on that node.
- Node values can reference environment variables, such as `${ES_PASSWORD}`.
- All flushes share one rotation, so a retry goes to whichever node is next when the retry runs. Other flushes can advance the rotation in between, so the retry can reach a different node or the original one.
- In v5.1.2 or later, a `_bulk` response can report that only some documents failed. Fluent Bit then re-sends the remaining documents as they were built for the original node (see [Bulk retries](#bulk-retries)). The `index`, `type`, `write_operation`, and `_id` values in that payload come from the original node, while the `path`, `pipeline`, credentials, and `compress` settings of the node that receives the retry apply. If nodes write to different indices, a retried document can land in an index set for another node. If nodes use different ingest pipelines, a retried document can be processed by another node's pipeline.
- In v5.1.0 and v5.1.1, documents that fail in a partially successful `_bulk` response are lost instead of retried (see [Bulk retries](#bulk-retries)).

The following example sends records to two clusters. Each node writes to its own index, and the second node uses its own credentials.

{% tabs %}
{% tab title="es-upstream.yaml" %}

```yaml
upstream_servers:
  - name: es-balancing
    nodes:
      - name: es-1
        host: es-1.example.com
        port: 9200
        index: logs-cluster-1

      - name: es-2
        host: es-2.example.com
        port: 9200
        tls: on
        index: logs-cluster-2
        http_user: fluent-bit
        http_passwd: ${ES_2_PASSWORD}
```

{% endtab %}
{% tab title="es-upstream.conf" %}

```text
[UPSTREAM]
  Name        es-balancing

[NODE]
  Name        es-1
  Host        es-1.example.com
  Port        9200
  Index       logs-cluster-1

[NODE]
  Name        es-2
  Host        es-2.example.com
  Port        9200
  Tls         On
  Index       logs-cluster-2
  Http_User   fluent-bit
  Http_Passwd ${ES_2_PASSWORD}
```

{% endtab %}
{% endtabs %}

Reference the upstream file from the output:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:
  outputs:
    - name: es
      match: '*'
      upstream: es-upstream.yaml
      suppress_type_name: on
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[OUTPUT]
  Name               es
  Match              *
  Upstream           es-upstream.conf
  Suppress_Type_Name On
```

{% endtab %}
{% endtabs %}

## Get started

To insert records into an Elasticsearch service, run the plugin from the command line or through the configuration file.

### Command line

The `es` plugin can read the parameters from the command line in the following ways:

- Through the `-p` argument (property).
- Setting them directly through the service URI.

The URI format is the following:

```text
es://host:port/index/type
```

Using the format specified, you could start Fluent Bit through:

```shell
fluent-bit -i cpu -t cpu -o es://192.168.2.3:9200/my_index/my_type \
    -o stdout -m '*'
```

Which is similar to the following command:

```shell
fluent-bit -i cpu -t cpu -o es -p Host=192.168.2.3 -p Port=9200 \
    -p Index=my_index -p Type=my_type -o stdout -m '*'
```

### Configuration file

In your main configuration file append the following sections.

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:
  inputs:
    - name: cpu
      tag: cpu

  outputs:
    - name: es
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
  Name  cpu
  Tag   cpu

[OUTPUT]
  Name  es
  Match *
  Host  192.168.2.3
  Port  9200
  Index my_index
  Type  my_type
```

{% endtab %}
{% endtabs %}

## Elasticsearch field names

Some input plugins can generate messages where the field names contains dots (`.`). For Elasticsearch 2.0, this isn't allowed. The current `es` plugin replaces a dot with an underscore (`_`):

```text
{"cpu0.p_cpu"=>17.000000}
```

becomes

```text
{"cpu0_p_cpu"=>17.000000}
```

## Use Fluent Bit ElasticSearch plugin with other services

Connect to Amazon OpenSearch or Elastic Cloud with the ElasticSearch plugin.

### Amazon OpenSearch Service

The Amazon OpenSearch Service adds an extra security layer where HTTP requests must be signed with AWS Sigv4. Fluent Bit v1.5 introduced full support for Amazon OpenSearch Service with IAM Authentication.

See [details](../../administration/aws-credentials.md) on how AWS credentials are fetched.

Example configuration:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:

  outputs:
    - name: es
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
  Name  es
  Match *
  Host  vpc-test-domain-ke7thhzoo7jawsrhmm6mb7ite7y.us-west-2.es.amazonaws.com
  Port  443
  Index my_index
  Type  my_type
  AWS_Auth   On
  AWS_Region us-west-2
  Tls        On
```

{% endtab %}
{% endtabs %}

Be aware that the `Port` is set to `443`, `tls` is enabled, and `AWS_Region` is set.

### Use Fluent Bit with Elastic Cloud

Fluent Bit supports connecting to [Elastic Cloud](https://www.elastic.co/docs/deploy-manage/deploy/elastic-cloud/cloud-hosted) by providing the `cloud_id` and the `cloud_auth` settings. `cloud_auth` uses the `elastic` user and password provided when the cluster was created. For details refer to the [Cloud ID usage page](https://www.elastic.co/docs/deploy-manage/deploy/elastic-cloud/find-cloud-id).

Example configuration:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:

  outputs:
    - name: es
      include_tag_key: true
      tag_key: tags
      tls: on
      tls.verify: off
      cloud_id: 'elastic-obs-deployment:ZXVybxxxxxxxxxxxg=='
      cloud_auth: 'elastic:2vxxxxxxxxYV'
```

{% endtab %}

{% tab title="fluent-bit.conf" %}

```text
[OUTPUT]
  Name               es
  Include_Tag_Key    true
  Tag_Key            tags
  Tls                On
  Tls.verify         Off
  Suppress_Type_Name On
  Cloud_id           elastic-obs-deployment:ZXVybxxxxxxxxxxxg==
  Cloud_auth         elastic:2vxxxxxxxxYV
```

{% endtab %}
{% endtabs %}

In Elastic Cloud version 8 and great, the type option must be removed by setting `Suppress_Type_Name On`.

Without this you will see errors like:

```text
{"error":{"root_cause":[{"type":"illegal_argument_exception","reason":"Action/metadata line [1] contains an unknown parameter [_type]"}],"type":"illegal_argument_exception","reason":"Action/metadata line [1] contains an unknown parameter [_type]"},"status":400}
```

## Troubleshooting

Use the following information to help resolve errors using the ElasticSearch plugin.

### Using multiple types in a single index

Elasticsearch 6.0 can't create multiple types in a single index. An error message like the following indicates you need to update your configuration to use a single type on each index.

```text
Rejecting mapping update to [products] as the final mapping would have more than 1 type:
```

This means that you can't set up your configuration like the following:.

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:

  outputs:
    - name: es
      match: 'foo.*'
      index: search
      type: type1

    - name: es
      match: 'bar.*'
      index: search
      type: type2
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[OUTPUT]
  Name  es
  Match foo.*
  Index search
  Type  type1

[OUTPUT]
  Name  es
  Match bar.*
  Index search
  Type  type2
```

{% endtab %}
{% endtabs %}

For details, read [the official blog post on that issue](https://www.elastic.co/guide/en/elasticsearch/reference/6.7/removal-of-types.html).

### Mapping type names can't start with underscores (`_`)

Fluent Bit v1.5 changed the default mapping type from `flb_type` to `_doc`, matching the recommendation from Elasticsearch for version 6.2 and greater ([see commit with rationale](https://github.com/fluent/fluent-bit/commit/04ed3d8104ca8a2f491453777ae6e38e5377817e#diff-c9ae115d3acaceac5efb949edbb21196)).

This doesn't work in Elasticsearch versions 5.6 through 6.1 ([discussion and fix](https://discuss.elastic.co/t/cant-use-doc-as-type-despite-it-being-declared-the-preferred-method/113837/9)).

Ensure you set an explicit map such as `doc` or `flb_type` in the configuration, as seen on the last line:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:

  outputs:
    - name: es
      match: '*'
      host: vpc-test-domain-ke7thhzoo7jawsrhmm6mb7ite7y.us-west-2.es.amazonaws.com
      port: 443
      index: my_index
      aws_auth: on
      aws_region: us-west-2
      tls: on
      type: doc
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[OUTPUT]
  Name  es
  Match *
  Host  vpc-test-domain-ke7thhzoo7jawsrhmm6mb7ite7y.us-west-2.es.amazonaws.com
  Port  443
  Index my_index
  AWS_Auth   On
  AWS_Region us-west-2
  Tls        On
  Type       doc
```

{% endtab %}
{% endtabs %}

### Validation failures

In Fluent Bit v1.8.2 and greater, Fluent Bit started using `create` method (instead of `index`) for data submission. This makes Fluent Bit compatible with `Datastream`, introduced in Elasticsearch 7.9. You might see errors like:

```text
Validation Failed: 1: an id must be provided if version type or value are set
```

If you see `action_request_validation_exception` errors on your pipeline with Fluent Bit versions greater than v1.8.2, correct them by turning on `Generate_ID` as follows:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:

  outputs:
    - name: es
      match: '*'
      host: 192.168.12.1
      generate_id: on
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[OUTPUT]
  Name es
  Match *
  Host  192.168.12.1
  Generate_ID on
```

{% endtab %}
{% endtabs %}

### `Logstash_Prefix_Key`

The following snippet demonstrates using the namespace name as extracted by the `kubernetes` filter as `logstash` prefix:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:

  outputs:
    - name: es
      match: '*'
      # ...
      logstash_prefix: logstash
      logstash_prefix_key: $kubernetes['namespace_name']
      # ...
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[OUTPUT]
  Name es
  Match *
  # ...
  Logstash_Prefix logstash
  Logstash_Prefix_Key $kubernetes['namespace_name']
  # ...
```

{% endtab %}
{% endtabs %}

For records that don't have the field `kubernetes.namespace_name`, the default prefix `logstash` will be used.

### `Target_index`

The following snippet demonstrates using `destination_index` record value as the Elasticsearch destination index,
using `fallback` as default index name if `destination_index` value isn't present in record.

```text
[OUTPUT]
  Name es
  Match *
  # ...
  Index fallback
  Target_index fluent-$destination_index
  # ...
```

For records that don't have the field `destination_index`, the value of `index` (`fallback`) will be used.
