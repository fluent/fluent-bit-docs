---
description: Short definitions of the terms used in the Fluent Bit documentation.
---

# Glossary

This page defines terms that appear throughout the Fluent Bit documentation. For a longer introduction, see [Key concepts](key-concepts.md) and [Data pipeline](data-pipeline.md).

## Backpressure

The condition where Fluent Bit ingests data faster than it can deliver it. See [Backpressure](../administration/backpressure.md).

## Buffer

The storage that holds data between ingestion and delivery, in memory, in the filesystem, or both. See [Buffering](../pipeline/buffering.md).

## Chunk

A group of records with the same tag that came from the same input. Fluent Bit buffers, routes, and retries data in chunks. See [Chunks](../pipeline/buffering.md#chunks).

## Classic mode

The older configuration format, typically stored in `.conf` files. It doesn't support some features, such as processors. See [Classic configuration files](../administration/configuring-fluent-bit/classic-mode.md).

## Coroutine

A lightweight unit of work that can pause and resume within a thread. Each time an output flushes a chunk, the flush runs in its own coroutine, so one thread can handle several flushes while they wait on the network. The `coro_stack_size` [service setting](../administration/configuring-fluent-bit/yaml/service-section.md) controls the memory each coroutine gets for its stack.

## Dead letter queue

A storage location for copies of chunks that Fluent Bit couldn't deliver. It's off by default. See [Dead letter queue](../administration/dead-letter-queue.md).

## Engine

The core of Fluent Bit. It runs the event loop that moves data from inputs to outputs and schedules flushes and retries. See [Scheduling and retries](../administration/scheduling-and-retries.md).

## Event

See [Record](#record).

## Filter

A plugin that changes, enriches, or drops records. Filters use a match rule to select records by tag, and run in the main thread. See [Filters](../pipeline/filters.md).

## Flush

The step where the engine hands buffered chunks to outputs for delivery. The `flush` [service setting](../administration/configuring-fluent-bit/yaml/service-section.md) controls how often it happens.

## Hot reload

Loading a changed configuration without restarting the Fluent Bit process. See [Hot reload](../administration/hot-reload.md).

## Input

A plugin that collects or receives data. See [Inputs](../pipeline/inputs.md).

## Match

The rule on a filter or output that selects data by tag. It can include wildcards. See [Match](key-concepts.md#match).

## Output

A plugin that delivers data to a destination. See [Outputs](../pipeline/outputs.md).

## Parser

A definition that turns unstructured text into structured records. See [Parsers](../pipeline/parsers.md).

## Pipeline

The path that data takes through Fluent Bit, from inputs to outputs. See [Data pipeline](data-pipeline.md).

## Processor

A component that changes data, like a filter, but is attached to a single input or output instead of using a match rule. Processors require YAML configuration. See [Processors](../pipeline/processors.md).

## Record

A single piece of data in the pipeline, such as one log line. Also called an event. See [Events or records](key-concepts.md#events-or-records).

## Record accessor

The syntax for referring to a field inside a record, such as `$kubernetes['namespace_name']`. See [Record accessor syntax](../administration/configuring-fluent-bit/classic-mode/record-accessor.md).

## Retry

Another attempt to deliver a chunk after an output reports a temporary failure. See [Configure retries](../administration/scheduling-and-retries.md#configure-retries).

## Routing

The step that decides which outputs receive each chunk or record. See [Routing](../pipeline/router.md).

## Stream processor

The component that runs SQL queries on records while they're in the pipeline. See [Stream processing](../stream-processing/overview.md).

## Structured message

A record whose content is organized as keys and values, instead of plain text. See [Structured messages](key-concepts.md#structured-messages).

## Tag

The label assigned to data when it's ingested. Match rules use it to select data. See [Tag](key-concepts.md#tag).

## Task

The engine's record of a chunk that's being delivered, including which outputs it goes to. The [internal dump](../administration/troubleshooting.md#tasks) reports the number of tasks for each input. In stream processing, a task is a SQL query instead.

## Timestamp

The time associated with a record, set by the input or taken from the data by a parser. See [Timestamp](key-concepts.md#timestamp).

## Upstream

A remote endpoint that Fluent Bit connects to. An upstream servers group lists several endpoints so that an output can balance load between them. See [Upstream servers](../administration/configuring-fluent-bit/yaml/upstream-servers-section.md).

## Worker

A thread that an output uses to deliver data outside the main thread. An output can have more than one. See [Multithreading](../administration/multithreading.md#outputs).
