# CLAUDE.md

The Homebrew tap of the elpasaporte tools (`brew tap elpasaporte/tap`). The README says what each formula and cask is; `docs/puente-host.md` and `docs/casks.md` hold the detail.

## Commands

```bash
just ci      # brew style on Formula and Casks, shellcheck + shfmt, tests/puente-setup-test
just audit   # brew audit --strict --new, only when this folder is the tapped elpasaporte/tap
```

Run brew with `HOMEBREW_NO_AUTO_UPDATE=1` (the justfile sets it). Never `brew install` or `brew tap` on the development machine to test a formula; CI runs `brew test-bot --only-tap-syntax`.

## Rules

- **`Casks/revisor.rb` and `Casks/respaldo.rb` belong to GoReleaser.** The release workflow of each tool commits them on a `v*` tag (`homebrew_casks` in its `.goreleaser.yaml`, with the secret `HOMEBREW_TAP_GITHUB_TOKEN`). Do not edit them here: change the tool's goreleaser config and release again. Until the first release they are `Casks/<name>.rb.template`; delete a template when its real cask arrives.
- **No `revisor` or `respaldo` formula.** A formula with a cask's name in the same tap wins `brew install elpasaporte/tap/<name>`; building from source is `go install`. The casks have no `depends_on`, because goreleaser prints `dependencies` in a layout `brew style` refuses; they name what they need in `caveats`.
- **`puente-host` installs from a tag of this repository** (`puente-host-X.Y.Z`, the tarball in `url` and `sha256`), and `head` stays. To release a change to its scripts, tag `main`, push the tag, and update `url` and `sha256`. A head-only formula is not enough: Homebrew clones it in its sandbox, which cannot read `~/Documents`, so git fails when its config includes a file there.
- The scripts have no `.sh` extension on purpose: `brew test-bot` checks every `*.sh` file in a tap with bash rules, and these are POSIX `sh`.
- `puente-host` installs `puente-host/puente-host` and `puente-host/puente-setup` from this repository, with `@HOMEBREW_PREFIX@`, `@PILAR@` and `@HOST@` filled in by `inreplace`. Keep the placeholders in step with the formula.
- **The host program is [pilar](https://github.com/elpasaporte/pilar)**, El Pasaporte's copy of gopass-jsonapi, which GoReleaser builds on each pilar tag `vX.Y.Z-pilar.N`. The formula has one `pilar` resource per OS and architecture (`pilar_<os>_<arch>.tar.gz`), each with `version` set because Homebrew cannot read it from that URL. A new pilar release changes the four resources (`url`, `version`, and `sha256` from the release's `checksums.txt`) and raises `revision`, so installed copies upgrade; a change to the scripts is a new `puente-host` tag, which resets `revision`.
- The manifest is `com.justwatch.gopass` with the IDs gopass-jsonapi itself writes (`internal/jsonapi/manifest` in gopasspw/gopass-jsonapi), so the extension and `gopass-jsonapi configure` stay interchangeable. The Chromium manifests also allow puente's Chrome Web Store ID, `dcfljialplggfhjgbpjgkmdidipijddc`, and its Microsoft Edge Add-ons ID, `odokaiomapelokcpchbfmhhjmkgddlej` (the CRX ID in Partner Center), and the Firefox manifest allows puente's own ID, `puente@elpasaporte.github.io`, which must match `browser_specific_settings.gecko.id` in puente's Firefox manifest. Homebrew cannot write to the home directory, so only `puente-setup` writes manifests, never the formula.
- No file in `Casks/` ends in `.rb` unless it holds a real cask with a real download: `brew readall` fails on one that does not. The macOS cask is `Casks/pasaporte-mac.rb.template` until a release exists.
- This repository is public: no key, store entry, `.gpg-id`, address or token, and no real home paths in tests.
