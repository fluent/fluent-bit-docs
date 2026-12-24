# Docker

Fluent Bit container images are available on Docker Hub ready for production usage. Current available images can be deployed in multiple architectures.

## Prerequisites

Before you begin, make sure you have the following:

- [Docker](https://docs.docker.com/get-started/get-docker/) installed and running.
- Permission to run `docker` commands.
- To verify image signatures, [Cosign](https://docs.sigstore.dev/cosign/system_config/installation/).

## Start Docker

Use the following command to start Docker with Fluent Bit:

```shell
docker run -ti cr.fluentbit.io/fluent/fluent-bit
```

### Use a configuration file

Use the following command to start Fluent Bit while using a configuration file:

{% tabs %}
{% tab title="Legacy Configuration: fluent-bit.conf" %}

```shell
docker run -ti -v ./fluent-bit.conf:/fluent-bit/etc/fluent-bit.conf \
  cr.fluentbit.io/fluent/fluent-bit
```

{% endtab %}

{% tab title="YAML configuration: fluent-bit.yaml" %}

```shell
docker run -ti -v ./fluent-bit.yaml:/fluent-bit/etc/fluent-bit.yaml \
  cr.fluentbit.io/fluent/fluent-bit \
  -c /fluent-bit/etc/fluent-bit.yaml

```

{% endtab %}
{% endtabs %}

## Tags and versions

The following table describes the Linux container tags that are available on Docker Hub [`fluent/fluent-bit`](https://hub.docker.com/r/fluent/fluent-bit/) repository:

| Tags | Manifest Architectures | Description |
| ------------ | ------------------------- | -------------------------------------------------------------- |
| 5.2.2-debug | amd64, arm64, arm/v7 | Debug images |
| 5.2.2 | amd64, arm64, arm/v7 | Release [v5.2.2](https://fluentbit.io/announcements/v5.2.2/) |
| 5.2.1-debug | amd64, arm64, arm/v7 | Debug images |
| 5.2.1 | amd64, arm64, arm/v7 | Release [v5.2.1](https://fluentbit.io/announcements/v5.2.1/) |
| 5.2.0-debug | amd64, arm64, arm/v7 | Debug images |
| 5.2.0 | amd64, arm64, arm/v7 | Release [v5.2.0](https://fluentbit.io/announcements/v5.2.0/) |
| 5.1.5-debug | amd64, arm64, arm/v7 | Debug images |
| 5.1.5 | amd64, arm64, arm/v7 | Release [v5.1.5](https://fluentbit.io/announcements/v5.1.5/) |
| 5.1.4-debug | amd64, arm64, arm/v7 | Debug images |
| 5.1.4 | amd64, arm64, arm/v7 | Release [v5.1.4](https://fluentbit.io/announcements/v5.1.4/) |
| 5.1.3-debug | amd64, arm64, arm/v7 | Debug images |
| 5.1.3 | amd64, arm64, arm/v7 | Release [v5.1.3](https://fluentbit.io/announcements/v5.1.3/) |
| 5.1.2-debug | amd64, arm64, arm/v7 | Debug images |
| 5.1.2 | amd64, arm64, arm/v7 | Release [v5.1.2](https://fluentbit.io/announcements/v5.1.2/) |
| 5.1.1-debug | amd64, arm64, arm/v7 | Debug images |
| 5.1.1 | amd64, arm64, arm/v7 | Release [v5.1.1](https://fluentbit.io/announcements/v5.1.1/) |
| 5.1.0-debug | amd64, arm64, arm/v7 | Debug images |
| 5.1.0 | amd64, arm64, arm/v7 | Release [v5.1.0](https://fluentbit.io/announcements/v5.1.0/) |
| 5.0.8-debug | amd64, arm64, arm/v7 | Debug images |
| 5.0.8 | amd64, arm64, arm/v7 | Release [v5.0.8](https://fluentbit.io/announcements/v5.0.8/) |
| 5.0.7-debug | amd64, arm64, arm/v7 | Debug images |
| 5.0.7 | amd64, arm64, arm/v7 | Release [v5.0.7](https://fluentbit.io/announcements/v5.0.7/) |
| 5.0.6-debug | amd64, arm64, arm/v7 | Debug images |
| 5.0.6 | amd64, arm64, arm/v7 | Release [v5.0.6](https://fluentbit.io/announcements/v5.0.6/) |
| 5.0.3-debug | amd64, arm64, arm/v7 | Debug images |
| 5.0.3 | amd64, arm64, arm/v7 | Release [v5.0.3](https://fluentbit.io/announcements/v5.0.3/) |
| 5.0.2-debug | amd64, arm64, arm/v7 | Debug images |
| 5.0.2 | amd64, arm64, arm/v7 | Release [v5.0.2](https://fluentbit.io/announcements/v5.0.2/) |
| 4.2.3-debug | amd64, arm64, arm/v7 | Debug images |
| 4.2.3 | amd64, arm64, arm/v7 | Release [v4.2.3](https://fluentbit.io/announcements/v4.2.3/) |
| 4.2.2-debug | amd64, arm64, arm/v7 | Debug images |
| 4.2.2 | amd64, arm64, arm/v7 | Release [v4.2.2](https://fluentbit.io/announcements/v4.2.2/) |
| 4.2.1-debug | amd64, arm64, arm/v7 | Debug images |
| 4.2.1 | amd64, arm64, arm/v7 | Release [v4.2.1](https://fluentbit.io/announcements/v4.2.1/) |
| 4.2.0-debug | amd64, arm64, arm/v7 | Debug images |
| 4.2.0 | amd64, arm64, arm/v7 | Release [v4.2.0](https://fluentbit.io/announcements/v4.2.0/) |
| 4.1.2-debug | amd64, arm64, arm/v7 | Debug images |
| 4.1.2 | amd64, arm64, arm/v7 | Release v4.1.2 |
| 4.1.1-debug | amd64, arm64, arm/v7 | Debug images |
| 4.1.1 | amd64, arm64, arm/v7 | Release [v4.1.1](https://fluentbit.io/announcements/v4.1.1/) |
| 4.1.0-debug | amd64, arm64, arm/v7 | Debug images |
| 4.1.0 | amd64, arm64, arm/v7 | Release [v4.1.0](https://fluentbit.io/announcements/v4.1.0/) |
| 4.0.12-debug | amd64, arm64, arm/v7 | Debug images |
| 4.0.12 | amd64, arm64, arm/v7 | Release [v4.0.12](https://fluentbit.io/announcements/v4.0.12/) |
| 4.0.11-debug | amd64, arm64, arm/v7 | Debug images |
| 4.0.11 | amd64, arm64, arm/v7 | Release [v4.0.11](https://fluentbit.io/announcements/v4.0.11/) |
| 4.0.10-debug | amd64, arm64, arm/v7 | Debug images |
| 4.0.10 | amd64, arm64, arm/v7 | Release [v4.0.10](https://fluentbit.io/announcements/v4.0.10/) |
| 4.0.9-debug | amd64, arm64, arm/v7 | Debug images |
| 4.0.9 | amd64, arm64, arm/v7 | Release [v4.0.9](https://fluentbit.io/announcements/v4.0.9/) |
| 4.0.8-debug | amd64, arm64, arm/v7 | Debug images |
| 4.0.8 | amd64, arm64, arm/v7 | Release [v4.0.8](https://fluentbit.io/announcements/v4.0.8/) |
| 4.0.7-debug | amd64, arm64, arm/v7 | Debug images |
| 4.0.7 | amd64, arm64, arm/v7 | Release [v4.0.7](https://fluentbit.io/announcements/v4.0.7/) |
| 4.0.6-debug | amd64, arm64, arm/v7 | Debug images |
| 4.0.6 | amd64, arm64, arm/v7 | Release [v4.0.6](https://fluentbit.io/announcements/v4.0.6/) |
| 4.0.5-debug | amd64, arm64, arm/v7 | Debug images |
| 4.0.5 | amd64, arm64, arm/v7 | Release [v4.0.5](https://fluentbit.io/announcements/v4.0.5/) |
| 4.0.4-debug | amd64, arm64, arm/v7 | Debug images |
| 4.0.4 | amd64, arm64, arm/v7 | Release [v4.0.4](https://fluentbit.io/announcements/v4.0.4/) |
| 4.0.3-debug | amd64, arm64, arm/v7 | Debug images |
| 4.0.3 | amd64, arm64, arm/v7 | Release [v4.0.3](https://fluentbit.io/announcements/v4.0.3/) |
| 4.0.1-debug | amd64, arm64, arm/v7 | Debug images |
| 4.0.1 | amd64, arm64, arm/v7 | Release [v4.0.1](https://fluentbit.io/announcements/v4.0.1/) |
| 4.0.0-debug | amd64, arm64, arm/v7 | Debug images |
| 4.0.0 | amd64, arm64, arm/v7 | Release [v4.0.0](https://fluentbit.io/announcements/v4.0.0/) |
| 3.2.10-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.2.10 | amd64, arm64, arm/v7, s390x | Release [v3.2.10](https://fluentbit.io/announcements/v3.2.10/) |
| 3.2.9-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.2.9 | amd64, arm64, arm/v7, s390x | Release [v3.2.9](https://fluentbit.io/announcements/v3.2.9/) |
| 3.2.8-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.2.8 | amd64, arm64, arm/v7, s390x | Release [v3.2.8](https://fluentbit.io/announcements/v3.2.8/) |
| 3.2.7-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.2.7 | amd64, arm64, arm/v7, s390x | Release [v3.2.7](https://fluentbit.io/announcements/v3.2.7/) |
| 3.2.6-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.2.6 | amd64, arm64, arm/v7, s390x | Release [v3.2.6](https://fluentbit.io/announcements/v3.2.6/) |
| 3.2.5-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.2.5 | amd64, arm64, arm/v7, s390x | Release [v3.2.5](https://fluentbit.io/announcements/v3.2.5/) |
| 3.2.4-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.2.4 | amd64, arm64, arm/v7, s390x | Release [v3.2.4](https://fluentbit.io/announcements/v3.2.4/) |
| 3.2.3-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.2.3 | amd64, arm64, arm/v7, s390x | Release [v3.2.3](https://fluentbit.io/announcements/v3.2.3/) |
| 3.2.2-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.2.2 | amd64, arm64, arm/v7, s390x | Release [v3.2.2](https://fluentbit.io/announcements/v3.2.2/) |
| 3.2.1-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.2.1 | amd64, arm64, arm/v7, s390x | Release [v3.2.1](https://fluentbit.io/announcements/v3.2.1/) |
| 3.1.10-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.1.10 | amd64, arm64, arm/v7, s390x | Release [v3.1.10](https://fluentbit.io/announcements/v3.1.10/) |
| 3.1.9-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.1.9 | amd64, arm64, arm/v7, s390x | Release [v3.1.9](https://fluentbit.io/announcements/v3.1.9/) |
| 3.1.8-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.1.8 | amd64, arm64, arm/v7, s390x | Release [v3.1.8](https://fluentbit.io/announcements/v3.1.8/) |
| 3.1.7-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.1.7 | amd64, arm64, arm/v7, s390x | Release [v3.1.7](https://fluentbit.io/announcements/v3.1.7/) |
| 3.1.6-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.1.6 | amd64, arm64, arm/v7, s390x | Release [v3.1.6](https://fluentbit.io/announcements/v3.1.6/) |
| 3.1.5-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.1.5 | amd64, arm64, arm/v7, s390x | Release [v3.1.5](https://fluentbit.io/announcements/v3.1.5/) |
| 3.1.4-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.1.4 | amd64, arm64, arm/v7, s390x | Release [v3.1.4](https://fluentbit.io/announcements/v3.1.4/) |
| 3.1.3-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.1.3 | amd64, arm64, arm/v7, s390x | Release [v3.1.3](https://fluentbit.io/announcements/v3.1.3/) |
| 3.1.2-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.1.2 | amd64, arm64, arm/v7, s390x | Release [v3.1.2](https://fluentbit.io/announcements/v3.1.2/) |
| 3.1.1-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.1.1 | amd64, arm64, arm/v7, s390x | Release [v3.1.1](https://fluentbit.io/announcements/v3.1.1/) |
| 3.1.0-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.1.0 | amd64, arm64, arm/v7, s390x | Release [v3.1.0](https://fluentbit.io/announcements/v3.1.0/) |
| 3.0.7-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.0.7 | amd64, arm64, arm/v7, s390x | Release [v3.0.7](https://fluentbit.io/announcements/v3.0.7/) |
| 3.0.6-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.0.6 | amd64, arm64, arm/v7, s390x | Release [v3.0.6](https://fluentbit.io/announcements/v3.0.6/) |
| 3.0.5-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.0.5 | amd64, arm64, arm/v7, s390x | Release [v3.0.5](https://fluentbit.io/announcements/v3.0.5/) |
| 3.0.4-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.0.4 | amd64, arm64, arm/v7, s390x | Release [v3.0.4](https://fluentbit.io/announcements/v3.0.4/) |
| 3.0.3-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.0.3 | amd64, arm64, arm/v7, s390x | Release [v3.0.3](https://fluentbit.io/announcements/v3.0.3/) |
| 3.0.2-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.0.2 | amd64, arm64, arm/v7, s390x | Release [v3.0.2](https://fluentbit.io/announcements/v3.0.2/) |
| 3.0.1-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.0.1 | amd64, arm64, arm/v7, s390x | Release [v3.0.1](https://fluentbit.io/announcements/v3.0.1/) |
| 3.0.0-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 3.0.0 | amd64, arm64, arm/v7, s390x | Release [v3.0.0](https://fluentbit.io/announcements/v3.0.0/) |
| 2.2.2-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 2.2.2 | amd64, arm64, arm/v7, s390x | Release [v2.2.2](https://fluentbit.io/announcements/v2.2.2/) |
| 2.2.1-debug | amd64, arm64, arm/v7, s390x | Debug images |
| 2.2.1 | amd64, arm64, arm/v7, s390x | Release [v2.2.1](https://fluentbit.io/announcements/v2.2.1/) |
| 2.2.0-debug | amd64, arm64, arm/v7 | Debug images |
| 2.2.0 | amd64, arm64, arm/v7 | Release [v2.2.0](https://fluentbit.io/announcements/v2.2.0/) |
| 2.1.10-debug | amd64, arm64, arm/v7 | Debug images |
| 2.1.10 | amd64, arm64, arm/v7 | Release [v2.1.10](https://fluentbit.io/announcements/v2.1.10/) |
| 2.1.9-debug | amd64, arm64, arm/v7 | Debug images |
| 2.1.9 | amd64, arm64, arm/v7 | Release [v2.1.9](https://fluentbit.io/announcements/v2.1.9/) |
| 2.1.8-debug | amd64, arm64, arm/v7 | Debug images |
| 2.1.8 | amd64, arm64, arm/v7 | Release [v2.1.8](https://fluentbit.io/announcements/v2.1.8/) |
| 2.1.7-debug | amd64, arm64, arm/v7 | Debug images |
| 2.1.7 | amd64, arm64, arm/v7 | Release [v2.1.7](https://fluentbit.io/announcements/v2.1.7/) |
| 2.1.6-debug | amd64, arm64, arm/v7 | Debug images |
| 2.1.6 | amd64, arm64, arm/v7 | Release [v2.1.6](https://fluentbit.io/announcements/v2.1.6/) |
| 2.1.5 | amd64, arm64, arm/v7 | Release [v2.1.5](https://fluentbit.io/announcements/v2.1.5/) |
| 2.1.5-debug | amd64, arm64, arm/v7 | Debug images |
| 2.1.3 | amd64, arm64, arm/v7 | Release [v2.1.3](https://fluentbit.io/announcements/v2.1.3/) |
| 2.1.3-debug | amd64, arm64, arm/v7 | Debug images |
| 2.1.2 | amd64, arm64, arm/v7 | Release [v2.1.2](https://fluentbit.io/announcements/v2.1.2/) |
| 2.1.2-debug | amd64, arm64, arm/v7 | Debug images |
| 2.1.1        | amd64, arm64, arm/v7 | Release [v2.1.1](https://fluentbit.io/announcements/v2.1.1/)   |
| 2.1.1-debug  | amd64, arm64, arm/v7 | v2.1.x releases (production + debug)                           |
| 2.1.0        | amd64, arm64, arm/v7 | Release [v2.1.0](https://fluentbit.io/announcements/v2.1.0/)   |
| 2.1.0-debug  | amd64, arm64, arm/v7 | v2.1.x releases (production + debug)                           |
| 2.0.11       | amd64, arm64, arm/v7 | Release [v2.0.11](https://fluentbit.io/announcements/v2.0.11/) |
| 2.0.11-debug | amd64, arm64, arm/v7 | v2.0.x releases (production + debug)                           |
| 2.0.10       | amd64, arm64, arm/v7 | Release [v2.0.10](https://fluentbit.io/announcements/v2.0.10/) |
| 2.0.10-debug | amd64, arm64, arm/v7 | v2.0.x releases (production + debug)                           |
| 2.0.9       | amd64, arm64, arm/v7 | Release [v2.0.9](https://fluentbit.io/announcements/v2.0.9/) |
| 2.0.9-debug | amd64, arm64, arm/v7 | v2.0.x releases (production + debug)                         |
| 2.0.8       | amd64, arm64, arm/v7 | Release [v2.0.8](https://fluentbit.io/announcements/v2.0.8/) |
| 2.0.8-debug | amd64, arm64, arm/v7 | v2.0.x releases (production + debug)                         |
| 2.0.6       | amd64, arm64, arm/v7 | Release [v2.0.6](https://fluentbit.io/announcements/v2.0.6/) |
| 2.0.6-debug | amd64, arm64, arm/v7 | v2.0.x releases (production + debug)                         |
| 2.0.5       | amd64, arm64, arm/v7 | Release [v2.0.5](https://fluentbit.io/announcements/v2.0.5/) |
| 2.0.5-debug | amd64, arm64, arm/v7 | v2.0.x releases (production + debug)                         |
| 2.0.4       | amd64, arm64, arm/v7 | Release [v2.0.4](https://fluentbit.io/announcements/v2.0.4/) |
| 2.0.4-debug | amd64, arm64, arm/v7 | v2.0.x releases (production + debug)                         |
| 2.0.3       | amd64, arm64, arm/v7 | Release [v2.0.3](https://fluentbit.io/announcements/v2.0.3/) |
| 2.0.3-debug | amd64, arm64, arm/v7 | v2.0.x releases (production + debug)                         |
| 2.0.2       | amd64, arm64, arm/v7 | Release [v2.0.2](https://fluentbit.io/announcements/v2.0.2/) |
| 2.0.2-debug | amd64, arm64, arm/v7 | v2.0.x releases (production + debug)                         |
| 2.0.1       | amd64, arm64, arm/v7 | Release [v2.0.1](https://fluentbit.io/announcements/v2.0.1/) |
| 2.0.1-debug | amd64, arm64, arm/v7 | v2.0.x releases (production + debug)                         |
| 2.0.0       | amd64, arm64, arm/v7 | Release [v2.0.0](https://fluentbit.io/announcements/v2.0.0/) |
| 2.0.0-debug | amd64, arm64, arm/v7 | v2.0.x releases (production + debug)                         |
| 1.9.9       | amd64, arm64, arm/v7 | Release [v1.9.9](https://fluentbit.io/announcements/v1.9.9/) |
| 1.9.9-debug | amd64, arm64, arm/v7 | v1.9.x releases (production + debug)                         |
| 1.9.8       | amd64, arm64, arm/v7 | Release [v1.9.8](https://fluentbit.io/announcements/v1.9.8/) |
| 1.9.8-debug | amd64, arm64, arm/v7 | v1.9.x releases (production + debug)                         |
| 1.9.7       | amd64, arm64, arm/v7 | Release [v1.9.7](https://fluentbit.io/announcements/v1.9.7/) |
| 1.9.7-debug | amd64, arm64, arm/v7 | v1.9.x releases (production + debug)                         |
| 1.9.6       | amd64, arm64, arm/v7 | Release [v1.9.6](https://fluentbit.io/announcements/v1.9.6/) |
| 1.9.6-debug | amd64, arm64, arm/v7 | v1.9.x releases (production + debug)                         |
| 1.9.5       | amd64, arm64, arm/v7 | Release [v1.9.5](https://fluentbit.io/announcements/v1.9.5/) |
| 1.9.5-debug | amd64, arm64, arm/v7 | v1.9.x releases (production + debug)                         |
| 1.9.4       | amd64, arm64, arm/v7 | Release [v1.9.4](https://fluentbit.io/announcements/v1.9.4/) |
| 1.9.4-debug | amd64, arm64, arm/v7 | v1.9.x releases (production + debug)                         |
| 1.9.3       | amd64, arm64, arm/v7 | Release [v1.9.3](https://fluentbit.io/announcements/v1.9.3/) |
| 1.9.3-debug | amd64, arm64, arm/v7 | v1.9.x releases (production + debug)                         |
| 1.9.2       | amd64, arm64, arm/v7 | Release [v1.9.2](https://fluentbit.io/announcements/v1.9.2/) |
| 1.9.2-debug | amd64, arm64, arm/v7 | v1.9.x releases (production + debug)                         |
| 1.9.1       | amd64, arm64, arm/v7 | Release [v1.9.1](https://fluentbit.io/announcements/v1.9.1/) |
| 1.9.1-debug | amd64, arm64, arm/v7 | v1.9.x releases (production + debug)                         |
| 1.9.0       | amd64, arm64, arm/v7 | Release [v1.9.0](https://fluentbit.io/announcements/v1.9.0/) |
| 1.9.0-debug | amd64, arm64, arm/v7 | v1.9.x releases (production + debug)                         |

It's strongly suggested that you always use the latest image of Fluent Bit.

Windows container images are provided on the same Docker Hub registry, tagged with a `windows-` prefix:

| Tag pattern | Base image | Windows Server version |
| --- | --- | --- |
| `windows-2022-<version>` | Server Core | 2022 |
| `windows-2025-<version>` | Server Core | 2025 |
| `windows-nano-2025-<version>` | Nano Server | 2025 |

Windows Server 2025 support, and the Nano Server image, are available in Fluent Bit version 5.1 and greater. Nano Server images are smaller than their Server Core counterparts, but don't include PowerShell and can't run plugins that shell out to external commands, such as `exec`. The Nano Server image ships with a default configuration that listens on the [Forward](../../pipeline/inputs/forward.md) input and writes to `stdout`, since there's no shell available to write one if needed.

```shell
docker pull cr.fluentbit.io/fluent/fluent-bit:windows-nano-2025-5.2.1
```

## Security updates and rebuilds

Linux images are built on a base image: Distroless for production images and Debian for `-debug` images. Packages in the base image receive security fixes on their own schedule, so a vulnerability scanner can report findings in a published image that aren't vulnerabilities in Fluent Bit.

When a fix is available for a critical or high finding in the base image packages, the images for the three most recent release series are rebuilt. The rebuild uses the updated base image and doesn't require a new Fluent Bit release. The Fluent Bit binary is rebuilt from the same release tag. Windows images are rebuilt together with the Linux images, on the current Windows Server base image.

- The version tag, such as `5.2.0`, moves to the newest build. So do its `-debug` and Windows tags, and the series tag, such as `5.2`, and `latest` when they point to that version. Pull the tag again to get a rebuild.
- Each rebuild also gets a dated tag that never moves, in the form `<version>-<YYYYMMDD>`, such as `5.2.0-20261117`. A second rebuild on the same day adds a counter, such as `5.2.0-20261117.2`. Debug and Windows images have matching dated tags, such as `5.2.0-20261117-debug` and `windows-2025-5.2.0-20261117`.
- When a release is rebuilt for the first time, its original build also gets a dated tag based on its original build date, such as `5.2.0-20261109`. A release that has never been rebuilt has only its version tag, so pin it by digest.

To pin an exact build, use a dated tag or the image digest:

```shell
docker pull cr.fluentbit.io/fluent/fluent-bit:5.2.0-20261117
docker pull cr.fluentbit.io/fluent/fluent-bit@sha256:<digest>
```

Two wiki pages are generated from the registries:

- [Container images](https://github.com/fluent/fluent-bit/wiki/Container-Images): every build of every release in the maintained series, with its tags, digests, and build date.
- [Container image security status](https://github.com/fluent/fluent-bit/wiki/Container-Image-Security-Status): known critical and high findings in the `linux/amd64` production and debug images of the newest release in each maintained series. Findings are split into those that a rebuild can fix and those that the base image distribution hasn't fixed yet. Windows images aren't scanned.

When a scanner reports a finding in a Fluent Bit image:

1. Find the digest you run on the container images page, under the full digests for your version. If a newer build of the same version exists, pull the version tag again. If you pin a dated tag or digest, change it to the newer build. Then recreate the container or roll out the workload, because a running container keeps the image it started with. If your version is superseded by a newer version, upgrade to that version.
1. Check the security status page. A finding listed under **No fix yet** has no fixed package available, so a rebuild can't remove it. A later rebuild clears it after the distribution publishes a fix.
1. If a fix is available and the current build doesn't include it, open a [GitHub issue](https://github.com/fluent/fluent-bit/issues) that asks for an image rebuild. Include the image tag, digest, and Common Vulnerabilities and Exposures (CVE) identifier. These findings are already public, so they don't need a private report.

Report vulnerabilities in Fluent Bit itself privately, as described in the [security policy](https://github.com/fluent/fluent-bit/blob/master/SECURITY.md).

## Multi-architecture images

Fluent Bit production stable images are based on [Distroless](https://github.com/GoogleContainerTools/distroless). Focusing on security, these images contain only the Fluent Bit binary and minimal system libraries and basic configuration.

Debug images are available for all architectures (for 1.9.0 and later), and contain a full Debian shell and package manager that can be used to troubleshoot or for testing purposes.

From a deployment perspective, there's no need to specify an architecture. The container client tool that pulls the image gets the proper layer for the running architecture.

## Verify signed container images

Version 1.9 and 2.0 container images are signed using Cosign/Sigstore. Verify these signatures using `cosign` ([install guide](https://docs.sigstore.dev/quickstart/quickstart-cosign/)):

```shell
$ cosign verify --key "https://packages.fluentbit.io/fluentbit-cosign.pub" fluent/fluent-bit:2.0.6

Verification for index.docker.io/fluent/fluent-bit:2.0.6 --
The following checks were performed on each of these signatures:
  - The cosign claims were validated
  - The signatures were verified against the specified public key

[{"critical":{"identity":{"docker-reference":"index.docker.io/fluent/fluent-bit"},"image":{"docker-manifest-digest":"sha256:c740f90b07f42823d4ecf4d5e168f32ffb4b8bcd87bc41df8f5e3d14e8272903"},"type":"cosign container image signature"},"optional":{"release":"2.0.6","repo":"fluent/fluent-bit","workflow":"Release from staging"}}]
```

Replace `cosign` with the binary installed if it has a different name (for example, `cosign-linux-amd64`).

Keyless signing is also provided but is still experimental:

```shell
COSIGN_EXPERIMENTAL=1 cosign verify fluent/fluent-bit:2.0.6
```

`COSIGN_EXPERIMENTAL=1` is used to allow verification of images signed in keyless mode. To learn more about keyless signing, see the [Sigstore keyless signature](https://docs.sigstore.dev/cosign/signing/overview/) documentation.

## Get started

1. Download the last stable image from 2.0 series:

   ```shell
   docker pull cr.fluentbit.io/fluent/fluent-bit:2.0
   ```

1. After the image is in place, run the following test which makes Fluent Bit measure CPU usage by the container:

   ```shell
   docker run -ti cr.fluentbit.io/fluent/fluent-bit:2.0 \
     -i cpu -o stdout -f 1
   ```

That command lets Fluent Bit measure CPU usage every second and flushes the results
to the standard output. For example:

```shell
[2019/10/01 12:29:02] [ info] [engine] started
[0] cpu.0: [1504290543.000487750, {"cpu_p"=>0.750000, "user_p"=>0.250000, "system_p"=>0.500000, "cpu0.p_cpu"=>0.000000, "cpu0.p_user"=>0.000000, "cpu0.p_system"=>0.000000, "cpu1.p_cpu"=>1.000000, "cpu1.p_user"=>0.000000, "cpu1.p_system"=>1.000000, "cpu2.p_cpu"=>1.000000, "cpu2.p_user"=>1.000000, "cpu2.p_system"=>0.000000, "cpu3.p_cpu"=>0.000000, "cpu3.p_user"=>0.000000, "cpu3.p_system"=>0.000000}]
```

## FAQ

### Why there is no Fluent Bit Docker image based on Alpine Linux?

Alpine Linux uses Musl C library instead of Glibc. Musl isn't fully compatible with Glibc, which generated many issues in the following areas when used with Fluent Bit:

- Memory Allocator: To run properly in high-load environments, Fluent Bit uses Jemalloc as a default memory allocator which reduces fragmentation and provides better performance. Jemalloc can't run smoothly with Musl and requires extra work.
- Alpine Linux Musl functions bootstrap have a compatibility issue when loading Golang shared libraries. This causes problems when trying to load Golang output plugins in Fluent Bit.
- Alpine Linux Musl Time format parser doesn't support Glibc extensions.
- The Fluent Bit maintainers' preference for base images are Distroless and Debian for security and maintenance reasons.

### Why use distroless containers?

The reasons for using distroless are well covered in

<!-- vale FluentBit.FirstPerson = NO -->

[Why should I use Distroless images?](https://github.com/GoogleContainerTools/distroless#why-should-i-use-distroless-images).

<!-- vale FluentBit.FirstPerson = YES -->

- Include only what you need, reduce the attack surface available.
- Reduces size and improves performance.
- Reduces false positives on scans (and reduces resources required for scanning).
- Reduces supply chain security requirements to only what you need.
- Helps prevent unauthorised processes or users interacting with the container.
- Less need to harden the container (and container runtime, Kubernetes, and so on).
- Faster CI/CD processes.

With any choice, there are downsides:

- No shell or package manager to update or add things.
  - Generally, dynamic updating is a bad idea in containers as the time it's done affects the outcome. Two containers started at different times using the same base image can perform differently or get different dependencies.
  - A better approach is to rebuild a new image version. You can do this with Distroless, but it's harder and requires multistage builds or similar to provide the new dependencies.
- Debugging can be harder.
  - More specifically you need applications set up to properly expose information for debugging rather than rely on traditional debug approaches of connecting to processes or dumping memory. This can be an upfront cost versus a runtime cost but does shift left in the development process so hopefully is a reduction overall.
- Assumption that Distroless is secure: nothing is secure and there are still exploits so it doesn't remove the need for securing your system.
- Sometimes you need to use a common base image, such as with audits, security, health, and so on.

Using `exec` to access a container will potentially impact resource limits.

For debugging, debug containers are available now in K8S:
<https://kubernetes.io/docs/tasks/debug/debug-application/debug-running-pod/#ephemeral-container>

- This can be a significantly different container from the one you want to investigate, with lots of extra tools or even a different base.
- No resource limits applied to this container, which can be good or bad.
- Runs in pod namespaces. It's another container that can access everything the others can.
- Might need architecture of the pod to share volumes or other information.
- Requires more recent versions of K8S and the container runtime plus RBAC allowing it.

## Next steps

- [Configure Fluent Bit](../../administration/configuring-fluent-bit.md) to collect, process, and send your data.
- [Run a logging pipeline locally](../../local-testing/logging-pipeline.md) with Docker Compose.
- [Monitor Fluent Bit](../../administration/monitoring.md) with its built-in HTTP server.
