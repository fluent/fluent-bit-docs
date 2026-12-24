---
noRobotsIndex: true
---

# Buffer

{% hint style="warning" %}
Fluent Bit 1.0 has reached end of life and no longer receives updates. For supported versions, see the [current documentation](https://docs.fluentbit.io/manual).
{% endhint %}

When the data or logs are ready to be routed to some destination, by default they are buffered in memory.

![](../.gitbook/assets/logging_pipeline_buffer%20%281%29%20%281%29%20%282%29%20%282%29%20%282%29%20%282%29%20%282%29%20%282%29.png)

> Note that buffered data is not longer a raw text, instead it's in Fluent Bit internal binary representation.

Optionally Fluent Bit offers a buffering mechanism in the file system that acts as a _backup system_ to avoid data loss in case of system failures.

