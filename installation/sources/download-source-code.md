---
noRobotsIndex: true
---

# Download Source Code

{% hint style="warning" %}
Fluent Bit 2.2 has reached end of life and no longer receives updates. For supported versions, see the [current documentation](https://docs.fluentbit.io/manual).
{% endhint %}

## Stable

For production systems, we strongly suggest that you always get the latest stable release of the source code in either zip or tarball format from Github using the following link pattern:

https://github.com/fluent/fluent-bit/archive/refs/tags/v&lt;release version&gt;.tar.gz
https://github.com/fluent/fluent-bit/archive/refs/tags/v&lt;release version&gt;.zip

For example for version 1.8.12 the link is the following: [https://github.com/fluent/fluent-bit/archive/refs/tags/v1.8.12.tar.gz](https://github.com/fluent/fluent-bit/archive/refs/tags/v1.8.12.tar.gz)

## Development

For anyone who aims to contribute to the project by testing or extending the code base, you can get the development version from our GIT repository:

```bash
$ git clone https://github.com/fluent/fluent-bit
```

Note that our _master_ branch is where the development of Fluent Bit happens.
Since it's a development version, expect issues when compiling or at run time.

We encourage everybody to help us testing every development version, at the end this is what will become stable.
