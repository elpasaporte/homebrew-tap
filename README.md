# homebrew-tap

![El Pasaporte logo: a passport with a key on its cover](https://raw.githubusercontent.com/elpasaporte/.github/main/brand/logo.svg)

*El pasaporte* is Spanish for "the passport": a family of tools that take one gopass password store to every device. This repository is its Homebrew tap.

```bash
brew tap elpasaporte/tap
```

## What is in it

| Name | Kind | What it installs |
| --- | --- | --- |
| `revisor` | cask | [revisor](https://github.com/elpasaporte/revisor), which checks a gopass store for weak, reused, leaked and old passwords. |
| `respaldo` | cask | [respaldo](https://github.com/elpasaporte/respaldo), which makes a printable recovery kit for the GPG key of a gopass store. |
| `puente-host` | formula | The native messaging host for [puente](https://github.com/elpasaporte/puente), the browser extension, and the `puente-setup` command that registers it with the browsers. |

`puente-host` installs its two scripts, which live in this repository, from a tag `puente-host-X.Y.Z`; `--HEAD` takes them from `main`:

```bash
brew install elpasaporte/tap/puente-host
```

## revisor and respaldo

Both are casks of prebuilt binaries, for macOS and Linux on amd64 and arm64:

```bash
brew install elpasaporte/tap/revisor elpasaporte/tap/respaldo
```

Nobody writes these casks by hand. When revisor or respaldo pushes a tag `vX.Y.Z`, its release workflow runs [GoReleaser](https://goreleaser.com/customization/homebrew_casks/), which publishes the GitHub release and commits `Casks/revisor.rb` or `Casks/respaldo.rb` here with the new version and checksums. A pre-release tag (`v1.2.0-rc.1`) leaves the cask as it is. To change a cask, change `homebrew_casks` in that tool's `.goreleaser.yaml` and release again.

Until the first release, `Casks/revisor.rb.template` and `Casks/respaldo.rb.template` show what GoReleaser will write. They are not named `.rb`, because `brew readall` refuses a cask whose download does not exist yet. Delete a template when its real cask arrives.

There are no formulae that build revisor or respaldo from source. A formula and a cask with the same name in one tap make `brew install elpasaporte/tap/revisor` pick the formula, and `go install` already builds from source:

```bash
go install github.com/elpasaporte/revisor/cmd/revisor@latest
go install github.com/elpasaporte/respaldo/cmd/respaldo@latest
```

## puente-host

A browser extension can talk to a program on the computer only through a native messaging host: the browser reads a small JSON manifest from a folder in the home directory, and the manifest names the program to start. The manifest for puente is `com.justwatch.gopass.json`, the name that gopassbridge and `gopass-jsonapi configure` use, so puente and gopassbridge both work with it. It allows the Chrome Web Store IDs `kkhfnlkhiapbiehimabddjbimfaijdhk` of gopassbridge and `dcfljialplggfhjgbpjgkmdidipijddc` of puente, the Microsoft Edge Add-ons ID `odokaiomapelokcpchbfmhhjmkgddlej` of puente, and the Firefox IDs `puente@elpasaporte.github.io` of puente and `{eec37db0-22ad-4bf1-9068-5ae08df8c7e9}` of gopassbridge.

The host starts `gpg-agent`, works around the open-files limit of macOS that makes gnupg 2.5 hang, and then runs `pilar listen`. [pilar](https://github.com/elpasaporte/pilar) is El Pasaporte's copy of gopass-jsonapi: it answers every message gopass-jsonapi answers, and adds the ones puente needs, such as the folder icons of the store. The formula installs the binary of a pilar release for the machine. Homebrew cannot write to the home directory when it installs a formula, so after the install run:

```bash
puente-setup install
```

`puente-setup install` writes the manifest for each of Chrome, Chrome Beta, Chromium, Brave, Edge and Firefox that has a profile folder; name the browsers to choose them (`puente-setup install brave firefox`). It replaces a manifest that `gopass-jsonapi configure` wrote. Add `--extension-id <id>` to also allow an unpacked build of puente, `puente-setup print chrome` shows a manifest without writing it, and `puente-setup remove` takes them all away again.

## pasaporte-mac

The macOS app has no release yet, so its cask is only a template: [`Casks/pasaporte-mac.rb.template`](Casks/pasaporte-mac.rb.template) says how to turn it into a cask once the first release is out.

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
