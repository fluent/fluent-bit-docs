# Configure Fluent Bit

Fluent Bit uses configuration files to store information about your specified [inputs](../pipeline/inputs.md), [outputs](../pipeline/outputs.md), [filters](../pipeline/filters.md), and more. You can write these configuration files in one of these formats:

- [YAML configuration files](./configuring-fluent-bit/yaml.md) are the standard configuration format as of Fluent Bit v3.2. They use the `.yaml` file extension.
- [Classic configuration files](./configuring-fluent-bit/classic-mode.md) will be deprecated at the end of 2026. They use the `.conf` file extension.

## Unit sizes

Some configuration settings in Fluent Bit use standardized unit sizes to define data and storage limits. For example, the `buffer_chunk_size` and `buffer_max_size` parameters for the [Tail](../pipeline/inputs/tail.md) input plugin use unit sizes.

The following table describes the unit sizes you can use and what they mean.

| Suffix | Description | Example |
| :--- | :--- | :--- |
| _none_ | **Bytes**: If you specify an integer without a unit size, Fluent Bit interprets that value as a bytes representation. | `32000` means 32,000 bytes. |
| `k`, `kb`, `K`, `KB` | **Kilobytes**: A unit of memory equal to 1,000 bytes. | `32k` means 32,000 bytes. |
| `m`, `mb`, `M`, `MB` | **Megabytes**: A unit of memory equal to 1,000,000 bytes. | `32m` means 32,000,000 bytes. |
| `g`, `gb`, `G`, `GB` | **Gigabytes**: A unit of memory equal to 1,000,000,000 bytes. | `32g` means 32,000,000,000 bytes. |

## Command line interface

Fluent Bit exposes most of its configuration features through the command line interface. Use the `-h` or `--help` flag to see a list of available options, or see the [command line reference](configuring-fluent-bit/command-line.md).

```shell
# Podman container tooling.
podman run --rm -ti fluent/fluent-bit --help

# Docker container tooling.
docker run --rm -it fluent/fluent-bit --help
```

### Validate configuration with `--dry-run`

Use the `--dry-run` flag to validate a configuration file without starting Fluent Bit:

```shell
fluent-bit --dry-run -c /path/to/fluent-bit.yaml
```

A successful validation prints `configuration test is successful` and exits with code `0`. If validation fails, Fluent Bit exits with a non-zero code and prints the errors to stderr.

As of Fluent Bit 4.2, `--dry-run` performs full property validation in addition to syntax checking. Prior to 4.2, unknown or misspelled plugin property names would only surface as errors at runtime; `--dry-run` now catches them during validation. For example, a configuration with an unknown property on a `dummy` input produces:

```
[error] [config] dummy: unknown configuration property 'invalid_property_that_does_not_exist'.
```

`--dry-run` also reports input and output settings that [can't be empty](configuring-fluent-bit/yaml/pipeline-section.md#empty-values) but have an empty value, including a value from an unset or empty environment variable. When its value is empty, a property that the plugin doesn't recognize is reported with this message instead of `unknown configuration property`:

```text
[error] [config] dummy: configuration property 'tag' has an empty value
```

### Generate a YAML configuration with `--generate-config`

Available in Fluent Bit version 5.2 and greater.

Use the `-G` or `--generate-config` flag to convert a pipeline defined with command line options into a [YAML configuration file](configuring-fluent-bit/yaml.md). Fluent Bit writes the generated YAML to standard output and exits without starting the pipeline:

```shell
fluent-bit -f 1 -i cpu -t cpu.local -o stdout -m '*' --generate-config > generated.yaml
```

The shell redirection replaces `generated.yaml` if it already exists, so choose a filename that doesn't overwrite an existing configuration.

The generated file contains the equivalent `service` settings and `pipeline` sections:

```yaml
service:
  "flush": "1"
pipeline:
  inputs:
    - "name": "cpu"
      "tag": "cpu.local"
  outputs:
    - "name": "stdout"
      "match": "*"
```

The generated configuration can also include `customs`, `stream_processor` tasks, and external `plugins` when you set them on the command line. If the command line defines nothing to convert, the output is `{}`. To check the result, run `fluent-bit --dry-run -c generated.yaml`.

Fluent Bit exits with an error, and doesn't generate a configuration, when `--generate-config` is combined with any of the following:

- `-c` or `--config`, because a configuration file is already in use.
- `-w` or `--workdir`.
- Startup trace options: `--trace`, `--trace-input`, `--trace-output`, or `--trace-output-property`.
- More than one parsers file set with `-R` or `--parser`.

Fluent Bit builds compiled with the `FLB_STATIC_CONF` option use a built-in configuration and don't process command line options. These builds ignore `-G` and `--generate-config`, don't generate YAML, and start the built-in pipeline instead. If you redirect standard output to a file, the file receives anything the built-in pipeline writes to standard output, such as records from a `stdout` output, instead of a configuration.

### Require FIPS mode with `--enable-fips`

Available in Fluent Bit version 5.1 and greater.

Use the `--enable-fips` flag to require the OpenSSL FIPS provider at startup:

```shell
fluent-bit --enable-fips -c /path/to/fluent-bit.yaml
```

This flag sets the `security.fips_mode` service property. If the FIPS provider isn't available, Fluent Bit exits instead of starting. For the requirements and the effect on plugin behavior, see [FIPS mode](configuring-fluent-bit/yaml/service-section.md#fips-mode).
