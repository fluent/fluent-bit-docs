---
noRobotsIndex: true
---

# Filters as processors

{% hint style="warning" %}
Fluent Bit 4.0 has reached end of life and no longer receives updates. For supported versions, see the [current documentation](https://docs.fluentbit.io/manual).
{% endhint %}

You can use any [filter](../filters.md) as a processor in Fluent Bit.

{% hint style="info" %}

Only [YAML configuration files](../../administration/configuring-fluent-bit/yaml.md) support processors.

{% endhint %}

## Grep example

In this example, the [Grep](../filters/grep.md) filter is an output processor that sends log records only if they match a specified regular expression.

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:
  inputs:
    - name: tail
      path: lines.txt
      parser: json

  outputs:
    - name: stdout
      match: '*'

      processors:
        logs:
          - name: grep
            regex: log aa
```

{% endtab %}
{% endtabs %}
