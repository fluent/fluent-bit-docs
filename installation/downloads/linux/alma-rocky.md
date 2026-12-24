# Rocky Linux and Alma Linux

Fluent Bit is distributed as the `fluent-bit` package and is available for the latest versions of Rocky or Alma Linux now that CentOS Stream is tracking more recent dependencies.

Fluent Bit supports the following architectures:

- `x86_64`
- `aarch64`
- `arm64v8`

## Prerequisites

Before you begin, make sure you have the following:

- A Rocky Linux or AlmaLinux system on one of the listed architectures.
- A user account with `sudo` access.
- Network access to `packages.fluentbit.io`.

## RHEL 9

From CentOS 9 Stream and later, the CentOS dependencies will update more often than
downstream usage. This might mean that incompatible (more recent) versions are
provided of certain dependencies (for example, OpenSSL). For OSS, there are RockyLinux
and AlmaLinux repositories. This might be required for RHEL 9 as well which will no
longer track equivalent CentOS 9 stream dependencies. No RHEL 9 build is provided, it
is expected to use one of the OSS variants listed.

## Configure YUM

The `fluent-bit` package is provided through a Yum repository. To add the repository reference to your system:

1. In `/etc/yum.repos.d/`, add a new file called `fluent-bit.repo`.
1. Add the following content to the file - replace `almalinux` with `rockylinux` if required:

   ```text
   [fluent-bit]
     name = Fluent Bit
     baseurl = https://packages.fluentbit.io/almalinux/$releasever/
     gpgcheck=1
     gpgkey=https://packages.fluentbit.io/fluentbit.key
     repo_gpgcheck=1
     enabled=1
   ```

1. As a best practice, enable `gpgcheck` and `repo_gpgcheck` for security reasons. Fluent Bit signs its repository metadata and all Fluent Bit packages.

## Install

1. After your repository is configured, run the following command to install it:

   ```shell
   sudo yum install fluent-bit
   ```

1. Start the service, and enable it to start at boot:

   ```shell
   sudo systemctl enable --now fluent-bit
   ```

To check the status of the service, run the following command:

```shell
systemctl status fluent-bit
```

The output is similar to the following:

```text
● fluent-bit.service - Fluent Bit
     Loaded: loaded (/usr/lib/systemd/system/fluent-bit.service; enabled; preset: disabled)
     Active: active (running) since Thu 2026-12-24 11:09:00 UTC; 4s ago
       Docs: https://docs.fluentbit.io/manual/
   Main PID: 130 (fluent-bit)
      Tasks: 4 (limit: 37707)
     Memory: 3.6M (peak: 3.6M)
        CPU: 9ms
     CGroup: /system.slice/fluent-bit.service
             └─130 /opt/fluent-bit/bin/fluent-bit -c //etc/fluent-bit/fluent-bit.conf
...
```

The default Fluent Bit configuration collects CPU usage metrics and sends the records to the standard output, which `systemd` writes to the journal. To see the outgoing data, run the following command:

```shell
sudo journalctl -u fluent-bit -f
```

## Next steps

- [Configure Fluent Bit](../../../administration/configuring-fluent-bit.md) to collect, process, and send your data. The service reads its configuration from `/etc/fluent-bit/fluent-bit.conf`.
- [Validate your data and structure](../../../local-testing/validating-your-data-and-structure.md) before you deploy your configuration.
- [Monitor Fluent Bit](../../../administration/monitoring.md) with its built-in HTTP server.
