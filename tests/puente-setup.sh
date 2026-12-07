#!/bin/sh
# Runs puente-setup against a throwaway home folder and checks the manifests it
# writes and removes.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

host="$work/libexec/puente-host"
mkdir -p "$work/libexec" "$work/home"
sed "s|@HOST@|$host|" "$root/puente-host/puente-setup.sh" >"$work/puente-setup"
chmod +x "$work/puente-setup"
setup() { HOME="$work/home" "$work/puente-setup" "$@"; }

fail() {
	echo "FAIL: $*" >&2
	exit 1
}

# json FILE KEY VALUE: the manifest is valid JSON and KEY holds VALUE.
json() {
	python3 - "$@" <<'EOF' || fail "$1: $2 is not $3"
import json, sys
path, key, want = sys.argv[1:]
with open(path) as f:
    got = json.load(f)[key]
sys.exit(0 if (want in got if isinstance(got, list) else got == want) else 1)
EOF
}

setup install >/dev/null 2>&1 && fail "install ran without the host"
sed "s|@GOPASS_JSONAPI@|/bin/true|; s|@HOMEBREW_PREFIX@|$work|" \
	"$root/puente-host/puente-host.sh" >"$host"
chmod +x "$host"

setup install >/dev/null 2>&1 && fail "install found a browser in an empty home"

case "$(uname -s)" in
Darwin)
	support="$work/home/Library/Application Support"
	chrome="$support/Google/Chrome"
	brave="$support/BraveSoftware/Brave-Browser/NativeMessagingHosts"
	firefox_profiles="$support/Firefox"
	firefox="$support/Mozilla/NativeMessagingHosts"
	;;
Linux)
	chrome="$work/home/.config/google-chrome"
	brave="$work/home/.config/BraveSoftware/Brave-Browser/NativeMessagingHosts"
	firefox_profiles="$work/home/.mozilla"
	firefox="$work/home/.mozilla/native-messaging-hosts"
	;;
*) fail "unsupported system $(uname -s)" ;;
esac
mkdir -p "$chrome" "$firefox_profiles"
chrome="$chrome/NativeMessagingHosts"

setup install >/dev/null
manifest="com.justwatch.gopass.json"
json "$chrome/$manifest" name com.justwatch.gopass
json "$chrome/$manifest" path "$host"
json "$chrome/$manifest" type stdio
json "$chrome/$manifest" allowed_origins "chrome-extension://kkhfnlkhiapbiehimabddjbimfaijdhk/"
json "$firefox/$manifest" path "$host"
json "$firefox/$manifest" allowed_extensions "{eec37db0-22ad-4bf1-9068-5ae08df8c7e9}"
[ -e "$brave/$manifest" ] && fail "install wrote for brave, which has no profile"

setup --extension-id abcdefghijklmnopabcdefghijklmnop install brave >/dev/null
json "$brave/$manifest" allowed_origins "chrome-extension://abcdefghijklmnopabcdefghijklmnop/"
json "$brave/$manifest" allowed_origins "chrome-extension://kkhfnlkhiapbiehimabddjbimfaijdhk/"

setup --extension-id "../x" print chrome >/dev/null 2>&1 && fail "accepted a bad extension ID"
setup install safari >/dev/null 2>&1 && fail "accepted an unknown browser"

setup remove chrome >/dev/null
[ -e "$chrome/$manifest" ] && fail "remove chrome left its manifest"
[ -e "$firefox/$manifest" ] || fail "remove chrome removed the firefox manifest"
setup remove >/dev/null
[ -e "$firefox/$manifest" ] && fail "remove left the firefox manifest"
[ -e "$brave/$manifest" ] && fail "remove left the brave manifest"

echo "puente-setup: all checks passed"
