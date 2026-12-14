# Tail

{% hint style="info" %}
**Supported event types:** `logs`
{% endhint %}

The _Tail_ input plugin lets you monitor text files. Its behavior is similar to the `tail -f` shell command.

The plugin reads every matched file in the `Path` pattern. For every new line found (separated by a newline character `\n`), it generates a new record. Optionally, you can use a database file so the plugin can have a history of tracked files and a state of offsets. This helps resume a state if the service is restarted.

## Configuration parameters

The plugin supports the following configuration parameters:

| Key | Description | Default |
| :--- | :--- | :--- |
| `buffer_chunk_size` | Set the initial buffer size to read file data. This value is used to increase buffer size. The value must be according to the [Unit Size](../../administration/configuring-fluent-bit.md#unit-sizes) specification. | `32k` |
| `buffer_max_size` | Set the limit of the buffer size per monitored file. When a buffer needs to be increased, this value is used to restrict the memory buffer growth. If reading a file exceeds this limit, the file is removed from the monitored file list. The value must be according to the [Unit Size](../../administration/configuring-fluent-bit.md#unit-sizes) specification. | `32k` |
| `db` | Specify the database file to keep track of monitored files and offsets. Recommended to be unique per plugin. | _none_ |
| `db.compare_filename` | This option determines whether to review both `inode` and `filename` when retrieving stored file information from the database. `true` verifies both `inode` and `filename`, while `false` checks only the `inode`. To review the `inode` and `filename` in the database, refer [see `keep_state`](#tailing-files-keeping-state). | `false` |
| `db.journal_mode` | Sets the journal mode for databases (`wal`). Enabling `wal` provides higher performance. `wal` isn't compatible with shared network file systems. | `wal` |
| `db.locking` | Specify that the database will be accessed only by Fluent Bit. Enabling this feature helps increase performance when accessing the database but restricts external tools from querying the content. | `false` |
| `db.sync` | Set a default synchronization (I/O) method. This flag affects how the internal SQLite engine does synchronization to disk. For more details about each option, see [the SQLite documentation](https://www.sqlite.org/pragma.html#pragma_synchronous). Most scenarios will be fine with `normal` mode. If you need full synchronization after every write operation, set `full` mode. `full` has a high I/O performance cost. Values: `extra`, `full`, `normal`, `off`. | `normal` |
| `docker_mode` | If enabled, the plugin will recombine split Docker log lines before passing them to any parser. This mode can't be used at the same time as Multiline. | `false` |
| `docker_mode_flush` | Wait period time in seconds to flush queued unfinished split lines. | `4` |
| `docker_mode_parser` | Specify an optional parser for the first line of the Docker multiline mode. The parser name must be registered in the `parsers.conf` file. | _none_ |
| `event_batch_size` | Set the maximum number of bytes to process per iteration for files monitored in event mode (files promoted from static to event-based monitoring). This prevents a single input plugin from consuming too many resources when large amounts of data is available. | `50M` |
| `exclude_path` | Set one or multiple shell patterns separated by commas to exclude files matching certain criteria. For example, `exclude_path *.gz,*.zip`. See [Path patterns](#path-patterns). | _none_ |
| `exit_on_eof` | When reading a file, exit as soon as it reaches the end of the file. Used for bulk load and tests. | `false` |
| `file_cache_advise` | Set the `posix_fadvise` in `POSIX_FADV_DONTNEED` mode. This reduces the usage of the kernel file cache. This option is ignored if not running on Linux. | `true` |
| `follow_symlinks` | Follow symbolic links when accessing files. Set to `false` to reject file paths that contain a symbolic link or a Windows reparse point in any component. See [Symbolic links](#symbolic-links). | `true` |
| `generic.encoding` | Set the non-Unicode encoding of the file data. Supported values: `ShiftJIS`, `UHC`, `GBK`, `GB18030`, `Big5`, `Win866`, `Win874`, `Win1250`, `Win1251`, `Win1252`, `Win1253`, `Win1254`, `Win1255`, and `Win1256`. | _none_ |
| `ignore_active_older_files` | Ignore files that are older than the value set in `ignore_older` even if the file is being ingested. | `false` |
| `ignore_older` | Ignores files older than `ignore_older`. Supports `m`, `h`, `d` (minutes, hours, days) syntax. | Read all. |
| `inotify_watcher` | Set to `false` to use file stat watcher instead of `inotify`. | `true` |
| `key` | When a message is unstructured (no parser applied), it's appended as a string under the key name `log`. This option lets you define an alternative name for that key. | `log` |
| `mem_buf_limit` | Set a memory limit that the Tail plugin can use when appending data to the engine. If the limit is reached, it will be paused. When the data is flushed, it resumes. | _none_ |
| `offset_key` | If enabled, Fluent Bit appends the offset of the current monitored file as part of the record. The value assigned becomes the key in the map. | _none_ |
| `parser` | Specify the name of a parser to interpret the entry as a structured message. | _none_ |
| `path` | Pattern specifying a specific log file or multiple ones through the use of common wildcards. Allows multiple patterns separated by commas. See [Path patterns](#path-patterns). | _none_ |
| `path_key` | If enabled, it appends the name of the monitored file as part of the record. The value assigned becomes the key in the map. | _none_ |
| `progress_check_interval` | Set the interval for checking file progress. This is an advanced option for fine-tuning file monitoring behavior. | `2s` |
| `progress_check_interval_nsec` | Set the nanosecond component of the progress check interval. This is an advanced option used in conjunction with `progress_check_interval` for sub-second precision. | `0` |
| `read_from_head` | For new discovered files on start (without a database offset/position), read the content from the head of the file, not tail. | `false` |
| `read_newly_discovered_files_from_head` | For newly discovered files after startup (without a database offset/position), read the content from the head of the file, not tail. This differs from `read_from_head` which only applies to files discovered at startup. | `true` |
| `refresh_interval` | The interval of refreshing the list of watched files in seconds. | `60` |
| `rotate_wait` | Specify the number of extra time in seconds to monitor a file once it's rotated in case some pending data is flushed. | `5` |
| `skip_empty_lines` | Skips empty lines in the log file from any further processing or output. | `false` |
| `skip_long_lines` | When a monitored file reaches its buffer capacity due to a very long line (`buffer_max_size`), the default behavior is to stop monitoring that file. `skip_long_lines` alters that behavior and instructs Fluent Bit to skip long lines and continue processing other lines that fit into the buffer size. | `false` |
| `static_batch_size` | Set the maximum number of bytes to process per iteration for the monitored static files (files that already exist upon Fluent Bit start). | `50M` |
| `tag` | Set a tag with `regexextract` fields that will be placed on lines read. For example, `kube.<namespace_name>.<pod_name>.<container_name>.<container_id>`. Tag expansion is supported: if the tag includes an asterisk (`*`), that asterisk will be replaced with the absolute path of the monitored file, with slashes replaced by dots. See [Workflow of Tail + Kubernetes Filter](../filters/kubernetes.md#workflow-of-tail-and-kubernetes-filter). | _none_ |
| `tag_regex` | Set a regular expression to extract fields from the filename. For example: `(?<pod_name>[a-z0-9](?:[-a-z0-9]*[a-z0-9])?(?:\\.[a-z0-9]([-a-z0-9]*[a-z0-9])?)*)_(?<namespace_name>[^_]+)_(?<container_name>.+)-(?<container_id>[a-z0-9]{64})\.log$`. | _none_ |
| `thread.ring_buffer.capacity` | Number of slots in the ring buffer for data entries when running in [threaded](../../administration/multithreading.md) mode. Each slot can hold one data entry. | `1024` |
| `thread.ring_buffer.window` | Percentage threshold (1-100) of the ring buffer capacity at which a flush is triggered when running in [threaded](../../administration/multithreading.md) mode. | `5` |
| `threaded` | Indicates whether to run this input in its own [thread](../../administration/multithreading.md#inputs). | `false` |
| `truncate_long_lines` | When enabled, truncates lines that exceed the buffer capacity after input encoding conversion to UTF-8. Use this option when dealing with character encoding conversions that might expand the line length. | `false` |
| `unicode.encoding` | Set the Unicode character encoding of the file data. This parameter requests two-byte aligned chunk and buffer sizes. If data isn't aligned for two bytes, Fluent Bit will use two-byte alignment automatically to avoid character breakages on consuming boundaries. Supported values: `UTF-16LE`, `UTF-16BE`, and `auto`. | _none_ |
| `watcher_interval` | Set the interval for the watcher that monitors symbolic link rotation. This is an advanced option for fine-tuning how often Fluent Bit checks if symbolic links have been rotated. | `2s` |
| `windows.path_encoding` | Windows only. Set the encoding Fluent Bit uses to interpret the configured `path` value. Supported values: `ansi`, `utf8` (also accepted as `utf-8`). See [Windows path encoding](#windows-path-encoding). | `ansi` |

## Buffers and memory management

The Tail plugin uses buffers to efficiently read and process log files. Understanding how these buffers work helps optimize memory usage and performance.

### File buffers versus Fluent Bit chunks

When a file is opened for monitoring, the Tail plugin allocates a buffer in memory of `buffer_chunk_size` bytes (defaults to 32&nbsp;KB). This buffer is used to read data from the file. If a single record (line) is longer than `buffer_chunk_size`, the buffer will grow up to `buffer_max_size` to accommodate it.

{% hint style="info" %}

These buffers are per-file. If you're monitoring many files, each file gets its own buffer, which can significantly increase memory usage.

{% endhint %}

### From buffers to chunks

Inside each file buffer, multiple lines or records might exist. The plugin processes these records and converts them to MessagePack format (binary serialization). This MessagePack data is then appended to what Fluent Bit calls a _chunk_, which is a collection of serialized records that belong to the same tag.

Although Fluent Bit has a soft limit of 2&nbsp;MB for chunks, input plugins like Tail can generate MessagePack buffers larger than 2&nbsp;MB, and the final chunk can exceed this soft limit.

### Memory protection with `mem_buf_limit`

If Fluent Bit isn't configured to use filesystem buffering, it needs mechanisms to protect against high memory consumption during backpressure scenarios (for example, when destination endpoints are down or network issues occur). The `mem_buf_limit` option restricts how much memory in chunks an input plugin can use.

When filesystem buffering is enabled, memory management works differently. For more details, see [Buffering](../../pipeline/buffering.md) and [Backpressure](../../administration/backpressure.md).

## Database file

File positioning behavior varies based on the presence or absence of a database file.

If a database file is present, the plugin restores the last known position (offset) from the database. If no previous position exists and `read_from_head` is `false`, it starts monitoring from the end of the file.

If no database file is present, positioning behavior depends on the value of `read_from_head`:

- When `read_from_head` is `true`, the plugin reads from the beginning of the file.
- When `read_from_head` is `false`, the plugin starts monitoring from the end of the file (classic "tail" behavior). This means that only new content written after Fluent Bit starts will be monitored.

The database file essentially stores `inode=offset` so it should be unique per instance of the plugin, for example if you have two tail inputs then use two separate `db` files for each. That way each tail input can independently track its own state.

{% hint style="info" %}

**Data Reliability and Recovery**

During normal operations and graceful shutdowns (SIGTERM), Fluent Bit synchronizes file offsets with the database to ensure no data is lost.

In unexpected shutdowns (for example, system crash, power loss, SIGKILL), Fluent Bit guarantees _at-least-once_ delivery. The database offset might slightly trail the actual processed position if an unexpected shutdown occurs after data is processed but before the new offset is committed to the database.

Upon restart, Fluent Bit resumes from the last committed checkpoint. This ensures no data is lost, though it might result in the re-ingestion of a minimal amount of previously processed records (duplication).

{% endhint %}

{% hint style="info" %}
The `unicode.encoding` parameter is dependent on the `simdutf` library, which is itself dependent on C++ version 11 or later. In environments that use earlier versions of C++, the `unicode.encoding` parameter will fail.

Additionally, the `auto` setting for `unicode.encoding` isn't supported in all cases, and can make mistakes when it tries to guess the correct encoding. For best results, use either the `UTF-16LE` or `UTF-16BE` setting if you know the encoding type of the target file.
{% endhint %}

## Monitor a large number of files

To monitor a large number of files, you can increase the `inotify` settings in your Linux environment by modifying the following `sysctl` parameters:

```text
sysctl fs.inotify.max_user_watches=LIMIT1
sysctl fs.inotify.max_user_instances=LIMIT2
```

Replace _`LIMIT1`_ and _`LIMIT2`_ with the integer values of your choosing. Higher values raise your `inotify` limit accordingly.

These changes revert upon reboot unless you write them to the appropriate `inotify.conf` file. Writing to the file ensures the settings persist across reboots. The specific filename can vary depending on how you built and installed Fluent Bit. For example, to write changes to a file named `fluent-bit_fs_inotify.conf`, run the following commands:

```shell
mkdir -p /etc/sysctl.d
echo fs.inotify.max_user_watches = LIMIT1 >> /etc/sysctl.d/fluent-bit_fs_inotify.conf
echo fs.inotify.max_user_instances = LIMIT2 >> /etc/sysctl.d/fluent-bit_fs_inotify.conf
```

Replace _`LIMIT1`_ and _`LIMIT2`_ with the integer values of your choosing.

You can also provide a custom systemd configuration file that overrides the default systemd settings for Fluent Bit. This override file must be located at `/etc/systemd/system/fluent-bit.service.d/override.conf` or `/etc/systemd/system/fluent-bit.service.d/override.yaml` depending on the configuration you choose. For example, you can add one of these snippets to your override file to raise the number of files that the Tail plugin can monitor:

{% tabs %}
{% tab title="override.yaml" %}

```yaml
service:
  limitnofile: LIMIT
```

{% endtab %}
{% tab title="override.conf" %}

```text
[Service]
  LimitNOFILE=LIMIT
```

{% endtab %}
{% endtabs %}

Replace _`LIMIT`_ with the integer value of your choosing.

If you don't already have an override file, you can use the following command to create one in the correct directory:

```shell
systemctl edit fluent-bit.service
```

### Inotify queue overflow handling

When the Linux inotify event queue overflows (indicated by an `IN_Q_OVERFLOW` event), Fluent Bit automatically reconciles all monitored files. During reconciliation it:

- Detects rotated files by comparing `inode` numbers and file names and re-registers watches as needed.
- Resets offset tracking for files that have been truncated.
- Retries watch registration for files that previously failed, for example due to `ENOSPC` when `fs.inotify.max_user_watches` is exhausted.

This behavior ensures that no log lines are silently skipped after a queue overflow. To reduce the risk of overflow, increase the kernel limits described in the previous section.

## Multiline support

Fluent Bit 1.8 and later supports multiline core capabilities for the Tail input plugin. Fluent Bit supports the both the old and new configuration mechanisms. To avoid breaking changes, users are encouraged to use the latest one. The two mechanisms are:

- Multiline core
- Old multiline

### Multiline core

Multiline core is exposed by the following configuration:

| Key | Description |
| :--- | :--- |
| `multiline.parser` | Specify one or multiple [Multiline Parser definitions](../parsers/multiline-parsing.md) to apply to the content. |

[Multiline Parser](../parsers/multiline-parsing.md) provides built-in configuration modes. When using a new `multiline.parser` definition, you must disable the old configuration from your tail section like:

- `parser`
- `parser_firstline`
- `parser_N`
- `multiline`
- `multiline_flush`
- `docker_mode`

### Multiline and containers

If you are running Fluent Bit to process logs coming from containers like Docker or CRI, you can use the built-in modes. This helps reassemble large messages originally split by Docker or CRI:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:
  inputs:
    - name: tail
      path: /var/log/containers/*.log
      multiline.parser: docker, cri
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[INPUT]
  Name              tail
  Path              /var/log/containers/*.log
  multiline.parser  docker, cri
```

{% endtab %}
{% endtabs %}

The two options separated by a comma mean Fluent Bit will try each parser in the list in order, applying the first one that matches the log.

It will use the first parser which has a `start_state` that matches the log.

For example, it will first try `docker`, and if `docker` doesn't match, it will then try `cri`.

### Pretty-printed JSON files

For log files that contain JSON objects split across multiple lines (pretty-printed JSON), use the built-in `json` multiline parser on tail. Pair it with the [Parser filter](../filters/parser.md) to parse the assembled `log` field.

For JSON Lines (one complete JSON object per line), set `parser: json` on the tail input instead. No multiline parser is needed.

See [Multiline parsing: JSON](../parsers/multiline-parsing.md#json) for a full configuration example.

### Old multiline configuration parameters

For the old multiline configuration, the following options exist to configure the handling of multiline logs:

| Key | Description | Default |
| :--- | :--- | :--- |
| `multiline` | If enabled, the plugin will try to discover multiline messages and use the proper parsers to compose the outgoing messages. When this option is enabled the Parser option isn't used. | `off` |
| `multiline_flush` | Wait period time in seconds to process queued multiline messages. | `4` |
| `parser_firstline` | Name of the parser that matches the beginning of a multiline message. The regular expression defined in the parser must include a group name (named `capture`), and the value of the last match group must be a string. | _none_ |
| `parser_N` | Optional. Extra parser to interpret and structure multiline entries. This option can be used to define multiple parsers. For example, `parser_1 ab1`, `parser_2 ab2`, `parser_N abN`. | _none_ |

### Old Docker mode configuration parameters

Docker mode exists to recombine JSON log lines split by the Docker daemon due to its line length limit. To use this feature, configure the tail plugin with the corresponding parser and then enable Docker mode using the `docker_mode`, `docker_mode_flush`, and `docker_mode_parser` parameters documented in the main [configuration parameters](#configuration-parameters) table.

## Get started

To tail text or log files, you can run the plugin from the command line or through the configuration file.

### Command line

From the command line you can let Fluent Bit parse text files with the following options:

```shell
fluent-bit -i tail -p path=/var/log/syslog -o stdout
```

### Configuration file

Append the following in your main configuration file:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:
  inputs:
    - name: tail
      path: /var/log/syslog

  outputs:
    - name: stdout
      match: '*'
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[INPUT]
  Name    tail
  Path    /var/log/syslog

[OUTPUT]
  Name   stdout
  Match  *
```

{% endtab %}
{% endtabs %}

### Old multiline example

When using multiline configuration you need to first specify `Multiline On` in the configuration and use the `Parser_Firstline` and additional parser parameters `Parser_N` if needed.

For example, you might be trying to read the following Java stack trace as a single event:

```text
Dec 14 06:41:08 Exception in thread "main" java.lang.RuntimeException: Something has gone wrong, aborting!
    at com.myproject.module.MyProject.badMethod(MyProject.java:22)
    at com.myproject.module.MyProject.oneMoreMethod(MyProject.java:18)
    at com.myproject.module.MyProject.anotherMethod(MyProject.java:14)
    at com.myproject.module.MyProject.someMethod(MyProject.java:10)
    at com.myproject.module.MyProject.main(MyProject.java:6)
```

Specify a `parser_firstline` parameter that matches the first line of a multiline event. When a match is made, Fluent Bit reads all future lines until another match with `parser_firstline` is made.

In this case you can use the following parser, which extracts the time as `time` and the remaining portion of the multiline as `log`.

{% tabs %}
{% tab title="parsers.yaml" %}

```yaml
parsers:
  - name: multiline
    format: regex
    regex: '/(?<time>[A-Za-z]+ \d+ \d+\:\d+\:\d+)(?<message>.*)/'
    time_key: time
    time_format: '%b %d %H:%M:%S'
```

{% endtab %}
{% tab title="parsers.conf" %}

```text
[PARSER]
  Name multiline
  Format regex
  Regex /(?<time>[A-Za-z]+ \d+ \d+\:\d+\:\d+)(?<message>.*)/
  Time_Key  time
  Time_Format %b %d %H:%M:%S
```

{% endtab %}
{% endtabs %}

To further parse the entire event, you can add additional parsers with `Parser_N` where N is an integer. The final Fluent Bit configuration looks like the following:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
parsers:
  - name: multiline
    format: regex
    regex: '/(?<time>[A-Za-z]+ \d+ \d+\:\d+\:\d+)(?<message>.*)/'
    time_key: time
    time_format: '%b %d %H:%M:%S'

pipeline:
  inputs:
      - name:  tail
        multiline: on
        read_from_head: true
        parser_firstline: multiline
        path: /var/log/java.log

  outputs:
      - name: stdout
        match: '*'
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
# Note this is added to parsers.conf and referenced in [SERVICE]
# [PARSER]
#   Name multiline
#   Format regex
#   Regex /(?<time>[A-Za-z]+ \d+ \d+\:\d+\:\d+)(?<message>.*)/
#   Time_Key  time
#   Time_Format %b %d %H:%M:%S

[INPUT]
  Name             tail
  Multiline        On
  Parser_Firstline multiline
  Path             /var/log/java.log

[OUTPUT]
  Name             stdout
  Match            *
```

{% endtab %}
{% endtabs %}

The output will be as follows:

```text
[0] tail.0: [1607928428.466041977, {"message"=>"Exception in thread "main" java.lang.RuntimeException: Something has gone wrong, aborting!
    at com.myproject.module.MyProject.badMethod(MyProject.java:22)
    at com.myproject.module.MyProject.oneMoreMethod(MyProject.java:18)
    at com.myproject.module.MyProject.anotherMethod(MyProject.java:14)
    at com.myproject.module.MyProject.someMethod(MyProject.java:10)", "message"=>"at com.myproject.module.MyProject.main(MyProject.java:6)"}]
```

## Tailing files keeping state

The _tail_ input plugin a feature to save the state of the tracked files, is strongly suggested you enabled this. For this purpose the `db` property is available.

For example:

```shell
fluent-bit -i tail -p path=/var/log/syslog -p db=/path/to/logs.db -o stdout
```

When Fluent Bit runs, the database file `_/path/to/logs.db` will be created. This database is backed by SQLite3. If you are interested in exploring the content, you can open it with the SQLite client tool:

```shell
sqlite3 tail.db
```

Which returns results like:

```text
-- Loading resources from /home/myusername/.sqliterc

SQLite version 3.14.1 2016-08-11 18:53:32
Enter ".help" for usage hints.
sqlite> SELECT * FROM in_tail_files;
id     name                              offset        inode         created
-----  --------------------------------  ------------  ------------  ----------
1      /var/log/syslog                   73453145      23462108      1480371857
sqlite>
```

When exploring, ensure Fluent Bit isn't hard working on the database file, or you will see `Error: database is locked` messages.

### Formatting SQLite

By default, SQLite client tools don't format the columns in a human-readable way. To explore the `in_tail_files` table, you can create a configuration file in `~/.sqliterc` with the following content:

```text
.headers on
.mode column
.width 5 32 12 12 10
```

## SQLite and write-ahead logging

Fluent Bit keeps the state or checkpoint of each file through using a SQLite database file. If the service is restarted, it can continue consuming files from it last checkpoint position (offset). The default options set are enabled for high performance and corruption-safe.

The SQLite journal mode enabled is write-ahead logging or `WAL`. This allows improved performance of read and write operations to disk. When enabled, you will see in your file system additional files being created, consider the following configuration statement:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:
  inputs:
    - name:  tail
      path: /var/log/containers/*.log
      db: test.db
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[INPUT]
  Name    tail
  Path    /var/log/containers/*.log
  DB      test.db
```

{% endtab %}
{% endtabs %}

The previous configuration enables a database file called `test.db` and in the same path for that file SQLite will create two additional files:

- `test.db-shm`
- `test.db-wal`

These two files support the `WAL` mechanism that helps improve performance and reduce the number system calls required. The `-wal` file refers to the file that stores the new changes to be committed. At some point the `WAL` file transactions are moved back to the real database file. The `-shm` file is a shared-memory type to allow concurrent-users to the `WAL` file.

### Write-ahead logging (`WAL`) and memory usage

The `WAL` mechanism gives higher performance but also might increase the memory usage by Fluent Bit. Most of this usage comes from the memory mapped and cached pages. In some cases you might see that memory usage keeps a bit high giving the impression of a memory leak, but actually isn't relevant unless you want your memory metrics back to normal. Fluent Bit 1.7.3 introduced the new option `db.journal_mode` that sets the journal mode for databases. By default, this mode is set to `WAL`. Allowed configurations for `db.journal_mode` are `DELETE | TRUNCATE | PERSIST | MEMORY | WAL | OFF` .

## File rotation

File rotation is properly handled, including `logrotate`'s `copytruncate` mode.

{% hint style="warning" %}

While file rotation is handled, there are risks of potential log loss when using `logrotate` with `copytruncate` mode:

- Race conditions: logs can be lost in the brief window between copying and truncating the file.
- Backpressure: if Fluent Bit is under backpressure, logs might be dropped if `copyttruncate` occurs before they can be processed and sent.
- See `logroate man page`: there is a very small-time slice between copying the file and truncating it, so some logging data might be lost.
- Final note: the `Path` patterns can't match the rotated files. Otherwise, the rotated file would be read again and lead to duplicate records.

{% endhint %}

## Path patterns

The wildcards that `path` and `exclude_path` support depend on the operating system. Fluent Bit scans each `path` pattern again every `refresh_interval`, so it picks up files that are created later.

On Linux and macOS:

- `path` supports `*`, `?`, and `[...]` in any part of the path, including directory names, such as `/var/log/*/app-*.log`. Wildcard matching is case-sensitive.
- Wildcards don't match names that start with `.`. Write the `.` explicitly, such as `/var/log/.*.log`.
- A leading `~` expands to the home directory of the user running Fluent Bit, and `~user` expands to that user's home directory.
- `path` doesn't support `{a,b}` alternatives or recursive matching. `**` works like `*` and matches within one directory level only.
- If Fluent Bit can't read a directory that a pattern needs, such as a subdirectory without read permission, it logs `read error, check permissions: <path>` and matches no files for the whole pattern until the next scan. On Linux, a missing directory in the part of the path before the first wildcard has the same effect.
- `exclude_path` patterns are matched against each file's path as `path` produced it, after `~` expansion, not only the filename. `*`, `?`, and `[...]` also match `/`, and a leading `.`. For example, `*.gz` excludes files ending in `.gz` in any directory, and `*/app-debug.log` excludes that file in any directory. `exclude_path` doesn't expand `~`.

On Windows:

- Only `*` makes `path` a pattern, and it can appear in directory names, such as `C:\logs\*\app-*.log`. `?` works only in a part of the path that also contains `*`. `[...]` isn't supported, and `~` isn't expanded. Matching isn't case-sensitive.
- `path` can use either `\` or `/` as the separator, including in patterns, such as `C:/logs/*.log`. Paths that start with `\\?\` must use `\`.
- Directories that can't be read are skipped without a log message, and the rest of the pattern is still scanned.
- `exclude_path` patterns are matched against both the full path and the filename, and matching isn't case-sensitive.
- Both `path` and `exclude_path` are interpreted according to `windows.path_encoding`. See [Windows path encoding](#windows-path-encoding).

## Symbolic links

By default, the Tail input follows symbolic links. When `follow_symlinks` is `false`, Fluent Bit opens each directory in a file's path without following links, and rejects the file if any component of the path is a symbolic link. On Windows, it also rejects junctions, mount points, and other reparse points. On Linux and macOS, a path with a `..` component is also rejected. On Windows, Fluent Bit first converts each matched path to an absolute path, which resolves `.` and `..` components, so only the components that remain are checked.

- On Linux and macOS, a file matched by `path` that's itself a symbolic link is skipped. The only message is `skip (invalid) entry=<path>` at the `debug` log level.
- If a directory in the path is a symbolic link, or on Windows if the file is a symbolic link, Fluent Bit logs `cannot open <path>` and doesn't tail the file. The file is checked again on every scan, so the error repeats every `refresh_interval`. Exclude these paths with `exclude_path`, or set `log_suppress_interval` to reduce the repeated messages.

The option applies to the file scan and to opening files. Rotation detection, file watching, and the database file still follow symbolic links.

Some common log locations rely on symbolic links. For example, the files in `/var/log/containers` on Kubernetes nodes are symbolic links, and `/var` and `/tmp` on macOS are symbolic links. Keep the default value for paths like these. The [Kubernetes](../filters/kubernetes.md) filter reads metadata from tags based on `/var/log/containers` file names by default, so keep `follow_symlinks` set to `true` when you use it with that layout.

## Windows path encoding

The `windows.path_encoding` parameter is available in Fluent Bit version 5.1 and greater, and applies only to Windows.

By default, Fluent Bit interprets the `path` value using the system's active ANSI code page and calls the ANSI Windows file APIs. Paths containing characters that the active code page can't represent, such as Japanese or emoji directory names on a system using a Western code page, can't be matched or opened in this mode.

Setting `windows.path_encoding` to `utf8` makes Fluent Bit treat the configured path as UTF-8, convert it to UTF-16, and call the wide-character Windows file APIs to glob, stat, and open files. Fluent Bit also handles extended-length path prefixes such as `\\?\` in this mode, so it can reach paths longer than the legacy `MAX_PATH` limit. Filenames reported in the records are converted back to UTF-8.

If you set `windows.path_encoding` to any value other than `ansi`, `utf8`, or `utf-8`, Fluent Bit logs an error and the plugin fails to start.

This parameter controls how Fluent Bit reads the path, not how it reads the contents of a file. To convert the encoding of the log data itself, see [Character encoding conversion](#character-encoding-conversion).

The following example enables UTF-8 path handling. Write the `path` value as UTF-8, and save your configuration file with UTF-8 encoding so that Fluent Bit receives the path as you intended:

{% tabs %}
{% tab title="windows-fluent-bit.yaml" %}

```yaml
pipeline:
  inputs:
    - name: tail
      path: 'C:\logs\app\*.log'
      windows.path_encoding: utf8
```

{% endtab %}
{% tab title="windows-fluent-bit.conf" %}

```text
[INPUT]
  Name                  tail
  Path                  C:\logs\app\*.log
  Windows.Path_Encoding utf8
```

{% endtab %}
{% endtabs %}

## Character encoding conversion

This feature allows Fluent Bit to convert logs from various character encodings into the standard UTF-8 format.
This is crucial for processing logs from systems, especially Windows, that use legacy or non-UTF-8 encodings.
Proper conversion ensures that your log data is correctly parsed, indexed, and searchable.

### When to use this feature

You should use this feature if your log files or messages aren't in UTF-8 and you are seeing garbled or incorrectly rendered characters.
This is common in environments that use:

- Modern Windows applications that log in UTF-16.

- Legacy Windows systems with applications that use traditional code pages (for example, ShiftJIS, GBK, Win1252).

### Character encoding configuration parameters

To enable encoding conversion, you will use one of the following two parameters within an input plugin configuration.

1. `unicode.encoding`

   Use this parameter for high-performance conversion of UTF-16 encoded logs to UTF-8. This method utilizes modern processor features (SIMD instructions) to accelerate the conversion process, making it highly efficient.

   - Use Case: Ideal for logs coming from modern Windows environments that default to UTF-16.
   - Supported Values:
     - `UTF-16LE` (Little-Endian)
     - `UTF-16BE` (Big-Endian)

1. `generic.encoding`

   Use this parameter to convert from a wide variety of other character encodings, particularly legacy Windows code pages.

   - Use Case: Essential for logs from older systems or applications configured for specific regions, common in East Asia and Eastern Europe.
   - Supported values: You can use any of the names or aliases in the following list.

### East Asian encodings

- `ShiftJIS` (Aliases: `SJIS`, `CP932`, `Windows-31J`)
- `GB18030`
- `GBK`: (Alias: `CP936`)
- `UHC` (Unified Hangul Code): (Aliases: `CP949` and `Windows-949`)
- `Big5`: (Alias: `CP950`)

### Windows (ANSI) encodings

- `Win1250` (Central European): (Alias: `CP1250`)
- `Win1251` (Cyrillic): (Alias: `CP1251`)
- `Win1252` (Western European / Latin): (Alias: `CP1252`)
- `Win1253` (Greek): (Alias: `CP1253`)
- `Win1254` (Turkish): (Alias: `CP1254`)
- `Win1255` (Hebrew): (Alias: `CP1255`)
- `Win1256` (Arabic): (Alias: `CP1256`)

### DOS (OEM) encodings

- `Win866` (Cyrillic - DOS): (Alias: `CP866`)
- `Win874` (Thai): (Alias: `CP874`)

### Configuration example

Here is an example of how to use `generic.encoding` with the Tail input plugin to read a log file encoded in ShiftJIS.

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:
    inputs:
      - name:  tail
        path: /var/log/containers/*.log
        generic.encoding:    ShiftJIS
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[INPUT]
    Name                tail
    Path                C:\path\to\your\sjis.log
    Generic.Encoding    ShiftJIS
```

{% endtab %}
{% endtabs %}

## Metrics

The Tail input plugin exposes plugin-specific metrics through the internal HTTP monitoring interface. The following table lists the metrics that apply to this plugin. [Monitoring](../../administration/monitoring.md) remains the complete reference for Fluent Bit metrics, including the labels attached to each one and the endpoints that expose them.

These metrics track file lifecycle events, processing progress, and unread byte abandonment:

| Metric | Type | Description | Unit |
| ------ | ---- | ----------- | ---- |
| `fluentbit_input_files_opened_total` | counter | The total number of opened files. | files |
| `fluentbit_input_files_closed_total` | counter | The total number of closed files. | files |
| `fluentbit_input_files_rotated_total` | counter | The total number of rotated files. | files |
| `fluentbit_input_files_processed_bytes_total` | counter | The cumulative number of raw source-file bytes processed. This counter advances with the resumable offset, so bytes held in the buffer as an incomplete trailing line aren't counted until that line completes. | bytes |
| `fluentbit_input_files_abandoned_bytes_total` | counter | The cumulative number of unread raw source-file bytes discarded when a monitored file is truncated or removed from the monitored list. Removal includes file deletion, rotation, and `rotate_wait` expiration. | bytes |
| `fluentbit_input_long_line_skipped_total` | counter | The total number of skipped occurrences for long lines when `skip_long_lines` is enabled. | occurrences |
| `fluentbit_input_long_line_truncated_total` | counter | The total number of truncated occurrences for long lines when `truncate_long_lines` is enabled. | occurrences |
| `fluentbit_input_multiline_truncated_total` | counter | The total number of truncated occurrences for multiline messages when `multiline.parser` is configured. | occurrences |

### Monitor log completeness

Comparing `fluentbit_input_files_processed_bytes_total` and `fluentbit_input_files_abandoned_bytes_total` provides a lag-independent indicator of whether log data was fully drained before files were removed from rotation or deleted:

$$
\text{Completeness} = \frac{\text{processed\_bytes}}{\text{processed\_bytes} + \text{abandoned\_bytes}}
$$

The denominator is zero when both counters are `0`, which is the case at startup before Fluent Bit processes or abandons any bytes. Treat the ratio as not applicable in that case instead of as a failure. Alerting rules must guard against this division by zero.

When the denominator is non-zero and `fluentbit_input_files_abandoned_bytes_total` is `0`, the ratio is `1.0`. This is the expected value under normal operation without premature file removal or backpressure drops during rotation.

Both metrics are cumulative counters, so this formula reports completeness across the entire lifetime of the Fluent Bit process. A single abandonment event lowers the value permanently, even after the underlying problem is fixed. To measure completeness over a recent window instead, apply the same formula to the rate of each counter:

```text
sum(rate(fluentbit_input_files_processed_bytes_total[5m]))
/
(sum(rate(fluentbit_input_files_processed_bytes_total[5m]))
  + sum(rate(fluentbit_input_files_abandoned_bytes_total[5m])) > 0)
```

The trailing `> 0` drops the result when the denominator is zero, which happens when both counters exist but neither advances during the window. Without that filter, the query evaluates `0 / 0` and returns a NaN sample instead of an empty result.
