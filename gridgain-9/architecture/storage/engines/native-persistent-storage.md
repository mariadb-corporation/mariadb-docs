---
description: >-
  How the GridGain 9 persistent storage engine stores data on disk, including
  checkpointing, write throttling, and storage configuration.
---

# Persistent Storage

## Overview

GridGain Persistence is designed to provide a quick and responsive persistent storage.
When using the persistent storage, GridGain stores all the data on disk, and loads as much data as it can into RAM for processing.

When persistence is enabled, GridGain stores each partition in a separate file on disk. In addition to data partitions, GridGain stores indexes and metadata.

## Profile Configuration

Each GridGain storage engine can have several storage profiles.

## Checkpointing

_Checkpointing_ is the process of copying dirty pages from RAM to partition files on disk. A dirty page is a page that was updated in RAM but was not written to the respective partition file.

After a checkpoint is created, all changes are persisted to disk and will be available if the node crashes and is restarted.

Checkpointing is designed to ensure durability of data and recovery in case of a node failure.

This process helps you utilize disk space frugally by keeping pages in the most up-to-date state on disk.

You can fine-tune checkpoint settings in the [aipersist](../../../reference/configuration/node-configuration-parameters.md#storage-configuration) storage engine configuration.

## Write Throttling

If a dirty page, scheduled for checkpointing, is updated before being written to disk, its previous state is copied to a special region called a checkpointing buffer. If the buffer overflows, GridGain would have to stop processing all updates until the [Checkpointing](#checkpointing) is over. As a result, write performance would drop to zero until the checkpointing cycle is completed.

To avoid the scenario where all updates are stopped, GridGain always performs write throttling once the checkpoint buffer is two thirds full. Once the threshold is reached, checkpoint writer priority is increased, and more priority is given to checkpointing over new updates as the buffer fills more. This prevents buffer overflow while also slowing down update rate.

In most cases, write throttling is caused by a slow drive, or a high update rate, and should not be a part of normal node operation. You can track write throttling by using [throttling metrics](../../../reference/monitoring/metrics-list.md#storage.aipersist.profiles.-profile).

## Out-of-Memory Errors

When a persistent storage profile (`aipersist`) cannot find a page to evict from its memory region, the node reports error `IGN-STORAGE-3` with the message `Out of memory in data region`.

{% hint style="info" %}
In GridGain 9.1, this error is reported with the code `IGN-STORAGE-3` starting with 9.1.29. Earlier 9.1 versions report it as `IGN-CMN-65535` with a generic hint. The recommendation below applies to both.
{% endhint %}

To resolve the error, increase the [`profiles.aipersist.sizeBytes`](../../../reference/configuration/node-configuration-parameters.md#storage-configuration) property of the profile.

## Storage Configuration

In GridGain 9, all storage configuration is consolidated under `ignite.storage` [node configuration](../../../reference/configuration/node-configuration-parameters.md#storage-configuration). For more information on how storage is configured, see [Storage Profiles and Engines](../README.md) documentation.

<sub>_This page is: Copyright © 2026 MariaDB. All rights reserved._</sub>

{% @marketo/form formId="4316" %}
