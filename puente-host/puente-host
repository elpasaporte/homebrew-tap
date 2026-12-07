#!/bin/sh
# The native-messaging host that puente's manifests point to. The browser
# starts it with a bare environment, so it finds gpg and gopass itself and then
# hands stdin and stdout to gopass-jsonapi.

export PATH="@HOMEBREW_PREFIX@/bin:/usr/local/bin:/usr/bin:/bin:$PATH"

# macOS gives a process an open-files limit near 2^31. gnupg 2.5 calls fstat()
# on every possible descriptor when it starts and hangs, so gpg-agent never
# makes its socket.
ulimit -n 10240 2>/dev/null

# A browser has no terminal, so start the agent here: it then asks for the
# passphrase through the graphical pinentry.
gpgconf --launch gpg-agent 2>/dev/null

exec "@GOPASS_JSONAPI@" listen
