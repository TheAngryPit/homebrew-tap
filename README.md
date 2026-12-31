# TheAngryPit tap 🍺 — my tools, one `brew install` away

Homebrew formulae for tools by [TheAngryPit](https://github.com/TheAngryPit).

## Install

```bash
brew install theangrypit/tap/mailcrawl
```

| Formula | What it is |
|---|---|
| [mailcrawl](https://github.com/TheAngryPit/mailcrawl) | Local mail archive with search, thread reads and a read-only MCP server |
| [mailcrawl-blood](https://github.com/TheAngryPit/mailcrawl/releases/tag/blood-0.11.0) | Native MailCrawl for Apple silicon on macOS 15 or later. Installs alongside `mailcrawl` |
| [thehivecomb](https://github.com/TheAngryPit/TheHiveComb) | Local skill vault gateway for Apple silicon and Linux x86_64 (Ubuntu 24.04 preview) |

## MailCrawl Blood

```sh
brew install theangrypit/tap/mailcrawl-blood
mailcrawl-blood --help
```

Keyword search works without a model. For optional semantic search, run `mailcrawl-embeddings status` to see the local options before downloading anything.

## TheHiveComb beta

Install the gateway once on Apple silicon or Linux x86_64. The formula includes the CLI and the local gateway. You decide which agents to enroll. Automatic suggestions stay off by default.

```sh
brew update
brew install theangrypit/tap/thehivecomb
thehivecomb --version
```

Expect `0.1.0-beta.7`. The gateway requires Node 26.15.1 or a newer 26.x patch. If `"$(brew --prefix node@26)/bin/node" --version` shows an older patch, run `brew upgrade node@26` before starting the gateway.

**Try Hermes.** The [sample walkthrough](https://github.com/TheAngryPit/TheHiveComb/blob/v0.1.0-beta.7/docs/hermes.md) uses a separate profile. You can try the shared vault without a Jev key and remove the connection when you finish.

**Upgrade from beta.6.** Read the [update and rollback guide](https://github.com/TheAngryPit/TheHiveComb/blob/v0.1.0-beta.7/docs/upgrade.md) before upgrading. Keep a private backup, the old service command and verified copies of the old gateway and plugin. Homebrew can remove the previous version. For a ClawHub plugin, confirm that [the matching version](https://github.com/TheAngryPit/TheHiveComb/blob/v0.1.0-beta.7/docs/clawhub.md#update-a-clawhub-copy) is available first.

When the gateway is idle, run `brew update` and `brew upgrade theangrypit/tap/thehivecomb`. Restart the service with its existing settings. Check the linked plugin result at startup. Update a ClawHub install separately and restart OpenClaw when idle. Check one known skill before removing your backup.

**On an older beta?** Use the [beta.4 to beta.5 steps](https://github.com/TheAngryPit/TheHiveComb/blob/v0.1.0-beta.5/docs/upgrade.md) and [beta.5 to beta.6 steps](https://github.com/TheAngryPit/TheHiveComb/blob/v0.1.0-beta.6/docs/upgrade.md) as needed. Use the archived releases for the intermediate versions. Homebrew installs the current formula.

We verify both archives from the immutable GitHub release before updating their checksums here.

## How a Mailcrawl release gets here

1. A version tag on the tool's repo starts its `release` workflow. Only the owner can create version tags.
2. That workflow builds the files in GitHub Actions, runs the tool's checks, attests where the files were built, and publishes them to an immutable GitHub release.
3. `update formula` in this repo downloads the release, refuses it unless the attestation came from that repo's `release.yml` and the checksum matches, then installs and tests the formula and opens a pull request.
4. The owner merges it. Every formula pins the file's SHA-256, so Homebrew refuses a file that changed after release.

## Repository settings this relies on

Code can't hold these, so they are set on GitHub:

- Each tool's repo has a tag ruleset on `v*` that only the owner can bypass, so nobody else can cut a release.
- Each tool's repo has immutable releases turned on, so a published file can't be replaced.
- This repo allows GitHub Actions to create pull requests, and `main` takes changes only through a pull request. A pull request opened by `update formula` gets no `tap tests` run of its own (GitHub starts no workflow from its own token), so that update run's link in the pull request body is its check.

## Check a file yourself

```bash
gh release download v0.1.0 --repo TheAngryPit/mailcrawl --pattern 'mailcrawl-0.1.0.tar.gz'
gh attestation verify mailcrawl-0.1.0.tar.gz --repo TheAngryPit/mailcrawl
```

## Development

```bash
scripts/check-formulae.sh
```

Runs `brew style`, `brew audit --strict --online`, install and `brew test` on every formula, as CI does.

## License

MIT.
