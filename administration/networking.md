# Networking

[Fluent Bit](https://fluentbit.io) implements a unified networking interface that's exposed to components like plugins. This interface abstracts the complexity of general I/O and is fully configurable.

A common use case is when a component or plugin needs to connect with a service to send and receive data. There are many challenges to handle like unresponsive services, networking latency, or any kind of connectivity error. The networking interface aims to abstract and simplify the network I/O handling, minimize risks, and optimize performance.

## Networking concepts

Fluent Bit uses the following networking concepts:

### TCP connect timeout

Typically, creating a new TCP connection to a remote server is straightforward and takes a few milliseconds. However, there are cases where DNS resolving, a slow network, or incomplete TLS handshakes might create long delays, or incomplete connection statuses.

- `net.connect_timeout` lets you configure the maximum time to wait for a connection to be established. This value already considers the TLS handshake process. When the asynchronous resolver is in use, the same value also bounds DNS lookups over both UDP and TCP, and a value of `0` or less disables the DNS lookup deadline. The `LEGACY` resolver isn't bounded by this timeout.

- `net.connect_timeout_log_error` indicates if an error should be logged in case of connect timeout. If disabled, the timeout is logged as a debug level message.

### TCP source address

On environments with multiple network interfaces, you can choose which interface to use for Fluent Bit data that will flow through the network.

Use `net.source_address` to specify which network address to use for a TCP connection and data flow.

### Connection keepalive

A connection keepalive refers to the ability of a client to keep the TCP connection open in a persistent way. This feature offers many benefits in terms of performance because communication channels are always established beforehand.

Any component that uses TCP channels like HTTP or [TLS](transport-security.md), can take use feature. For configuration purposes use the `net.keepalive` property.

### Connection keepalive idle timeout

If a connection keepalive is enabled, there might be scenarios where the connection can be unused for long periods of time. Unused connections can be removed. To control how long a keepalive connection can be idle, Fluent Bit uses a configuration property called `net.keepalive_idle_timeout`.

### DNS mode

The global `dns.mode` value issues DNS requests using the specified protocol, either TCP or UDP. If a transport layer protocol is specified, plugins that configure the `net.dns.mode` setting override the global setting.

### DNS resolver

The `net.dns.resolver` value selects which resolver implementation resolves hostnames for outbound connections. `ASYNC` uses the bundled asynchronous resolver, which runs on the Fluent Bit event loop and doesn't block the worker while a lookup is in flight. `LEGACY` uses the operating system resolver through `getaddrinfo()`, which blocks the worker until the lookup completes.

When neither the global `dns.resolver` nor `net.dns.resolver` is set, each connection uses the resolver that matches the operating mode of the plugin making the connection. Asynchronous plugins use the asynchronous resolver, and synchronous plugins use the operating system resolver. When only `net.dns.resolver` is unset, the plugin inherits the global `dns.resolver` value instead. Setting `ASYNC` doesn't make a synchronous plugin asynchronous. Set `LEGACY` when you need name resolution to follow the behavior of the host platform, and expect the worker to block for the duration of each lookup.

The `net.dns.mode` setting applies only to the asynchronous resolver. When `net.dns.resolver` is set to `LEGACY`, the operating system determines the transport protocol and `net.dns.mode` has no effect.

The global `dns.resolver` value sets the resolver for every plugin. Plugins that configure the `net.dns.resolver` setting override the global setting.

### Maximum connections per worker

For optimal performance, Fluent Bit tries to deliver data quickly and create TCP connections on-demand and in keepalive mode. In highly scalable environments, you might limit how many connections are created in parallel.

Use the `net.max_worker_connections` property in the output plugin section to set the maximum number of allowed connections. This property acts at the worker level. For example, if you have five workers and `net.max_worker_connections` is set to 10, a maximum of 50 connections is allowed. If the limit is reached, the output plugin issues a retry.

### Listener backlog

When Fluent Bit listens for incoming connections (for example, in input plugins like HTTP, TCP, OpenTelemetry, Forward, and Syslog), the operating system maintains a queue of pending connections. The `net.backlog` option controls the maximum number of pending connections that can be queued before new connection attempts are refused. Increasing this value can help Fluent Bit handle bursts of incoming connections more gracefully. The default value is `128`.

{% hint style="info" %}

On Linux, the effective backlog value might be capped by the kernel parameter `net.core.somaxconn`. If you need to allow a greater number of pending connections, you can increase this system setting.

{% endhint %}

### Incoming connection limits

Input plugins that accept stream connections limit how many connections each listener keeps open. This includes [Forward](../pipeline/inputs/forward.md), [TCP](../pipeline/inputs/tcp.md), [Syslog](../pipeline/inputs/syslog.md) in `tcp` and `unix_tcp` modes, [MQTT](../pipeline/inputs/mqtt.md), and inputs that use the [shared HTTP listener](configuring-fluent-bit/yaml/pipeline-section.md#shared-http-listener-settings-for-inputs), such as [HTTP](../pipeline/inputs/http.md) and [OpenTelemetry](../pipeline/inputs/opentelemetry.md). The `unix_socket` input is also limited, unless its `socket_mode` is `DGRAM`. UDP listeners aren't limited.

Set the limit with `net.max_connections` in the input plugin section. The default is `64`, and `0` turns off the limit. If the input uses more than one listener worker, through `workers` or `http_server.workers`, each worker has its own limit. The `http_server.max_connections` setting is a separate limit, counted across all workers, and doesn't raise this one.

When a listener already has `net.max_connections` connections, Fluent Bit accepts each new connection and closes it immediately, without logging anything. The `unix_socket` input is an exception: it logs `could not accept new connection` at the `error` level for each connection it closes. The client sees the connection close. Size the limit for the peak number of concurrent connections, not the number of clients. For example, a Fluent Bit sender's `forward` output can keep at least one connection open for each of its workers, which is `2` by default, and more when flushes overlap. A Forward aggregator can then reach the default limit with 32 or fewer senders. To serve more connections, raise `net.max_connections`, or set it to `0` to remove the limit.

Fluent Bit also closes idle connections to make room. This happens when more than half of the limit is in use and the connection idle timeout is longer than 60 seconds. Fluent Bit then closes the connection that has been idle the longest, if it has been idle for at least 60 seconds. It closes at most one connection on each periodic check and doesn't log it. Any read or write resets a connection's idle time. The `unix_socket` input is an exception: it doesn't close idle connections to make room, so new connections stay refused until a client disconnects.

For inputs that don't use the shared HTTP listener, the idle timeout is `net.io_timeout`, which defaults to `600s`, so Fluent Bit closes a connection that stays idle for 10 minutes. It logs an error such as `connection #<number> from tcp://<address>:<port> timed out after <seconds> seconds (IO timeout)`. Set `net.accept_timeout_log_error` to `false` to log this at the `debug` level instead. Clients that stay connected but can go more than 10 minutes without sending data, such as some Syslog or MQTT clients, need a longer `net.io_timeout`. A longer timeout doesn't stop Fluent Bit from closing idle connections to make room. When more than half of `net.max_connections` is in use, a client that's idle for 60 seconds can still be closed, so also set `net.max_connections` to at least twice the number of connections you expect.

Inputs that use the shared HTTP listener use `http_server.idle_timeout`, `10s` by default, unless you set `net.io_timeout` to a value greater than `0s` in the input plugin section. They log an idle connection timeout before the first request or between requests at the `debug` level. With the default idle timeout, these inputs close idle connections after 10 seconds, so Fluent Bit doesn't need to close them to make room. This changes if you set a timeout longer than 60 seconds.

{% hint style="warning" %}
If you turn off idle timeouts, idle connections are never closed. You turn them off by setting `net.io_timeout` to `0s`. For inputs that use the HTTP listener, you turn them off by setting `http_server.idle_timeout` to `0` and leaving `net.io_timeout` unset or `0s`. Idle clients can then hold every connection slot and keep new clients out until you raise `net.max_connections`. Restrict which clients can connect, for example with network rules or TLS client certificates.
{% endhint %}

Inputs that accept connections support these networking settings:

| Property | Description | Default |
| --- | --- | --- |
| `net.accept_timeout` | Set maximum time allowed to establish an incoming connection. This time includes the TLS handshake. | `10s` |
| `net.accept_timeout_log_error` | On a client accept or idle timeout, specify whether to log an error. When disabled, the timeout is logged as a debug message. Inputs that use the shared HTTP listener log idle timeouts between requests at the `debug` level regardless. | `true` |
| `net.backlog` | Set the backlog size for listening sockets. | `128` |
| `net.io_timeout` | Set maximum time a connection can stay idle. For inputs that use the shared HTTP listener, `http_server.idle_timeout` (`10s` by default) applies unless this is set to a value greater than `0s`. | `600s` |
| `net.keepalive` | For inputs that use the shared HTTP listener, set to `false` to close each HTTP/1.x connection after its response. Other inputs ignore it. | `true` |
| `net.max_connections` | Set maximum number of connections for each listener. `0` turns off the limit. | `64` |
| `net.share_port` | Allow multiple plugins to bind to the same port. | `false` |

## Configuration options

The following table describes the network configuration properties available and their usage in optimizing performance or adjusting configuration needs for plugins that rely on networking I/O:

| Property                        | Description                                                                                                        | Default |
|:--------------------------------|:-------------------------------------------------------------------------------------------------------------------|:--------|
| `net.connect_timeout`           | Set maximum time allowed to establish a connection, this time includes the TLS handshake.                          | `10s`   |
| `net.connect_timeout_log_error` | On connection timeout, specify if it should log an error. When disabled, the timeout is logged as a debug message. | `true`  |
| `net.io_timeout`                | Set maximum time a connection can stay idle while assigned.                                                        | `0s`    |
| `net.keepalive`                 | Enable or disable connection keepalive support.                                                                    | `true`  |
| `net.keepalive_idle_timeout`    | Set maximum time expressed in seconds for an idle keepalive connection.                                            | `30s`   |
| `net.dns.mode`                  | Select the primary DNS connection type (`TCP` or `UDP`).                                                           | _none_  |
| `net.dns.prefer_ipv4`           | Prioritize IPv4 DNS results when trying to establish a connection.                                                 | `false` |
| `net.dns.prefer_ipv6`           | Prioritize IPv6 DNS results when trying to establish a connection.                                                 | `false` |
| `net.dns.resolver`              | Select the DNS resolver implementation: `ASYNC` (non-blocking) or `LEGACY` (operating system resolver).            | _none_  |
| `net.keepalive_max_recycle`     | Set maximum number of times a keepalive connection can be used before it's retired.                                | `2000`  |
| `net.max_worker_connections`    | Set maximum number of TCP connections that can be established per worker.                                          | `0`     |
| `net.proxy_env_ignore`          | Ignore the `HTTP_PROXY`/`http_proxy` and `NO_PROXY`/`no_proxy` environment variables when set.                     | `false` |
| `net.tcp_keepalive`             | Enable or disable Keepalive support.                                                                               | `off`   |
| `net.tcp_keepalive_time`        | Interval between the last data packet sent and the first TCP keepalive probe.                                      | `-1`    |
| `net.tcp_keepalive_interval`    | Interval between TCP keepalive probes when no response is received on a `keepidle` probe.                          | `-1`    |
| `net.tcp_keepalive_probes`      | Number of unacknowledged probes to consider a connection dead.                                                     | `-1`    |
| `net.source_address`            | Specify network address to bind for data traffic.                                                                  | _none_  |

These settings apply to plugins that open outgoing connections, such as outputs and inputs like Prometheus Scrape. For input plugins that accept connections, see [Incoming connection limits](#incoming-connection-limits).

In v5.2 or later, `net.io_timeout` also limits how long each attempt to send data can block on unencrypted TCP connections that Fluent Bit uses in blocking mode. It isn't a strict inactivity limit for the whole write. An attempt that sends part of the data before the limit expires ends normally, and the attempt that sends the rest gets a new limit. As a result, a write can block for up to about twice `net.io_timeout` after it last made progress. When it expires, the write fails with a connection error. On Linux and macOS, Fluent Bit then closes the connection instead of returning it to the keepalive pool. Earlier versions didn't limit these writes, so a write to an unresponsive destination could block indefinitely. With the default value, `0s`, writes aren't limited.

Some outputs set their own default. For example, the [Azure Blob](../pipeline/outputs/azure_blob.md) output with `buffering_enabled` set to `true` and `tls` set to `off` uses its `io_timeout` value, `60s` by default, when `net.io_timeout` isn't set. In v5.2 or later, setting `net.io_timeout` explicitly overrides it, and `0s` disables the write limit.

## Example

This example sends five random messages through a TCP output connection. The remote side uses the `nc` (netcat) utility to see the data.

Use the following configuration snippet of your choice in a corresponding file named `fluent-bit.yaml` or `fluent-bit.conf`:

{% tabs %}
{% tab title="fluent-bit.yaml" %}

```yaml
service:
  flush: 1
  log_level: info

pipeline:
  inputs:
    - name:  random
      samples: 5

  outputs:
    - name: tcp
      match: '*'
      host: 127.0.0.1
      port: 9090
      format: json_lines
      # Networking Setup
      net.dns.mode: TCP
      net.connect_timeout: 5s
      net.source_address: 127.0.0.1
      net.keepalive: true
      net.keepalive_idle_timeout: 10s
```

{% endtab %}
{% tab title="fluent-bit.conf" %}

```text
[SERVICE]
  flush     1
  log_level info

[INPUT]
  name      random
  samples   5

[OUTPUT]
  name      tcp
  match     *
  host      127.0.0.1
  port      9090
  format    json_lines
  # Networking Setup
  net.dns.mode                TCP
  net.connect_timeout         5s
  net.source_address          127.0.0.1
  net.keepalive               true
  net.keepalive_idle_timeout  10s
```

{% endtab %}
{% endtabs %}

In another terminal, start `nc` and make it listen for messages on TCP port 9090:

```shell
nc -l 9090
```

Start Fluent Bit with the configuration file you defined previously to see data flowing to netcat:

```shell
$ nc -l 9090

{"date":1587769732.572266,"rand_value":9704012962543047466}
{"date":1587769733.572354,"rand_value":7609018546050096989}
{"date":1587769734.572388,"rand_value":17035865539257638950}
{"date":1587769735.572419,"rand_value":17086151440182975160}
{"date":1587769736.572277,"rand_value":527581343064950185}
```

If the `net.keepalive` option isn't enabled, Fluent Bit closes the TCP connection and netcat quits.

After the five records arrive, the connection idles. After 10 seconds, the connection closes due to `net.keepalive_idle_timeout`.
