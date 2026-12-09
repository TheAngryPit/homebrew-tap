# TheAngryPit tap 🍺 — my tools, one `brew install` away

Homebrew formulae for tools by [TheAngryPit](https://github.com/TheAngryPit).

## Install

```bash
brew install theangrypit/tap/mailcrawl
```

| Formula | What it is |
|---|---|
| [mailcrawl](https://github.com/TheAngryPit/mailcrawl) | Local mail archive with search, thread reads and a read-only MCP server |

## How a release gets here

1. A version tag on the tool's repo starts its `release` workflow. Only the owner can create version tags.
2. That workflow builds the files in GitHub Actions, runs the tool's checks, attests where the files were built, and publishes them to an immutable GitHub release.
3. `update formula` in this repo downloads the release, refuses it unless the attestation came from that repo's `release.yml` and the checksum matches, then installs and tests the formula and opens a pull request.
4. The owner merges it. Every formula pins the file's SHA-256, so Homebrew refuses a file that changed after release.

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
