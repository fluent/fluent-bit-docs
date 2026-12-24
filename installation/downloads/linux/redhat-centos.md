# Red Hat and CentOS

Fluent Bit is distributed as the `fluent-bit` package and is available for the latest stable CentOS system.

Fluent Bit supports the following architectures:

- `x86_64`
- `aarch64`
- `arm64v8`

For CentOS 9 and later, Fluent Bit uses [CentOS Stream](https://www.centos.org/centos-stream/) as the canonical base system.

The recommended secure deployment approach is to use the following instructions:

## Prerequisites

Before you begin, make sure you have the following:

- A CentOS Stream system, or a compatible system that uses the AlmaLinux or Rocky Linux packages.
- A user account with `sudo` access.
- Network access to `packages.fluentbit.io`.

## CentOS 8

CentOS 8 is now end-of-life, so the default Yum repositories are unavailable.

Ensure you've configured an appropriate mirror. For example:

```shell
$ sed -i 's/mirrorlist/#mirrorlist/g' /etc/yum.repos.d/CentOS-* && \

$ sed -i 's|#baseurl=http://mirror.centos.org|baseurl=http://vault.centos.org|g' /etc/yum.repos.d/CentOS-*
```

An alternative is to use Rocky or Alma Linux, which should be equivalent.

## RHEL, AlmaLinux, RockyLinux, and CentOS 9 Stream

From CentOS 9 Stream and later, the CentOS dependencies will update more often than downstream usage. This might mean that incompatible (more recent) versions are
provided of certain dependencies (for example, OpenSSL). For OSS, Fluent Bit also provide RockyLinux and AlmaLinux repositories.

Replace the `centos` string in Yum configuration with `almalinux` or `rockylinux` to use those repositories instead. This might be required for RHEL 9 as well which will no longer track equivalent CentOS 9 stream dependencies. No RHEL 9 build is provided, as it's expected you're using one of the OSS variants listed.

## Configure YUM

The`fluent-bit` package is provided through a Yum repository. To add the repository reference to your system:

1. In `/etc/yum.repos.d/`, add a new file called `fluent-bit.repo`.
1. Add the following content to the file:

   ```text
   [fluent-bit]
   name=Fluent Bit
   baseurl=https://packages.fluentbit.io/centos/$releasever/
   gpgcheck=1
   gpgkey=https://packages.fluentbit.io/fluentbit.key
   repo_gpgcheck=1
   enabled=1
   ```

1. As a best practice, enable `gpgcheck` and `repo_gpgcheck` for security reasons. Fluent Bit signs its repository metadata and all Fluent Bit packages.

### Install

1. Ensure your [GPG key](../linux.md#gpg-key-updates) is up to date.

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

## FAQ

### Yum install fails with a `404 - Page not found` error for the package mirror

The `fluent-bit.repo` file for the latest installations of Fluent Bit uses a `$releasever` variable to determine the correct version of the package to install to your system:

```text
[fluent-bit]
name=Fluent Bit
baseurl=https://packages.fluentbit.io/centos/$releasever/
```

Depending on your Red Hat distribution version, this variable can return a value other than the OS major release version (for example, RHEL7 Server distributions return `7Server` instead of `7`). The Fluent Bit package URL uses the major OS release version, so any other value here will cause a 404.

To resolve this issue, replace the `$releasever` variable with your system's OS major release version. For example:

```text
[fluent-bit]
name=Fluent Bit
baseurl=https://packages.fluentbit.io/centos/7/
gpgcheck=1
gpgkey=https://packages.fluentbit.io/fluentbit.key
repo_gpgcheck=1
enabled=1
```

### Yum install fails with incompatible dependencies using CentOS 9+

CentOS 9 and later will no longer be compatible with RHEL 9 as it might track more recent dependencies. Alternative AlmaLinux and RockyLinux repositories are available.

See the previous guidance.

## Next steps

- [Configure Fluent Bit](../../../administration/configuring-fluent-bit.md) to collect, process, and send your data. The service reads its configuration from `/etc/fluent-bit/fluent-bit.conf`.
- [Validate your data and structure](../../../local-testing/validating-your-data-and-structure.md) before you deploy your configuration.
- [Monitor Fluent Bit](../../../administration/monitoring.md) with its built-in HTTP server.
