# Get started with Fluent Bit

This guide shows you how to run your first Fluent Bit pipeline. The pipeline generates a sample message every second and prints it to your terminal, so you don't need any other services.

## Prerequisites

You need one of the following:

- [Docker](https://docs.docker.com/get-started/get-docker/), to run the Fluent Bit container image.
- A Linux system that runs AlmaLinux, Amazon Linux, CentOS Stream, Debian, Rocky Linux, or Ubuntu, to install the Fluent Bit package. You also need a user account with `sudo` access, and the `ca-certificates`, `curl`, and `gpg` packages. Minimal Debian and Ubuntu installations might not include them. To install them, run `sudo apt-get update && sudo apt-get install ca-certificates curl gpg`.

For other platforms, such as Raspberry Pi, macOS, Windows, and Kubernetes, see [Download and install Fluent Bit](../installation/downloads.md).

## Create a configuration file

Create a file named `fluent-bit.yaml` with the following content:

```yaml
service:
  flush: 1
  log_level: info

pipeline:
  inputs:
    - name: dummy
      tag: quickstart
      dummy: '{"message": "Hello from Fluent Bit"}'

  outputs:
    - name: stdout
      match: '*'
```

This configuration has the following parts:

- `service` sets global options. Here, Fluent Bit sends data to its outputs every second.
- `inputs` uses the [`dummy`](../pipeline/inputs/dummy.md) plugin to generate a sample message, and gives each message the tag `quickstart`.
- `outputs` uses the [`stdout`](../pipeline/outputs/standard-output.md) plugin to print every message whose tag matches `*`, which is all of them.

## Run Fluent Bit

Run the following commands from the directory that contains `fluent-bit.yaml`:

{% tabs %}
{% tab title="Container image" %}

```shell
docker run --rm -ti \
  -v ./fluent-bit.yaml:/fluent-bit/etc/fluent-bit.yaml \
  cr.fluentbit.io/fluent/fluent-bit:5.2 \
  -c /fluent-bit/etc/fluent-bit.yaml
```

{% endtab %}
{% tab title="Linux package" %}

1. Install the package with the installation script. Review the script before you run it, or follow the [instructions for your distribution](../installation/downloads/linux.md) instead.

   ```shell
   curl https://raw.githubusercontent.com/fluent/fluent-bit/master/install.sh | sh
   ```

1. Start Fluent Bit with your configuration file. The package doesn't add `fluent-bit` to your `PATH`, so use the full path:

   ```shell
   /opt/fluent-bit/bin/fluent-bit -c fluent-bit.yaml
   ```

{% endtab %}
{% endtabs %}

## Check the output

After some startup messages, Fluent Bit prints one line every second. The output is similar to the following:

```text
[0] quickstart: [[1798117435.676223413, {}], {"message"=>"Hello from Fluent Bit"}]
[0] quickstart: [[1798117436.676371170, {}], {"message"=>"Hello from Fluent Bit"}]
[0] quickstart: [[1798117437.676298094, {}], {"message"=>"Hello from Fluent Bit"}]
```

Each line shows the tag, the timestamp, and the message. If you see these lines, your pipeline works.

To stop Fluent Bit, press `Control+C`.

## Next steps

- [Configure Fluent Bit](../administration/configuring-fluent-bit.md) to learn about the configuration file and command line options.
- [Key concepts](../concepts/key-concepts.md) explains terms such as events, tags, and matching.
- [Data pipeline](../concepts/data-pipeline.md) explains how data moves from [inputs](../pipeline/inputs.md) through [filters](../pipeline/filters.md) to [outputs](../pipeline/outputs.md).
- [Run a logging pipeline locally](../local-testing/logging-pipeline.md) to send data to Elasticsearch.
- [Lab resources](../about/resources.md) has free hands-on workshops that go from first pipelines to Kubernetes and OpenTelemetry.
