# The casks

`Casks/` holds the casks of revisor, respaldo and pasaporte-mac. None of them has a release yet, so each is still a `Casks/<name>.rb.template`. They are not named `.rb`, because `brew readall` refuses a cask whose download does not exist yet. Delete a template when its real cask arrives.

## revisor and respaldo

Both will be casks of prebuilt binaries, for macOS and Linux on amd64 and arm64.

Nobody writes these casks by hand. When revisor or respaldo pushes a tag `vX.Y.Z`, its release workflow runs [GoReleaser](https://goreleaser.com/customization/homebrew_casks/), which publishes the GitHub release and commits `Casks/revisor.rb` or `Casks/respaldo.rb` here with the new version and checksums. A pre-release tag (`v1.2.0-rc.1`) leaves the cask as it is. To change a cask, change `homebrew_casks` in that tool's `.goreleaser.yaml` and release again.

Until the first release, `Casks/revisor.rb.template` and `Casks/respaldo.rb.template` show what GoReleaser will write.

There are no formulae that build revisor or respaldo from source. A formula and a cask with the same name in one tap make `brew install elpasaporte/tap/revisor` pick the formula, and `go install` already builds from source:

```bash
go install github.com/elpasaporte/revisor/cmd/revisor@latest
go install github.com/elpasaporte/respaldo/cmd/respaldo@latest
```

## pasaporte-mac

The macOS app has no release yet, so its cask is only a template: [`Casks/pasaporte-mac.rb.template`](../Casks/pasaporte-mac.rb.template) says how to turn it into a cask once the first release is out.
