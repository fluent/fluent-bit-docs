# Upgrade notes

The following article covers the relevant compatibility changes for users upgrading from previous Fluent Bit versions.

For more details about changes on each release, refer to the [Official Release Notes](https://fluentbit.io/announcements/).

Release notes will be prepared in advance of a Git tag for a release. An official release should provide both a tag and a release note together to allow users to verify and understand the release contents.

The tag drives the binary release process. Release binaries (containers and packages) will appear after a tag and its associated release note. This lets users to expect the new release binary to appear and allow/deny/update it as appropriate in their infrastructure.

## Fluent Bit v5.2

Review [What's new in Fluent Bit v5.2](whats-new-in-fluent-bit-v5.md#fluent-bit-v5.2) before you upgrade to Fluent Bit `v5.2` from `5.1` or an earlier series.

### Native log processing

Version `5.2` changes internal log decoding, processor execution, and chunk allocation. Before deploying an upgrade, test representative log payloads and processor chains with your buffering and backpressure settings. Check record contents, routing, and delivery under load.

### Opt in to Fluent Typed Scripting

The new `fts` processor is configured through the YAML `processors` section. Existing Lua filters continue to use the `lua` filter plugin. To adopt Fluent Typed Scripting (FTS), write policies against its typed API and configure an `fts` processor for each signal you want to process. See the [FTS processor guide](https://github.com/fluent/fluent-bit/blob/master/plugins/processor_fts/README.md) for its callback contract and resource limits.

### Stricter validation and security fixes

Version `5.2` tightens several checks that can change the behavior of existing configurations. Review the following changes before you upgrade:

- `https` URLs with an explicit port, such as `https://example.com:8443`, now always use TLS. Earlier versions connected to some of these URLs without TLS, including the [Amazon S3](../pipeline/outputs/s3.md) `authorization_endpoint_url` and the [Azure Blob](../pipeline/outputs/azure_blob.md) `configuration_endpoint_url`. If you set the [Stackdriver](../pipeline/outputs/stackdriver.md) or [Google Cloud Storage](../pipeline/outputs/gcs.md) `metadata_server` to an `https` address, it now fails with `TLS context required for URL`. Use the default `http` address instead.
- The [NATS](../pipeline/outputs/nats.md) output rejects tags that aren't valid NATS subjects, such as tags that contain spaces, `*`, or `>`, and drops those chunks. Rename the tags, or set `invalid_subject_action` to `encode`, which publishes those tags, and tags that already start with `_flb_encoded.`, to `_flb_encoded.` subjects that subscribers and permissions must then cover.
- The [File](../pipeline/outputs/file.md) output escapes more characters in the `out_file`, CSV, and LTSV formats. Update any tools that parse these files.
- The [Forward](../pipeline/inputs/forward.md) and [Syslog](../pipeline/inputs/syslog.md) inputs refuse to start when the Unix socket path is a symbolic link, such as `/dev/log` on many systemd-based systems, or is too long. The Syslog input also fails to start when `buffer_chunk_size` or `buffer_max_size` is out of range.
- The [Rewrite tag](../pipeline/filters/rewrite-tag.md) filter can no longer be used as an output processor, and Fluent Bit fails to start with that configuration.
- HTTP-based inputs close the connection, without a response, for HTTP/1 requests whose request line, headers, and closing blank line exceed `32KiB`. If clients send larger headers, raise `http_server.http1_max_header_size`. See [Pipeline](../administration/configuring-fluent-bit/yaml/pipeline-section.md).
- Inputs that validate `OAuth 2.0` tokens accept `JWKS` responses up to `1M`, including headers, which raises the earlier limit of 4,096 bytes, and apply a new `30s` time limit to the `JWKS` response. Adjust `oauth2.jwks_buffer_max_size` or `oauth2.jwks_response_timeout` if needed.
- The [OpenTelemetry](../pipeline/outputs/opentelemetry.md) output, when it uses HTTP/2 or gRPC, drops chunks whose responses exceed the new `http_client.*` size and header limits. Responses that exceed `http_client.response_timeout` are retried. See [Service](../administration/configuring-fluent-bit/yaml/service-section.md).
- `AWS_CONTAINER_CREDENTIALS_FULL_URI` now requires `http` hosts to be IP addresses in the allowed loopback and link-local ranges, or the exact ECS and EKS Pod Identity addresses, or the `Greengrass` endpoint. Host names that only started with or contained an allowed address, such as `127.example.com`, are rejected. If it's rejected, Fluent Bit can fall back to the EC2 instance role. See [AWS credentials](../administration/aws-credentials.md).
- The [Amazon S3](../pipeline/outputs/s3.md) authorization endpoint and the [Azure Blob](../pipeline/outputs/azure_blob.md) configuration endpoint now verify TLS certificates using the output's `tls.verify` and certificate authority settings. Earlier versions didn't verify them. A configuration endpoint that fails verification stops Fluent Bit from starting.
- Regular expression searches that exceed a fixed work limit fail. Filters, routing, and multiline parsing treat a failed search as no match, while some include and exclude lists in metrics inputs treat it as a match. See [Regular expression format](../pipeline/parsers/regular-expression.md).
- The [Prometheus text file](../pipeline/inputs/prometheus-textfile.md) input sends one merged payload for each scrape and adds a `fluentbit_textfile_scrape_error` metric.

### Changes in Fluent Bit v5.2.1

Version `5.2.1` includes the following changes that can affect existing configurations or monitoring:

- YAML configuration files are combined with their included files before Fluent Bit reads them. A top-level `defaults` key is now reserved and must be a mapping, and an unquoted `<<` key is now a merge key. New limits apply to the combined files, such as 4,096 files and 65,536 YAML nodes, which large generated configurations can reach. On Linux and macOS, a relative wildcard include whose directory can't be read is now an error. See [Defaults](../administration/configuring-fluent-bit/yaml/defaults-section.md) and [Includes](../administration/configuring-fluent-bit/yaml/includes-section.md).
- A YAML upstream file that defines more than one group still uses only the last group, but now logs a warning. If that last group defines no nodes, Fluent Bit fails to start, even if an earlier group defines nodes. See [Upstream servers](../administration/configuring-fluent-bit/yaml/upstream-servers-section.md).
- The [Google Cloud Storage](../pipeline/outputs/gcs.md) output now adds the record timestamp to each record, including in Parquet files, in a field named `date` in ISO 8601 format by default. To keep the earlier output, set `json_date_key` to `false`. See [Record timestamp](../pipeline/outputs/gcs.md#record-timestamp).
- The [Forward](../pipeline/inputs/forward.md) input rejects a compressed message whose data is corrupt or truncated, instead of ingesting the entries decoded before the error, and closes the connection without an acknowledgment.
- The [Amazon S3](../pipeline/outputs/s3.md#throttling) output now supports `throttle`. If `throttle` was already on for an S3 output, a separate uploader now sends the buffered data, and `auto_retry_requests` has no effect. At shutdown, buffered data stays in `store_dir` for the next start instead of being uploaded, so put `store_dir` on persistent storage.
- On Windows, Fluent Bit doesn't load certificates from the Windows store that are also in the `Disallowed` store. If the `Disallowed` store can't be opened, or a reload of the Windows store fails, new TLS connections that use the Windows store fail, even with `tls.verify` off. A plugin that sets `tls.windows.certstore_name` fails to start instead. See [Windows certificate store](../administration/transport-security.md#windows-certificate-store).
- The [rate gate](../administration/configuring-fluent-bit/yaml/pipeline-section.md#rate-metrics-and-rate-limiting-for-inputs) counts routes that an output's throttle cooldown is holding as backpressure, which can lower the effective limit. A new `fluentbit_input_rate_gate_deferred_routes` metric reports them.
- Fluent Bit sets its exit code after all plugins have shut down. A plugin that fails during shutdown can make Fluent Bit exit with a non-zero code after a normal stop, for example an Amazon S3 output with `throttle` on that can't save its upload state. A non-zero code from a pipeline that a hot reload replaced can carry over. See [Exit codes](../administration/troubleshooting.md#exit-codes).
- The [MQTT](../pipeline/inputs/mqtt.md) input completes the QoS 2 handshake, refuses `SUBSCRIBE` requests, and closes the connection when a client sends a second `CONNECT`.
- The [Kubernetes](../pipeline/filters/kubernetes.md#authorization-token) filter removes trailing line breaks from tokens read from `kube_token_file` or `kube_token_command`, and rejects a token that contains only line breaks.

### Changes in Fluent Bit v5.2.2

Version `5.2.2` adds new limits and checks that can stop Fluent Bit from starting, or reject connections and requests that earlier versions accepted. It also changes how some data is written.

Check these settings before you upgrade, because they can stop Fluent Bit from starting:

- Inputs that set `oauth2.validate` to `true` must also set `oauth2.allowed_audience`, or set `oauth2.allow_any_audience` to `true`. Set `oauth2.allowed_audience` to the `aud` value in the tokens your clients send. See [Incoming `OAuth 2.0` `JWT` validation settings](../administration/configuring-fluent-bit/yaml/pipeline-section.md#incoming-oauth-2.0-jwt-validation-settings).
- An input that sets any other `oauth2.*` setting must also set `oauth2.validate`. Earlier versions started without it and accepted requests without a token. Set it to `true` to validate tokens, or to `false` to keep accepting requests without one.
- An include pattern can have wildcards in at most four path components. See [Includes](../administration/configuring-fluent-bit/yaml/includes-section.md#limits-and-errors).
- A regular expression can't be nested more than 255 levels deep. In a parsers file, a deeper expression stops Fluent Bit from starting. See [Regular expression nesting limit](../pipeline/parsers/regular-expression.md#regular-expression-nesting-limit).
- On Windows, when `event_data_as_map` is on, the [Windows Event Log (winevtlog)](../pipeline/inputs/windows-event-log-winevtlog.md) input requires an `event_template_cache_size` of 65,536 or less.

The following changes affect clients that send data to Fluent Bit:

- Each listener accepts at most 64 connections at the same time by default, for each worker. Fluent Bit closes any further connections, and most inputs don't log it. This affects inputs that accept stream connections, such as [Forward](../pipeline/inputs/forward.md), [TCP](../pipeline/inputs/tcp.md), [Syslog](../pipeline/inputs/syslog.md), [MQTT](../pipeline/inputs/mqtt.md), and the HTTP-based inputs. If you expect more connections, raise `net.max_connections` before you upgrade, or set it to `0` to remove the limit. See [Incoming connection limits](../administration/networking.md#incoming-connection-limits).
- Inputs that don't use the shared HTTP listener, such as Forward, TCP, Syslog, and MQTT, close connections that are idle for 10 minutes. When more than half of the connection limit is in use, they can close connections that are idle for 60 seconds. Earlier versions kept idle connections open. For clients that stay quiet longer, raise `net.io_timeout` and `net.max_connections`.
- The [HTTP](../pipeline/inputs/http.md), [Splunk](../pipeline/inputs/splunk.md), [Elasticsearch](../pipeline/inputs/elasticsearch.md), and [Prometheus remote write](../pipeline/inputs/prometheus-remote-write.md) inputs limit a decompressed request body to four times `http_server.buffer_max_size`, which is `16M` by default. The earlier default was `100M`. Larger requests get a `413` response. To restore the earlier limit, set `http_server.max_decoded_body_size` to `100M`.
- The HTTP, Splunk, and Elasticsearch inputs reject a request with more than 65,536 records or 1,048,576 JSON tokens with a `413` response. An Elasticsearch `index` or `create` operation counts as two records, so the limit is 32,768 of these operations. The HTTP input also rejects URL-encoded forms with more than 16,384 fields. Send smaller batches, or raise `parser.max_records`, `parser.max_json_tokens`, or `parser.max_form_fields`.
- When `enable_health_endpoint` is on, the HTTP input responds with `400` to `GET /health` requests that have a body. Earlier versions responded with `200`. Send health checks without a body.
- The Prometheus remote write input limits the memory used to decode a request, and responds with `400` to a request that exceeds it, without logging anything. The limit is fixed. With 10 short labels and one sample for each series, a request can have about 15,000 series. If your requests are larger, send fewer samples in each one.
- The [OpenTelemetry](../pipeline/inputs/opentelemetry.md) input applies two fixed limits to Protocol Buffers metrics, and responds with `400` over HTTP when a request exceeds one. A data point can lack at most 128 of the attribute keys that its metric's other points use. Resource attributes that repeat for each scope can add up to at most 2 MiB of copies.
- The OpenTelemetry input rejects an `OTLP/GRPC` request that contains more than 1,024 gRPC messages. To accept more, raise `grpc_max_frames`. See [gRPC message count limit](../pipeline/inputs/opentelemetry.md#grpc-message-count-limit).
- HTTP-based inputs close the connection, without a response, for an HTTP/1 request that has a `Transfer-Encoding` value other than `chunked`, or that has both `Transfer-Encoding` and `Content-Length` headers. See [Request body framing](../administration/configuring-fluent-bit/yaml/pipeline-section.md#request-body-framing).

The following changes affect the data that Fluent Bit writes or sends:

- The [Elasticsearch](../pipeline/outputs/elasticsearch.md#index-name-formatting) and [OpenSearch](../pipeline/outputs/opensearch.md#index-name-formatting) outputs drop a chunk, without retrying it, when a formatted index name is longer than 255 bytes. Check long `index` and `logstash_prefix` values, and prefixes that come from record keys.
- `NaN` and infinite values are always written as `null` in JSON, and `json.convert_nan_to_null` has no effect. Earlier versions could write `nan`, `inf`, and `-inf`, which aren't valid JSON.
- The [content modifier](../pipeline/processors/content-modifier.md) processor's `convert` action writes floating-point numbers as strings in their shortest form. For example, the number `3.3` becomes `3.3` instead of `3.2999999999999998`.
- The [Multiline](../pipeline/filters/multiline-stacktrace.md#partial-message-limits) filter, in `partial_message` mode, splits a message that exceeds `multiline_buffer_limit`, `2MB` by default, into several records. It also joins at most 1,024 messages at the same time. To change the limits, set `multiline_buffer_limit` in the `service` section and `partial_message.max_pending` in the filter.
- The [Plot](../pipeline/outputs/plot.md#default-filename) output, when `file` isn't set, replaces `/` and a leading `.` in the tag with `_` to create the filename. If other tools read these files, update their paths.
- When the [Amazon S3](../pipeline/outputs/s3.md#requests-to-pre-signed-urls) output uses `authorization_endpoint_url`, it requests the URL to cancel a multipart upload from `/multipart_abort_presigned_url/` instead of `/multipart_upload_presigned_url/`. Make sure that your authorization endpoint serves this route.

## Fluent Bit v5.1

### Debian and Ubuntu package upgrades restart the service

Upgrading the `fluent-bit` package on Debian or Ubuntu now runs `systemctl daemon-reload` and restarts the service as part of the upgrade, but only when the service is already running on a host that uses `systemd`. A stopped service stays stopped, and installing the package for the first time doesn't start it. If an unplanned restart isn't safe, stop the service before upgrading and start it again afterward. See [Debian](downloads/linux/debian.md#upgrade-fluent-bit) and [Ubuntu](downloads/linux/ubuntu.md#upgrade-fluent-bit).

### Syslog output `mode` accepts `tls` and `dtls`

The [Syslog output](../pipeline/outputs/syslog.md) `mode` setting now accepts `tls` and `dtls`, both of which automatically enable TLS, in addition to the existing `tcp` and `udp` values. Existing configurations that pair `mode: tcp` with a separate `tls: on` setting are unaffected.

### Input rate metrics and rate gate

All input plugins now measure their own ingestion rate and can optionally pause when that rate is too high. Rate measurement is always on and exposes new `fluentbit_input_rate_bytes` and `fluentbit_input_rate_records` metrics. The `rate_window` setting controls the time window used to measure this byte and record rate, and defaults to `1s`. The rate gate itself is opt-in: set `rate_gate` to `true` and configure `rate_gate.max_bytes` or `rate_gate.max_records` to pause ingestion once it exceeds a threshold, with `rate_gate.backpressure` and `rate_gate.resume_ratio` controlling how the effective limit and resume behavior work. See [Rate metrics and rate limiting for inputs](../administration/configuring-fluent-bit/yaml/pipeline-section.md#rate-metrics-and-rate-limiting-for-inputs) and [per-input buffering settings](../pipeline/buffering.md#per-input-settings) for details.

No action is required unless you want to opt in to the new rate gate.

### 64-bit timestamp handling beyond 2038

Event timestamps at or after the 2038 32-bit `time_t` rollover now round-trip correctly through the internal msgpack `EventTime` encoding that Fluent Bit uses. On platforms where `time_t` is still 32-bit, timestamps remain bound by that platform's range.

### `tls.verify_client_cert` applies even when `tls.verify` is off

In v5.1.2 and earlier, setting `tls.verify_client_cert on` had no effect on a listener that also set `tls.verify off`. Fluent Bit never asked the client for a certificate and accepted any client that connected, despite the option requesting mutual TLS (`mTLS`).

In v5.1.3 and later, enabling `tls.verify_client_cert` always forces certificate validation for that listener. Fluent Bit logs a warning when you combine it with `tls.verify off`, and clients that don't present a certificate signed by the configured CA are rejected.

Review any input plugin that sets both options. If you rely on accepting clients without a certificate, remove `tls.verify_client_cert` from that input before you upgrade. If you intended `mTLS`, no change is required, and the listener starts enforcing it.

## Fluent Bit v5.0

### `hot_reloaded_times` metric type change

The internal metric `fluentbit_hot_reloaded_times` has changed from a gauge to a counter. The previous gauge registration caused incorrect results when using PromQL functions like `rate()` and `increase()`, which expect counters.

If you have Prometheus dashboards or alerting rules that reference `fluentbit_hot_reloaded_times`, update them to use counter-appropriate PromQL functions (for example, `rate()` or `increase()` instead of gauge-specific functions like `delta()`).

### Shared HTTP listener settings for HTTP-based inputs

The HTTP-based input plugins now use a shared HTTP listener configuration model. In Fluent Bit `v5.0`, the canonical setting names are:

- `http_server.http2`
- `http_server.buffer_chunk_size`
- `http_server.buffer_max_size`
- `http_server.max_connections`
- `http_server.workers`
- `http_server.ingress_queue_event_limit`
- `http_server.ingress_queue_byte_limit`

Legacy per-plugin names such as `http2`, `buffer_chunk_size`, and `buffer_max_size` are still accepted as compatibility aliases, but new configurations should use the `http_server.*` names.

If you tune `http`, `splunk`, `elasticsearch`, `opentelemetry`, or `prometheus_remote_write` inputs, review those sections and migrate to the shared naming so future upgrades are clearer.

### Mutual TLS for input plugins

Input plugins that support TLS now also support `tls.verify_client_cert`. Enable this option to require and validate the client certificate presented by the sender.

If Fluent Bit is the TLS termination point and you need mutual TLS (`mTLS`), add `tls.verify_client_cert on` together with the usual `tls.crt_file` and `tls.key_file` settings.

### New internal logs input

Fluent Bit `v5.0` adds the `fluentbit_logs` input plugin, which mirrors the Fluent Bit internal log stream back into the data pipeline as structured log records.

Use this input if you want to forward Fluent Bit diagnostics to another destination, filter them, or store them alongside the rest of your telemetry.

### Emitter backpressure with filesystem storage

The internal emitter plugin, used by filters such as `rewrite_tag`, now automatically enables `storage.pause_on_chunks_overlimit` when filesystem storage is in use and that option hasn't been explicitly configured.

Previously, the emitter could accumulate chunks beyond the `storage.max_chunks_up` limit. Pipelines that use `rewrite_tag` or other emitter-backed filters with filesystem storage will now pause when the configured storage limit is reached.

If you rely on the previous unlimited accumulation behavior, explicitly set `storage.pause_on_chunks_overlimit off` on the relevant input. Otherwise, review your `storage.max_chunks_up` value to ensure it's tuned for your expected throughput.

### More `OAuth 2.0` coverage

Fluent Bit `v5.0` expands `OAuth 2.0` support in both directions:

- HTTP-based inputs can validate incoming bearer tokens using `oauth2.validate`, `oauth2.issuer`, and `oauth2.jwks_url`.
- The HTTP output can acquire access tokens with `oauth2.enable` and supports `basic`, `post`, and `private_key_jwt` client authentication.

If you previously handled authentication outside Fluent Bit for these cases, review the plugin pages for the new built-in options.

### Forward output: `retain_metadata_in_forward_mode` default changed to `true`

Starting in Fluent Bit v5.0.4, the `forward` output plugin's `retain_metadata_in_forward_mode` option defaults to `true` (previously `false`). When `true`, Fluent Bit embeds event metadata into the Forward protocol payload using the extended MessagePack format.

Fluentd receivers don't understand this format and will reject events with a warning similar to:

```text
[input1] skip invalid event: host="..." tag="..." time=[..., {}] record={...}
```

If you send data from Fluent Bit to a Fluentd aggregator using the `forward` output, explicitly set `retain_metadata_in_forward_mode false` to restore the previous behavior:

{% tabs %}
{% tab title="YAML" %}

```yaml
pipeline:
  outputs:
    - name: forward
      match: "*"
      host: fluentd-host
      port: 24224
      retain_metadata_in_forward_mode: false
```

{% endtab %}
{% tab title="Classic" %}

```text
[OUTPUT]
    Name    forward
    Match   *
    Host    fluentd-host
    Port    24224
    Retain_Metadata_In_Forward_Mode false
```

{% endtab %}
{% endtabs %}

For more details, see [GitHub issue #11877](https://github.com/fluent/fluent-bit/issues/11877).

For a broader overview of user-visible additions in this release, see [What's new in Fluent Bit v5](whats-new-in-fluent-bit-v5.md).

## Fluent Bit v4.2

### Vivo exporter output plugin

The HTTP endpoint paths exposed by the Vivo exporter output plugin have changed. All endpoints now follow an `/api/v1/` prefix:

| Signal | Endpoint |
| --- | --- |
| Logs | `/api/v1/logs` |
| Metrics | `/api/v1/metrics` |
| Traces | `/api/v1/traces` |
| Internal metrics | `/api/v1/internal/metrics` |

If you have tooling or dashboards that query the Vivo exporter HTTP endpoints directly, update the endpoint paths accordingly.

## Fluent Bit v4.0

### Package support for older Linux distributions

Official binary packages are no longer produced for the following Linux distributions:

- Ubuntu 16.04 (`Xenial`)
- Ubuntu 18.04 (`Bionic`)
- Ubuntu 20.04 (`Focal`)

Users on these platforms should upgrade their OS or build Fluent Bit from source.

### Kafka plugin support on older platforms

The Kafka input and output plugins are disabled in official packages for CentOS 7 and Amazon Linux 2 (ARM64). This is due to a Kafka library (`librdkafka`) update that requires a newer glibc version than these platforms provide.

Users who need Kafka support on these platforms must build Fluent Bit from source against a compatible version of `librdkafka`.

## Fluent Bit v3.0

### HTTP/2 enabled by default for HTTP-based input plugins

The following input plugins now have HTTP/2 support enabled by default (`http2 true`):

- `opentelemetry`
- `splunk`
- `elasticsearch`
- `http`

These plugins transparently support both HTTP/1.1 and HTTP/2 connections. If your clients don't support HTTP/2, or if you have a reverse proxy or load balancer that doesn't handle HTTP/2 correctly, add `http2 off` to the affected input plugin configuration section.

## Fluent Bit v2.0

### TLS library

mbedTLS is no longer supported as a TLS backend. All TLS connections now use OpenSSL. If you compile Fluent Bit from source and previously linked against mbedTLS, you must now link against OpenSSL. Official binary packages already use OpenSSL.

## Fluent Bit v4.0+

By default, configuration files use YAML syntax and the `.yaml` file extension. 

You may need to update your custom deployments to either use YAML configuration files
or switch back to using legacy configuration in the arguments to the Fluent Bit binary.

In Linux environments, you must override the systemd unit to specify `-c <legacy config file>`.

Similarly, in Windows and macOS container environments, the default launch command uses YAML configuration files
by default.

## Fluent Bit v1.9.9

The `td-agent-bit` package is no longer provided after this release. Users should switch to the `fluent-bit` package.

## Fluent Bit v1.6

If you are migrating from previous version of Fluent Bit, review the following important changes:

### Tail input plugin

By default, the tail input plugin follows a file from the end after the service starts, instead of reading it from the beginning. Every file found when the plugin starts is followed from it last position. New files discovered at runtime or when files rotate are read from the beginning.

To keep the old behavior, set the option `read_from_head` to `true`.

### Stackdriver output plugin

The `project_id` of [resource](https://docs.cloud.google.com/logging/docs/reference/v2/rest/v2/MonitoredResource) in [LogEntry](https://docs.cloud.google.com/logging/docs/reference/v2/rest/v2/LogEntry) sent to Google Cloud Logging would be set to the `project_id` rather than the project number. To learn the difference between Project ID and project number, see [Creating and managing projects](https://docs.cloud.google.com/resource-manager/docs/creating-managing-projects#before_you_begin).

If you have existing queries based on the resource's `project_id,` update your query accordingly.

## Fluent Bit v1.5

The migration from v1.4 to v1.5 is pretty straightforward.

- The `keepalive` configuration mode has been renamed to `net.keepalive`. Now, all Network I/O keepalive is enabled by default. To learn more about this and other associated configuration properties read the [Networking Administration](https://docs.fluentbit.io/manual/administration/networking#connection-keepalive) section. - If you use the Elasticsearch output plugin, the default value of `type` [changed from `flb_type` to `_doc`](https://github.com/fluent/fluent-bit/commit/04ed3d8104ca8a2f491453777ae6e38e5377817e#diff-c9ae115d3acaceac5efb949edbb21196). Many versions of Elasticsearch tolerate this, but Elasticsearch v5.6 through v6.1 require a `type` without a leading underscore. See the [Elasticsearch output plugin documentation FAQ entry](https://docs.fluentbit.io/manual/pipeline/outputs/elasticsearch#mapping-type-names-cant-start-with-underscores) for more.

## Fluent Bit v1.4

If you are migrating from Fluent Bit v1.3, there are no breaking changes.

## Fluent Bit v1.3

If you are migrating from Fluent Bit v1.2 to v1.3, there are no breaking changes. If you are upgrading from an older version, review the following incremental changes:

## Fluent Bit v1.2

### Docker, JSON, parsers, and decoders

Fluent Bit v1.2 fixed many issues associated with JSON encoding and decoding.

For example, when parsing Docker logs, it's no longer necessary to use decoders. The new Docker parser looks like this:

```text
[PARSER]
  Name        docker
  Format      json
  Time_Key    time
  Time_Format %Y-%m-%dT%H:%M:%S.%L
  Time_Keep   On
```

### Kubernetes filter

Fluent Bit made improvements to Kubernetes Filter handling of string-encoded `log` messages. If the `Merge_Log` option is enabled, it will try to handle the log content as a JSON map, if so, it will add the keys to the root map.

In addition, fixes and improvements were made to the `Merge_Log_Key` option. If a merge log succeed, all new keys will be packaged under the key specified by this option. A suggested configuration is as follows:

```text
[FILTER]
  Name Kubernetes
  Match kube.*
  Kube_Tag_Prefix kube.var.log.containers.
  Merge_Log On
  Merge_Log_Key log_processed
```

As an example, if the original log content is the following map:

```json
{"key1": "val1", "key2": "val2"}
```

the final record will be composed as follows:

```json
{"log": "{\"key1\": \"val1\", \"key2\": \"val2\"}", "log_processed": { "key1": "val1", "key2": "val2" } }
```

## Fluent Bit v1.1

If you are upgrading from Fluent Bit 1.0.x or earlier, review the following relevant changes when switching to Fluent Bit v1.1 or later series:

### Kubernetes filter

Fluent Bit introduced a new configuration property called `Kube_Tag_Prefix` to help Tag prefix resolution and address an unexpected behavior in previous versions.

During the `1.0.x` release cycle, a commit in the Tail input plugin changed the default behavior on how the Tag was composed when using the wildcard for expansion generating breaking compatibility with other services. Consider the following configuration example:

```text
[INPUT]
  Name tail
  Path /var/log/containers/*.log
  Tag kube.*
```

The expected behavior is that Tag will be expanded to:

```text kube.var.log.containers.apache.log ```

The change introduced in the 1.0 series switched from absolute path to the base filename only:

```text kube.apache.log ```

The Fluent Bit v1.1 release restored the default behavior and now the Tag is composed using the absolute path of the monitored file.

Having absolute path in the Tag is relevant for routing and flexible configuration where it also helps to keep compatibility with Fluentd behavior.

This behavior switch in Tail input plugin affects how Filter Kubernetes operates. When the filter is used it needs to perform local metadata lookup that comes from the file names when using Tail as a source. With the new `Kube_Tag_Prefix` option you can specify the prefix used in the Tail input plugin. For the previous configuration example the new configuration will look like:

```text
[INPUT]
  Name tail
  Path /var/log/containers/*.log
  Tag kube.*

[FILTER]
  Name kubernetes
  Match *
  Kube_Tag_Prefix kube.var.log.containers.
```

The proper value for `Kube_Tag_Prefix` must be composed by Tag prefix set in Tail
input plugin plus the converted monitored directory replacing slashes with dots.
