# Raspberry Pi

Fluent Bit is distributed as the `fluent-bit` package and is available for [Raspberry Pi](https://www.raspberrypi.com/software/operating-systems/). The following versions are supported:

- Raspbian Bookworm (12)
- Raspbian Bullseye (11)
- Raspbian Buster (10)

## Server GPG key

The first step is to add the Fluent Bit server GPG key to your keyring so you can get Fluent Bit signed packages:

```shell
sudo sh -c 'curl https://packages.fluentbit.io/fluentbit.key | sudo apt-key add - '
```

## Update your sources lists

On Debian and derivative systems such as Raspbian, you need to add the Fluent Bit APT server entry to your sources lists.

Add the following content at bottom of your `/etc/apt/sources.list` file.

### Raspbian 12 (Bookworm)

```shell
echo "deb https://packages.fluentbit.io/raspbian/bookworm bookworm main" | sudo tee /etc/apt/sources.list.d/fluent-bit.list
```

### Raspbian 11 (Bullseye)

```shell
echo "deb https://packages.fluentbit.io/raspbian/bullseye bullseye main" | sudo tee /etc/apt/sources.list.d/fluent-bit.list
```

### Raspbian 10 (Buster)

```shell
echo "deb https://packages.fluentbit.io/raspbian/buster buster main" | sudo tee /etc/apt/sources.list.d/fluent-bit.list
```

### Update your repositories database

Now let your system update the `apt` database:

```shell
sudo apt-get update
```

{% hint style="info" %}

Fluent Bit recommends upgrading your system (`sudo apt-get upgrade`) to avoid potential issues with expired certificates.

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
