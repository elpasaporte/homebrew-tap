export HOMEBREW_NO_AUTO_UPDATE := "1"

tap := "elpasaporte/tap"

default:
    @just --list

# Every check that runs without tapping: style, the shell scripts, their tests.
ci: style lint test

# Homebrew's RuboCop rules on the formulae and the casks (templates are skipped).
style:
    brew style Formula Casks

# shellcheck and shfmt on puente-host's scripts and the tests.
lint:
    shellcheck puente-host/puente-host puente-host/puente-setup tests/puente-setup-test
    shfmt --diff puente-host tests

# puente-setup against a throwaway home folder.
test:
    sh tests/puente-setup-test

fmt:
    shfmt --write puente-host tests
    brew style --fix Formula Casks

# brew audit needs the tap installed; it runs when the tapped copy is this folder.
audit:
    #!/bin/sh
    set -eu
    tapped=$(brew --repository {{ tap }})
    if [ "$(cd "$tapped" 2>/dev/null && pwd -P)" != "$(pwd -P)" ]; then
        echo "{{ tap }} is not tapped from this folder; skipping brew audit (CI runs it)"
        exit 0
    fi
    brew audit --strict --new --tap={{ tap }}
