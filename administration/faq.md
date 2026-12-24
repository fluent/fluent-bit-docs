---
description: Answers to common questions about running Fluent Bit.
---

# Frequently asked questions

If your question isn't answered here, see [Troubleshooting](troubleshooting.md) or [get help from the community](troubleshooting.md#get-help).

## General

### What's the difference between Fluentd and Fluent Bit?

Both collect, process, and deliver telemetry data. Fluent Bit is written in C, uses less memory, and has its plugins built in. Fluentd is written in C and Ruby and has a larger set of external plugins. See [Fluentd and Fluent Bit](../about/fluentd-and-fluent-bit.md) for a full comparison.

### Should you use YAML or classic configuration files?

Use [YAML](configuring-fluent-bit/yaml.md) for new configurations. Some features, such as [processors](../pipeline/processors.md), work only in YAML. For the status of the older format, see [Classic configuration files](configuring-fluent-bit/classic-mode.md).

### How do you check a configuration file without starting the pipeline?

Run Fluent Bit with the `--dry-run` flag. See [Validate configuration](configuring-fluent-bit.md#validate-configuration-with-dry-run).

### How do you get more detailed logs?

Set `log_level` to `debug`, or set the `FLB_LOG_LEVEL` environment variable to change the level for a single run. See [Log level](configuring-fluent-bit/yaml/service-section.md#log-level).

### How do you apply configuration changes without a restart?

Enable [hot reload](hot-reload.md), which is off by default.

## Data delivery

### Why does an input log `paused (mem buf overlimit)`?

The input reached its `mem_buf_limit`, usually because an output can't deliver data fast enough. The input resumes when buffered data is delivered or discarded. See [Backpressure](backpressure.md#manage-backpressure-for-memory-only-buffering).

### What happens to data when a destination is unavailable?

For most outputs, Fluent Bit retries each chunk once by default, then discards it. To change the number of retries, set `retry_limit` on the output. See [Configure retries](scheduling-and-retries.md#configure-retries). To keep copies of undelivered chunks, enable the [dead letter queue](dead-letter-queue.md).

Some outputs manage their own buffering and retries, with different settings and defaults. For example, the [Amazon S3](../pipeline/outputs/s3.md) output retries up to five times by default, then moves the data to a quarantine area. Check the page for your output.

## Installation

### Docker

- [Why is there no image based on Alpine Linux?](../installation/downloads/docker.md#why-there-is-no-fluent-bit-docker-image-based-on-alpine-linux)
- [Why do the images use distroless containers?](../installation/downloads/docker.md#why-use-distroless-containers)

### Red Hat and CentOS

- [Why does `yum install` fail with a 404 error?](../installation/downloads/linux/redhat-centos.md#yum-install-fails-with-a-404-page-not-found-error-for-the-package-mirror)
- [Why does `yum install` fail with incompatible dependencies on CentOS 9 and later?](../installation/downloads/linux/redhat-centos.md#yum-install-fails-with-incompatible-dependencies-using-centos-9)

### Windows

- [Can you manage the Fluent Bit service with PowerShell?](../installation/downloads/windows.md#can-you-manage-fluent-bit-service-using-powershell)

## OpenSearch output

- [How do you use a Kubernetes namespace as the index prefix?](../pipeline/outputs/opensearch.md#logstash_prefix_key)
- [How do you send data to Amazon OpenSearch Service?](../pipeline/outputs/opensearch.md#fluent-bit-and-amazon-opensearch-service)
- [How do you send data to Amazon OpenSearch Serverless?](../pipeline/outputs/opensearch.md#fluent-bit-and-amazon-opensearch-serverless)
- [Why does OpenSearch reject the `_type` parameter?](../pipeline/outputs/opensearch.md#action-metadata-contains-an-unknown-parameter-type)
- [How do you find errors that the Fluent Bit logs don't explain?](../pipeline/outputs/opensearch.md#issues-with-the-opensearch-cluster)
