# TheAngryPit tap 🍺 — my tools, one `brew install` away

Homebrew formulae for tools by [TheAngryPit](https://github.com/TheAngryPit).

## Install

```bash
brew install theangrypit/tap/mailcrawl
```

| Formula | What it is |
|---|---|
| [mailcrawl](https://github.com/TheAngryPit/mailcrawl) | Local mail archive with search, thread reads and a read-only MCP server |
| [thehivecomb](https://github.com/TheAngryPit/TheHiveComb) | Local skill vault gateway for Apple silicon and Linux x86_64 (Ubuntu 24.04 preview) |

## TheHiveComb beta

The gateway requires Node 26.15.1 or a newer 26.x patch. If `"$(brew --prefix node@26)/bin/node" --version` still reports an older patch after installation, run `brew upgrade node@26` before starting the gateway.

```bash
brew update
brew install theangrypit/tap/thehivecomb
thehivecomb --help
```

**Upgrading from beta.4?** Read the [upgrade and rollback guide](https://github.com/TheAngryPit/TheHiveComb/blob/v0.1.0-beta.5/docs/upgrade.md) first and follow its beta.4 to beta.5 steps before upgrading to beta.6. Save the gateway command and directory, make a private backup and keep verified copies of the old gateway and plugin. Homebrew can remove the previous version.

**Upgrading from beta.5?** Read the [beta.6 upgrade and rollback guide](https://github.com/TheAngryPit/TheHiveComb/blob/v0.1.0-beta.6/docs/upgrade.md). Save a private backup and verified copies of the old gateway and plugin first. If you use ClawHub, confirm the matching plugin is available. When the gateway is idle, run `brew update` and `brew upgrade theangrypit/tap/thehivecomb`. Restart the gateway with the same vault and settings. The formula installs the gateway and CLI without enrolling agents or enabling suggestions.

Check the gateway startup result for a locally linked plugin. If you installed through ClawHub, follow the [separate plugin upgrade steps](https://github.com/TheAngryPit/TheHiveComb/blob/v0.1.0-beta.6/docs/clawhub.md#update-a-clawhub-copy), including the check for a pinned version. Restart OpenClaw when idle after a plugin update.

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
