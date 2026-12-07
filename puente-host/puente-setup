#!/bin/sh
# Writes the native-messaging manifests that let puente (and gopassbridge)
# talk to gopass-jsonapi. Homebrew cannot write to the home directory, so the
# user runs this once after "brew install puente-host".
set -eu

HOST="@HOST@"
NAME="com.justwatch.gopass"
BROWSERS="chrome chromium brave firefox"
# The Chrome Web Store ID and the Firefox add-on ID of gopassbridge, which
# puente keeps so both work with the same manifest.
CHROME_ORIGINS="chrome-extension://kkhfnlkhiapbiehimabddjbimfaijdhk/"
FIREFOX_EXTENSION="{eec37db0-22ad-4bf1-9068-5ae08df8c7e9}"

usage() {
	cat <<EOF
Usage: puente-setup [--extension-id ID]... install [browser...]
       puente-setup remove [browser...]
       puente-setup [--extension-id ID]... print browser

Writes or removes the manifest $NAME.json that points the browser to
$HOST.

Browsers: $BROWSERS. Without a browser, install writes the manifest for
each one that has a profile folder, and remove removes it from all of them.

  --extension-id ID   also allow this Chromium extension ID, for example an
                      unpacked build of puente
EOF
}

die() {
	echo "puente-setup: $*" >&2
	exit 1
}

# Prints the folder that holds the browser's profiles; install skips a browser
# whose folder is missing.
profile_dir() {
	case "$(uname -s)/$1" in
	Darwin/chrome) echo "$HOME/Library/Application Support/Google/Chrome" ;;
	Darwin/chromium) echo "$HOME/Library/Application Support/Chromium" ;;
	Darwin/brave) echo "$HOME/Library/Application Support/BraveSoftware/Brave-Browser" ;;
	Darwin/firefox) echo "$HOME/Library/Application Support/Firefox" ;;
	Linux/chrome) echo "$HOME/.config/google-chrome" ;;
	Linux/chromium) echo "$HOME/.config/chromium" ;;
	Linux/brave) echo "$HOME/.config/BraveSoftware/Brave-Browser" ;;
	Linux/firefox) echo "$HOME/.mozilla" ;;
	*) die "unknown browser or system: $(uname -s)/$1" ;;
	esac
}

manifest_dir() {
	case "$(uname -s)/$1" in
	Darwin/firefox) echo "$HOME/Library/Application Support/Mozilla/NativeMessagingHosts" ;;
	Linux/firefox) echo "$HOME/.mozilla/native-messaging-hosts" ;;
	*) echo "$(profile_dir "$1")/NativeMessagingHosts" ;;
	esac
}

manifest() {
	if [ "$1" = firefox ]; then
		key=allowed_extensions
		allowed="        \"$FIREFOX_EXTENSION\""
	else
		key=allowed_origins
		allowed=""
		for origin in $CHROME_ORIGINS; do
			allowed="${allowed:+$allowed,
}        \"$origin\""
		done
	fi
	cat <<EOF
{
    "name": "$NAME",
    "description": "Gopass wrapper to search and return passwords",
    "path": "$HOST",
    "type": "stdio",
    "$key": [
$allowed
    ]
}
EOF
}

install_one() {
	dir=$(manifest_dir "$1")
	mkdir -p "$dir"
	manifest "$1" >"$dir/$NAME.json"
	echo "$1: wrote $dir/$NAME.json"
}

remove_one() {
	file="$(manifest_dir "$1")/$NAME.json"
	if [ -f "$file" ]; then
		rm "$file"
		echo "$1: removed $file"
	fi
}

check_browser() {
	case " $BROWSERS " in
	*" $1 "*) ;;
	*) die "unknown browser: $1 (one of: $BROWSERS)" ;;
	esac
}

while [ $# -gt 0 ]; do
	case "$1" in
	--extension-id)
		[ $# -ge 2 ] || die "--extension-id needs an ID"
		case "$2" in
		*[!a-p]* | "") die "not a Chromium extension ID: $2" ;;
		esac
		CHROME_ORIGINS="$CHROME_ORIGINS chrome-extension://$2/"
		shift 2
		;;
	-h | --help)
		usage
		exit 0
		;;
	*) break ;;
	esac
done

[ $# -ge 1 ] || {
	usage >&2
	exit 2
}
command="$1"
shift
for browser in "$@"; do
	check_browser "$browser"
done

case "$command" in
install)
	[ -x "$HOST" ] || die "the host $HOST is missing; reinstall puente-host"
	if [ $# -gt 0 ]; then
		for browser in "$@"; do
			install_one "$browser"
		done
	else
		found=""
		for browser in $BROWSERS; do
			if [ -d "$(profile_dir "$browser")" ]; then
				install_one "$browser"
				found=1
			fi
		done
		[ -n "$found" ] || die "no browser profile found; name the browser, for example: puente-setup install chrome"
	fi
	;;
remove)
	targets="${*:-$BROWSERS}"
	for browser in $targets; do
		remove_one "$browser"
	done
	;;
print)
	[ $# -eq 1 ] || die "print needs one browser"
	manifest "$1"
	;;
*)
	usage >&2
	exit 2
	;;
esac
