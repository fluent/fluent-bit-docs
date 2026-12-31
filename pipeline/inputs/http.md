
# HTTP

{% hint style="info" %}
**Supported event types:** `logs`
{% endhint %}

The _HTTP_ input plugin lets Fluent Bit open an HTTP port that you can then route data to in a dynamic way.

## Configuration parameters

The following table includes both:

- settings specific to the HTTP input plugin
- shared `http_server.*` listener settings that are used by several HTTP-based inputs

For a cross-plugin explanation of the shared listener settings, see
[Shared HTTP listener settings for inputs](../../administration/configuring-fluent-bit/yaml/pipeline-section.md#shared-http-listener-settings-for-inputs).

| Key                                     | Description                                                                                                                                                                                                                                                                    | Default       |
| --------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------- |
| `add_remote_addr`                       | Adds a `REMOTE_ADDR` field to the record. The value of `REMOTE_ADDR` is the client's address, which is extracted from the `X-Forwarded-For` header.                                                                                                                            | `false`       |
| `buffer_chunk_size`                     | This sets the chunk size for incoming JSON messages. These chunks are then stored and managed in the space available by `buffer_max_size`. Compatibility alias for `http_server.buffer_chunk_size`.                                                                            | `512K`        |
| `buffer_max_size`                       | Specify the maximum buffer size to receive a JSON message. Compatibility alias for `http_server.buffer_max_size`.                                                                                                                                                              | `4M`          |
| `enable_health_endpoint`                | Enable a `GET /health` endpoint for this input instance. It returns a JSON response with `status` and `timestamp` fields. `GET /health` requests with a body, a `Content-Length` greater than `0`, chunked transfer encoding, or a `Content-Encoding` header get `400`.        | `false`       |
| `http2`                                 | Enable HTTP/2 support. Compatibility alias for `http_server.http2`.                                                                                                                                                                                                            | `true`        |
| `http_server.max_connections`           | Maximum number of concurrent active HTTP connections. `0` means unlimited.                                                                                                                                                                                                     | `0`           |
| `http_server.http1_buffer_limit`        | Total HTTP/1 request data held across connections and workers. `0` selects `256MiB` or `buffer_max_size`, if larger. Introduced in v6.0. See [Request buffer limit](../../administration/configuring-fluent-bit/yaml/pipeline-section.md#request-buffer-limit).                | `0`           |
| `http_server.workers`                   | Number of HTTP listener worker threads.                                                                                                                                                                                                                                        | `1`           |
| `http_server.ingress_queue_event_limit` | Maximum number of deferred ingress queue entries. Applies only when `http_server.workers` is greater than `1` or `oauth2.validate` is `true`.                                                                                                                                  | `8192`        |
| `http_server.ingress_queue_byte_limit`  | Maximum size of the deferred ingress queue. Applies only when `http_server.workers` is greater than `1` or `oauth2.validate` is `true`.                                                                                                                                        | `256M`        |
| `http_server.max_decoded_body_size`     | Maximum size of a request body after decompression. Defaults to four times `buffer_max_size`. `0` selects `100M`. Introduced in v5.2. See [Request body decompression](../../administration/configuring-fluent-bit/yaml/pipeline-section.md#request-body-decompression).       | `16M`         |
| `listen`                                | The address to listen on.                                                                                                                                                                                                                                                      | `0.0.0.0`     |
| `oauth2.allow_any_audience`             | Accept tokens for any audience. Can't be combined with `oauth2.allowed_audience`. Logs a startup warning.                                                                                                                                                                      | `false`       |
| `oauth2.allowed_audience`               | Expected audience (`aud`) claim. Required when `oauth2.validate` is `true`, unless `oauth2.allow_any_audience` is `true`.                                                                                                                                                      | _none_        |
| `oauth2.allowed_clients`                | Authorized `client_id` or `azp` claim values. Can be specified multiple times.                                                                                                                                                                                                 | _none_        |
| `oauth2.issuer`                         | Expected issuer (`iss`) claim. Required when `oauth2.validate` is `true`.                                                                                                                                                                                                      | _none_        |
| `oauth2.jwks_buffer_max_size`           | Maximum size of the `JWKS` HTTP response, including headers and body, `4096` bytes to `16M`. Supported in v5.2 or later.                                                                                                                                                       | `1M`          |
| `oauth2.jwks_ca_file`                   | PEM bundle of trusted certificate authorities for an HTTPS `oauth2.jwks_url`. Can't be combined with `oauth2.jwks_ca_path`.                                                                                                                                                    | _none_        |
| `oauth2.jwks_ca_path`                   | Existing OpenSSL hashed directory of trusted certificates for an HTTPS `oauth2.jwks_url`. Can't be combined with `oauth2.jwks_ca_file`.                                                                                                                                        | _none_        |
| `oauth2.jwks_key_thumbprint`            | Restrict validation to one RSA signing key by its SHA-256 JWK thumbprint, encoded as unpadded base64url (43 characters).                                                                                                                                                       | _none_        |
| `oauth2.jwks_max_stale`                 | How long to allow cached keys after the cache expires if a refresh is in progress or fails. Whole seconds, with an optional `s`, `m`, `h`, or `d` suffix. `0` disables stale key use.                                                                                          | `0`           |
| `oauth2.jwks_refresh_interval`          | Seconds after a fetch before the next request that needs validation refetches `JWKS` keys. Keys aren't refreshed in the background.                                                                                                                                            | `300`         |
| `oauth2.jwks_response_timeout`          | Time limit for the `JWKS` HTTP response after the request is sent, `1s` to `300s`. Supported in v5.2 or later.                                                                                                                                                                 | `30s`         |
| `oauth2.jwks_url`                       | `JWKS` endpoint URL used to fetch public keys for `JWT` validation. Required when `oauth2.validate` is `true`. HTTPS or HTTP; HTTP logs a warning. See [security](../../administration/configuring-fluent-bit/yaml/pipeline-section.md#jwks-endpoint-security).                | _none_        |
| `oauth2.validate`                       | Enable `OAuth 2.0` `JWT` validation for incoming requests.                                                                                                                                                                                                                     | `false`       |
| `parser.max_form_fields`                | Maximum number of fields in a URL-encoded form request. See [Request parser limits](../../administration/configuring-fluent-bit/yaml/pipeline-section.md#request-parser-limits).                                                                                               | `16KiB`       |
| `parser.max_json_tokens`                | Maximum number of JSON tokens in a request. See [Request parser limits](../../administration/configuring-fluent-bit/yaml/pipeline-section.md#request-parser-limits).                                                                                                           | `1MiB`        |
| `parser.max_records`                    | Maximum number of records in a request. See [Request parser limits](../../administration/configuring-fluent-bit/yaml/pipeline-section.md#request-parser-limits).                                                                                                               | `64KiB`       |
| `port`                                  | The port for Fluent Bit to listen on.                                                                                                                                                                                                                                          | `9880`        |
| `remote_addr_key`                       | Key name for the remote address field added to the record when `add_remote_addr` is enabled.                                                                                                                                                                                   | `REMOTE_ADDR` |
| `success_header`                        | Add an HTTP header key/value pair on success. Multiple headers can be set. For example, `X-Custom custom-answer`.                                                                                                                                                              | _none_        |
| `successful_response_code`              | Allows setting successful response code. Supported values: `200`, `201`, and `204`.                                                                                                                                                                                            | `201`         |
| `tag_key`                               | Specify the key name to overwrite a tag. If set, the tag will be overwritten by a value of the key.                                                                                                                                                                            | _none_        |
| `threaded`                              | Indicates whether to run this input in its own [thread](../../administration/multithreading.md#inputs).                                                                                                                                                                        | `false`       |

The `http_server.ingress_queue_event_limit` and `http_server.ingress_queue_byte_limit` settings matter only when `http_server.workers` is greater than `1` or `oauth2.validate` is `true`. With validation enabled, the input always uses an HTTP worker thread and the deferred ingress queue, even with one worker.

### TLS / SSL

HTTP input plugin supports TLS/SSL. For more details about the properties available and general configuration, refer to [Transport Security](../../administration/transport-security.md).

### gzipped content

The HTTP input plugin will accept and automatically handle gzipped content in version 2.2.1 or later if the header `Content-Encoding: gzip` is set on the received data. It also decompresses `zstd` and `snappy` content: in v3.x only when `http2` is `true`, which is the default, and in v4.0 or later whatever the `http2` value. In v5.2 or later, requests with any other encoding except `identity`, such as `deflate`, are rejected with `400`, and decompressed bodies are limited by `http_server.max_decoded_body_size`. See [Request body decompression](../../administration/configuring-fluent-bit/yaml/pipeline-section.md#request-body-decompression).

### `OAuth 2.0 JWT` validation

When `oauth2.validate` is set to `true`, the HTTP input plugin validates the `Authorization: Bearer <token>` header on every incoming request, except `GET /health` requests when `enable_health_endpoint` is enabled. In v5.2 or later, the token is validated before the request body is decompressed. Requests with a missing, expired, or invalid token are rejected with a `401` response. So are tokens for another audience, unless `oauth2.allow_any_audience` is `true`.

If you configure any other `oauth2.*` setting, you must also set `oauth2.validate`, or Fluent Bit doesn't start. With an explicit `false`, the other settings aren't applied, and requests are accepted without a token.

`oauth2.issuer` and `oauth2.jwks_url` are both required when validation is enabled, and so is either `oauth2.allowed_audience` or `oauth2.allow_any_audience`. See [Incoming `OAuth 2.0` `JWT` validation settings](../../administration/configuring-fluent-bit/yaml/pipeline-section.md#incoming-oauth-2.0-jwt-validation-settings). `JWKS` keys are fetched on demand, not in the background. When no key set has been fetched yet, or the cached set is older than `oauth2.jwks_refresh_interval` seconds, the next request that carries an RS256 token with a `kid` header triggers a fetch from `oauth2.jwks_url`.

A `JWKS` fetch fails when the endpoint can't be reached or fails HTTPS certificate verification, returns a status other than `200`, returns an empty or invalid response, or the response exceeds `oauth2.jwks_buffer_max_size` or reaches the `oauth2.jwks_response_timeout` limit. If a refresh fails, the input returns `401` by default. Set `oauth2.jwks_max_stale` to allow a limited time to use previously cached keys. See [`JWKS` fetch limits](../../administration/configuring-fluent-bit/yaml/pipeline-section.md#jwks-fetch-limits) for retry behavior and the effect on key revocation.

## Get started

This plugin supports dynamic tags which let you send data with different tags through the same input. See the following for an example:

[Link to video](https://asciinema.org/a/375571)

### Set a tag

The tag for the HTTP input plugin is set by adding the tag to the end of the request URL. This tag is then used to route the event through the system.

For example, in the following curl message the tag set is `app.log` because the end path is `/app.log`:

```shell
curl -d '{"key1":"value1","key2":"value2"}' -XPOST -H "content-type: application/json" http://localhost:8888/app.log
```

### Add a remote address field

The `add_remote_addr` configuration parameter, when activated, adds a `REMOTE_ADDR` field to the records. The value of `REMOTE_ADDR` is the client's address, which is extracted from the `X-Forwarded-For` header.

In most cases, only a single `X-Forwarded-For` header is in the request, so the following curl would add a `REMOTE_ADDR` field which would be set to `host1`:

```shell
curl -d '{"key1":"value1"}' -XPOST -H 'Content-Type: application/json' -H 'X-Forwarded-For: host1, host2' http://localhost:8888
```

However, if your system sets multiple `X-Forwarded-For` headers in the request, the one used (first, or last) depends on the value of the `http2` parameter. For example:

Assuming the following X-Forwarded-For headers are in the request:

```text
X-Forwarded-For: host1, host2
X-Forwarded-For: host3, host4
```

The value of `REMOTE_ADDR` will be:

| `http2` value    | `REMOTE_ADDR` value |
|------------------|---------------------|
| `true` (default) | `host3`             |
| `false`          | `host1`             |

### Configuration file

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:
  inputs:
    - name: http
      listen: 0.0.0.0
      port: 8888

  outputs:
    - name: stdout
      match: app.log
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[INPUT]
  Name   http
  Listen 0.0.0.0
  Port   8888

[OUTPUT]
  Name  stdout
  Match app.log
```

{% endtab %}
{% endtabs %}

### Configuration file `http.0` example

If you don't set the tag, `http.0` is automatically used. If you have multiple HTTP inputs then they will follow a pattern of `http.N` where `N` is an integer representing the input.

```shell
curl -d '{"key1":"value1","key2":"value2"}' -XPOST -H "content-type: application/json" http://localhost:8888
```

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:
  inputs:
    - name: http
      listen: 0.0.0.0
      port: 8888

  outputs:
    - name: stdout
      match: http.0
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[INPUT]
  Name   http
  Listen 0.0.0.0
  Port   8888

[OUTPUT]
  Name  stdout
  Match http.0
```

{% endtab %}
{% endtabs %}

#### Set `tag_key`

The `tag_key` configuration option lets you specify the key name that will be used to overwrite a tag. The tag's value will be replaced with the value associated with the specified key. For example, setting `tag_key` to `custom_tag` and the log event contains a JSON field with the key `custom_tag`. Fluent Bit will use the value of that field as the new tag for routing the event through the system.

### Curl request

```shell
curl -d '{"key1":"value1","key2":"value2"}' -XPOST -H "content-type: application/json" http://localhost:8888/app.log
```

### Configuration file `tag_key` example

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:
  inputs:
    - name: http
      listen: 0.0.0.0
      port: 8888
      tag_key: key1

  outputs:
    - name: stdout
      match: value1
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[INPUT]
  Name    http
  Listen  0.0.0.0
  Port    8888
  Tag_Key key1

[OUTPUT]
  Name  stdout
  Match value1
```

{% endtab %}
{% endtabs %}

#### Set `add_remote_addr`

The `add_remote_addr` configuration option lets you activate a feature that systematically adds the `REMOTE_ADDR` field to events, and set its value to the client's address. The address will be extracted from the `X-Forwarded-For` header of the request. The format is:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:
  inputs:
    - name: http
      listen: 0.0.0.0
      port: 8888
      add_remote_addr: true
  outputs:
    - name: stdout
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[INPUT]
  Name http
  Listen 0.0.0.0
  Port 8888
  Add_Remote_Addr true

[OUTPUT]
  Name stdout
```

{% endtab %}
{% endtabs %}

#### Example curl to test this feature

```shell
curl -d '{"key1":"value1"}' -XPOST -H 'Content-Type: application/json' -H 'X-Forwarded-For: host1, host2' http://localhost:8888
```

#### Set multiple custom `HTTP` headers on success

The `success_header` parameter lets you set multiple HTTP headers on success. The format is:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:
  inputs:
    - name: http
      success_header:
        - X-Custom custom-answer
        - X-Another another-answer
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[INPUT]
  Name           http
  Success_Header X-Custom custom-answer
  Success_Header X-Another another-answer
```

{% endtab %}
{% endtabs %}

#### Example curl message

```shell
curl -d @app.log -XPOST -H "content-type: application/json" http://localhost:8888/app.log
```

### Configuration file example 3

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:
  inputs:
    - name: http
      listen: 0.0.0.0
      port: 8888

  outputs:
    - name: stdout
      match: '*'
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[INPUT]
  Name   http
  Listen 0.0.0.0
  Port   8888

[OUTPUT]
  Name  stdout
  Match *
```

{% endtab %}
{% endtabs %}

### Enable `OAuth 2.0 JWT` validation

The following example enables `JWT` validation using a `JWKS` endpoint. All incoming requests must include a valid bearer token issued by the specified issuer.

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:
  inputs:
    - name: http
      listen: 0.0.0.0
      port: 8888
      oauth2.validate: true
      oauth2.issuer: https://auth.example.com
      oauth2.jwks_url: https://auth.example.com/.well-known/jwks.json
      oauth2.allowed_audience: my-service
      oauth2.jwks_refresh_interval: 300

  outputs:
    - name: stdout
      match: '*'
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[INPUT]
  Name                      http
  Listen                    0.0.0.0
  Port                      8888
  Oauth2.validate           true
  Oauth2.issuer             https://auth.example.com
  Oauth2.jwks_url           https://auth.example.com/.well-known/jwks.json
  Oauth2.allowed_audience   my-service
  Oauth2.jwks_refresh_interval 300

[OUTPUT]
  Name  stdout
  Match *
```

{% endtab %}
{% endtabs %}

### Command line

```shell
fluent-bit -i http -p port=8888 -o stdout
```
