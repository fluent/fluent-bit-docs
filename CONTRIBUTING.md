<!-- vale off -->
<!-- markdownlint-disable MD033 -->

# Contributing to Fluent Bit docs

First of all, thanks for taking the time to read this guide. The fact that you're here means you're interested in contributing to Fluent Bit, and we greatly appreciate your time.

This repository contains the files for the [Fluent Bit documentation library](https://docs.fluentbit.io/manual). Keeping these docs separate from the [main Fluent Bit repository](https://github.com/fluent/fluent-bit) helps reduce the number of commits to the Fluent Bit source code and makes it easier to maintain both projects.

Fluent Bit has a group of dedicated maintainers who oversee this repository, including several technical writers. These writers will review any pull requests you open, so don't be afraid to contribute, even if you're not a writer by trade. Your suggestions are valuable, and we'll help you wrangle any stray commas.

## :star: Quick tips

Before you contribute to the Fluent Bit docs, review these critical tips:

- [Sign off](#sign-off-your-git-commits) your Git commits.
- Use [soft line wraps](#line-wraps) in Markdown files.
- Review the results of [linters](#linters) for style and formatting guidance.

## Review process

After you open a pull request in this repository, a Fluent Bit maintainer will review it, add comments or suggestions as needed, and then merge it. Open your pull request against `master`, unless you're making a [backport](#backports).

Merging into `master` doesn't update the docs site. Your changes appear there after they reach a [release branch](#branches-and-published-versions).

### Branches and published versions

GitBook builds each version of the docs site from a branch in this repository:

| Branch | Where it's published |
| --- | --- |
| `master` | Not published. Contains the docs for the next release. |
| The current release branch, such as `5.2` | The default version, at `https://docs.fluentbit.io/manual`. |
| Older release branches, such as `5.1` | That version's own path, such as `https://docs.fluentbit.io/manual/5.1`. |

After a change is merged into a release branch, the docs site usually updates within a few minutes.

### Backports

A backport is a second pull request that applies a merged `master` change to a release branch. A change needs a backport if it also applies to the current release, such as a correction or missing information about an existing feature. Changes that apply only to unreleased features don't need one.

Maintainers open the backport pull requests:

- If you're a maintainer, backport your own changes after they merge into `master`.
- If you're not a maintainer, add a comment to your pull request that says it needs a backport and to which version. We also recommend that you [open an issue](https://github.com/fluent/fluent-bit-docs/issues/new) that links to your pull request, so that the backport doesn't get missed.

### Request review without merging

If you're contributing documentation for a Fluent Bit feature that's still in development, ask a maintainer to add the `waiting-on-code-merge` label to your pull request. This lets other maintainers know that your changes aren't ready to merge yet, even if they were approved.

### Stale pull requests

If you open a pull request that requires extended discussion or review, the Fluent Bit maintainers will add a `waiting-for-user` label to your pull request. This label means that we're blocked from moving forward until you reply. To keep contributions from going stale, we'll wait 45 days for your response, after which we might close the pull request if we don't hear back from you.

## Pass DCO checks

To pass this repository's [DCO checks](https://github.com/apps/dco), you'll need to adhere to the following Git practices.

### Set your email in Git

To sign commits properly, you must first set your email address in your local Git environment. This should be the same email address associated with your GitHub account.

For more information, refer to GitHub's guide to [setting your commit email address in Git](https://docs.github.com/en/account-and-profile/setting-up-and-managing-your-personal-account-on-github/managing-email-preferences/setting-your-commit-email-address#setting-your-commit-email-address-in-git).

### Sign off your Git commits

You must sign off your commits to certify your identity as the commit author. A commit is signed off when its commit message looks like this:

```text
pipeline: outputs: syslog: fix grammar in examples
Signed-off-by: Tux <tux@linux.org>
```

For faster signing, you can use the `-s` flag:

`git commit -a -s -m "pipeline: outputs: syslog: fix grammar in examples"`

> :bulb: If you're using VSCode, the [**Git: Always Sign Off**](https://github.com/microsoft/vscode/issues/83096#issuecomment-545350047) option appends a `Signed-off-by:` message to all of your commits.

### Fix "DCO is missing" errors

If a DCO error blocks your pull request from merging, refer to this guide about [how to add sign-offs retroactively](https://github.com/src-d/guide/blob/master/developer-community/fix-DCO.md#how-to-add-sign-offs-retroactively).

## License

The Fluent Bit documentation is licensed under the [Apache License v2.0](./LICENSE). When you sign off a commit, you certify that you have the right to submit your contribution under this license.

## Style guidelines

The Fluent Bit documentation follows the [Google developer documentation style guide](https://developers.google.com/style) for most topics related to grammar and style. We don't expect you to memorize these style rules, but the maintainers who review your pull request might suggest changes accordingly.

The active [linters](#linters) in this repository flag certain style errors and, in some cases, explain how to fix them.

## Formatting guidelines

The Fluent Bit docs library is built and hosted through [GitBook](https://gitbook.com/docs/). Unfortunately, GitBook doesn't support local previews for contributors, but a Fluent Bit maintainer with a dedicated GitBook account can verify that things are formatted correctly.

### GitBook previews

GitBook can add a preview to your pull request that shows the docs with your changes. To find it, expand the list of checks near the bottom of your pull request and look for a check whose name starts with `GitBook`, then open that check's link. Some previews open only for maintainers who have access to the Fluent Bit docs in GitBook. If you can't open yours, ask a maintainer to check it for you.

Pull requests against `master` usually get a preview. Those against release branches don't always get one. If there's no `GitBook` check, ask a maintainer to verify the formatting.

### Line wraps

When GitBook renders pages, it treats all newlines literally, which means hard line wraps in Markdown files create awkward line breaks in the Fluent Bit docs site. Due to this, docs contributions must use soft line wraps.

<details>
<summary>:white_check_mark: Example: soft line wraps</summary>

```text
Soft-wrapped text uses newlines only to mark the end of a paragraph. From the perspective of a text editor, this means each paragraph looks like a single, unbroken line of text.

After two newlines, another paragraph begins.
```

</details>

<details>
<summary>:no_entry_sign: Example: hard line wraps</summary>

```text
Hard-wrapped text uses newlines
in the middle of sentences and
paragraphs.

This can make text easier for
humans to read, but GitBook
renders hard line wraps
awkwardly.
```

</details>

### Quotes

By default, Google Docs and Microsoft Word turn standard straight quotes into "smart"
curly quotes. If you copy-paste from one of these tools, you must correct the quotes back to straight quotes. You can also turn off smart quotes in [Google Docs](https://support.google.com/docs/thread/217182974/can-i-turn-smart-quotes-off-in-a-google-doc?hl=en) or [Microsoft Word](https://support.microsoft.com/en-us/word/smart-quotes-in-word-and-powerpoint) to prevent this problem.

### Table of contents

When you create a new `.md` file for a new page, you must add an entry to this repository's [`SUMMARY.md` file](https://github.com/fluent/fluent-bit-docs/blob/master/SUMMARY.md) (or ask a maintainer to add it on your behalf). If you don't update `SUMMARY.md`, the new page won't appear in the table of contents on the Fluent Bit docs site.

Similarly, if you update the `# h1` title header of an existing page, be sure to update that page's `SUMMARY.md` entry to match. `SUMMARY.md` entries takes precedence over in-page headers, which means that if you update a page's `# h1` title without updating `SUMMARY.md`, the unchanged `SUMMARY.md` title will persist in both the rendered page and the table of contents.

## Plugin documentation

When documenting a Fluent Bit plugin, follow these standards to keep plugin pages consistent.

### Configuration parameters table

- **Sort parameters alphabetically** by key name.
- **List all parameters** defined in the plugin's `config_map`, plus the common `workers` parameter.
- **Use `_none_` in the Default cell** when the parameter's default is `NULL` in the source `config_map`. Leave the cell empty only when the parameter has no entry in `config_map` at all (for example, `host` and `port`, which come from the network defaults).
- Use this table header format:

  ```markdown
  | Key | Description | Default |
  | --- | ----------- | ------- |
  ```

### Configuration examples

Every plugin page should include both a YAML and a classic configuration example, presented as tabs:

```markdown
{% tabs %}
{% tab title="fluent-bit.yaml" %}
...
{% endtab %}
{% tab title="fluent-bit.conf" %}
...
{% endtab %}
{% endtabs %}
```

We have some checks in CI to validate these examples so ensure the `scripts/validate-changed-files.sh` script passes for your branch vs the origin.
This uses the Fluent Bit linux container so may not always pass, e.g. for Windows plugins.
Suppressions can be defined in the `scripts/test-config.sh` script with a comment explaining why.

### Key casing in examples

Key casing differs between the two configuration formats:

- **YAML** (`fluent-bit.yaml`): All keys are lowercase. For example: `api_key`, `log_level`, `match`.
- **Classic** (`fluent-bit.conf`): Keys use Title_Case — capitalize the first letter of every underscore-separated word. For example: `Api_Key`, `Log_Level`, `Match`.

| YAML key | Classic key |
| --- | --- |
| `api_key` | `Api_Key` |
| `log_group_name` | `Log_Group_Name` |
| `match` | `Match` |
| `name` | `Name` |

This applies to all keys in every section (`[SERVICE]`, `[INPUT]`, `[OUTPUT]`, and so on).

## Linters

This repository runs linters as GitHub Actions for each pull request. If a linter finds errors or makes suggested changes, you can view these results in the **Files changed** tab.

<details>
<summary>:mag: Examples: linter results</summary>

![An example of a warning-level Vale result.](./.gitbook/assets/vale-example-warning.png)

![An example of an error-level Vale result.](./.gitbook/assets/vale-example-error.png)

![An example of a Markdownlint result.](./.gitbook/assets/markdownlint-example.png)

</details>

### Vale

[Vale](https://docs.vale.sh/) lints prose for style and clarity. In addition to reviewing the results of each Vale test in GitHub, you can use the [Vale plugin for VSCode](https://marketplace.visualstudio.com/items?itemName=ChrisChinchilla.vale-vscode) to view errors and suggestions locally.

Vale tests for the Fluent Bit docs are stored in the [`/vale-styles`](https://github.com/fluent/fluent-bit-docs/tree/master/vale-styles) folder. Most Vale tests are at the `suggestion` or `warning` level and won't block pull requests from merging. However, tests at the `error` level will block merging until the associated issue is fixed.

### Markdownlint

[Markdownlint](https://github.com/markdownlint/markdownlint) lints Markdown formatting and makes suggestions for improvements. In addition to reviewing the results of each test in GitHub, you can use the [markdownlint plugin for VSCode](https://marketplace.visualstudio.com/items?itemName=DavidAnson.vscode-markdownlint) to view suggestions locally.

Markdownlint tests for the Fluent Bit docs are stored in [`markdownlint.json`](https://github.com/fluent/fluent-bit-docs/blob/master/.markdownlint.json). These tests don't block pull requests from merging.

## Additional resources

For general guidance about writing documentation, consult the following resources:

- [Open Source Technical Documentation Essentials (LFC111)](https://training.linuxfoundation.org/training/open-source-technical-documentation-essentials-lfc111/)
- [Creating Effective Documentation for Developers (LFC112)](https://training.linuxfoundation.org/training/creating-effective-documentation-for-developers-lfc112/)
- [Google Technical Writing Courses for Engineers](https://developers.google.com/tech-writing)

<!-- vale on -->
<!-- markdownlint-disable MD033 -->
