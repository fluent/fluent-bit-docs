# Backpressure

<img referrerpolicy="no-referrer-when-downgrade" src="https://static.scarf.sh/a.png?x-pxid=63e37cfe-9ce3-4a18-933a-76b9198958c1" alt="tracking" />

It's possible for Fluent Bit to ingest or create data faster than it can flush that data to the intended destinations. This creates a condition known as _backpressure_.

Fluent Bit can accommodate a certain amount of backpressure by [buffering](../pipeline/buffering.md) that data until it can be processed and routed. However, if Fluent Bit continues buffering new data to temporary storage faster than it can flush old data, that storage will eventually reach capacity.

Strategies for managing backpressure vary depending on the [buffering mode](../pipeline/buffering.md#buffering-modes) for each active input plugin. Because of this, choosing the right buffering mode is also a key part of managing backpressure.

## Manage backpressure for memory-only buffering

If one or more active input plugins use [memory-only buffering](../pipeline/buffering.md#memory-only-buffering), use the following settings to manage backpressure.

{% hint style="warning" %}
Some input plugins are prone to data loss after `mem_buf_limit` capacity is reached during memory-only buffering. If you need to avoid data loss, consider using [filesystem buffering](../pipeline/buffering.md#filesystem-buffering-hybrid) instead.
{% endhint %}

### Set `mem_buf_limit` for input plugins

For input plugins that use memory-only buffering, you can configure the `mem_buf_limit` setting to enforce a limit for how much data that plugin can buffer to memory.

{% hint style="info" %}
This setting doesn't affect how much data can be buffered to memory by plugins that use filesystem buffering.
{% endhint %}

When the specified `mem_buf_limit` capacity is reached, Fluent Bit will stop buffering data from that source plugin until enough buffered chunks are flushed. Most plugins emit a log message that says `[warn] [input] <PLUGIN NAME> paused (mem buf overlimit)` when buffering pauses.

After more memory becomes available, Fluent Bit will resume buffering data from that source plugin. Most plugins emit a log message that says `[info] [input] <PLUGIN NAME> resume (mem buf overlimit)` when buffering resumes.

#### Behavior when capacity is reached

The following example demonstrates what happens when an input plugin with memory-only buffering reaches its `mem_buf_limit` capacity:

- The input plugin's `mem_buf_limit` is set to `1MB`.
- The input plugin tries to append 700&nbsp;KB.
- The engine routes the data to an output plugin.
- The output plugin's backend is down, which means it won't accept the data.
- Engine scheduler retries the flush after 10 seconds.
- The input plugin tries to append 500&nbsp;KB.

In this situation, the engine allows appending those 500&nbsp;KB of data into the memory, with a total of 1.2&nbsp;MB of data buffered. The limit is permissive and will allow a single write past the capacity of `mem_buf_limit`. When the limit is exceeded, Fluent Bit takes the following actions:

- It blocks local buffers for the input plugin (can't append more data).
- It notifies the input plugin, invoking a `pause` callback.

The engine protects itself and won't append more data coming from the input plugin in question. It's the responsibility of the plugin to keep state and decide what to do in a `paused` state.

In a few seconds, if the scheduler was able to flush the initial 700&nbsp;KB of data or it has given up after retrying, that amount of memory is released and the following actions occur:

- Upon data buffer release (700&nbsp;KB), the internal counters get updated.
- Counters now are set at 500&nbsp;KB.
- Because 500&nbsp;KB is less than 1&nbsp;MB, it checks the input plugin state.
- If the plugin is paused, it invokes a `resume` callback.
- The input plugin can continue appending more data.

## Pause behavior for HTTP-based inputs

The HTTP-based input plugins [`http`](../pipeline/inputs/http.md), [`splunk`](../pipeline/inputs/splunk.md), [`elasticsearch`](../pipeline/inputs/elasticsearch.md), [`opentelemetry`](../pipeline/inputs/opentelemetry.md), and [`prometheus_remote_write`](../pipeline/inputs/prometheus-remote-write.md) act on the `pause` and `resume` callbacks by pausing their [shared HTTP listener](configuring-fluent-bit/yaml/pipeline-section.md#shared-http-listener-settings-for-inputs). This applies whichever backpressure mechanism paused the input.

While one of these inputs is paused:

- The listening socket stays open, but Fluent Bit accepts and immediately closes each incoming connection. Clients see a connection that closes before a response arrives rather than a refused connection.
- Connections that are already open are closed instead of being kept alive, and any request still in flight is dropped.

Because the client never receives a successful response for these requests, it's responsible for retrying. Configure your senders to retry on connection failure so data isn't lost while an input is paused. When the `resume` callback runs, the listener starts accepting connections again.

## Manage backpressure for filesystem buffering

If one or more active input plugins use [filesystem buffering](../pipeline/buffering.md#filesystem-buffering-hybrid), use the following settings to manage backpressure.

### Set `storage.max_chunks_up` in global settings

In the [`service` section](../administration/configuring-fluent-bit/yaml/service-section.md) of your Fluent Bit configuration file, you can configure the `storage.max_chunks_up` setting. This setting is a global cap on how many filesystem-backed chunks can be `up` (mapped into memory) at any time, and is shared across all input plugins that use filesystem buffering.

{% hint style="info" %}
This setting doesn't affect how much data can be buffered to memory by plugins that use memory-only buffering.
{% endhint %}

When the `storage.max_chunks_up` capacity is reached, input plugins that use filesystem buffering stop bringing new chunks up into memory. Whether these input plugins continue buffering data to the filesystem depends on each plugin's specified `storage.pause_on_chunks_overlimit` value.

### Tune `storage.backlog.mem_limit` for the backlog plugin

`storage.backlog.mem_limit` only governs the built-in `storage_backlog` input plugin, which promotes filesystem chunks left over from a previous Fluent Bit run back into memory so output plugins can flush them. While the up chunks owned by `storage_backlog` consume less memory than this limit, Fluent Bit continues to promote additional backlog chunks. Reaching this limit doesn't pause regular input plugins, and the limit doesn't cap memory used by inputs other than `storage_backlog`.

### Set `storage.pause_on_chunks_overlimit` for input plugins

For input plugins that use filesystem buffering, you can configure the `storage.pause_on_chunks_overlimit` setting to specify how each plugin should behave after the global `storage.max_chunks_up` capacity is reached.

If `storage.pause_on_chunks_overlimit` is set to `off` for an input plugin, the input plugin will stop buffering data to memory but continue buffering data to the filesystem.

If `storage.pause_on_chunks_overlimit` is set to `on` for an input plugin, Fluent Bit checks the global count of `up` filesystem chunks after it appends data from that input. If the count is greater than or equal to `storage.max_chunks_up`, Fluent Bit pauses that input, which then stops accepting new data. Each input is checked only when data from that input is appended, so reaching the limit doesn't pause other inputs at the same time.

Fluent Bit checks whether a paused input can resume only when one of that input's own delivery tasks is released, for example after a successful delivery or when its retries run out. It also checks when `storage.total_limit_size` drops chunks from that input. Other changes to the global count don't resume it, such as a chunk moving from `up` to `down` while it waits for a retry, or chunks from other inputs being flushed. The check doesn't run periodically, so an input can stay paused after the global count drops under the limit.

For example, with `Retry_Limit` set to `no_limits` and a destination that's unavailable, no task is released, so the input can stay paused for the whole outage, unless `storage.total_limit_size` drops chunks from it. With a finite `Retry_Limit`, an output that runs out of retries discards its copy of the data, unless the [Dead Letter Queue](dead-letter-queue.md) keeps it. The queue skips the copy when it's full. The task is released once every output it's routed to has finished, and the input resumes if the global count is then under `storage.max_chunks_up`. Chunks from other inputs can still keep the count at the limit. To keep ingesting data regardless of the global count, set `storage.pause_on_chunks_overlimit` to `off`. Raising `storage.max_chunks_up` only delays the pause. See [Scheduling and retries](scheduling-and-retries.md).

### Set `storage.total_limit_size` for output plugins

Fluent Bit implements the concept of logical queues for buffered chunks. Based on its tag, a chunk can be routed to multiple destinations. Fluent Bit keeps an internal reference from where each chunk was created and where it needs to go. To limit the number of queued chunks, set the `storage.total_limit_size` for any active output plugins that route data ingested by input plugins that use filesystem buffering.

Network failures or latency in third-party services is common for output destinations. In some cases, a chunk is tagged for multiple destinations with varying response times, or one destination is generating more backpressure than others. If an output plugin reaches its configured `storage.total_limit_size` capacity, the oldest chunk from its queue will be discarded to make room for new data.

## Limit flush requests in flight

In v5.1.3 or later, Fluent Bit limits the number of flush requests that can be in flight at the same time. This prevents the engine from blocking while it writes to an output worker that's itself blocked writing its result back to the engine. On Linux the limit is 4096. On other platforms the limit is 1024.

When the limit is reached, Fluent Bit doesn't start more tasks until the next flush cycle. The tasks remain queued and aren't dropped. Fluent Bit logs a debug message in the following format:

```text
[debug] [engine] 4096 flush requests in flight, deferring tasks of input dummy.0 to the next flush cycle
```

You can't configure this limit. On Linux, Fluent Bit can lower it at startup if the engine channel capacity is small.
