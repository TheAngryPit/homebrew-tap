# TheAngryPit tap 🍺 — my tools, one `brew install` away

Homebrew formulae for tools by [TheAngryPit](https://github.com/TheAngryPit).

## Install

```bash
brew install theangrypit/tap/mailcrawl
```

| Formula | What it is |
|---|---|
| [mailcrawl](https://github.com/TheAngryPit/mailcrawl) | Local mail search in Blood for Apple silicon on macOS 15 or later |
| [thehivecomb](https://github.com/TheAngryPit/TheHiveComb) | Local skill vault gateway for Apple silicon and Linux x86_64 (Ubuntu 24.04 preview) |

## MailCrawl

Run `mailcrawl --help` after installation. The old `mailcrawl-blood` name points to the same executable.

If the separate `mailcrawl-blood` formula is still linked, run `brew unlink theangrypit/tap/mailcrawl-blood` before installing or upgrading `theangrypit/tap/mailcrawl`. Keep the old keg until you verify the new command. Check `type -a mailcrawl` for older launchers on your PATH.

Upgrading from Python changes the executable and platform requirements. Back up the archive and configuration before upgrading. Installation does not convert data or change scheduled jobs. Review the [profile transfer guide](https://github.com/TheAngryPit/mailcrawl/blob/main/src/blood/mailcrawl/PRIVATE-CANDIDATE.md#rehearse-a-transfer-from-python) before using existing data.

Keyword search works without a model. For optional semantic search, run `mailcrawl-embeddings status` to see the local options before downloading anything.

## TheHiveComb beta

Install the gateway once on Apple silicon or Linux x86_64. The formula includes the CLI and the local gateway. You decide which agents to enroll. Automatic suggestions stay off by default.

```sh
brew update
brew install theangrypit/tap/thehivecomb
thehivecomb --version
```

Expect `0.1.0-beta.9.3`. The gateway requires Node 26.15.1 or a newer 26.x patch. If `"$(brew --prefix node@26)/bin/node" --version` shows an older patch, run `brew upgrade node@26` before starting the gateway.

**Try Hermes.** The [sample walkthrough](https://github.com/TheAngryPit/TheHiveComb/blob/v0.1.0-beta.9.3/docs/hermes.md) uses a separate profile. You can try the shared vault without a Jev key and remove the connection when you finish.

**Try Pi Roam.** The [optional plugin](https://github.com/TheAngryPit/TheHiveComb/blob/v0.1.0-beta.9.3/integrations/pi/roam/README.md) can give each main session its own vault. It stays off unless you install and enable it. A shared MCP connector still shares access.

**Upgrade from beta.8 or beta.9.** Read the [update and rollback guide](https://github.com/TheAngryPit/TheHiveComb/blob/v0.1.0-beta.9.3/docs/upgrade.md) before upgrading. Keep a private backup, the old service command and verified copies of the old gateway and plugin. Homebrew can remove the previous version. For a ClawHub plugin, confirm that [the matching version](https://github.com/TheAngryPit/TheHiveComb/blob/v0.1.0-beta.9.3/docs/clawhub.md#update-a-clawhub-copy) is available first.

When the gateway is idle, run `brew update` and `brew upgrade theangrypit/tap/thehivecomb`. Restart the service with its existing settings. Check the linked plugin result at startup. Update a ClawHub install separately and restart OpenClaw when idle. Check one known skill before removing your backup.

**On an older beta?** Use the [beta.4 to beta.5 steps](https://github.com/TheAngryPit/TheHiveComb/blob/v0.1.0-beta.5/docs/upgrade.md) and [beta.5 to beta.6 steps](https://github.com/TheAngryPit/TheHiveComb/blob/v0.1.0-beta.6/docs/upgrade.md) and the [beta.7](https://github.com/TheAngryPit/TheHiveComb/blob/v0.1.0-beta.7/docs/upgrade.md) and [beta.8](https://github.com/TheAngryPit/TheHiveComb/blob/v0.1.0-beta.8/docs/upgrade.md) guides as needed. Use the archived releases for the intermediate versions. Homebrew installs the current formula.

We verify both archives from the immutable GitHub release before updating their checksums here.

## Updating MailCrawl

Check the runtime and optional setup archives against the [published release](https://github.com/TheAngryPit/mailcrawl/releases/tag/blood-0.11.0). Pin both SHA-256 digests in the formula. Submit changes by pull request. The owner merges after the tap checks pass.

## Development

```bash
scripts/check-formulae.sh
```

Runs `brew style`, `brew audit --strict --online`, install and `brew test` on every formula, as CI does.

## License

MIT.
