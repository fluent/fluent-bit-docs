---
noRobotsIndex: true
---

# Getting Started

{% hint style="warning" %}
Fluent Bit 1.3 has reached end of life and no longer receives updates. For supported versions, see the [current documentation](https://docs.fluentbit.io/manual).
{% endhint %}

[Fluent Bit](http://fluentbit.io) is a straightforward tool and to get started with it we need to understand it basic workflow. Consider the following diagram a global overview of it:

![Fluent Bit Workflow](../.gitbook/assets/logging_pipeline%20%281%29.png)

| Interface | Description |
| :--- | :--- |
| [Input](input.md) | Entry point of data. Implemented through _Input Plugins_, this interface allows to gather or receive data. E.g: log file content, data over TCP, built-in metrics, etc. |
| [Parser](parser.md) | Parsers allow to convert unstructured data gathered from the Input interface into a structured one. Parsers are optional and depends on Input plugins. |
| [Filter](filter.md) | The filtering mechanism allows to _alter_ the data ingested by the Input plugins. Filters are implemented as plugins. |
| [Buffer](buffer.md) | By default, the data ingested by the Input plugins, resides in memory until is routed and delivered to an Output interface. |
| [Routing](routing.md) | Data ingested by an Input interface is _tagged_, that means that a Tag is assigned and this one is used to determinate where the data should be routed based on a _match_ rule. |
| [Output](output.md) | An output defines a destination for the data. Destinations are handled by output plugins. Note that thanks to the Routing interface, the data can be delivered to multiple destinations. |

