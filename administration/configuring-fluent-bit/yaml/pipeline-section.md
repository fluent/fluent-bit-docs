# Pipeline

The `pipeline` section of YAML configuration files defines the flow of how data is collected, processed, and sent to its final destination. This section contains the following subsections:

- [`inputs`](#inputs): Configures input plugins.
- [`filters`](#filters): Configures filters.
- [`outputs`](#outputs): Configures output plugins.


{% hint style="info" %}

Unlike filters, processors and parsers aren't defined within a unified section of YAML configuration files and don't use tag matching. Instead, each input or output plugin defined in the configuration file can have a `parsers` key and a `processors` key to configure the parsers and processors for that specific plugin.

{% endhint %}

## Syntax

The `pipeline` section of a YAML configuration file uses the following syntax:

```yaml
pipeline:
    inputs:
        ...
    filters:
        ...
    outputs:
        ...
```

Each of the subsections for `inputs`, `filters`, and `outputs` constitutes an array of maps that has the parameters for each. Most properties are either strings or numbers and can be defined directly.

For example:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:
    inputs:
        - name: tail
          path: /var/log/example.log
          parser: json

          processors:
              logs:
                  - name: record_modifier

    filters:
        - name: grep
          match: '*'
          regex: key pattern

    outputs:
        - name: stdout
          match: '*'
```

{% endtab %}
{% endtabs %}


{% hint style="info" %}

It's possible to define multiple `pipeline` sections, but they won't operate independently. Instead, Fluent Bit merges all defined pipelines into a single pipeline internally.

{% endhint %}

### Empty values

A setting is empty when its value is an empty string, such as `tag: ""`, or when the key has no value, such as `tag:`. A value from an environment variable that's unset or set to an empty string is also empty. YAML null values such as `~` and `null` aren't empty: Fluent Bit uses them as literal strings.

Settings that Fluent Bit handles for every input or output plugin can't be empty. These include `alias`, `log_level`, `net.*` settings, and on/off settings such as `tls.verify`. For inputs, they also include `tag`, `mem_buf_limit`, and `storage.type`, and for outputs, `workers`. `oauth2.*` settings can't be empty either, except on the `http` output. On inputs and outputs that run an HTTP listener, such as the `http` input and the `prometheus_exporter` output, the [shared HTTP listener settings](#shared-http-listener-settings-for-inputs) and their aliases can't be empty.

An empty value for one of these settings stops Fluent Bit from starting, or halts a [hot reload](../../hot-reload.md) and keeps the running configuration. Fluent Bit logs:

```text
[error] [config] dummy: configuration property 'tag' has an empty value
[error] [config] could not configure property 'tag' on input plugin with section name 'dummy'
```

The following settings accept an empty value:

- `host` and `port`, and the input `listen` setting. Fluent Bit uses the plugin's default.
- `tls.*` settings that take a path or a string, such as `tls.ca_file`.
- The output `retry_limit` setting. Fluent Bit uses a limit of `1`.
- The output `match` setting. If the output also sets `match_regex`, Fluent Bit routes records by `match_regex` alone. Otherwise, if the configuration has one input and one output, the output receives all records. In any other case, the output receives no records, and Fluent Bit logs a `NO match` warning.
- Plugin-specific settings. Fluent Bit doesn't apply the setting's default value, so the result depends on the plugin: some plugins use their own default, and others use the empty value. For example, an empty `logstash_prefix` in the `es` output creates index names without a prefix. To use a default value, remove the setting.

## Inputs

The `inputs` section defines one or more [input plugins](../../../pipeline/inputs.md). In addition to the settings unique to each plugin, all input plugins support the following configuration parameters:

| Key | Description |
| --- | ----------- |
| `name` | Name of the input plugin. Defined as subsection of the `inputs` section. |
| `tag` | Tag name associated to all records coming from this plugin. |
| `log_level` | Set the plugin's logging verbosity level. Allowed values are: `off`, `error`, `warn`, `info`, `debug`, and `trace`. Defaults to the `service` section's `log_level`. |

The `name` parameter is required and defines for Fluent Bit which input plugin should be loaded. The `tag` parameter is required for all plugins except for the `forward` plugin, which provides dynamic tags.

There is no hard-coded limit on the number of input plugins. The practical maximum depends on available system resources such as memory and file descriptors.

### Count log records by tag for inputs

Each input can override the service-wide [`telemetry.metrics.logs.tag_records.enabled`](service-section.md#count-log-records-by-tag) setting with a nested `telemetry` block of its own. An input that doesn't set this block inherits the `service` value.

Only the `enabled` key is valid at the input level. Setting `max_series` or `max_tag_length` on an input is a startup error, because those limits are service-wide.

The following example enables per-tag counting for the whole service and disables it for one noisy input:

```yaml
service:
  telemetry:
    metrics:
      logs:
        tag_records:
          enabled: true

pipeline:
  inputs:
    - name: tail
      tag: app.logs
      path: /var/log/app/*.log

    - name: tail
      alias: high_cardinality
      tag: dynamic.*
      path: /var/log/dynamic/*.log
      telemetry:
        metrics:
          logs:
            tag_records:
              enabled: false
```

### Rate metrics and rate limiting for inputs

Available in Fluent Bit version 5.1 and greater.

Every input plugin measures its own ingestion rate, and can optionally pause itself when that rate gets too high. All input plugins support the following settings:

| Key | Description | Default |
| --- | ----------- | ------- |
| `rate_window` | Time window used to measure the ingestion rate, such as `1s`, `1m`, or `1h`. Whatever window you choose, the resulting rate is always published in per-second units. | `1s` |
| `rate_gate` | Enable the rate gate, which pauses ingestion while the measured rate exceeds the configured limits. | `false` |
| `rate_gate.max_bytes` | Maximum ingestion rate in bytes per second. Set to `0` to leave the byte rate unlimited. This value must follow [unit size](../../configuring-fluent-bit.md#unit-sizes) specifications. | `0` |
| `rate_gate.max_records` | Maximum ingestion rate in records per second. Set to `0` to leave the record rate unlimited. | `0` |
| `rate_gate.backpressure` | Lower the effective limits while the input has busy chunks, pending delivery retries, or routes that an output's throttle cooldown is holding. | `true` |
| `rate_gate.resume_ratio` | Fraction of the effective limit that the measured rate must fall to before ingestion resumes. Accepts a value greater than `0` and less than or equal to `1`. | `0.80` |

Rate measurement is always active, and publishes the [`fluentbit_input_rate_bytes` and `fluentbit_input_rate_records`](../../monitoring.md#v2-metrics) metrics. The rate gate is opt-in and takes effect only when you enable `rate_gate` and set at least one of `rate_gate.max_bytes` or `rate_gate.max_records` to a non-zero value. A limit of `0` is unlimited.

When the gate is enabled and either the measured byte rate or record rate exceeds its limit, Fluent Bit pauses the input, logs a warning, and schedules a one-shot timer to reevaluate the rate. The input resumes only when both measured rates are no greater than their respective effective limits multiplied by `rate_gate.resume_ratio`. Limits set to `0` are unlimited and are excluded from both checks. This gap between the pause and resume thresholds keeps an input at the limit from repeatedly pausing and resuming.

While `rate_gate.backpressure` is enabled, the limits you configure aren't applied directly. Fluent Bit divides each limit by the number of busy chunks, plus retry attempts, plus routes that an output's [throttle](../../scheduling-and-retries.md#throttling) cooldown is holding, plus one. Retry attempts count every failed flush that's waiting for a retry, so a chunk whose flush to one output failed three times adds three. A busy chunk with one or more held routes counts once for each held route instead of once as a busy chunk, even if its routes to other outputs are still in progress. Retry attempts for that chunk are still counted. An input with no pending work is held to the full limit, while an input whose destination is backed up is held to a progressively smaller share of it, which slows ingestion before chunks accumulate. Set `rate_gate.backpressure` to `false` to apply the configured limits as fixed values instead.

The following example limits an HTTP input to 5MB per second, measured over a five-second window:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:
  inputs:
    - name: http
      listen: 0.0.0.0
      port: 8888
      rate_window: 5s
      rate_gate: true
      rate_gate.max_bytes: 5M
```

{% endtab %}
{% endtabs %}

### Shared HTTP listener settings for inputs

Some HTTP-based input plugins share the same listener implementation and support the following common settings in addition to their plugin-specific parameters:

These settings are shared by HTTP-based inputs such as `http`, `splunk`,
`elasticsearch`, `opentelemetry`, and `prometheus_remote_write`.
Use these keys the same way across those plugins.

If a plugin page shows one of the `http_server.*` keys in its configuration
table, it is documenting one of these shared listener settings, not a
plugin-specific behavior.

| Key | Description | Default |
| --- | ----------- | ------- |
| `http_server.http2` | Enable HTTP/2 support for the input listener. | `true` |
| `http_server.buffer_max_size` | Set the maximum size of the HTTP request buffer. In v5.2 or later, the `opentelemetry` input defaults to 64 MiB instead. | `4M` |
| `http_server.max_decoded_body_size` | Set the maximum size of a request body after automatic decompression. When this key isn't set, the limit is four times `http_server.buffer_max_size`, except on the `opentelemetry` input, which uses a different default. `0` selects `100M`, for every input. Introduced in v5.2. See [Request body decompression](#request-body-decompression). | `16M` |
| `http_server.buffer_chunk_size` | Set the allocation chunk size used for the HTTP request buffer. | `512K` |
| `http_server.http1_max_header_size` | Set the maximum size of an HTTP/1 request line and headers, including the line-ending characters. Uses binary units: `K`, `KB`, and `KiB` all mean 1,024 bytes, and `M`/`G` scale the same way. `0` selects the default. The `http_server.buffer_max_size` limit still applies. Supported in v5.2 or later. See [Request header limits](#request-header-limits). | `32KiB` |
| `http_server.http1_buffer_limit` | Set the total size of HTTP/1 request data that an input holds while it receives requests, counted across all its connections and workers. Uses the same binary units as `http_server.http1_max_header_size`. `0` selects `256MiB`, or `http_server.buffer_max_size` if that's larger. Introduced in v6.0. See [Request buffer limit](#request-buffer-limit). | `0` |
| `http_server.max_connections` | Set the maximum number of concurrent active HTTP connections, counted across all workers. `0` means unlimited. The separate `net.max_connections` limit also applies, `64` connections for each listener worker by default. See [Incoming connection limits](../../networking.md#incoming-connection-limits). | `0` |
| `http_server.workers` | Set the number of HTTP listener worker threads. | `1` |
| `http_server.ingress_queue_event_limit` | Set the maximum number of deferred ingress queue entries. This setting applies only when the deferred ingress queue is used. See the note after this table. | `8192` |
| `http_server.ingress_queue_byte_limit` | Set the maximum size of the deferred ingress queue. This setting applies only when the deferred ingress queue is used. See the note after this table. | `256M` |
| `http_server.idle_timeout` | Maximum time an idle accepted HTTP connection is kept open. Connections that remain idle beyond this duration are closed. Set to `0` to disable. Accepts time values such as `10s` or `1m`. If the input sets `net.io_timeout` to a value greater than `0s`, that value applies instead. | `10s` |

Fluent Bit uses the deferred ingress queue when `http_server.workers` is greater than `1`, and on the `http` and `opentelemetry` inputs when `oauth2.validate` is `true`, whatever the number of workers. Otherwise, the two `http_server.ingress_queue_*` settings have no effect.

For backward compatibility, some plugins also accept the legacy aliases `http2`, `buffer_max_size`, `buffer_chunk_size`, `max_connections`, and `workers`. The other `http_server.*` keys, such as `http_server.http1_max_header_size`, have no alias and must use the full name.

All inputs that use the shared listener also pause and resume it in response to [backpressure](../../backpressure.md#pause-behavior-for-http-based-inputs). While an input is paused, Fluent Bit accepts and immediately closes incoming connections instead of buffering the requests, so clients must retry.

#### Request header limits

Fluent Bit reads the request line and headers of each HTTP/1 request before it processes the request. The `http_server.http1_max_header_size` limit counts the request line, the headers, and the blank line that ends them. Fluent Bit closes the connection without a response when:

- The request line and headers reach `http_server.http1_max_header_size` without the blank line that ends them. This limit is new in v5.2.
- The request method is longer than 11 bytes, or contains a carriage return or line feed.
- The request target contains a carriage return or line feed.
- The protocol version doesn't start with `HTTP/1.`.

If the request reaches `http_server.buffer_max_size` first, Fluent Bit responds with `413 Request Entity Too Large` and closes the connection. Setting `http_server.http1_max_header_size` higher than `http_server.buffer_max_size` has no effect beyond the buffer limit.

Earlier versions don't enforce a separate header size limit; only `http_server.buffer_max_size`, `4M` by default, bounds the request line and headers. In v5.2 or later, requests whose headers reach the `32KiB` default, for example because of large cookies or tokens, are dropped without a response or a log message. If your clients send large headers, raise `http_server.http1_max_header_size` before you upgrade.

These checks apply to HTTP/1 requests, including HTTP/1.1 requests that ask to upgrade to HTTP/2. Connections that start directly with the HTTP/2 connection preface aren't affected.

Fluent Bit fails to start if `http_server.http1_max_header_size` isn't a number, is negative, or has a suffix other than `K`, `KB`, `KiB`, `M`, `MB`, `MiB`, `G`, `GB`, or `GiB`, and logs `[http_server] invalid http_server.http1_max_header_size`. The suffixes aren't case-sensitive and must follow the number without a space. Fractional values are truncated to whole bytes, and values that truncate to `0` select the default.

#### Request buffer limit

In v6.0 or later, Fluent Bit limits how much HTTP/1 request data an input holds in memory at one time. The `http_server.http1_buffer_limit` limit counts the bytes received for requests that Fluent Bit hasn't finished processing, across all connections and all `http_server.workers` threads of the input. When new data would take the total over the limit, Fluent Bit responds with `503 Service Unavailable` to the connection that sent it and closes that connection. Requests on other connections aren't affected, and clients can retry the rejected request.

The default, `0`, selects `256MiB`, or `http_server.buffer_max_size` if that's larger, so a single request that fits the buffer limit also fits this limit when no other requests are in progress. The limit applies to HTTP/1 requests, including HTTP/1.1 requests that ask to upgrade to HTTP/2. Connections that start directly with the HTTP/2 connection preface aren't counted.

Fluent Bit fails to start if `http_server.http1_buffer_limit` isn't valid under the same rules as `http_server.http1_max_header_size`, and logs `[http_server] invalid http_server.http1_buffer_limit`.

#### Request body framing

Fluent Bit reads the body of an HTTP/1 request by its `Content-Length` header, or by chunked transfer encoding. Fluent Bit closes the connection without a response or a log message when:

- The `Transfer-Encoding` header is empty, appears more than once, or has any value other than `chunked`, such as `gzip`, `identity`, or `gzip, chunked`. The value isn't case-sensitive. To send a compressed body, use the `Content-Encoding` header instead.
- The request has both a `Transfer-Encoding` header and a `Content-Length` header.
- The `Content-Length` header isn't a whole number, such as `-1`, `+9`, or `9, 9`, or the request has more than one `Content-Length` header with different values.
- A `POST` or `PUT` request has neither a `Content-Length` header nor chunked transfer encoding.
- A chunked body is empty, or uses chunk extensions or trailer fields.

These rules apply to HTTP/1 requests, including requests that ask to upgrade to HTTP/2. Connections that start with the HTTP/2 connection preface aren't affected.

The body ends after the number of bytes in `Content-Length`, or after the last chunk of a chunked body. Fluent Bit ignores empty lines before a request line if they end with a carriage return and a line feed. Any other bytes after the body, for example when `Content-Length` is smaller than the body, are read as the start of the next request, as described for pipelined requests in the next paragraph.

Fluent Bit doesn't support HTTP/1.1 pipelining. If a client sends a request before it receives the response to the previous one, Fluent Bit can process the later request late, or drop it without a response. Fluent Bit processes at most one waiting request each time more data arrives, discards requests that follow a request without a body, and drops requests that are still waiting when the connection closes. Wait for each response before you send the next request on the same connection.

#### Request body decompression

In v5.0 or later, these inputs automatically decompress request bodies sent with the `Content-Encoding` header set to `gzip`, `zstd`, or `snappy`, whatever the `http2` setting. In earlier versions, the supported encodings depended on the input and, for some inputs, on the `http2` setting. Requests without a `Content-Encoding` header, or with `identity`, aren't decompressed. `http_server.buffer_max_size` limits the request as received, and `http_server.max_decoded_body_size` limits the body after decompression.

When `http_server.max_decoded_body_size` isn't set, the limit is four times the `http_server.buffer_max_size` value, so it's `16M` with the default `4M` buffer, and it changes when you change the buffer size. This also applies when you set the buffer size with the `buffer_max_size` alias. If your clients send bodies that expand to more than four times the buffer size, set `http_server.max_decoded_body_size` to the largest decompressed size you want to accept. An explicit value is used as is, whatever the buffer size, and `0` selects `100M`.

The `opentelemetry` input applies a different default. When `http_server.max_decoded_body_size` isn't set, the decompressed body is limited to the input's request size limit, which is its `buffer_max_size` value, or 64 MiB if that isn't set. Setting `http_server.max_decoded_body_size` to `0` selects `100M`. The `opentelemetry` input also checks the decompressed body against its `buffer_max_size` value, so it rejects a larger body even when `http_server.max_decoded_body_size` is higher.

In v5.2 or later, Fluent Bit rejects a request that it can't decompress, and responds with one of the following statuses:

- `413`: the decompressed body is larger than `http_server.max_decoded_body_size`.
- `503`: Fluent Bit couldn't allocate memory to decompress the body. Clients can retry the request.
- `400`: the body is invalid, or uses an unsupported or stacked encoding, such as `deflate` or `gzip, zstd`.

Earlier versions passed bodies with `deflate` or other unsupported encodings to the input without decompressing them. If your clients send `deflate`, switch them to `gzip`, `zstd`, or `snappy` before you upgrade.

When `oauth2.validate` is enabled on the `http` or `opentelemetry` input, Fluent Bit v5.2 or later validates the token before it decompresses the body, so a request without a valid token is rejected with `401` before decompression. In v5.0 and v5.1, Fluent Bit decompressed the body first and validated the token afterward, so unauthenticated requests could still use decompression resources. On the `http` input with `enable_health_endpoint` enabled, `GET /health` requests don't require a token. Fluent Bit responds with `400` to a `GET /health` request that has a body, a `Content-Length` greater than `0`, chunked transfer encoding, or any `Content-Encoding` header, without decompressing the body. A request with another `Transfer-Encoding` value is closed without a response, as described in [Request body framing](#request-body-framing). This check applies whether or not `oauth2.validate` is enabled.

The `splunk`, `elasticsearch`, and `prometheus_remote_write` inputs also check each request before they decompress its body. The `splunk` input checks the `HEC` token when `splunk_token` is set, the method, the endpoint, and, on the raw endpoints, that a `Content-Type` header is present. The `elasticsearch` input checks the method, the `/_bulk` endpoint, and that the `Content-Type` header is `application/x-ndjson` or `application/json`. The `prometheus_remote_write` input checks the method and, when `uri` is set, the request path. Fluent Bit answers a request that fails one of these checks with an error status, `400`, `401`, or `403`, without decompressing its body.

In v6.0 or later, Fluent Bit runs these checks on an HTTP/1 request as soon as its headers are complete. When a check fails, Fluent Bit sends the error status and closes the connection without waiting for the body. On the `http` input, this applies when `oauth2.validate` or `enable_health_endpoint` is enabled, and on the `opentelemetry` input when `oauth2.validate` is enabled. For HTTP/2 requests, and in earlier versions, Fluent Bit receives each whole request before it checks it, so `http_server.buffer_max_size` still limits a request that's rejected.

#### Request parser limits

The `http`, `elasticsearch`, and `splunk` inputs limit how much content they parse from a single request. These limits apply in addition to the size limits, so a request that's smaller than `http_server.buffer_max_size` can still exceed them.

| Key | Description | Inputs | Default |
| --- | ----------- | ------ | ------- |
| `parser.max_json_tokens` | Set the maximum number of JSON tokens in a request. Each object, array, key, and value counts as one token, including nested ones. For example, `{"a":1,"b":2}` has five tokens. The highest effective limit is `16MiB`, even if you set a higher value. | `http`, `elasticsearch`, `splunk` | `1MiB` |
| `parser.max_records` | Set the maximum number of records in a JSON request. Each element of a top-level array counts as one record, and so does each top-level object outside an array. | `http`, `elasticsearch`, `splunk` | `64KiB` |
| `parser.max_form_fields` | Set the maximum number of fields, separated by `&`, in an `application/x-www-form-urlencoded` request. A trailing `&` counts as an extra field. | `http` | `16KiB` |

The values are counts, not sizes in bytes. The suffixes are binary multipliers: `K`, `KB`, and `KiB` all mean 1,024, and `M` and `G` scale the same way. The default `parser.max_records` value, `64KiB`, is 65,536 records. Values must be positive whole numbers up to `2147483647`, and these limits can't be turned off. With an invalid value, Fluent Bit doesn't start, and logs an error such as `parser.max_records must be a positive count up to 2147483647`.

When a request exceeds a limit, the input responds with `413` and discards the whole request, including the records within the limit. The `splunk` input also logs the warning `JSON payload exceeds the parser limits, skipping`. The `http` and `elasticsearch` inputs don't log a message. The exception is a `parser.max_json_tokens` value of exactly `2147483647`. With that value, all three inputs respond to a request that has more than `16MiB` tokens with `400` instead of `413`, and log the warning `invalid JSON message, skipping`.

In the `elasticsearch` input, each action line and each document counts as one record. An `index` or `create` operation has both, so the default limit allows 32,768 of these operations in a request. In the `splunk` input, the limits apply only to JSON events. They don't apply to the raw endpoints, such as `/services/collector/raw`, or to requests with the `text/plain` content type.

If your clients send larger batches, reduce the batch size in the client or raise the limits. The following example raises the record and token limits for an `elasticsearch` input:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:
  inputs:
    - name: elasticsearch
      port: 9200
      parser.max_records: 128KiB
      parser.max_json_tokens: 4MiB

  outputs:
    - name: stdout
      match: '*'
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[INPUT]
  Name                    elasticsearch
  Port                    9200
  Parser.Max_Records      128KiB
  Parser.Max_Json_Tokens  4MiB

[OUTPUT]
  Name   stdout
  Match  *
```

{% endtab %}
{% endtabs %}

### Incoming `OAuth 2.0` `JWT` validation settings

The HTTP-based input plugins that support bearer token validation share the following `oauth2.*` settings:

| Key | Description | Default |
| --- | ----------- | ------- |
| `oauth2.validate` | Enable `OAuth 2.0` `JWT` validation for incoming requests. | `false` |
| `oauth2.issuer` | Expected issuer (`iss`) claim. Required when `oauth2.validate` is `true`. | _none_ |
| `oauth2.jwks_url` | `JWKS` endpoint URL used to fetch public keys for token validation. Required when `oauth2.validate` is `true`. Must use HTTPS or HTTP. An HTTP URL logs a warning. See [`JWKS` endpoint security](#jwks-endpoint-security). | _none_ |
| `oauth2.allowed_audience` | Expected audience (`aud`) claim. Required when `oauth2.validate` is `true`, unless `oauth2.allow_any_audience` is `true`. A token's `aud` value, or one of the strings in its `aud` array, must match it exactly. | _none_ |
| `oauth2.allow_any_audience` | Accept tokens for any audience instead of checking `oauth2.allowed_audience`. Can't be combined with `oauth2.allowed_audience`. Fluent Bit logs a warning at startup when it's enabled. | `false` |
| `oauth2.allowed_clients` | Authorized `client_id` or `azp` claim values. This key can be specified multiple times. | _none_ |
| `oauth2.jwks_refresh_interval` | Seconds after a fetch before the next request that needs validation refetches `JWKS` keys. Keys aren't refreshed in the background. | `300` |
| `oauth2.jwks_buffer_max_size` | Maximum size of the `JWKS` HTTP response, including headers and body. Must be between `4096` bytes and `16M`. Uses [unit sizes](../../configuring-fluent-bit.md#unit-sizes). Supported in v5.2 or later. | `1M` |
| `oauth2.jwks_ca_file` | PEM bundle of trusted certificate authorities for an HTTPS `oauth2.jwks_url`. Can't be combined with `oauth2.jwks_ca_path`. | _none_ |
| `oauth2.jwks_ca_path` | Existing OpenSSL hashed directory of trusted certificates for an HTTPS `oauth2.jwks_url`. Can't be combined with `oauth2.jwks_ca_file`. | _none_ |
| `oauth2.jwks_key_thumbprint` | Restrict validation to one RSA signing key by its SHA-256 JWK thumbprint, encoded as unpadded base64url, which is 43 characters long. | _none_ |
| `oauth2.jwks_max_stale` | How long to allow cached keys after the cache expires if a refresh is in progress or fails. Whole seconds, optionally followed by `s`, `m`, `h`, or `d`. `0` disables stale key use. | `0` |
| `oauth2.jwks_response_timeout` | Time limit for receiving the `JWKS` HTTP response after the request is sent. Must be between `1s` and `300s`. Supported in v5.2 or later. See [`JWKS` fetch limits](#jwks-fetch-limits). | `30s` |

These settings apply only when `oauth2.validate` is `true`. If you configure any other `oauth2.*` setting and leave out `oauth2.validate`, Fluent Bit doesn't start. It logs an error that names one of the settings, such as `'oauth2.issuer' is set but oauth2.validate is not enabled`. To fix it, do one of the following:

- To validate tokens, set `oauth2.validate` to `true`.
- To accept requests without a token, remove the `oauth2.*` settings, or keep them and set `oauth2.validate` to `false`. With an explicit `false`, Fluent Bit starts and logs a warning that the other settings aren't applied.

The `--dry-run` option detects a missing `oauth2.validate`. If the new configuration for a [hot reload](../../hot-reload.md) leaves it out, the reload is halted and the previous pipeline keeps running.

When validation is enabled, requests without a valid `Authorization: Bearer <token>` header are rejected. On the `http` input, `GET /health` requests are exempt when `enable_health_endpoint` is enabled.

When validation is enabled, set either `oauth2.allowed_audience` or `oauth2.allow_any_audience`, but not both. Otherwise, the input fails to start, so Fluent Bit doesn't start. It logs `oauth2.validate requires a non-empty oauth2.allowed_audience` or `configure only one of oauth2.allowed_audience and oauth2.allow_any_audience`, followed by `unable to create oauth2 jwt context`. An empty `oauth2.allowed_audience` value, including an environment variable that resolves to an empty string, stops startup with `configuration property 'oauth2.allowed_audience' has an empty value` instead.

Tokens without an `aud` claim are always rejected. An `aud` claim that's an empty array, that isn't a string or an array, or whose first array element isn't a string is treated as missing. Fluent Bit logs a missing `aud` claim as `OAuth2 validation failed: missing aud claim (rejecting request with 401)` at the `error` level. With `oauth2.allowed_audience`, a token whose `aud` doesn't match is also rejected. Fluent Bit logs it as `OAuth2 validation failed: invalid argument (rejecting request with 401)` at the `error` level, the same message as for some other failed checks, and logs the `Audience mismatch` detail only at the `debug` level. With `oauth2.allow_any_audience` set to `true`, Fluent Bit accepts tokens issued for other services if they pass the other checks, and logs `oauth2.allow_any_audience is enabled; tokens for other audiences may be accepted` at startup. Set `oauth2.allowed_audience` to the `aud` value that your token issuer puts in tokens meant for this input. Enable `oauth2.allow_any_audience` only if you trust every token that the issuer signs, for any service.

The audience settings are checked when the input starts and by the `--dry-run` option. A [hot reload](../../hot-reload.md) checks them before it stops the previous pipeline, so a reload with an audience setting that's empty, not set, or conflicting is halted, and the previous pipeline keeps running.

#### `JWKS` endpoint security

{% hint style="warning" %}
Use HTTPS for `oauth2.jwks_url` on the [HTTP](../../../pipeline/inputs/http.md) and [OpenTelemetry](../../../pipeline/inputs/opentelemetry.md) inputs. HTTP can't authenticate the server that supplies the signing keys. Anyone who can change the response can substitute keys and make the input accept forged tokens. Enabling TLS on the input listener doesn't protect the outgoing request for keys.
{% endhint %}

Existing HTTP URLs continue to work without an opt-in setting. With validation enabled, Fluent Bit logs `oauth2.jwks_url uses insecure HTTP` at startup, during `--dry-run` and [hot reload](../../hot-reload.md), and on every HTTP fetch, including retries. Cache hits don't trigger this warning. Fluent Bit rejects schemes other than HTTP and HTTPS, even if the URL includes a port, and logs `oauth2.jwks_url must use HTTPS or HTTP`.

To migrate, replace `oauth2.jwks_url: http://idp.example.com/keys` with the issuer's HTTPS endpoint, such as `oauth2.jwks_url: https://idp.example.com/keys`. Fluent Bit verifies the certificate chain and hostname and never falls back to HTTP.

If the issuer uses a private certificate authority (CA), set either `oauth2.jwks_ca_file` or `oauth2.jwks_ca_path` on the input. Setting both is an error. If you omit both, Fluent Bit checks the `SSL_CERT_FILE` environment variable first, then `SSL_CERT_DIR`, and uses the system trust store if both are empty or unset. A CA setting or one of these environment variables replaces the system trust store for this connection. For an HTTPS URL, `oauth2.jwks_ca_path` and `SSL_CERT_DIR` must name an existing directory.

To trust only one RSA signing key, obtain its JWK thumbprint (RFC 7638) through an independent trusted channel and set `oauth2.jwks_key_thumbprint`. Fluent Bit ignores the other keys in the key set. If no key matches, Fluent Bit logs `no eligible signing keys in JWKS` and rejects every token until a later refresh returns the matching key. Only one key can be pinned, so a key rotation interrupts validation. Before you change the thumbprint, tokens signed with the new key are rejected. After the change, tokens signed with the old key are rejected, even if they haven't expired. Coordinate the change with the issuer. Omit this setting to follow key rotation at the verified endpoint.

Fluent Bit checks `oauth2.jwks_url`, `oauth2.jwks_key_thumbprint`, and, for an HTTPS URL, the CA settings when the input starts and with the `--dry-run` option, without contacting the endpoint. An invalid value stops Fluent Bit from starting. A [hot reload](../../hot-reload.md) with an invalid value is halted, and the previous pipeline keeps running.

#### `JWKS` fetch limits

The `oauth2.jwks_buffer_max_size` and `oauth2.jwks_response_timeout` limits are checked only when `oauth2.validate` is `true`. Size values use decimal units, so `1M` is 1,000,000 bytes. Time values are whole seconds: a plain number, or a number followed by `s`, `m`, `h`, or `d`, in either case. Fractions are truncated, and other suffixes are ignored, so `30ms` means 30 seconds. `oauth2.jwks_max_stale` is stricter: a fraction or another suffix stops Fluent Bit from starting.

An out-of-range value stops Fluent Bit from starting. The `--dry-run` option detects out-of-range values, and a [hot reload](../../hot-reload.md) with one is halted while the previous pipeline keeps running.

Fluent Bit checks the URL at startup but contacts the endpoint only when it needs keys. A request with an RS256 token and a `kid` header triggers a fetch if no key set has been fetched yet or `oauth2.jwks_refresh_interval` seconds have elapsed since the last successful fetch. Malformed tokens, tokens without `kid`, and tokens that use another algorithm are rejected without a fetch. While the cache is current, a token whose `kid` isn't in it is rejected without a fetch, so a new signing key is accepted only after the next refresh.

One HTTP worker per input fetches keys at a time, and a slow endpoint delays other requests on that worker. Other workers of the same input that need keys wait for the fetch, up to `oauth2.jwks_response_timeout`, unless `oauth2.jwks_max_stale` lets them use cached keys. Other inputs continue to run. The `oauth2.jwks_response_timeout` clock starts after the request is sent, so DNS resolution, connection setup, and the TLS handshake aren't included.

A successful refresh replaces the entire cached key set. A valid empty `keys` array removes all previous keys. Fluent Bit skips keys that aren't RSA keys and RSA keys without a `kid`. A key without `kty`, a malformed RSA key, or two keys with the same `kid` make the whole response malformed. If a fetch fails or the response is malformed, Fluent Bit keeps the previous set and retries at most once per second as requests arrive.

By default, validation fails if fresh keys are unavailable. The [HTTP](../../../pipeline/inputs/http.md) input responds with `401`. The [OpenTelemetry](../../../pipeline/inputs/opentelemetry.md) input responds with `401`, or with gRPC status `16` (`UNAUTHENTICATED`) for gRPC requests.

To keep using cached keys briefly during a refresh or after a failure, set `oauth2.jwks_max_stale` to a duration such as `30s`. This period starts when the cache expires. Retries don't extend it. Allowing stale keys can delay revocation, so leave the default of `0` if you need to stop using keys as soon as the cache expires.

### Example input configuration

The following is an example of an `inputs` section that contains a `cpu` plugin.

```yaml
pipeline:
    inputs:
        - name: cpu
          tag: my_cpu
```

## Filters

The `filters` section defines one or more [filters](../../../pipeline/filters.md). In addition to the settings unique to each filter, all filters support the following configuration parameters:

| Key | Description |
| --- | ----------- |
| `name` | Name of the filter plugin. Defined as a subsection of the `filters` section. |
| `match` | A pattern to match against the tags of incoming records. It's case-sensitive and supports the star (`*`) character as a wildcard. |
| `match_regex` | A regular expression to match against the tags of incoming records. Use this option if you want to use the full regular expression syntax. |
| `log_level` | Set the plugin's logging verbosity level. Allowed values are: `off`, `error`, `warn`, `info`, `debug`, and `trace`. Defaults to the `service` section's `log_level`. |

The `name` parameter is required and lets Fluent Bit know which filter should be loaded. One of either the `match` or `match_regex` parameters is required. If both are specified, `match_regex` takes precedence.

There is no hard-coded limit on the number of filter plugins. The practical maximum depends on available system resources such as memory.

### Example filter configuration

The following is an example of a `filters` section that contains a `grep` plugin:

```yaml
pipeline:
    filters:
        - name: grep
          match: '*'
          regex: log aa
```


## Outputs

The `outputs` section defines one or more [output plugins](../../../pipeline/outputs.md). In addition to the settings unique to each plugin, all output plugins support the following configuration parameters:

| Key | Description |
| --- | ----------- |
| `name` | Name of the output plugin. Defined as a subsection of the `outputs` section. |
| `match` | A pattern to match against the tags of incoming records. It's case-sensitive and supports the star (`*`) character as a wildcard. |
| `match_regex` | A regular expression to match against the tags of incoming records. Use this option if you want to use the full regular expression syntax. |
| `log_level` | Set the plugin's logging verbosity level. Allowed values are: `off`, `error`, `warn`, `info`, `debug`, and `trace`. The output log level defaults to the `service` section's `log_level`. |

Fluent Bit has no hard-coded limit on the number of output plugins. The routing `bitmask` is dynamically sized at startup based on the number of configured output plugins. The practical maximum depends on available system resources such as memory and file descriptors.

### Outgoing `OAuth 2.0` client credentials settings

Output plugins that support outgoing `OAuth 2.0` authentication can expose the following shared `oauth2.*` settings:

| Key | Description | Default |
| --- | ----------- | ------- |
| `oauth2.enable` | Enable `OAuth 2.0` client credentials for outgoing requests. | `false` |
| `oauth2.token_url` | Token endpoint URL. | _none_ |
| `oauth2.client_id` | Client ID. | _none_ |
| `oauth2.client_secret` | Client secret. | _none_ |
| `oauth2.scope` | Optional scope parameter. | _none_ |
| `oauth2.audience` | Optional audience parameter. | _none_ |
| `oauth2.resource` | Optional resource parameter. | _none_ |
| `oauth2.authorization_details` | Optional JSON string sent as the `authorization_details` parameter ([RFC 9396](https://www.rfc-editor.org/rfc/rfc9396)) in `OAuth 2.0` token requests. Fluent Bit doesn't validate the JSON. Can't be used with `oauth2.authorization_details_file`: if both are set, the output fails to start. | _none_ |
| `oauth2.authorization_details_file` | Path to a file that contains the `authorization_details` JSON. Fluent Bit reads the file once at startup, trims leading and trailing whitespace, and reuses the value for every token refresh. Fluent Bit doesn't validate the JSON. The output fails to start if the file can't be read or is empty. Can't be used with `oauth2.authorization_details`: if both are set, the output fails to start. | _none_ |
| `oauth2.auth_method` | Client authentication method. Supported values: `basic`, `post`, `private_key_jwt`. | `basic` |
| `oauth2.jwt_key_file` | PEM private key file used with `private_key_jwt`. | _none_ |
| `oauth2.jwt_cert_file` | Certificate file used to derive the `kid` or `x5t` header value for `private_key_jwt`. | _none_ |
| `oauth2.jwt_aud` | Audience to use in `private_key_jwt` assertions. Defaults to `oauth2.token_url` when unset. | _none_ |
| `oauth2.jwt_header` | JWT header claim name used for the thumbprint. Supported values: `kid`, `x5t`. | `kid` |
| `oauth2.jwt_ttl_seconds` | Lifetime in seconds for `private_key_jwt` client assertions. | `300` |
| `oauth2.refresh_skew_seconds` | Seconds before expiry at which to refresh the access token. | `60` |
| `oauth2.timeout` | Timeout for token requests. | `0s` |
| `oauth2.connect_timeout` | Connect timeout for token requests. | `0s` |
| `oauth2.user_agent` | Optional `User-Agent` header to include on `OAuth 2.0` token requests. | _none_ |

#### Token responses

Fluent Bit accepts a token response only when it has the HTTP status `200` and a JSON object body that contains all of these keys:

- `access_token`: the token. Fluent Bit sends it in an `Authorization: Bearer <access_token>` header.
- `token_type`: the type of the token. Fluent Bit requires this key, but always sends the token with the `Bearer` scheme.
- `expires_in`: the lifetime of the token in seconds, as a JSON number without a decimal point or exponent, such as `3600`, or as a string of digits, such as `"3600"`. A value such as `3600.0` or `36e2` is rejected. The value can't be greater than `315360000`, which is 10 years.

Fluent Bit reads the token response, including HTTP headers and body, into a buffer of up to 64 KiB. Only keys of the top-level object are used, so nested objects and arrays, such as the `authorization_details` that some authorization servers return, don't affect which keys are read. Apart from the buffer size, there's no limit on the number of JSON elements in the body.

Fluent Bit treats a token as valid for 90% of its `expires_in` value, and requests a new token `oauth2.refresh_skew_seconds` before that time. The 90% value must be greater than `oauth2.refresh_skew_seconds`. With the default of `60` seconds, `expires_in` must be at least `67`. If you set `oauth2.refresh_skew_seconds` to `0` or less, Fluent Bit uses `60`. If a key appears more than once, Fluent Bit uses the last value. Each `expires_in` value must still meet these requirements.

When Fluent Bit rejects a token response, the output doesn't send the records and retries the flush, as set by the output's `retry_limit` setting. If the response is larger than the 64 KiB buffer, the HTTP client stops reading before Fluent Bit parses the body, and Fluent Bit logs `[http_client] cannot increase buffer` and `[oauth2] cannot issue request, http_do=-1`. If the body isn't valid JSON, Fluent Bit logs `[oauth2] cannot parse payload`. If the body isn't a JSON object, it logs `[oauth2] invalid JSON response`. For other rejections, such as a missing key or an HTTP status other than `200`, Fluent Bit doesn't log the reason. The HTTP output and the OpenTelemetry output over HTTP/1.1 log `could not flush records to <host>:<port> (http_do=-1)`. When the OpenTelemetry output uses HTTP/2 or gRPC, it logs `failed to obtain oauth2 access token`.

#### Authorization details

The following example requests a token scoped by `authorization_details` that are read from a file:

```yaml
pipeline:
  outputs:
    - name: http
      match: '*'
      host: ingest.example.com
      port: 443
      tls: on
      oauth2.enable: true
      oauth2.token_url: https://auth.example.com/oauth2/token
      oauth2.client_id: ${CLIENT_ID}
      oauth2.client_secret: ${CLIENT_SECRET}
      oauth2.scope: ingest
      oauth2.authorization_details_file: /etc/fluent-bit/authorization-details.json
```

### Example output configuration

The following is an example of an `outputs` section that contains a `stdout` plugin:

```yaml
pipeline:
    outputs:
        - name: stdout
          match: 'my*cpu'
```
