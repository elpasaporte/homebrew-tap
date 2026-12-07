# CLAUDE.md

The Homebrew tap of the elpasaporte tools (`brew tap elpasaporte/tap`). The README says what each formula is.

## Commands

```bash
just ci      # brew style, shellcheck + shfmt, tests/puente-setup.sh
just audit   # brew audit --strict --new, only when this folder is the tapped elpasaporte/tap
```

Run brew with `HOMEBREW_NO_AUTO_UPDATE=1` (the justfile sets it). Never `brew install` or `brew tap` on the development machine to test a formula; CI runs `brew test-bot --only-tap-syntax`.

## Rules

- `revisor`, `respaldo` and `puente-host` are head-only until their repositories publish releases. When one does, add `url` and `sha256` from the release and keep `head`.
- The Go formulae build `./cmd/<name>` and their test runs `<name> --help`; change both if the layout of that repository changes.
- `puente-host` installs `puente-host/puente-host.sh` and `puente-host/puente-setup.sh` from this repository, with `@HOMEBREW_PREFIX@`, `@GOPASS_JSONAPI@` and `@HOST@` filled in by `inreplace`. Keep the placeholders in step with the formula.
- The manifest is `com.justwatch.gopass` with the IDs gopass-jsonapi itself writes (`internal/jsonapi/manifest` in gopasspw/gopass-jsonapi), so the extension and `gopass-jsonapi configure` stay interchangeable. Homebrew cannot write to the home directory, so only `puente-setup` writes manifests, never the formula.
- No file in `Casks/` ends in `.rb` unless it holds a real cask: `brew readall` fails on one that does not. The macOS cask is `Casks/pasaporte-mac.rb.template` until a release exists.
- This repository is public: no key, store entry, `.gpg-id`, address or token, and no real home paths in tests.
