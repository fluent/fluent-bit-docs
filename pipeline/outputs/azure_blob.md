---
description: Microsoft certified Azure Storage Blob connector
---

# Azure Blob

{% hint style="info" %}
**Supported event types:** `logs`
{% endhint %}

The Azure Blob output plugin allows ingesting your records into [Azure Blob Storage](https://azure.microsoft.com/en-us/products/storage/blobs/) service. This connector is designed to use the Append Blob and Block Blob API.

The Fluent Bit plugin works with the official Azure Service and can be configured to be used with a service emulator such as [Azurite](https://github.com/Azure/Azurite).

## Azure Storage account

Ensure you have an Azure Storage account. [Azure Blob Storage Tutorial (video)](https://www.youtube.com/watch?v=-sCKnOm8G_g) explains how to set up your account.

## Configuration parameters

Fluent Bit exposes the following configuration properties.

| Key                                    | Description                                                                                                                                                                                                                                                                            | Default                       |
| :------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :---------------------------- |
| `account_name`                         | Azure Storage account name.                                                                                                                                                                                                                                                            | _none_                        |
| `auth_type`                            | Specify the type to authenticate against the service. Supported values: `key`, `sas`.                                                                                                                                                                                                  | `key`                         |
| `auto_create_container`                | If `container_name` doesn't exist in the remote service, enabling this option handles the exception and auto-creates the container.                                                                                                                                                    | `true`                        |
| `azure_blob_buffer_key`                | Set the Azure Blob buffer key which needs to be specified when using multiple instances of Azure Blob output plugin and buffering is enabled.                                                                                                                                          | `key`                         |
| `blob_name`                            | Template for the blob name of log records. Supports the tokens of [path templating](#path-templating). Defaults to the tag. See [Blob name templating](#blob-name-templating).                                                                                                         | _none_                        |
| `blob_type`                            | Specify the desired blob type. Supported values: `appendblob`, `blockblob`.                                                                                                                                                                                                            | `appendblob`                  |
| `blob_uri_length`                      | Set the length of the generated blob URI used when creating and uploading objects to Azure Blob Storage.                                                                                                                                                                               | `64`                          |
| `buffer_dir`                           | Specifies the location of directory where the buffered data will be stored.                                                                                                                                                                                                            | `/tmp/fluent-bit/azure-blob/` |
| `buffer_file_delete_early`             | Whether to delete the buffered file early after successful blob creation.                                                                                                                                                                                                              | `false`                       |
| `buffering_enabled`                    | Enable buffering into disk before ingesting into Azure Blob. This option requires `blob_type` to be set to `blockblob`. It isn't compatible when `blob_type` = `appendblob`. Fluent Bit returns a configuration error and fails to start.                                  | `false`                       |
| `compress`                             | Sets payload compression in network transfer. Supported values: `gzip`, `zstd`.                                                                                                                                                                                                        | _none_                        |
| `compress_blob`                        | Enables compression in the final `blockblob` file. When enabled without `compress`, it uses GZIP; if `compress` is also set, it inherits that codec. This option isn't compatible when `blob_type` = `appendblob`. Fluent Bit returns a configuration error and fails to start.        | `false`                       |
| `configuration_endpoint_bearer_token`  | Bearer token for the configuration endpoint.                                                                                                                                                                                                                                           | _none_                        |
| `configuration_endpoint_password`      | Basic authentication password for the configuration endpoint.                                                                                                                                                                                                                          | _none_                        |
| `configuration_endpoint_url`           | Configuration endpoint URL.                                                                                                                                                                                                                                                            | _none_                        |
| `configuration_endpoint_username`      | Basic authentication username for the configuration endpoint.                                                                                                                                                                                                                          | _none_                        |
| `container_name`                       | Name of the container that will contain the blobs.                                                                                                                                                                                                                                     | _none_                        |
| `database_file`                        | Absolute path to a database file used to store blob file contexts.                                                                                                                                                                                                                     | _none_                        |
| `date_key`                             | Key name used to store the record timestamp.                                                                                                                                                                                                                                           | `@timestamp`                  |
| `delete_on_max_upload_error`           | Whether to delete the buffer file on maximum upload errors.                                                                                                                                                                                                                            | `false`                       |
| `emulator_mode`                        | To send data to an Azure emulator service like [Azurite](https://github.com/Azure/Azurite), enable this option to format the requests in the expected format.                                                                                                                          | `false`                       |
| `endpoint`                             | When using an emulator, this option lets you specify the absolute HTTP address of such service. For example, `http://127.0.0.1:10000`.                                                                                                                                                 | _none_                        |
| `file_delivery_attempt_limit`          | Maximum number of delivery attempts for a file.                                                                                                                                                                                                                                        | `1`                           |
| `follow_symlinks`                      | Follow symbolic links when reading files from the [Blob](../inputs/blob.md) input. Set to `false` to reject paths with a symlink, a Windows reparse point, or `..`. A rejected part logs `cannot read file part <path>` and isn't retried until `upload_part_freshness_limit` expires. | `true`                        |
| `io_timeout`                           | Network I/O timeout used when `buffering_enabled` is `true` and `net.io_timeout` isn't set. In v5.2 or later, an explicit `net.io_timeout`, including `0s`, takes precedence. Earlier versions always used `io_timeout` when buffering was enabled.                                    | `60s`                         |
| `part_delivery_attempt_limit`          | Maximum number of delivery attempts for a file part.                                                                                                                                                                                                                                   | `1`                           |
| `part_size`                            | Size of each part when uploading blob files.                                                                                                                                                                                                                                           | `25M`                         |
| `path`                                 | Optional. The path to store your blobs. If your blob name is `myblob`, specify subdirectories for storage using `path`. This option also supports [path templating](#path-templating). For example, setting `path` to `/logs/$TAG/%Y/%m/%d/$UUID` stores blobs under a dynamic prefix. | _none_                        |
| `sas_token`                            | Specify the Azure Storage shared access signatures to authenticate against the service. This configuration property is mandatory when `auth_type` is `sas`.                                                                                                                            | _none_                        |
| `scheduler_max_retries`                | Maximum number of retries for the scheduler send blob.                                                                                                                                                                                                                                 | `3`                           |
| `shared_key`                           | Specify the Azure Storage Shared Key to authenticate against the service. This configuration property is mandatory when `auth_type` is `key`.                                                                                                                                          | _none_                        |
| `store_dir_limit_size`                 | Set the max size of the buffer directory.                                                                                                                                                                                                                                              | `8G`                          |
| `tls`                                  | Enable or disable TLS encryption. Azure service requires this to be set to `on`.                                                                                                                                                                                                       | `off`                         |
| `unify_tag`                            | Whether to create a single buffer file when buffering mode is enabled.                                                                                                                                                                                                                 | `false`                       |
| `upload_file_size`                     | Specifies the size of files to be uploaded in MB.                                                                                                                                                                                                                                      | `200M`                        |
| `upload_part_freshness_limit`          | Maximum lifespan of an uncommitted file part.                                                                                                                                                                                                                                          | `6D`                          |
| `upload_parts_timeout`                 | Timeout for uploading parts of a blob file.                                                                                                                                                                                                                                            | `10M`                         |
| `upload_timeout`                       | Optional. Specify a timeout for uploads. Fluent Bit will start ingesting buffer files which have been created more than `x` minutes and haven't reached `upload_file_size` limit yet.                                                                                                  | `30m`                         |
| `workers`                              | The number of [workers](../../administration/multithreading.md#outputs) to perform flush operations for this output.                                                                                                                                                                   | `0`                           |

### Path templating

When `path` is set, Fluent Bit resolves the value as a template (similar to the Amazon S3 output) before each upload. The resolved prefix is persisted alongside buffered files, so retries and restarts keep writing to the same Azure path. Leading and trailing slashes are removed automatically to avoid duplicate separators.

| Token / syntax                                                    | Example output           | Notes                                                                                                                                                                                                                                                                                                                                                    |
| :---------------------------------------------------------------- | :----------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `strftime` directives such as `%Y`, `%m`, `%d`, `%H`, `%M`, `%S` | `2025/12/16/05/42/00`    | Uses the event timestamp when available; falls back to the current Fluent Bit time.                                                                                                                                                                                                                                                                      |
| `%3N`                                                             | `123`                    | Millisecond portion of the event timestamp, zero-padded to three digits.                                                                                                                                                                                                                                                                                 |
| `%9N`, `%L`                                                       | `123456789`              | Nanosecond portion of the event timestamp, zero-padded to nine digits. `%L` is an alias for `%9N`.                                                                                                                                                                                                                                                       |
| `$UUID`                                                           | `a1b2c3d4`               | Eight-character random suffix generated once per blob so all references for that blob share the same value.                                                                                                                                                                                                                                             |
| `$TAG`                                                            | `var.log.containers.app` | Expands to the full tag that matched the output.                                                                                                                                                                                                                                                                                                         |
| `$TAG[n]`                                                         | `app`                    | Expands to the nth component (zero-based) of the tag split on dots. This uses Fluent Bit [record accessor syntax](../../administration/configuring-fluent-bit/classic-mode/record-accessor.md); see its [templating limitations](../../administration/configuring-fluent-bit/classic-mode/record-accessor.md#limitations-of-record_accessor-templating). |

#### Example

```yaml
pipeline:
  outputs:
    - name: azure_blob
      match: '*'
      account_name: YOUR_ACCOUNT_NAME
      shared_key: YOUR_SHARED_KEY
      container_name: logs
      blob_type: blockblob
      path: "/$TAG[0]/$TAG[4]/%Y/%m/%d/%H/%3N/$UUID"
      buffering_enabled: true
```

If a chunk arrives with the tag `kube.var.log.containers.app-default`, this configuration creates blobs under `kube/app-default/2025/12/16/05/042/abcd1234/...`.

### Blob name templating

By default, the blob name of log records is the tag. With append blobs and a stable `path`, each tag maps to one blob. Block blobs get a random suffix and a timestamp on each upload, and a `path` that changes, for example with time tokens, also produces more blobs for one tag. Set `blob_name` to a template that uses the same tokens as [path templating](#path-templating). The result is the blob name inside the `path` prefix. Leading and trailing `/` are removed, and a `/` inside the name is kept as a directory separator.

For example, with the tag `fb.my-namespace.my-pod.my-container`, the following configuration writes to `my-pod/my-container.log`:

```yaml
pipeline:
  outputs:
    - name: azure_blob
      match: '*'
      account_name: YOUR_ACCOUNT_NAME
      shared_key: YOUR_SHARED_KEY
      container_name: logs
      tls: on
      blob_name: "$TAG[2]/$TAG[3].log"
```

The following rules apply to `blob_name`:

- **Empty result:** the template must resolve to a non-empty name. A result made only of slashes is also empty, because leading and trailing `/` are trimmed first. An empty name doesn't depend on time, so retrying can't help. Fluent Bit logs `cannot resolve 'blob_name' for tag '<tag>'` Without buffering, the chunk is dropped at once, without retries. With `buffering_enabled`, the upload is retried like any other failed upload, up to `scheduler_max_retries` times, and then the buffer file is marked inactive, or deleted if `delete_on_max_upload_error` is set.
- **Tokens that expand to nothing:** an out-of-range `$TAG[n]` expands to an empty string. For example, `a/$TAG[9]/b` becomes `a//b`. Other `$name` tokens, such as `$INDEX` or a record key, aren't supported. The template is expanded without a record, so they resolve to an empty string. Don't use them in `blob_name`.
- **Time tokens:** `strftime` directives use the time of the upload attempt in UTC, not the record timestamp. For log records, `path` is resolved with the same time, so both agree. As in `path`, `%3N`, `%9N`, and `%L` are replaced only at their first occurrence, and a later occurrence is passed to `strftime` as is, so use each of them at most once. Each upload attempt, including a retry, resolves the template again, so a retried upload can move to a different date blob. With `buffering_enabled`, records buffered shortly before midnight can end up in the next day's blob.
- **`$UUID`:** a new value is generated on every upload attempt, including each retry. It's independent of any `$UUID` in `path`. Avoid `$UUID` with `blob_type` set to `appendblob` unless you want a new blob for each attempt.
- **Encoding:** in the request URL, every character except letters, digits, `-`, `_`, `.`, `~`, and `/` is percent-encoded, including legal URL characters such as `:`, `@`, `=`, and `+`. The stored blob name keeps the original characters.
- **Block blobs:** `blob_name` also applies when `blob_type` is `blockblob`, but the blob isn't named exactly as the template result. The name is `<result>.<random>.<epoch-ms>`, plus `.gz` or `.zst` with `compress_blob`. `<random>` is `blob_uri_length` characters, and `<epoch-ms>` is the upload time in Unix milliseconds. Buffering requires `blockblob`, so with `buffering_enabled` the name is never exactly the template result.
- **`unify_tag`:** with `buffering_enabled` and `unify_tag`, `$TAG` expands to `fluentbit-buffer-file-unify-tag.log` instead of the record tag. `$TAG[n]` splits that value, so `$TAG[2]` and higher are always empty.
- **Blob input:** `blob_name` doesn't apply to files sent by the [Blob](../inputs/blob.md) input.

## Get started

Fluent Bit can deliver records to the official service or an emulator.

### Configuration for Azure Storage

The following configuration example generates a random message with a custom tag:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
service:
  flush: 1
  log_level: info

pipeline:
  inputs:
    - name: dummy
      dummy: '{"name": "Fluent Bit", "year": 2020}'
      samples: 1
      tag: var.log.containers.app-default-96cbdef2340.log

  outputs:
    - name: azure_blob
      match: "*"
      account_name: YOUR_ACCOUNT_NAME
      shared_key: YOUR_SHARED_KEY
      path: kubernetes
      container_name: logs
      auto_create_container: on
      tls: on
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[SERVICE]
  Flush     1
  Log_Level info

[INPUT]
  Name      dummy
  Dummy     {"name": "Fluent Bit", "year": 2020}
  Samples   1
  Tag       var.log.containers.app-default-96cbdef2340.log

[OUTPUT]
  Name                  azure_blob
  Match                 *
  Account_Name          YOUR_ACCOUNT_NAME
  Shared_Key            YOUR_SHARED_KEY
  Path                  kubernetes
  Container_Name        logs
  Auto_Create_Container on
  Tls                   on
```

{% endtab %}
{% endtabs %}

After you run the configuration file, you will be able to query the data using the Azure Storage Explorer. The example generates the following content in the explorer:

![Azure Blob](../../.gitbook/assets/azure_blob.png)

### Configuring and using Azure Emulator: Azurite

#### Install and run Azurite

1. Install Azurite using `npm`:

   ```shell
   npm install -g azurite
   ```

1. Run the service:

   ```shell
   azurite
   ```

   The command should return results similar to:

   ```text
    Azurite Blob service is starting at http://127.0.0.1:10000
    Azurite Blob service is successfully listening at http://127.0.0.1:10000
    Azurite Queue service is starting at http://127.0.0.1:10001
    Azurite Queue service is successfully listening at http://127.0.0.1:10001
   ```

#### Configuring Fluent Bit for Azurite

[Azurite](https://github.com/Azure/Azurite) comes with a default `account_name` and `shared_key`. Instead of the defaults, be sure to use the specific values provided in the following example:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
service:
  flush: 1
  log_level: info

pipeline:
  inputs:
    - name: dummy
      dummy: '{"name": "Fluent Bit", "year": 2020}'
      samples: 1
      tag: var.log.containers.app-default-96cbdef2340.log

  outputs:
    - name: azure_blob
      match: "*"
      account_name: INSERT_ACCOUNT_NAME
      shared_key: INSERT_SHARED_KEY
      path: kubernetes
      container_name: logs
      auto_create_container: on
      tls: off
      emulator_mode: on
      endpoint: http://127.0.0.1:10000
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[SERVICE]
  Flush     1
  Log_Level info

[INPUT]
  Name      dummy
  Dummy     {"name": "Fluent Bit", "year": 2020}
  Samples   1
  Tag       var.log.containers.app-default-96cbdef2340.log

[OUTPUT]
  Name                  azure_blob
  Match                 *
  Account_Name          INSERT_ACCOUNT_NAME
  Shared_Key            INSERT_SHARED_KEY
  Path                  kubernetes
  Container_Name        logs
  Auto_Create_Container on
  Tls                   off
  Emulator_Mode         on
  Endpoint              http://127.0.0.1:10000
```

{% endtab %}
{% endtabs %}

After running the Fluent Bit configuration, you will see the data flowing into Azurite:

```shell
$ azurite

Azurite Blob service is starting at http://127.0.0.1:10000
Azurite Blob service is successfully listening at http://127.0.0.1:10000
Azurite Queue service is starting at http://127.0.0.1:10001
Azurite Queue service is successfully listening at http://127.0.0.1:10001
127.0.0.1 - - [03/Sep/2020:17:40:03 +0000] "GET /devstoreaccount1/logs?restype=container HTTP/1.1" 404 -
127.0.0.1 - - [03/Sep/2020:17:40:03 +0000] "PUT /devstoreaccount1/logs?restype=container HTTP/1.1" 201 -
127.0.0.1 - - [03/Sep/2020:17:40:03 +0000] "PUT /devstoreaccount1/logs/kubernetes/var.log.containers.app-default-96cbdef2340.log?comp=appendblock HTTP/1.1" 404 -
127.0.0.1 - - [03/Sep/2020:17:40:03 +0000] "PUT /devstoreaccount1/logs/kubernetes/var.log.containers.app-default-96cbdef2340.log HTTP/1.1" 201 -
127.0.0.1 - - [03/Sep/2020:17:40:04 +0000] "PUT /devstoreaccount1/logs/kubernetes/var.log.containers.app-default-96cbdef2340.log?comp=appendblock HTTP/1.1" 201 -
```

## Configuration endpoint TLS

Fluent Bit fetches its remote configuration from the configuration endpoint once, when the output starts. In v5.2 or later, when `configuration_endpoint_url` is an `https` URL, Fluent Bit verifies the configuration endpoint's certificate, regardless of the `tls` setting. Use an `https` URL: with an `http` URL, the connection isn't encrypted or verified. The configuration endpoint's username, password, or bearer token is sent in plain text, and its response, which can include the storage `shared_key` or `sas_token`, can be read by anyone who can observe the traffic. The endpoint is authenticated only when `tls.verify` is `on`. If you turn off `tls.verify`, a server that impersonates the endpoint can receive these credentials and return its own configuration, for example a different storage host, container, or path that receives your data.

The configuration endpoint connection uses these output settings: `tls.verify`, `tls.debug`, `tls.ca_path`, `tls.ca_file`, `tls.crt_file`, `tls.key_file`, and `tls.key_passwd`. Other TLS settings, such as `tls.vhost`, `tls.min_version`, `tls.max_version`, `tls.ciphers`, and `tls.crl_file`, don't apply to it. See [TLS/SSL](../../administration/transport-security.md) for these settings.

- When `tls.verify` is `on`, which is the default, Fluent Bit also checks that the configuration endpoint's certificate matches the host name in the URL, even if `tls.verify_hostname` is `off`.
- If `tls.ca_path` is set, Fluent Bit uses it and ignores `tls.ca_file`. If only `tls.ca_file` is set, it must contain the certificate authorities for both Azure Blob Storage and the configuration endpoint. If neither is set, Fluent Bit uses the system certificate store.
- If `tls.crt_file` and `tls.key_file` are set, Fluent Bit also presents that client certificate to the configuration endpoint if the configuration endpoint requests one. You can't use a client certificate for Azure Blob Storage without also sending it to the configuration endpoint.

Earlier versions didn't verify the configuration endpoint's certificate. In v5.2 or later, a verification failure stops Fluent Bit from starting. Before you upgrade, check for these cases:

- The configuration endpoint uses a self-signed certificate, or one from a private certificate authority. Add the authority to `tls.ca_path` if it's set, or to `tls.ca_file` otherwise. If you add it to `tls.ca_path`, run `openssl rehash` on that directory, because Fluent Bit only finds certificates there through their hashed file names.
- You set `tls.ca_file` or `tls.ca_path` for a private Azure Blob Storage endpoint, and the configuration endpoint uses a public certificate authority. Setting either option stops Fluent Bit from using the system certificate store, so add the public authority to the same location.
- The configuration endpoint's certificate doesn't match the host in the URL, for example when the URL uses an IP address that isn't in the certificate's subject alternative names. Use a URL whose host matches the certificate.
