# Command line reference

This page lists the flags that the `fluent-bit` command accepts. For guides to `--dry-run`, `--generate-config`, and `--enable-fips`, see [Command line interface](../configuring-fluent-bit.md#command-line-interface).

To see the flags and plugins that your binary supports, run `fluent-bit --help`. Some flags depend on the platform or on the options that Fluent Bit was built with.

## How flags are applied

You can run Fluent Bit with a configuration file, with flags only, or with both:

```shell
fluent-bit -i cpu -t cpu.local -p interval_sec=5 -o stdout -m '*'
```

- **Order matters for plugin flags.** `--prop`, `--tag`, and `--match` apply to the plugin that comes before them. In the previous example, `-p interval_sec=5` configures the `cpu` input, and `-m '*'` configures the `stdout` output.
- **The configuration file takes precedence for service settings.** If a flag and the configuration file both set the same service setting, such as `flush` or `log_level`, Fluent Bit uses the value from the file. The flag applies only if the file doesn't set it.
- **Plugins are combined.** Fluent Bit runs the plugins that you define with flags in addition to those in the configuration file.

## Configuration and process flags

| Flag | Description |
| :--- | :--- |
| `-c`, `--config=FILE` | Load a [YAML](yaml.md) or [classic](classic-mode.md) configuration file. |
| `-R`, `--parser=FILE` | Load a parsers file. Sets the `parsers_file` service setting. |
| `-e`, `--plugin=FILE` | Load an external plugin from a shared library. |
| `-w`, `--workdir=PATH` | Change to this directory at startup. A relative path to the configuration file is resolved from it. For `--parser` and `--plugin`, use absolute paths with this flag, because Fluent Bit checks them before it changes the directory. |
| `-D`, `--dry-run` | Validate the configuration and exit. |
| `-G`, `--generate-config` | Print the YAML equivalent of the other flags and exit. |
| `-d`, `--daemon` | Run in the background. Not available on Windows. |
| `--supervisor` | Run Fluent Bit as a child of a supervising process, which restarts it if it exits with an error. Not available on Windows. |

## Pipeline flags

| Flag | Description |
| :--- | :--- |
| `-i`, `--input=INPUT` | Add an [input](../../pipeline/inputs.md) plugin. |
| `-F`, `--filter=FILTER` | Add a [filter](../../pipeline/filters.md) plugin. |
| `-o`, `--output=OUTPUT` | Add an [output](../../pipeline/outputs.md) plugin. |
| `-C`, `--custom=CUSTOM` | Add a custom plugin. |
| `-p`, `--prop="A=B"` | Set a property of the preceding plugin. Repeat the flag to set more properties. |
| `-t`, `--tag=TAG` | Set the tag of the preceding input. Same as `-p tag=TAG`. |
| `-m`, `--match=MATCH` | Set the match pattern of the preceding filter or output. Same as `-p match=MATCH`. |
| `-T`, `--sp-task=SQL` | Add a [stream processor](../../stream-processing/overview.md) task. |
| `-f`, `--flush=SECONDS` | Set the flush interval in seconds. Sets the `flush` service setting. Default: `1`. |

The following example generates records, keeps those that match a pattern, and prints them as JSON:

```shell
fluent-bit -i dummy -p 'dummy={"level":"error"}' -t app \
  -F grep -m app -p 'regex=level error' \
  -o stdout -m app -p format=json_lines
```

## Logging flags

| Flag | Description |
| :--- | :--- |
| `-v`, `--verbose` | Set the log level to `debug`. In builds with trace logging, `-vv` sets it to `trace`. |
| `-q`, `--quiet` | Turn off log messages. Outputs such as `stdout` still print records. |
| `-l`, `--log_file=FILE` | Write log messages to a file instead of standard error. Sets the `log_file` service setting. |

If the `FLB_LOG_LEVEL` [environment variable](yaml/service-section.md#log-level) is set, it takes precedence over `--verbose`, `--quiet`, and the configuration file.

## Service flags

Each of these flags sets a [service setting](yaml/service-section.md).

| Flag | Service setting | Description |
| :--- | :--- | :--- |
| `-H`, `--http`, `--http_server` | `http_server` | Turn on the [monitoring HTTP server](../monitoring.md). |
| `-L`, `--http_listen=ADDRESS` | `http_listen` | Set the address that the HTTP server listens on. Default: `0.0.0.0`. |
| `-P`, `--port=PORT`, `--http_port=PORT` | `http_port` | Set the TCP port of the HTTP server. Default: `2020`. |
| `-b`, `--storage_path=PATH` | `storage.path` | Set the directory for [filesystem buffering](../../pipeline/buffering.md). |
| `-s`, `--coro_stack_size=BYTES` | `coro_stack_size` | Set the coroutine stack size in bytes. |
| `-Y`, `--enable-hot-reload` | `hot_reload` | Turn on [hot reload](../hot-reload.md). |
| `-W`, `--disable-thread-safety-on-hot-reload` | `hot_reload.ensure_thread_safety` | Turn off thread safety during hot reload. |
| `--enable-fips` | `security.fips_mode` | Require OpenSSL FIPS mode at startup. |
| `-M`, `--windows_maxstdio=NUMBER` | `windows.maxstdio` | Set the maximum number of open files, from `512` to `2048`. Only available on Windows. |

The following example turns on the HTTP server on the local interface only:

```shell
fluent-bit -i cpu -o stdout -m '*' -H -L 127.0.0.1 -P 2020
```

{% hint style="info" %}

In Fluent Bit 5.2, `--help` shows the `-W` flag as `--disable-thread-safety-on-hot-reloading`, which Fluent Bit doesn't accept. Use `-W` or `--disable-thread-safety-on-hot-reload`.

{% endhint %}

## Trace flags

These flags control [Tap](../troubleshooting.md#tap), which traces records as they move through the pipeline. The flags that start a trace need `--enable-chunk-trace`.

| Flag | Description |
| :--- | :--- |
| `-Z`, `--enable-chunk-trace` | Allow tracing, either from the HTTP API or with the following flags. Sets the `enable_chunk_trace` service setting. |
| `--trace-input=INPUT` | Trace this input from startup, for example `dummy.0`. |
| `--trace-output=OUTPUT` | Send the trace to this output plugin. |
| `--trace-output-property="A=B"` | Set a property of the trace output. |
| `--trace="PIPELINE"` | Set the input, the output, and its properties in one flag. |

The following commands are equivalent:

```shell
fluent-bit -Z -i dummy -o null \
  --trace-input=dummy.0 --trace-output=stdout --trace-output-property=format=json_lines

fluent-bit -Z -i dummy -o null \
  --trace="input=dummy.0 output=stdout output.format=json_lines"
```

## Help and information flags

| Flag | Description |
| :--- | :--- |
| `-h`, `--help` | Print the available flags and plugins. After a plugin flag, print the help of that plugin. |
| `-J`, `--help-json` | Print the available plugins and their settings as JSON. After a plugin flag, print only that plugin. |
| `-r`, `--processor=PROCESSOR` | Select a [processor](../../pipeline/processors.md) to print its help. You can't configure processors with flags. |
| `-V`, `--version` | Print the version. |
| `-S`, `--sosreport` | Print a support report at startup, with details about the system, the build, and the configuration. |

The following examples print the settings of the `tail` input and of the `content_modifier` processor:

```shell
fluent-bit -i tail --help
fluent-bit -r content_modifier --help
```

{% hint style="warning" %}

The support report includes the properties of your plugins, which can contain passwords and tokens. Review the report before you share it.

{% endhint %}
