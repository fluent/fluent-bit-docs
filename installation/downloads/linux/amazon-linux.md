# Amazon Linux

Fluent Bit is distributed as the `fluent-bit` package and is available for Amazon Linux 2 and Amazon Linux 2023. The following architectures are supported:

- x86_64
- aarch64 / arm64v8

## Prerequisites

Before you begin, make sure you have the following:

- An instance that runs Amazon Linux 2 or Amazon Linux 2023.
- A user account with `sudo` access.
- Network access to `packages.fluentbit.io`.

## Install on Amazon EC2

To install Fluent Bit and related AWS output plugins on Amazon Linux 2 on EC2 using AWS Systems Manager, follow [this AWS guide](https://github.com/aws/aws-for-fluent-bit/tree/mainline/examples/fluent-bit/systems-manager-ec2).

## General installation

To install Fluent Bit on any Amazon Linux instance, follow these steps.

<!-- markdownlint-disable MD029 -->

1. Fluent Bit is provided through a Yum repository. To add the repository reference to your system, add a new file called `fluent-bit.repo` in `/etc/yum.repos.d/` with the following content:

{% tabs %}
{% tab title="Amazon Linux 2" %}

```text
[fluent-bit]
  name = Fluent Bit
  baseurl = https://packages.fluentbit.io/amazonlinux/2/
  gpgcheck=1
  gpgkey=https://packages.fluentbit.io/fluentbit.key
  enabled=1
```

{% endtab %}
{% tab title="Amazon Linux 2023" %}

```text
[fluent-bit]
  name = Fluent Bit
  baseurl = https://packages.fluentbit.io/amazonlinux/2023/
  gpgcheck=1
  gpgkey=https://packages.fluentbit.io/fluentbit.key
  enabled=1
```

{% endtab %}
{% endtabs %}

{% hint style="info" %}

You should always enable `gpgcheck` for security reasons. All Fluent Bit packages are signed.

{% endhint %}

2. Ensure your [GPG key](../linux.md#gpg-key-updates) is up to date.
3. After your repository is configured, run the following command to install it:

   ```shell
   sudo yum install fluent-bit
   ```

4. Start the service, and enable it to start at boot:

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

<!-- markdownlint-enable MD029 -->

## Next steps

- [Configure Fluent Bit](../../../administration/configuring-fluent-bit.md) to collect, process, and send your data. The service reads its configuration from `/etc/fluent-bit/fluent-bit.conf`.
- [Validate your data and structure](../../../local-testing/validating-your-data-and-structure.md) before you deploy your configuration.
- [Monitor Fluent Bit](../../../administration/monitoring.md) with its built-in HTTP server.
