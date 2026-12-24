---
description: An overview of free public labs for learning how to successfully use Fluent Bit.
noRobotsIndex: true
---

# Lab resources

{% hint style="warning" %}
Fluent Bit 4.2 has reached end of life and no longer receives updates. For supported versions, see the [current documentation](https://docs.fluentbit.io/manual).
{% endhint %}

<img referrerpolicy="no-referrer-when-downgrade" src="https://static.scarf.sh/a.png?x-pxid=83d7b072-bdfc-4f7d-810d-3ab42267ff54" />

To use these lab resources to their full extent, you'll need to [install](../installation/downloads.md) resources in your local environment to test and run Fluent Bit.

## O11y workshops by Chronosphere

Chronosphere provides several [open source observability workshops](https://o11y-workshops.gitlab.io/), including a Fluent Bit workshop:

{% embed url="https://o11y-workshops.gitlab.io/workshop-fluentbit/" %}
Fluent Bit workshop for getting started with cloud native telemetry pipelines
{% endembed %}

1. [Lab 1 - Introduction to Fluent Bit](https://o11y-workshops.gitlab.io/workshop-fluentbit/#/3)
1. [Lab 2 - Installing Fluent Bit](https://o11y-workshops.gitlab.io/workshop-fluentbit/#/4)
1. [Lab 3 - Exploring First Pipelines](https://o11y-workshops.gitlab.io/workshop-fluentbit/#/5)
1. [Lab 4 - Exploring More Pipelines](https://o11y-workshops.gitlab.io/workshop-fluentbit/#/6)
1. [Lab 5 - Understanding Backpressure](https://o11y-workshops.gitlab.io/workshop-fluentbit/#/7)
1. [Lab 6 - Avoid Telemetry Data Loss](https://o11y-workshops.gitlab.io/workshop-fluentbit/#/8)
1. [Lab 7 - Pipeline Integration with OpenTelemetry](https://o11y-workshops.gitlab.io/workshop-fluentbit/#/9)
1. [Lab 8 - Controlling logs with Fluent Bit on Kubernetes](https://o11y-workshops.gitlab.io/workshop-fluentbit/#/10)
1. [Lab 9 - Visualizing Fluent Bit telemetry data with OpenSearch](https://o11y-workshops.gitlab.io/workshop-fluentbit/#/11)
1. [Lab 10 - Advanced telemetry routing](https://o11y-workshops.gitlab.io/workshop-fluentbit/#/12)

You can also view the source files for these workshops on [GitLab](https://gitlab.com/o11y-workshops/workshop-fluentbit).

## Fluent Bit pod logging on Kubernetes workshop by Amazon

This workshop by Amazon covers deploying Fluent Bit for pod-level logging on Kubernetes and routing data to CloudWatch Logs.

{% embed url="https://eksworkshop.com/docs/observability/logging/pod-logging/fluentbit-setup" %}
