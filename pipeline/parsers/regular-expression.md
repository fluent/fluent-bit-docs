# Regular expression format

Use the _regular expression_ parser format to create custom parsers with Ruby regular expressions. These regular expressions use named capture to define which content belongs to which key name.

Use [Tail multiline](../inputs/tail.md#multiline-support) when you need to support regular expressions across multiple lines from a `tail`. The Tail input plugin treats each line as a separate entity.

{% hint style="warning" %}

This parser uses Onigmo, which is a backtracking regular expression's engine. When using complex regular expression patterns, Onigmo can take a long time to perform pattern matching. This can cause a [regular expression denial of service (ReDoS)](https://community.owasp.org/attacks/Regular_expression_Denial_of_Service_-_ReDoS).

{% endhint %}

Setting the format to regular expressions requires a `regex` configuration key.

For available configuration parameters, see [Configuring custom parsers](configuring-parser.md).

## Regular expression work limit

In v5.2 or later, Fluent Bit limits how much work the regular expression engine can do for each search, which the engine calls the match operation limit. The limit applies to every regular expression in Fluent Bit, not only to parsers. A search can use up to 10,000,000 engine steps. For a search that scans the text, the steps from all starting positions count toward the same limit. The limit is set when Fluent Bit is built and can't be configured.

When a search reaches the limit, it fails, and Fluent Bit logs an error such as `[regex] search failed: -17`, or `[router] regex match failed: -17` for tag matching. The code `-17` means the limit was reached. Most features treat the failed search as no match, so the effect depends on where the expression is used:

- The [Parser](../filters/parser.md) filter keeps the original record and tries the next parser, if any.
- The [Syslog](../inputs/syslog.md) input logs the warning `error parsing log message with parser '<name>'` and drops the message.
- A [Grep](../filters/grep.md) filter `regex` rule drops the record, and an `exclude` rule keeps it.
- A [conditional routing](../router.md#conditional-routing) `regex` rule evaluates to false, and a `not_regex` rule evaluates to true.
- A `match_regex` pattern on a filter or output doesn't match the tag, so the filter isn't applied, or the records aren't routed to the output. Filters match the tag each time records are added, and outputs each time a chunk is created, so the error can repeat many times for the same tag.
- A [multiline](multiline-parsing.md) rule treats the line as not matching.
- A [Tail](../inputs/tail.md) input `tag_regex` that fails for a filename prevents that file from being read.
- Some features don't treat a failed search as no match. A failed search can count as a match in [Sampling](../processors/sampling.md) processor attribute conditions. The same applies to the include, exclude, ignore, allow, and deny lists of the [Node exporter metrics](../inputs/node-exporter-metrics.md), [Process exporter metrics](../inputs/process-exporter-metrics.md), and [Windows exporter metrics](../inputs/windows-exporter-metrics.md) inputs. It also applies to the name and type filters of the [Thermal](../inputs/thermal.md) input. Depending on the list, the item can then be included or excluded unexpectedly. If you use regular expressions in these features, check the logs for `search failed` errors.

{% hint style="warning" %}

A regular expression can run on data from sources you don't control, such as record fields or tags received by the [Forward](../inputs/forward.md) input. Crafted values can then reach the limit on purpose and change the outcome. For example, they can skip a filter, or keep a record that a Grep `exclude` rule should drop, because a failed `exclude` search keeps the record. For these expressions, use anchored patterns, and avoid nested quantifiers such as `(a+)+` and repeated alternatives that can match the same text, such as `(a|a)*` or `(\w|\d)+`. These alternatives can reach the limit even in an anchored pattern without nested quantifiers. Don't rely on regular expression matching alone for filtering that must always apply.

{% endhint %}

## Regular expression nesting limit

Fluent Bit can't compile a regular expression that's nested more than 255 levels deep. Each group, such as `(?:...)`, `(...)`, or `(?=...)`, adds a level, and so does each character class, such as `[a-z]`. A quantifier, such as `*`, `+`, `?`, or `{1}`, adds a level on top of the expression it repeats, whether that's a group or a single character. Alternatives separated by `|` don't add levels. For example, 255 nested groups compile, but 128 nested groups that each have a quantifier don't, and neither do 255 nested groups that contain `[a]` or `a*`. Like the work limit, this limit applies to every regular expression in Fluent Bit and can't be configured.

In most features, a regular expression that can't be compiled stops Fluent Bit from starting. For example, a parser logs `Invalid regex pattern`, and a [Grep](../filters/grep.md) filter logs `could not compile regex pattern`. The message doesn't say why the expression can't be compiled, so if the expression is valid, check its nesting depth. Some features handle the error differently:

- A [Tail](../inputs/tail.md) input logs `invalid 'tag_regex' config value`, ignores `tag_regex`, and tags records as if `tag_regex` weren't set. A `*` in `tag` is still replaced with the path of the monitored file, as described for the Tail [`tag`](../inputs/tail.md#configuration-parameters) setting.
- A [conditional routing](../router.md#conditional-routing) `regex` or `not_regex` rule doesn't log an error, and the condition evaluates to false.
- A `match_regex` pattern on a filter or output doesn't log an error and is ignored. A filter that also sets `match` uses `match` instead. A filter without `match` stops Fluent Bit from starting with the message `NO match rule for <name> filter instance`. An output without `match` logs `NO match for <name> output instance` and receives no records through tag matching. It still receives the records of any conditional route that sends records to it, and in a pipeline with one input, one output, and no conditional routes, it receives all records.

The `--dry-run` option reports this error for parsers, multiline parsers, and processor `condition` rules. It doesn't report errors in expressions that plugins compile when Fluent Bit starts, such as the rules of the Grep filter or the Content Modifier processor, or in `match_regex`, `tag_regex`, and conditional routing expressions.

## Configuration parameters

The `regex` parser supports the following format-specific configuration parameter:

| Key | Description | Default |
| --- | ----------- | ------- |
| `skip_empty_values` | If enabled, the parser ignores empty values of the record. | `true` |

Fluent Bit uses the [Onigmo](https://github.com/k-takata/Onigmo) regular expression library in Ruby mode.

You can use only alphanumeric characters and underscore in group names. For example, a group name like `(?<user-name>.*)` causes an error due to the invalid dash (`-`) character. Use the [Rubular](https://rubular.com/) web editor to test your expressions.

The following parser configuration example provides rules that can be applied to an Apache HTTP Server log entry:

{% tabs %}
{% tab title="parsers.yaml" %}

```yaml
parsers:
  - name: apache
    format: regex
    regex: '^(?<host>[^ ]*) [^ ]* (?<user>[^ ]*) \[(?<time>[^\]]*)\] "(?<method>\S+)(?: +(?<path>[^\"]*?)(?: +\S*)?)?" (?<code>[^ ]*) (?<size>[^ ]*)(?: "(?<referer>[^\"]*)" "(?<agent>[^\"]*)")?$'
    time_key: time
    time_format: '%d/%b/%Y:%H:%M:%S %z'
    types: pid:integer size:integer
```

{% endtab %}
{% tab title="parsers.conf" %}

```text
[PARSER]
  Name   apache
  Format regex
  Regex  ^(?<host>[^ ]*) [^ ]* (?<user>[^ ]*) \[(?<time>[^\]]*)\] "(?<method>\S+)(?: +(?<path>[^\"]*?)(?: +\S*)?)?" (?<code>[^ ]*) (?<size>[^ ]*)(?: "(?<referer>[^\"]*)" "(?<agent>[^\"]*)")?$
  Time_Key time
  Time_Format %d/%b/%Y:%H:%M:%S %z
  Types code:integer size:integer
```

{% endtab %}
{% endtabs %}

As an example, review the following Apache HTTP Server log entry:

```text
192.168.2.20 - - [29/Jul/2015:10:27:10 -0300] "GET /cgi-bin/try/ HTTP/1.0" 200 3395
```

This log entry doesn't provide a defined structure for Fluent Bit. Enabling the proper parser can help to make a structured representation of the entry:

```text
[1154104030, {"host"=>"192.168.2.20",
              "user"=>"-",
              "method"=>"GET",
              "path"=>"/cgi-bin/try/",
              "code"=>"200",
              "size"=>"3395",
              "referer"=>"",
              "agent"=>""
              }
]
```
