---
description: Kubernetes Production Grade Log Processor
---

# Kubernetes

[Fluent Bit](https://fluentbit.io) is a lightweight and extensible log processor with full support for Kubernetes:

- Process Kubernetes containers logs from the file system or Systemd/Journald.
- Enrich logs with Kubernetes Metadata.
- Centralize your logs in third party storage services like Elasticsearch, InfluxDB, HTTP, and so on.

## Concepts

Before getting started it's important to understand how Fluent Bit will be deployed. Kubernetes manages a cluster of nodes. The Fluent Bit log agent tool needs to run on every node to collect logs from every pod. Fluent Bit is deployed as a DaemonSet, which is a pod that runs on every node of the cluster.

When Fluent Bit runs, it reads, parses, and filters the logs of every pod. In addition, Fluent Bit adds metadata to each entry using the [Kubernetes](../../pipeline/filters/kubernetes.md) filter plugin.

The Kubernetes filter plugin talks to the Kubernetes API Server to retrieve relevant information such as the `pod_id`, `labels`, and `annotations`. Other fields, such as `pod_name`, `container_id`, and `container_name`, are retrieved locally from the log file names. All of this is handled automatically, and no intervention is required from a configuration aspect.

## Prerequisites

Before you begin, make sure you have the following:

- A running Kubernetes cluster.
- [`kubectl`](https://kubernetes.io/docs/tasks/tools/) configured to connect to the cluster.
- [Helm](https://helm.sh/docs/intro/install/) installed.
- Permission to manage DaemonSets, Services, ConfigMaps, service accounts, cluster roles, and cluster role bindings.
- Permission to manage Secrets in the target namespace, because Helm stores its release data in Secrets by default.

## Installation

Fluent Bit should be deployed as a DaemonSet, so it will be available on every node of your Kubernetes cluster.

The recommended way to deploy Fluent Bit for Kubernetes is with the official [Helm Chart](https://github.com/fluent/helm-charts).

### OpenShift

If you are using Red Hat OpenShift you must set up Security Context Constraints (SCC) using the relevant option in the helm chart.

### Installing with Helm chart

[Helm](https://helm.sh) is a package manager for Kubernetes and lets you deploy application packages into your running cluster. Fluent Bit is distributed using a Helm chart found in the [Fluent Helm Charts repository](https://github.com/fluent/helm-charts).

Use the following command to add the Fluent Helm charts repository

```shell
helm repo add fluent https://fluent.github.io/helm-charts
```

To validate that the repository was added, run `helm search repo fluent` to ensure the charts were added. The default chart can then be installed by running the following command:

```shell
helm upgrade --install fluent-bit fluent/fluent-bit
```

### Default values

The default chart values include configuration to read container logs. With Docker parsing, Systemd logs apply Kubernetes metadata enrichment, and output to an Elasticsearch cluster. You can modify the [included values file](https://github.com/fluent/helm-charts/blob/main/charts/fluent-bit/values.yaml) to specify additional outputs, health checks, monitoring endpoints, or other configuration options.

## Details

The default configuration of Fluent Bit ensures the following:

- Consume all containers logs from the running node and parse them with either the `docker` or `cri` multi-line parser.
- Persist how far it got into each file it's tailing so if a pod is restarted it picks up from where it left off.
- The Kubernetes filter adds Kubernetes metadata, specifically `labels` and `annotations`. The filter only contacts the API Server when it can't find the cached information, otherwise it uses the cache.
- The default backend in the configuration is Elasticsearch set by the [Elasticsearch Output Plugin](../../pipeline/outputs/elasticsearch.md). It uses the Logstash format to ingest the logs. If you need a different `Index` and `Type`, refer to the plugin option and update as needed.
- There is an option called `Retry_Limit`, which is set to `False`. If Fluent Bit can't flush the records to Elasticsearch, it will retry indefinitely until it succeeds.

## Windows deployment

You can deploy Fluent Bit as a DaemonSet on Windows nodes. Fluent Bit publishes [Windows container images](docker.md) for Windows Server 2022 and Windows Server 2025. Use the image that matches the Windows Server version of your nodes.

### Log files overview

When deploying Fluent Bit to Windows nodes that use the `containerd` runtime, there are three log locations that you need to pay attention to:

- `C:\var\log\containers\<pod>_<namespace>_<container>-<container_id>.log`

  This is the main log file you need to watch. Configure Fluent Bit to follow this file. It's a symlink to a log file in `C:\var\log\pods`, with some additional metadata in the file's name.

- `C:\var\log\pods`

  This directory contains the log files that the container runtime writes. Normally you don't directly read from this directory, but you need to make sure that it's visible to Fluent Bit.

- `C:\var\log\kubelet\kubelet.err.log`

  This is the error log file from the `kubelet` process running on the host. Retain this file for future troubleshooting, including debugging deployment failures. Its location depends on how your cluster was set up. For example, some clusters use `C:\k\kubelet.err.log`.

Typically, your deployment YAML contains the following image, node selector, and volume configuration:

```yaml
spec:
  nodeSelector:
    kubernetes.io/os: windows
  containers:
  - name: fluent-bit
    image: fluent/fluent-bit:windows-2022-5.2.2
    volumeMounts:
    - mountPath: C:\var\log
      name: varlog
  volumes:
  - name: varlog
    hostPath:
      path: C:\var\log
```

If your `kubelet` log file is in another directory, mount that directory too. If your nodes use a Docker-based runtime, also mount the directory where Docker stores container logs, which is `C:\ProgramData\docker\containers` by default.

### Configure Fluent Bit

Assuming the basic volume configuration described previously, you can apply one of the following configurations to start logging:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:
  inputs:
    - name: tail
      tag: kube.*
      path: 'C:\\var\\log\\containers\\*.log'
      multiline.parser: docker, cri
      db: 'C:\\fluent-bit\\tail_containers.db'
      mem_buf_limit: 7MB
      refresh_interval: 10

    - name: tail
      tag: kubelet.err
      path: 'C:\\var\\log\\kubelet\\kubelet.err.log'
      db: 'C:\\fluent-bit\\tail_kubelet.db'

  filters:
    - name: kubernetes
      match: kube.*
      kube_url: 'https://kubernetes.default.svc.cluster.local:443'

  outputs:
    - name: stdout
      match: '*'
```

{% endtab %}

{% tab title="fluent-bit.conf" %}

```text
[INPUT]
  Name              tail
  Tag               kube.*
  Path              C:\\var\\log\\containers\\*.log
  Multiline.Parser  docker, cri
  DB                C:\\fluent-bit\\tail_containers.db
  Mem_Buf_Limit     7MB
  Refresh_Interval  10

[INPUT]
  Name              tail
  Tag               kubelet.err
  Path              C:\\var\\log\\kubelet\\kubelet.err.log
  DB                C:\\fluent-bit\\tail_kubelet.db

[FILTER]
  Name              kubernetes
  Match             kube.*
  Kube_URL          https://kubernetes.default.svc.cluster.local:443

[OUTPUT]
  Name   stdout
  Match  *
```

{% endtab %}
{% endtabs %}

The built-in `docker` and `cri` [multiline parsers](../../pipeline/parsers/multiline-parsing.md) detect the log format and join lines that the container runtime split.

### Mitigate unstable network on Windows pods

Windows pods often lack working DNS immediately after boot ([#78479](https://github.com/kubernetes/kubernetes/issues/78479)). To mitigate this issue, `filter_kubernetes` provides a built-in mechanism to wait until the network starts up:

- `DNS_Retries`: Retries N times until the network start working (6)
- `DNS_Wait_Time`: Lookup interval between network status checks (30)

By default, Fluent Bit waits for three minutes (30 seconds x 6 times). If it's not enough for you, update the configuration as follows:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
    filters:
        - name: kubernetes
          ...
          dns_retries: 10
          dns_wait_time: 30
```

{% endtab %}

{% tab title="fluent-bit.conf" %}

```text
[filter]
    Name kubernetes
    ...
    DNS_Retries 10
    DNS_Wait_Time 30
```

{% endtab %}
{% endtabs %}

## Next steps

- [Configure the Kubernetes filter](../../pipeline/filters/kubernetes.md) to control how Fluent Bit adds metadata to your logs.
- [Choose an output](../../pipeline/outputs.md) to send your logs to. The default chart values send them to Elasticsearch.
- [Collect Kubernetes events](../../pipeline/inputs/kubernetes-events.md) in addition to container logs. In the Helm chart values, set `rbac.eventsAccess` to `true` so that Fluent Bit can read events.
- [Monitor Fluent Bit](../../administration/monitoring.md) with its built-in HTTP server.
