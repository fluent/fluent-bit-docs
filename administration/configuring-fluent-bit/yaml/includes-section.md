# Includes

The `includes` section of YAML configuration files lets you specify additional YAML files to be combined with the current configuration. This lets you organize complex configurations into smaller, manageable files and include them as needed.

These files are identified as a list of filenames and can include relative or absolute paths. If a path isn't specified as absolute, it will be treated as relative to the file that includes it. In v5.1.3 or later, if the file isn't found relative to the including file, Fluent Bit tries the path relative to the working directory. On Windows, both `\` and `/` work as path separators, and drive-letter and Universal Naming Convention (UNC) paths are treated as absolute.

## Usage

The following example demonstrates how to include additional YAML files using relative path references. This is the file system path structure:

```text
├── fluent-bit.yaml
├── inclusion-1.yaml
└── subdir
    └── inclusion-2.yaml
```

{% hint style="info" %}
Environment variables aren't supported in includes section. The path for each file must be specified as a literal string or as an alias of a string. For more information about aliases, see [Defaults](./defaults-section.md).
{% endhint %}

You can reference these files in `fluent-bit.yaml` as follows:

```yaml
includes:
  - inclusion-1.yaml
  - subdir/inclusion-2.yaml
```

Ensure that the included files are formatted correctly and contain valid YAML configurations for seamless integration.

## How includes are combined

Fluent Bit combines the main file and every included file into one configuration before it reads any section:

- Each included file's top-level sections are inserted where its `includes` entry appears, in list order. Fluent Bit reads each file in the list before it reads the next entry, and included files can have their own `includes` section.
- Sections such as `pipeline` can appear in more than one file. Their contents are combined in the order described in the previous item. The `service` section is an exception: defining `service` more than once, in one file or across files, is an error. In v5.2.3 or later, an [overlay](#overlays) file can define `service` to change the existing settings.
- The `includes` key must be written literally as a top-level key. It can't come from a merge key (`<<`). The `includes` key isn't case-sensitive.

Because included files are combined in this order, YAML anchors defined in an included file can be used by aliases that appear after the `includes` entry for that file. For details, see [Defaults](./defaults-section.md).

## Wildcards

An include path that contains `*` is a wildcard pattern. A path without `*` is opened as a literal filename, even if it contains other wildcard characters such as `?` or `[`.

- A relative wildcard pattern is resolved only against the directory of the including file. It doesn't fall back to the working directory.
- On Linux and macOS, a relative pattern that matches no files logs a `no match` warning and is skipped. An absolute pattern must match at least one file, or Fluent Bit stops with an error. A directory in the pattern that exists but can't be read, such as one without read permission, is an error for both kinds of pattern. To keep a drop-in directory optional, use a relative pattern, or keep a placeholder file in the directory.
- On Windows, a pattern that matches no files, or whose directory can't be read, is skipped without a warning, whether it's relative or absolute.
- On Linux and macOS, a directory whose name matches the pattern is read as a file, which is an error. Windows skips directories.
- A pattern can match the including file itself. For example, `*.yaml` in `fluent-bit.yaml` matches `fluent-bit.yaml`, which is an error. Keep files that are included by a wildcard in their own directory.
- Fluent Bit doesn't sort the files matched by a pattern. Don't rely on the order of files matched by one pattern, for example for anchors that one matched file defines and another uses. List those files as separate entries instead.

{% hint style="warning" %}
A file included by a wildcard can define any configuration, such as inputs that run commands, outputs that send data to other hosts, or plugins to load. It can also redefine anchors used elsewhere, and variables in the `env` section. New `env` values also apply where those variables are used earlier in the configuration. Anyone who can add a file to a matched directory can change what Fluent Bit runs and where it sends data. Make sure that only the account that runs Fluent Bit, or an administrator, can write to directories matched by a wildcard. Listing a file explicitly doesn't protect its anchors: a file matched by a later wildcard can redefine an anchor, and aliases after that use the new value. Restricting write access to the matched directories is the only protection.
{% endhint %}

## Overlays

In v5.2.3 or later, an `includes` entry that starts with `$overlay` names an overlay file. An overlay changes settings in the configuration that's already loaded, instead of adding its sections to it. Use overlays to keep a base configuration and change some of its settings for each site or environment.

### Overlay example

Put the following three files in the same directory and start Fluent Bit with `fluent-bit -c main.yaml`.

In `main.yaml`:

```yaml
includes:
  - $overlay service-defaults.yaml
  - $overlay site-defaults.yaml

service:
  flush: 5
  telemetry:
    metrics:
      logs:
        tag_records:
          enabled: true
          max_series: 100

pipeline:
  inputs:
    - name: dummy
      alias: app
      samples: 1
      tag: app.base
  outputs:
    - name: stdout
      match: 'app.*'
```

In `service-defaults.yaml`:

```yaml
service:
  flush: 2

pipeline:
  inputs:
    - name: dummy
      alias: app
      tag: app.service
```

In `site-defaults.yaml`:

```yaml
service:
  telemetry:
    metrics:
      logs:
        tag_records:
          max_series: 20

pipeline:
  inputs:
    - name: dummy
      alias: app
      tag: app.site
```

After both overlays, the effective settings are:

```yaml
service:
  flush: 2
  telemetry:
    metrics:
      logs:
        tag_records:
          enabled: true
          max_series: 20

pipeline:
  inputs:
    - name: dummy
      alias: app
      samples: 1
      tag: app.site
  outputs:
    - name: stdout
      match: 'app.*'
```

The first overlay sets `flush`. The second sets `max_series` and the final tag. Both overlays change the same `dummy` input, which they find by its alias, `app`. The values of `enabled` and `samples` come from `main.yaml`.

### Order

Fluent Bit reads the main file, including its ordinary `includes` entries, and then applies its overlays from top to bottom. When a value is set in more than one file, the last file applied wins.

An overlay can list its own overlays. Fluent Bit applies them right after the overlay that lists them, before it moves on to the next entry in the parent file. For example, if `main.yaml` lists `$overlay sites/site3.yaml` and then `$overlay final.yaml`, and `sites/site3.yaml` lists `$overlay site4.yaml`, the order is `main.yaml`, `sites/site3.yaml`, `sites/site4.yaml`, and then `final.yaml`.

Overlay paths resolve like ordinary include paths, so `site4.yaml` is found relative to `sites/site3.yaml`. An overlay path can be a wildcard pattern, but Fluent Bit doesn't sort the files that a pattern matches. To control which overlay wins, list each overlay file in its own entry.

### What an overlay can change

An overlay file can contain only a `service` section and `pipeline.inputs`. Declare outputs, filters, `env` variables, and other sections in the base configuration.

- `service`: the overlay's settings are merged into the existing `service` section. Nested maps are merged key by key. Other values, including lists, replace the earlier value. A value that changes between a map and another type replaces the whole value. Top-level `service` keys follow the usual spelling rules, so `log_level` and `logLevel` are the same key. Keys inside nested maps are case-sensitive.
- `pipeline.inputs`: an overlay input with an `alias` that matches an existing input changes that input. The match is exact and uses the `alias` value as written, before environment variables are replaced. The input keeps its place in the pipeline, and its `name` must match the existing input. Each property in the overlay replaces the existing value, and a `processors` entry replaces all of the input's processors. An overlay input without an alias, or with an alias that doesn't match, is added as a new input.

Each input must have exactly one `name` and at most one non-empty `alias`. When a configuration uses overlays, each alias must be unique within the main configuration and within each overlay file. Later overlays can change the same alias again.

Each overlay file must hold a single YAML document, and it has its own anchors: it can't use anchors defined in the main file or in another overlay. Within an overlay file, aliases and merge keys (`<<`) work as described in [Defaults](./defaults-section.md). An overlay file can also have ordinary `includes` entries. The files they include belong to the overlay and share its anchors.

### Overlay file names

Fluent Bit treats an entry as an overlay when its value starts with `$overlay` followed by a space, a tab, or nothing else. This also applies to a quoted value or to an alias of a string. To include an ordinary file whose name starts with `$overlay` and a space, write the path as `./$overlay site.yaml`.

Only the main file and overlay files can list overlays. A file included by an ordinary `includes` entry can't.

### Overlay errors

Fluent Bit stops with an error when any of the following happens:

- An overlay entry has no path. The error is `$overlay requires a file path`.
- An overlay file can't be read or applied. The error is `could not apply overlay '<path>'`, after the error that caused it.
- An overlay entry is in a file included by an ordinary `includes` entry. The error is `$overlay requires an entry or overlay file`.
- An overlay file contains more than one YAML document. The error is `expected one YAML document per overlay file in <file>`. When the main file lists overlays, it must also contain a single document, or the error is `overlays require a single entry document`.
- An overlay contains a section other than `service` and `pipeline.inputs`. The error is `unsupported overlay section '<section>'`, or `overlays support only service and pipeline.inputs` for an `env` section.
- An overlay input's alias matches an input with a different plugin name. The error is `plugin mismatch for overlay input '<alias>'`.
- An input doesn't have exactly one `name`, or has more than one `alias`, or an empty one. The error is `overlay inputs require one plugin name and at most one nonempty alias`.
- Two inputs in the main configuration or in the same overlay file use the same alias. The error is `duplicate input alias '<alias>' within configuration layer`.
- One file defines `service` more than once, or the same file is listed more than once. These are the same errors as for ordinary includes.
- The configuration lists 4,096 or more overlays. The error is `overlay include limit exceeded`.

## Limits and errors

Fluent Bit stops with an error when any of the following happens:

- An included file can't be opened. The error is the system error, such as `No such file or directory`.
- An included file contains invalid YAML. The error names the file, line, and column.
- The same path is included more than once, for example by a listed file and a wildcard pattern in the same directory that also matches it. The error is `file '<path>' is already included`.
- A file includes itself, directly or through other files, by a path in the same directory as the original. This returns the same error.
- A chain of nested includes is longer than 256 files, counting the main file. The error is `maximum YAML include depth (256) exceeded`.
- The configuration uses more than 4,096 files, including the main file and empty files. The error is `YAML included file limit (4096) exceeded`.
- A wildcard pattern has more than four path components that contain a wildcard. In a pattern with `*`, the `*` and `?` characters count as wildcards. On Linux and macOS, bracket expressions such as `[ab]` also count, and a character escaped with a backslash doesn't. The error is `include pattern '<pattern>' has more than 4 path components with wildcards`.
- A wildcard pattern has more than 64 path components, counted from the first component that contains a wildcard to the end of the pattern. On Linux and macOS, an unescaped `[` starts the count even if no `]` closes it. The error is `include pattern '<pattern>' has more than 64 path components to expand`.
- A wildcard pattern doesn't fit in the maximum path length of the system, such as 4,096 bytes on Linux or 260 characters on Windows. A relative pattern is measured after it's joined to the directory of the including file. On Linux and macOS, the error is usually `include pattern '<pattern>' is longer than <N> bytes`. If a relative pattern is too long to be joined to the directory, or on Windows, only the `including file` line described after this list is logged.
- The combined files exceed the limits listed in [Defaults](./defaults-section.md#limits).

On Linux and macOS, the wildcard limits apply to the pattern after it's joined to the directory of the including file, so wildcard characters in that directory also count. The error message shows the joined pattern, shortened to 128 characters.

For an include error, a following line names the including file, the line number, and the `includes` entry that failed, such as `including file 'missing.yaml' at fluent-bit.yaml:2`. If the entry or the whole `includes` list is an alias, the file and line number are where the path is written instead. For an aliased entry, such as `- *inputs_file`, that's the anchor. For an aliased list, it's the item inside the anchored list. That location can be in a different file.

On Linux and macOS, an include loop is always stopped with an error, whatever paths it uses. One exception applies to the previous list. Fluent Bit reads a link to an including file in a different directory as a separate file, because its relative includes resolve against that directory. That file is included again without an error and creates its plugins twice. Other repeated includes are detected by comparing paths, not files. The same file reached through a different path, such as `./inputs.yaml` and `inputs.yaml`, an absolute path, or a symbolic link, is also included again without an error. Write the path to each file in only one way.
