# Variables

<img referrerpolicy="no-referrer-when-downgrade" src="https://static.scarf.sh/a.png?x-pxid=1731c7b5-34c6-424f-bfc6-88c2aa71e81f" />

Fluent Bit supports the usage of environment variables in any value associated to a key when using a configuration file.

The variables are case sensitive and can be used in the following format:

* **Standard:** `${MY_VARIABLE}`
* **With Default Value:** `${MY_VARIABLE:-default_value}` (**v5.0.6+**) 

When Fluent Bit starts, the configuration reader will detect any request for `${MY_VARIABLE}` and will try to resolve its value.

When Fluent Bit is running under [`systemd`](https://systemd.io/) (using the official packages), environment variables can be set in the following files:

- `/etc/default/fluent-bit` (Debian based system)
- `/etc/sysconfig/fluent-bit` (Others)

These files are ignored if they don't exist.

### Fallback behavior

{% hint style="info" %}
Minimum Fluent Bit version 5.0.6
{% endhint %}

If the `${VARIABLE:-DEFAULT}` syntax is used, Fluent Bit will use the `DEFAULT` value if the variable meets either of the following conditions:
1. The variable **isn't defined** (unset).
2. The variable is defined but set to an **empty string** (`''`).

The default value can contain other variables, such as `${MY_VAR:-${OTHER_VAR:-default_value}}`. Fluent Bit expands a default only when it uses it, following the same conditions for each variable in the chain. If every variable in the chain is unset or empty and the last one has no default, the expression resolves to an empty string, Fluent Bit logs a warning, and keeps any text around it.

Fluent Bit expands variables only in configuration values, not inside the value of another variable. For example, a `${...}` reference inside a value set with `@SET` is used literally.

Defaults can be nested up to 16 levels deep, which allows up to 17 variables in one chain. If Fluent Bit needs a default nested deeper than that, it logs `[env] default value expansion exceeds 16 nested levels` and can't resolve the value:

* In the `[SERVICE]`, `[FILTER]`, or `[CUSTOM]` section, Fluent Bit fails to start.
* In an `[INPUT]` or `[OUTPUT]` section, Fluent Bit handles the setting the same way as an empty value. Most settings that Fluent Bit handles for every input or output plugin, such as `Tag`, `Alias`, `Log_Level`, `Workers`, and `net.*` settings, stop Fluent Bit from starting. Plugin-specific settings accept the empty value, but Fluent Bit doesn't apply their default values, so the result depends on the plugin.

## Example

Create the following configuration file \(`fluent-bit.conf`\):

```yaml
[SERVICE]
  Flush        1
  Daemon       Off
  Log_Level    info

[INPUT]
  Name cpu
  Tag  cpu.local

[OUTPUT]
  Name  ${MY_OUTPUT}
  Match *
```

Open a terminal and set the environment variable:

```shell
export MY_OUTPUT=stdout
```

The previous command sets the `stdout` value to the variable `MY_OUTPUT`.

Run Fluent Bit with the recently created configuration file:

```shell
$ bin/fluent-bit -c fluent-bit.conf

...
[0] cpu.local: [1491243925, {"cpu_p"=>1.750000, "user_p"=>1.750000, "system_p"=>0.000000, "cpu0.p_cpu"=>3.000000, "cpu0.p_user"=>2.000000, "cpu0.p_system"=>1.000000, "cpu1.p_cpu"=>0.000000, "cpu1.p_user"=>0.000000, "cpu1.p_system"=>0.000000, "cpu2.p_cpu"=>4.000000, "cpu2.p_user"=>4.000000, "cpu2.p_system"=>0.000000, "cpu3.p_cpu"=>1.000000, "cpu3.p_user"=>1.000000, "cpu3.p_system"=>0.000000}]
```
