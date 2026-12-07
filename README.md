# homebrew-tap

*El pasaporte* is Spanish for "the passport": a family of tools that take one gopass password store to every device. This repository is its Homebrew tap.

```bash
brew tap elpasaporte/tap
```

## Formulae

| Formula | What it installs |
| --- | --- |
| `revisor` | [revisor](https://github.com/elpasaporte/revisor), which checks a gopass store for problems. |
| `respaldo` | [respaldo](https://github.com/elpasaporte/respaldo), which backs up a gopass store. |
| `puente-host` | The native messaging host for [puente](https://github.com/elpasaporte/puente), the browser extension, and the `puente-setup` command that registers it with the browsers. |

`revisor` and `respaldo` have no release yet, so they build from the `main` branch and need `--HEAD`:

```bash
brew install --HEAD elpasaporte/tap/revisor elpasaporte/tap/respaldo
```

`puente-host` also builds from `main`, because its two scripts live in this repository.

## puente-host

A browser extension can talk to a program on the computer only through a native messaging host: the browser reads a small JSON manifest from a folder in the home directory, and the manifest names the program to start. The manifest for puente is `com.justwatch.gopass.json`, the name that gopassbridge and `gopass-jsonapi configure` use, so puente and gopassbridge both work with it. It allows the Chrome Web Store ID `kkhfnlkhiapbiehimabddjbimfaijdhk` and the Firefox ID `{eec37db0-22ad-4bf1-9068-5ae08df8c7e9}`.

The host starts `gpg-agent`, works around the open-files limit of macOS that makes gnupg 2.5 hang, and then runs `gopass-jsonapi listen`. Homebrew cannot write to the home directory when it installs a formula, so after the install run:

```bash
brew install --HEAD elpasaporte/tap/puente-host
puente-setup install
```

`puente-setup install` writes the manifest for each of Chrome, Chromium, Brave and Firefox that has a profile folder; name the browsers to choose them (`puente-setup install brave firefox`). It replaces a manifest that `gopass-jsonapi configure` wrote. Add `--extension-id <id>` to also allow an unpacked build of puente, `puente-setup print chrome` shows a manifest without writing it, and `puente-setup remove` takes them all away again.

## Casks

The macOS app has no release yet, so its cask is only a template: [`Casks/pasaporte-mac.rb.template`](Casks/pasaporte-mac.rb.template) says how to turn it into a cask once the first release is out.

## Development

```bash
just ci      # brew style, shellcheck and shfmt, and the puente-setup tests
just audit   # brew audit --strict --new, when this folder is the tapped elpasaporte/tap
just fmt     # format the scripts and fix what brew style can
```

CI runs `brew test-bot --only-tap-syntax` (style, `brew readall` and `brew audit` on the whole tap) and the script checks.

## Related

- [passwords-droid](https://github.com/elpasaporte/passwords-droid): the Android client.
- [puente](https://github.com/elpasaporte/puente): the browser extension.

## License

MIT, see [LICENSE](LICENSE).
