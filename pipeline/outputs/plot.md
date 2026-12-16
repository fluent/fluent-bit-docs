---
description: Generate data file for GNU Plot
---

# Plot

The _Plot_ output plugin generates data files in a format compatible with GNU Plot (`gnuplot`), a command-line graphing tool. This plugin lets you export your telemetry data for visualization and analysis using `gnuplot`.

## Configuration parameters

This plugin supports the following parameters:

| Key | Description | Default |
|:--- |:----------- |:------- |
| `file` | Set filename to store the records. If not set, the plugin writes to a file in the working directory that's named after the record tag. See [Default filename](#default-filename). If the file can't be opened, the plugin falls back to writing to STDOUT. | _none_ |
| `key` | Specify the key name from the record to extract as the value. The value must be a numeric type (integer or float). If not specified, the plugin uses the first field from the record. | _none_ |
| `workers` | The number of [workers](../../administration/multithreading.md#outputs) to perform flush operations for this output. | `0` |

## Default filename

When `file` isn't set, the plugin derives the filename from the tag of each chunk of records:

- ASCII letters, digits, `_`, `-`, and `.` don't change, except a `.` at the start of the tag.
- Every other byte, including `/` and a leading `.`, becomes `_`. A non-ASCII character becomes one `_` for each of its UTF-8 bytes.
- A tag longer than 255 bytes is cut to its first 255 bytes.

For example, the tag `app/logs.v1` writes to `app_logs.v1`, `.hidden` writes to `_hidden`, and `café` writes to `caf__`. Different tags can produce the same filename, such as `app/logs` and `app_logs`. Their records go to the same file.

The plugin creates the file in the current working directory of the Fluent Bit process, not in the directory of the configuration file. To change it, start Fluent Bit with the `-w` or `--workdir` [command-line option](../../administration/configuring-fluent-bit.md). When [`daemon`](../../administration/configuring-fluent-bit/yaml/service-section.md) is on, the working directory is always `/`. A `systemd` service without a `WorkingDirectory` setting, such as the one in the Fluent Bit packages, also runs in `/`.

If a symbolic link with the derived name exists, the plugin doesn't follow it. It logs `could not open <name>, switching to STDOUT` and writes to STDOUT instead. A path set in `file` follows symbolic links.

## Output format

The Plot output plugin generates data files in a format suitable for `gnuplot`. The output format is space-separated values with two columns: timestamp and value.

The output format is:

```text
timestamp value
```

Where:
- `timestamp` is a floating-point Unix timestamp
- `value` is the numeric value extracted from the specified key (or the first field if `Key` isn't specified)

The plugin only supports numeric values (integers or floats). If the specified key isn't found or the value isn't numeric, an error is logged and the record is skipped.

## Get started

You can run the plugin from the command line or through the configuration file.

### Command line

From the command line you can generate plot data files with the following options:

```shell
fluent-bit -i cpu -o plot -p file=cpu_data.dat -p key=cpu_p
```

This example extracts the `cpu_p` field from CPU metrics and writes timestamp-value pairs to `cpu_data.dat`.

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
    - name: plot
      match: '*'
      file: cpu_data.dat
      key: cpu_p
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[INPUT]
  Name cpu
  Tag  cpu

[OUTPUT]
  Name  plot
  Match *
  File  cpu_data.dat
  Key   cpu_p
```

{% endtab %}
{% endtabs %}

## Example usage with `gnuplot`

After generating the data file with Fluent Bit, you can use `gnuplot` to visualize the data:

1. Generate the data file:

```shell
fluent-bit -i cpu -o plot -p file=cpu_data.dat -p key=cpu_p -f 1
```

This command collects CPU metrics, extracts the `cpu_p` field (CPU percentage), and writes timestamp-value pairs to `cpu_data.dat`. The output file will contain lines like:

```text
1704067200.123456 25.5
1704067201.123456 30.2
1704067202.123456 28.7
```

2. Create a `gnuplot` script (for example, `plot.gp`):

```text
set terminal png
set output "cpu_usage.png"
set xlabel "Time"
set ylabel "CPU Usage (%)"
set xdata time
set timefmt "%s"
set format x "%H:%M:%S"
plot "cpu_data.dat" using 1:2 with lines title "CPU Usage"
```

3. Run `gnuplot`:

```shell
gnuplot plot.gp
```

This will generate a `PNG` image file showing the CPU usage over time.

{% hint style="info" %}

- The `Key` parameter is optional. If not specified, the plugin uses the first field from the record.
- Only numeric values (integers or floats) are supported. Non-numeric values will cause the record to be skipped with an error logged.
- If the specified `Key` isn't found in a record, an error is logged and that record is skipped.
- If the output file can't be opened (for example, due to permissions), the plugin automatically falls back to writing to STDOUT.
- The output file is opened in append mode, so new data is added to existing files.
- New output files get mode `0640`, minus any bits set in the process `umask`. If the directory has a default ACL, that ACL applies instead of the `umask`. Existing files keep their permissions.

{% endhint %}
