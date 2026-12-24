# Debian

Fluent Bit is distributed as the `fluent-bit` package and is available for the latest stable Debian system.

The following architectures are supported

- `x86_64`
- `aarch64`
- `arm64v8`

The recommended secure deployment approach is to use the following instructions:

## Prerequisites

Before you begin, make sure you have the following:

- A supported Debian release on one of the listed architectures.
- A user account with `sudo` access.
- The `ca-certificates`, `curl`, and `gpg` packages. Minimal installations might not include them. To install them, run the following command:

  ```shell
  sudo apt-get update && sudo apt-get install ca-certificates curl gpg
  ```

## Server GPG key

The first step is to add the Fluent Bit server GPG key to your keyring to ensure you can get the correct signed packages.

Follow the official [Debian wiki guidance](https://wiki.debian.org/DebianRepository/UseThirdParty#OpenPGP_Key_distribution).

```shell
sudo sh -c 'curl https://packages.fluentbit.io/fluentbit.key | gpg --dearmor > /usr/share/keyrings/fluentbit-keyring.gpg'
```

## Update your sources lists

For Debian, you must add the Fluent Bit APT server entry to your sources lists.
Ensure codename is set to your specific [Debian release name](https://wiki.debian.org/DebianReleases#Production_Releases). (for example: `bookworm` for Debian 12).

```shell
codename=$(grep -oP '(?<=VERSION_CODENAME=).*' /etc/os-release 2>/dev/null || lsb_release -cs 2>/dev/null)
```

Update your source's lists:

```bash
echo "deb [signed-by=/usr/share/keyrings/fluentbit-keyring.gpg] https://packages.fluentbit.io/debian/$codename $codename main" | sudo tee /etc/apt/sources.list.d/fluent-bit.list
```

## Update your repositories database

Update your system's `apt` database:

```shell
sudo apt-get update
```

{% hint style="info" %}

Fluent Bit recommends upgrading your system (`sudo apt-get upgrade`). This could avoid potential issues with expired certificates.

{% endhint %}

## Install Fluent Bit

1. Ensure your [GPG key](../linux.md#gpg-key-updates) is up to date.

1. Use the following `apt-get` command to install the latest Fluent Bit:

   ```shell
   sudo apt-get install fluent-bit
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
     Loaded: loaded (/usr/lib/systemd/system/fluent-bit.service; enabled; preset: enabled)
     Active: active (running) since Thu 2026-12-24 11:09:42 UTC; 4s ago
       Docs: https://docs.fluentbit.io/manual/
   Main PID: 169 (fluent-bit)
      Tasks: 4 (limit: 7070)
     Memory: 4.0M (peak: 4.0M)
        CPU: 9ms
     CGroup: /system.slice/fluent-bit.service
             └─169 /opt/fluent-bit/bin/fluent-bit -c //etc/fluent-bit/fluent-bit.conf
...
```

The default Fluent Bit configuration collects CPU usage metrics and sends the records to the standard output, which `systemd` writes to the journal. To see the outgoing data, run the following command:

```shell
sudo journalctl -u fluent-bit -f
```

## Upgrade Fluent Bit

Upgrading the `fluent-bit` package reloads the `systemd` unit files and restarts the service, so the new version starts running as soon as the upgrade finishes.

The restart applies only when the service is already running on a host that uses `systemd`. A stopped service stays stopped, and installing the package for the first time doesn't start it.

If a restart isn't safe to take at that moment, stop the service before you upgrade the package and start it again when you're ready:

```shell
sudo systemctl stop fluent-bit
sudo apt-get install --only-upgrade fluent-bit
sudo systemctl start fluent-bit
```

## Next steps

- [Configure Fluent Bit](../../../administration/configuring-fluent-bit.md) to collect, process, and send your data. The service reads its configuration from `/etc/fluent-bit/fluent-bit.conf`.
- [Validate your data and structure](../../../local-testing/validating-your-data-and-structure.md) before you deploy your configuration.
- [Monitor Fluent Bit](../../../administration/monitoring.md) with its built-in HTTP server.
