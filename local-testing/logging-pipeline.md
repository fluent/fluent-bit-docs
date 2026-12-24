# Run a logging pipeline locally

You can test logging pipelines locally to observe how they handle log messages. This guide explains how to use [Docker Compose](https://docs.docker.com/compose/) to run Fluent Bit and Elasticsearch locally, but you can use the same principles to test other plugins.

## Create a configuration file

Start by creating one of the corresponding Fluent Bit configuration files to start testing.

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
pipeline:
  inputs:
    - name: dummy
      dummy: '{"top": {".dotted": "value"}}'

  outputs:
    - name: es
      match: '*'
      host: elasticsearch
      replace_dots: on
      suppress_type_name: on
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[INPUT]
  Name dummy
  Dummy {"top": {".dotted": "value"}}

[OUTPUT]
  Name es
  Match *
  Host elasticsearch
  Replace_Dots On
  Suppress_Type_Name On
```

{% endtab %}
{% endtabs %}

## Use Docker Compose

Use [Docker Compose](https://docs.docker.com/compose/) to run Fluent Bit (with the configuration file mounted) and Elasticsearch. In the same directory as your configuration file, create a file named `docker-compose.yaml`. Use the version that matches your configuration file:

{% tabs %}
{% tab title="docker-compose.yaml for fluent-bit.yaml" %}

```yaml
services:
  fluent-bit:
    image: fluent/fluent-bit:5.2
    command: ["-c", "/fluent-bit/etc/fluent-bit.yaml"]
    volumes:
      - ./fluent-bit.yaml:/fluent-bit/etc/fluent-bit.yaml
    depends_on:
      elasticsearch:
        condition: service_healthy
  elasticsearch:
    image: elasticsearch:9.6.0
    mem_limit: 1500m
    ports:
      - "127.0.0.1:9200:9200"
    environment:
      - discovery.type=single-node
      - xpack.security.enabled=false
    healthcheck:
      test: ["CMD-SHELL", "curl -fs 'localhost:9200/_cluster/health?wait_for_status=yellow&timeout=3s'"]
      interval: 5s
      retries: 30
```

{% endtab %}
{% tab title="docker-compose.yaml for fluent-bit.conf" %}

```yaml
services:
  fluent-bit:
    image: fluent/fluent-bit:5.2
    command: ["-c", "/fluent-bit/etc/fluent-bit.conf"]
    volumes:
      - ./fluent-bit.conf:/fluent-bit/etc/fluent-bit.conf
    depends_on:
      elasticsearch:
        condition: service_healthy
  elasticsearch:
    image: elasticsearch:9.6.0
    mem_limit: 1500m
    ports:
      - "127.0.0.1:9200:9200"
    environment:
      - discovery.type=single-node
      - xpack.security.enabled=false
    healthcheck:
      test: ["CMD-SHELL", "curl -fs 'localhost:9200/_cluster/health?wait_for_status=yellow&timeout=3s'"]
      interval: 5s
      retries: 30
```

{% endtab %}
{% endtabs %}

Fluent Bit starts after Elasticsearch is ready to receive data.

{% hint style="warning" %}

This example turns off Elasticsearch security and publishes its port only on `127.0.0.1`. Use it only for local testing. In Docker Engine versions earlier than 28.0.0, other hosts on the same network segment can still reach that port. Use version 28.0.0 or later, or run the example on a network that you trust.

{% endhint %}

Start both services:

```shell
docker compose up --detach
```

## View indexed logs

To view indexed logs, run the following command:

```shell
curl "localhost:9200/_search?pretty" \
  -H 'Content-Type: application/json' \
  -d'{ "query": { "match_all": {} }}'
```

## Reset index

To reset your index, run the following command:

```shell
curl -X DELETE "localhost:9200/fluent-bit?pretty"
```
