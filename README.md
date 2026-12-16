# homebrew-tap

![El Pasaporte logo: a passport with a key on its cover](https://raw.githubusercontent.com/elpasaporte/.github/main/brand/logo.svg)

*El pasaporte* is Spanish for "the passport": a family of tools that take one gopass password store to every device. This repository is its Homebrew tap.

```bash
brew tap elpasaporte/tap
```

## What is in it

| Name | Kind | What it installs |
| --- | --- | --- |
| `puente-host` | formula | The native messaging host for [puente](https://github.com/elpasaporte/puente), the browser extension, and the `puente-setup` command that registers it with the browsers. |
| `revisor` | cask, with its first release | [revisor](https://github.com/elpasaporte/revisor), which checks a gopass store for weak, reused, leaked and old passwords. |
| `respaldo` | cask, with its first release | [respaldo](https://github.com/elpasaporte/respaldo), which makes a printable recovery kit for the GPG key of a gopass store. |
| `pasaporte-mac` | cask, with its first release | [pasaporte-mac](https://github.com/elpasaporte/pasaporte-mac), the macOS app. |

## puente-host

```bash
brew install elpasaporte/tap/puente-host
puente-setup install
```

The formula installs the host and [pilar](https://github.com/elpasaporte/pilar), El Pasaporte's copy of gopass-jsonapi. Homebrew cannot write to the home directory, so `puente-setup install` writes the browser manifests after the install. [docs/puente-host.md](docs/puente-host.md) explains the manifest, the extension IDs it allows and the options of `puente-setup`.

## revisor, respaldo and pasaporte-mac

These tools have no release yet, so the tap has no cask to install for them. Each cask arrives with the tool's first release; until then `Casks/` holds only templates. To build revisor or respaldo from source now:

```bash
go install github.com/elpasaporte/revisor/cmd/revisor@latest
go install github.com/elpasaporte/respaldo/cmd/respaldo@latest
```

[docs/casks.md](docs/casks.md) explains how GoReleaser writes the casks and why the tap has no formulae for these tools.

## Development

```bash
just ci      # brew style on the formulae and casks, shellcheck and shfmt, and the puente-setup tests
just audit   # brew audit --strict --new, when this folder is the tapped elpasaporte/tap
just fmt     # format the scripts and fix what brew style can
```

CI runs `brew test-bot --only-tap-syntax` (style, `brew readall` and `brew audit` on the whole tap) and the script checks.

## Related

- [pasaporte-android](https://github.com/elpasaporte/pasaporte-android): the Android client.
- [puente](https://github.com/elpasaporte/puente): the browser extension.

## License

MIT, see [LICENSE](LICENSE).
