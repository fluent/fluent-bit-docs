---
description: >-
  The docker input plugin allows you to collect Docker container metrics such as
  memory usage and CPU consumption.
noRobotsIndex: true
---

# Docker Metrics

{% hint style="warning" %}
Fluent Bit 1.7 has reached end of life and no longer receives updates. For supported versions, see the [current documentation](https://docs.fluentbit.io/manual).
{% endhint %}

Content:

* [Configuration Parameters](https://github.com/fluent/fluent-bit-docs/tree/4961938ae3018e520208ebdfa1b2181f6332d2ca/pipeline/inputs/docker.md#configuration-parameters)
* [Configuration File](https://github.com/fluent/fluent-bit-docs/tree/4961938ae3018e520208ebdfa1b2181f6332d2ca/pipeline/inputs/docker.md#configuration-file)

## Configuration Parameters

The plugin supports the following configuration parameters:

| Key | Description | Default |
| :--- | :--- | :--- |
| Interval\_Sec | Polling interval in seconds | 1 |
| Include | A space-separated list of containers to include |  |
| Exclude | A space-separated list of containers to exclude |  |

If you set neither `Include` nor `Exclude`, the plugin will try to get metrics from _all_ the running containers.

## Configuration File

Here is an example configuration that collects metrics from two docker instances \(`6bab19c3a0f9` and `14159be4ca2c`\).

```python
[INPUT]
    Name         docker
    Include      6bab19c3a0f9 14159be4ca2c
[OUTPUT]
    Name   stdout
    Match  *
```

This configuration will produce records like below.

```text
[1] docker.0: [1571994772.00555745, {"id"=>"6bab19c3a0f9", "name"=>"postgresql", "cpu_used"=>172102435, "mem_used"=>5693400, "mem_limit"=>4294963200}]
```

